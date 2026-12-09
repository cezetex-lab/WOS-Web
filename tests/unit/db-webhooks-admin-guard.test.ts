// @vitest-environment node
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

const RPCS = [
  'admin_create_webhook',
  'admin_delete_webhook',
  'admin_toggle_webhook',
  'admin_get_webhooks',
  'admin_get_webhook_logs',
  'admin_get_external_notifications',
];
const GUARD_TOKENS = ['user_role_assignments', 'authz_is_owner', 'authz_check_admin'];

describe.skipIf(!hasDb())('C-P1-03 misc: Webhooks RPC admin guard', { timeout: 15000 }, () => {
  for (const fn of RPCS) {
    it(`${fn} punya admin guard`, async () => {
      const src = await withDb(async (client) => {
        const r = await client.query<{ prosrc: string }>(
          `select prosrc from pg_proc where proname=$1 limit 1`,
          [fn],
        );
        return r.rows[0]?.prosrc ?? '';
      });
      expect(src, `${fn} harus ada`).not.toBe('');
      const hasGuard = GUARD_TOKENS.some((t) => src.includes(t));
      expect(hasGuard, `${fn} harus memuat guard`).toBe(true);
      expect(src, `${fn} harus raise 42501`).toContain('42501');
    });
  }
});