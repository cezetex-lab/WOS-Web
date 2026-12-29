// @vitest-environment node
/**
 * db-ceo-role-and-org.test.ts — penjaga P1-F14-J (role ceo) + seed hr_org.
 *
 * Menguji EFEK di DB live:
 *   - role ceo ada di role_codes/admin_roles/permission sets; NRP001 memakai ceo
 *     pada user_roles dan user_role_assignments; NRP100 tetap admin_pusat.
 *   - hr_org berisi 17 karyawan, satu root (NRP001), tanpa siklus/yatim.
 *   - simulasi JWT (transaksi ROLLBACK): NRP001 lolos gate admin, NRP100 tetap
 *     lolos sebagai admin_pusat, worker NRP002 ditolak.
 *   - tidak ada lagi gate fungsi yang hanya menerima literal admin_pusat.
 */
import { describe, expect, it } from 'vitest';
import { hasDb, inRolledBackTx, withDb } from '../helpers/db';

async function asUser(c: { query: (q: string, p?: unknown[]) => Promise<{ rows: Array<Record<string, unknown>> }> }, nrp: string) {
  const id = await c.query(`select auth_id from employees_core where nrp = $1`, [nrp]);
  expect(id.rows.length, `auth_id untuk ${nrp} harus ada`).toBeGreaterThan(0);
  await c.query(`select set_config('request.jwt.claim.sub', $1, true)`, [id.rows[0].auth_id]);
}

describe.skipIf(!hasDb())('P1-F14-J: role ceo NRP001', { timeout: 15000 }, () => {
  it('role ceo terdaftar di role_codes, admin_roles, dan mewarisi permission set admin_pusat', async () => {
    await withDb(async (c) => {
      const rc = await c.query(`select is_active from role_codes where code = 'ceo'`);
      expect(rc.rows.length, 'role_codes.ceo hilang').toBe(1);
      expect(rc.rows[0].is_active).toBe(true);

      const ar = await c.query(`select is_active, permissions from admin_roles where role_code = 'ceo'`);
      expect(ar.rows.length, 'admin_roles.ceo hilang').toBe(1);
      expect(ar.rows[0].is_active).toBe(true);
      expect(ar.rows[0].permissions).toEqual(['*']);

      const sets = await c.query(
        `select role_code, permission_set from role_permission_sets
          where role_code in ('admin_pusat','ceo') order by role_code, permission_set`,
      );
      const pusat = sets.rows.filter((r) => r.role_code === 'admin_pusat').map((r) => r.permission_set);
      const ceo = sets.rows.filter((r) => r.role_code === 'ceo').map((r) => r.permission_set);
      expect(pusat.length, 'admin_pusat harus punya permission set').toBeGreaterThan(0);
      expect(ceo, 'ceo harus mewarisi set yang sama dengan admin_pusat').toEqual(pusat);
    });
  });

  it('NRP001 memakai ceo (level 5) dan NRP100 tetap admin_pusat', async () => {
    await withDb(async (c) => {
      const ur = await c.query(`select nrp, role, role_level from user_roles where nrp in ('NRP001','NRP100') order by nrp`);
      expect(ur.rows).toEqual([
        { nrp: 'NRP001', role: 'ceo', role_level: 5 },
        { nrp: 'NRP100', role: 'admin_pusat', role_level: 3 },
      ]);

      const asg = await c.query(
        `select role_code, scope_type, scope_bu_id, is_primary
           from user_role_assignments where nrp = 'NRP001'`,
      );
      expect(asg.rows, 'NRP001 harus punya tepat satu assignment definitif ceo').toEqual([
        { role_code: 'ceo', scope_type: 'ENTERPRISE', scope_bu_id: 'BU04', is_primary: true },
      ]);
    });
  });

  it('semua gate admin_pusat di fungsi DB sudah menerima ceo', async () => {
    await withDb(async (c) => {
      const r = await c.query(
        `select p.proname
           from pg_proc p join pg_namespace n on n.oid = p.pronamespace
          where n.nspname = 'public'
            and p.prosrc like '%''admin_pusat''%'
            and p.prosrc not like '%''ceo''%'
          order by 1`,
      );
      expect(r.rows.map((x) => x.proname), 'masih ada gate yang menolak ceo').toEqual([]);
    });
  });
});

describe.skipIf(!hasDb())('hr_org: hierarki 17 karyawan', { timeout: 15000 }, () => {
  it('berisi 17 baris, satu root NRP001, semua atasan valid, tanpa siklus', async () => {
    await withDb(async (c) => {
      const total = await c.query(`select count(*)::int n from hr_org`);
      expect(total.rows[0].n).toBe(17);

      const roots = await c.query(`select nrp from hr_org where atasan_nrp is null order by nrp`);
      expect(roots.rows.map((r) => r.nrp)).toEqual(['NRP001']);

      const orphan = await c.query(
        `select h.nrp from hr_org h left join hr_org p on p.nrp = h.atasan_nrp
          where h.atasan_nrp is not null and p.nrp is null`,
      );
      expect(orphan.rows, 'atasan_nrp harus menunjuk karyawan yang ada').toEqual([]);

      const reachable = await c.query(
        `with recursive tree(nrp) as (
           select nrp from hr_org where atasan_nrp is null
           union all
           select h.nrp from hr_org h join tree t on h.atasan_nrp = t.nrp
         ) select count(*)::int n from tree`,
      );
      expect(reachable.rows[0].n, 'semua node harus terjangkau dari root (tanpa siklus)').toBe(17);
    });
  });
});

describe.skipIf(!hasDb())('simulasi JWT: gate admin untuk ceo/admin_pusat/worker', { timeout: 15000 }, () => {
  it('NRP001 (ceo): context role ceo, lolos authz, bisa baca org structure', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP001');
      const ctx = await c.query(`select get_current_user_context() as ctx`);
      expect(ctx.rows[0].ctx.role).toBe('ceo');
      expect(ctx.rows[0].ctx.role_level).toBe(5);
      expect(ctx.rows[0].ctx.is_owner).toBe(false);

      const gates = await c.query(
        `select authz_check_admin('employee.view_all') as can_admin,
                is_admin_or_owner() as admin_or_owner,
                authz_in_scope('NRP002') as in_scope`,
      );
      expect(gates.rows[0]).toEqual({ can_admin: true, admin_or_owner: true, in_scope: true });

      const org = await c.query(`select admin_get_org_structure() as res`);
      const res = org.rows[0].res;
      expect(res.ok).toBe(true);
      expect(res.data).toHaveLength(17);
      expect(res.data.filter((d: { atasan: string | null }) => !d.atasan).map((d: { nrp: string }) => d.nrp)).toEqual(['NRP001']);
    });
  });

  it('NRP100 (admin_pusat) tetap lolos; NRP002 (worker) ditolak', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP100');
      const ctx = await c.query(`select get_current_user_context() as ctx`);
      expect(ctx.rows[0].ctx.role).toBe('admin_pusat');
      const org = await c.query(`select admin_get_org_structure() as res`);
      expect(org.rows[0].res.ok).toBe(true);
      expect(org.rows[0].res.data).toHaveLength(17);
    });

    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP002');
      const gates = await c.query(
        `select authz_check_admin('employee.view_all') as can_admin,
                is_admin_or_owner() as admin_or_owner`,
      );
      expect(gates.rows[0]).toEqual({ can_admin: false, admin_or_owner: false });
      await expect(c.query(`select admin_get_org_structure()`)).rejects.toMatchObject({ code: '42501' });
    });
  });
});
