// @vitest-environment node
/**
 * db-assets-admin-guard.test.ts — C-P1-03 A batch 2 (Assets).
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

describe.skipIf(!hasDb())('C-P1-03 A batch 2: Assets RPC admin guard', { timeout: 15000 }, () => {
  for (const fn of ['admin_get_assets', 'admin_get_asset_assignments', 'checkout_asset', 'checkin_asset']) {
    it(`${fn} punya admin guard`, async () => {
      const src = await withDb(async (client) => {
        const r = await client.query<{ prosrc: string }>(
          `select prosrc from pg_proc where proname=$1 limit 1`,
          [fn],
        );
        return r.rows[0]?.prosrc ?? '';
      });
      expect(src, `${fn} harus ada user_role_assignments`).toContain('user_role_assignments');
      expect(src, `${fn} harus ada authz_is_owner`).toContain('authz_is_owner');
      expect(src, `${fn} harus raise 42501`).toContain('42501');
    });
  }
});