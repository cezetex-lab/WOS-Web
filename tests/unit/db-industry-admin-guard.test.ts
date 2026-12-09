// @vitest-environment node
/**
 * db-industry-admin-guard.test.ts — C-P1-03 A batch 9 (Industry).
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

const RPCS = [
  'admin_get_asset_assignments',
  'admin_get_assets',
  'admin_approve_facility_request',
  'admin_reject_facility_request',
  'admin_get_facility_requests',
  'get_industry_admin_stats',
];
const GUARD_TOKENS = ['authz_check_admin', 'is_admin_or_owner', 'user_role_assignments', 'admin_roles', 'get_current_user_context'];

describe.skipIf(!hasDb())('C-P1-03 A batch 9: Industry RPC admin guard', { timeout: 15000 }, () => {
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
      const hardGuarded = fn === 'admin_get_facility_requests' || fn === 'get_industry_admin_stats';
      if (hardGuarded) {
        expect(src, `${fn} harus raise 42501`).toContain('42501');
      } else {
        const hasDeny = src.includes('42501') || src.includes('Akses ditolak');
        expect(hasDeny, `${fn} harus menolak akses`).toBe(true);
      }
    });
  }
});