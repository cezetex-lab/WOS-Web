// @vitest-environment node
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

describe.skipIf(!hasDb())('Worker facility requests RPC guard', { timeout: 15000 }, () => {
  it('get_my_facility_requests raises 42501 for unauthenticated', async () => {
    const src = await withDb(async (client) => {
      const r = await client.query<{ prosrc: string }>(
        `select prosrc from pg_proc where proname=$1 limit 1`,
        ['get_my_facility_requests'],
      );
      return r.rows[0]?.prosrc ?? '';
    });
    expect(src).not.toBe('');
    expect(src).toContain('42501');
    expect(src).toContain('authz_current_nrp');
  });
});