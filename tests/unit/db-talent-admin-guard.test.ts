// @vitest-environment node
/**
 * db-talent-admin-guard.test.ts — C-P1-03 A batch 5 (Talent & Performance).
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

const RPCS = [
  'admin_get_badges',
  'admin_get_kpi_by_division',
  'admin_get_kpi_overview',
  'admin_get_kpi_trend',
  'admin_get_low_performers',
  'admin_get_okr',
  'admin_get_top_performers',
];

const GUARD_TOKENS = ['authz_check_admin', 'is_admin_or_owner', 'user_role_assignments'];

describe.skipIf(!hasDb())('C-P1-03 A batch 5: Talent & Performance RPC admin guard', { timeout: 15000 }, () => {
  for (const fn of RPCS) {
    it(`${fn} punya admin guard`, async () => {
      const src = await withDb(async (client) => {
        const r = await client.query<{ prosrc: string }>(
          `select prosrc from pg_proc where proname=$1 limit 1`,
          [fn],
        );
        return r.rows[0]?.prosrc ?? '';
      });
      expect(src, `${fn} harus ada (prosrc kosong = tidak ditemukan)`).not.toBe('');
      const hasGuard = GUARD_TOKENS.some((t) => src.includes(t));
      expect(hasGuard, `${fn} harus memuat salah satu guard: ${GUARD_TOKENS.join(' | ')}`).toBe(true);
      const hasDeny = src.includes('42501') || src.includes('Akses ditolak');
      expect(hasDeny, `${fn} harus menolak akses`).toBe(true);
    });
  }
});