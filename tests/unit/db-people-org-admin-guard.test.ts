// @vitest-environment node
/**
 * db-people-org-admin-guard.test.ts — C-P1-03 A batch 3 (Core — People/Org).
 *
 * Semua RPC admin yang dipakai halaman People/Org wajib punya guard in-body:
 *   - admin_get_employees, admin_get_divisions, admin_get_org_structure,
 *     admin_get_master_data, admin_get_role_matrix (sudah ada sebelum batch 3)
 *   - admin_get_employee_stats, admin_deactivate_worker (ditambah migrasi 297)
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

const RPCS = [
  'admin_get_employees',
  'admin_get_employee_stats',
  'admin_deactivate_worker',
  'admin_get_divisions',
  'admin_get_org_structure',
  'admin_get_master_data',
  'admin_get_role_matrix',
];

const GUARD_TOKENS = ['authz_check_admin', 'is_admin_or_owner', 'user_role_assignments'];

describe.skipIf(!hasDb())('C-P1-03 A batch 3: People/Org RPC admin guard', { timeout: 15000 }, () => {
  for (const fn of RPCS) {
    it(`${fn} punya admin guard`, async () => {
      const src = await withDb(async (client) => {
        const r = await client.query<{ prosrc: string }>(
          `select prosrc from pg_proc where proname=$1 limit 1`,
          [fn],
        );
        return r.rows[0]?.prosrc ?? '';
      });
      const hasGuard = GUARD_TOKENS.some((t) => src.includes(t));
      expect(src, `${fn} harus ada (prosrc kosong = tidak ditemukan)`).not.toBe('');
      expect(hasGuard, `${fn} harus memuat salah satu guard: ${GUARD_TOKENS.join(' | ')}`).toBe(true);
    });
  }
});