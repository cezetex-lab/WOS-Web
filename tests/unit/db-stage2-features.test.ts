// @vitest-environment node
/**
 * db-stage2-features.test.ts — penjaga tahap 2:
 *   - get_worker_benefits mengembalikan data hr_benefits (bukan stub '[]')
 *   - admin_export_sheet mengembalikan CSV nyata untuk role berizin
 *   - create_simper_request membuat permohonan SIMPER atas nama pemanggil
 * Semua penulisan diuji dalam transaksi ROLLBACK.
 */
import { describe, expect, it } from 'vitest';
import { hasDb, inRolledBackTx, withDb } from '../helpers/db';

async function asUser(
  c: { query: (q: string, p?: unknown[]) => Promise<{ rows: Array<Record<string, unknown>> }> },
  nrp: string,
) {
  const id = await c.query(`select auth_id from employees_core where nrp = $1`, [nrp]);
  expect(id.rows.length, `auth_id ${nrp} harus ada`).toBeGreaterThan(0);
  await c.query(`select set_config('request.jwt.claim.sub', $1, true)`, [id.rows[0].auth_id]);
}

describe.skipIf(!hasDb())('tahap 2: get_worker_benefits', { timeout: 15000 }, () => {
  it('mengembalikan baris hr_benefits milik worker', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP002');
      const r = await c.query(`select get_worker_benefits('NRP002') as res`);
      const res = r.rows[0].res as { ok: boolean; data: Array<Record<string, unknown>> };
      expect(res.ok).toBe(true);
      expect(res.data.length, 'NRP002 punya benefit di hr_benefits').toBeGreaterThan(0);
      expect(res.data[0]).toHaveProperty('jenis_benefit');
      expect(res.data[0]).toHaveProperty('nilai');
    });
  });

  it('menolak worker yang meminta benefit NRP lain', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP003');
      const r = await c.query(`select get_worker_benefits('NRP002') as res`);
      expect((r.rows[0].res as { ok: boolean }).ok).toBe(false);
    });
  });
});

describe.skipIf(!hasDb())('tahap 2: admin_export_sheet CSV', { timeout: 15000 }, () => {
  it('admin_pusat dan ceo mendapat CSV employees + payroll', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP100');
      const emp = await c.query(`select admin_export_sheet('employees') as res`);
      const eRes = emp.rows[0].res as { ok: boolean; csv: string; rows: number };
      expect(eRes.ok).toBe(true);
      expect(eRes.csv).toMatch(/^nrp,nama,email,divisi,business_unit_id,posisi,status_kerja,tanggal_masuk/);
      expect(eRes.rows).toBeGreaterThanOrEqual(17);
      expect(eRes.csv).toContain('NRP001');

      await asUser(c, 'NRP001');
      const pay = await c.query(`select admin_export_sheet('payroll') as res`);
      const pRes = pay.rows[0].res as { ok: boolean; csv: string; rows: number };
      expect(pRes.ok).toBe(true);
      expect(pRes.csv).toMatch(/^nrp,periode,base_salary/);
      expect(pRes.rows).toBeGreaterThan(0);
    });
  });

  it('admin_finance mendapat CSV; worker ditolak 42501; sheet asing ok:false', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP102');
      const r = await c.query(`select admin_export_sheet('attendance') as res`);
      const res = r.rows[0].res as { ok: boolean; rows: number };
      expect(res.ok).toBe(true);
      expect(res.rows).toBeGreaterThan(0);

      const unknown = await c.query(`select admin_export_sheet('tidak_ada') as res`);
      expect((unknown.rows[0].res as { ok: boolean }).ok).toBe(false);
    });

    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP002');
      await expect(c.query(`select admin_export_sheet('employees')`)).rejects.toMatchObject({ code: '42501' });
    });
  });
});

describe.skipIf(!hasDb())('tahap 2: create_simper_request', { timeout: 15000 }, () => {
  it('worker bisa mengirim permohonan dan melihatnya di get_simper_list', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP003');
      const r = await c.query(`select create_simper_request('PIT-1', 'Uji integrasi tahap 2') as res`);
      const res = r.rows[0].res as { ok: boolean; data?: { id: string; nrp: string; status: string } };
      expect(res.ok).toBe(true);
      expect(res.data?.nrp).toBe('NRP003');
      expect(res.data?.status).toBe('ACTIVE');

      const list = await c.query(`select get_simper_list('NRP003') as res`);
      const rows = (list.rows[0].res as { ok: boolean; data: Array<{ id: string }> }).data;
      expect(rows.some((x) => x.id === res.data?.id)).toBe(true);
    });
  });

  it('validasi zona/tujuan dan tanpa JWT ditolak', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP003');
      const badZone = await c.query(`select create_simper_request('ZONA-X', 'Tujuan valid') as res`);
      expect((badZone.rows[0].res as { ok: boolean }).ok).toBe(false);
      const badPurpose = await c.query(`select create_simper_request('PIT-1', 'x') as res`);
      expect((badPurpose.rows[0].res as { ok: boolean }).ok).toBe(false);
    });

    await inRolledBackTx(async (c) => {
      await c.query(`select set_config('request.jwt.claim.sub', '', true)`);
      await expect(c.query(`select create_simper_request('PIT-1', 'Tanpa login')`)).rejects.toMatchObject({ code: '42501' });
    });
  });
});

describe.skipIf(!hasDb())('tahap 2: get_emergency_procedures', { timeout: 15000 }, () => {
  it('user login mendapat prosedur + kontak darurat', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP002');
      const r = await c.query(`select get_emergency_procedures() as res`);
      const res = r.rows[0].res as { ok: boolean; data: Array<Record<string, unknown>> };
      expect(res.ok).toBe(true);
      expect(res.data.length).toBeGreaterThanOrEqual(6);
      const first = res.data.find((x) => x.code === 'EP-001');
      expect(first).toBeTruthy();
      expect(String(first?.steps)).toContain('Evakuasi');
      expect(String(first?.contact)).toContain('112');
    });
  });

  it('tanpa JWT ditolak 42501', async () => {
    await inRolledBackTx(async (c) => {
      await c.query(`select set_config('request.jwt.claim.sub', '', true)`);
      await expect(c.query(`select get_emergency_procedures()`)).rejects.toMatchObject({ code: '42501' });
    });
  });
});

describe.skipIf(!hasDb())('tahap 2: admin_update_emergency_contact', { timeout: 15000 }, () => {
  it('admin dapat mengisi kontak internal dan mengosongkannya tanpa nomor karangan', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP100');
      const updated = await c.query(
        `select admin_update_emergency_contact('EP-001', '  Posko HSE 021-555-0100 / Security 021-555-0101  ') as res`,
      );
      const res = updated.rows[0].res as { ok: boolean; code: string; contact: string | null };
      expect(res.ok).toBe(true);
      expect(res.code).toBe('EP-001');
      expect(res.contact).toBe('Posko HSE 021-555-0100 / Security 021-555-0101');

      const read1 = await c.query(`select get_emergency_procedures() as res`);
      const rows1 = (read1.rows[0].res as { data: Array<{ code: string; contact: string | null }> }).data;
      expect(rows1.find((x) => x.code === 'EP-001')?.contact).toBe('Posko HSE 021-555-0100 / Security 021-555-0101');

      const cleared = await c.query(`select admin_update_emergency_contact('EP-001', '   ') as res`);
      const clearRes = cleared.rows[0].res as { ok: boolean; contact: string | null };
      expect(clearRes.ok).toBe(true);
      expect(clearRes.contact).toBeNull();

      const read2 = await c.query(`select get_emergency_procedures() as res`);
      const rows2 = (read2.rows[0].res as { data: Array<{ code: string; contact: string | null }> }).data;
      expect(rows2.find((x) => x.code === 'EP-001')?.contact).toBeNull();
    });
  });

  it('worker dan tanpa JWT ditolak 42501', async () => {
    await inRolledBackTx(async (c) => {
      await asUser(c, 'NRP002');
      await expect(
        c.query(`select admin_update_emergency_contact('EP-001', 'Kontak karangan')`),
      ).rejects.toMatchObject({ code: '42501' });
    });

    await inRolledBackTx(async (c) => {
      await c.query(`select set_config('request.jwt.claim.sub', '', true)`);
      await expect(
        c.query(`select admin_update_emergency_contact('EP-001', 'Kontak karangan')`),
      ).rejects.toMatchObject({ code: '42501' });
    });
  });
});

