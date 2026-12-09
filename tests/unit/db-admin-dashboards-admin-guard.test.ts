// @vitest-environment node
/**
 * db-admin-dashboards-admin-guard.test.ts — C-P1-03 A batch 10 (Admin Dashboards).
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

const RPCS = ['admin_get_pending_requests', 'get_auto_healing_actions', 'get_anomaly_sentinel'];
const GUARD_TOKENS = ['authz_check_admin', 'is_admin_or_owner', 'user_role_assignments'];

describe.skipIf(!hasDb())('C-P1-03 A batch 10: Admin Dashboards RPC admin guard', { timeout: 15000 }, () => {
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
      expect(src, `${fn} harus raise 42501`).toContain('42501');
    });
  }
});