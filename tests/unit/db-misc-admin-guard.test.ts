// @vitest-environment node
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

const RPCS = [
  'admin_get_audit_log',
  'admin_export_sheet',
  'generate_admin_otp',
  'verify_admin_otp',
  'owner_assign_admin_user',
  'owner_create_admin_role',
  'owner_get_admin_accounts',
  'owner_get_admin_roles',
  'owner_update_admin_role',
];
const GUARD_TOKENS = [
  'authz_check_admin',
  'user_role_assignments',
  'authz_is_owner',
  'check_owner_identity',
  'system_owner_identity',
];

describe.skipIf(!hasDb())('C-P1-03 misc: audit/export/otp/owner-admin-roles guard', { timeout: 20000 }, () => {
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