// @vitest-environment node
/**
 * db-planning-admin-guard.test.ts — C-P1-03 A batch 1 (Planning).
 *
 * Guard: get_workforce_planning() harus punya admin guard
 * (admin_pusat atau owner bypass) sebelum mengembalikan data.
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

describe.skipIf(!hasDb())('C-P1-03 A batch 1: Planning RPC admin guard', { timeout: 15000 }, () => {
  it('get_workforce_planning punya admin guard', async () => {
    const src = await withDb(async (client) => {
      const r = await client.query<{ prosrc: string }>(
        `select prosrc from pg_proc where proname='get_workforce_planning' limit 1`,
      );
      return r.rows[0]?.prosrc ?? '';
    });
    expect(src).toContain('user_role_assignments');
    expect(src).toContain("admin_pusat");
    expect(src).toContain('authz_is_owner');
    expect(src).toContain("42501");
  });

  it('admin_get_budget dan admin_get_referrals punya admin guard', async () => {
    for (const fn of ['admin_get_budget', 'admin_get_referrals']) {
      const src = await withDb(async (client) => {
        const r = await client.query<{ prosrc: string }>(
          `select prosrc from pg_proc where proname=$1 limit 1`,
          [fn],
        );
        return r.rows[0]?.prosrc ?? '';
      });
      expect(src, `${fn} harus punya guard`).toMatch(/user_role_assignments|is_admin_or_owner|authz_check_admin/);
      expect(src, `${fn} harus raise 42501`).toContain('42501');
    }
  });
});