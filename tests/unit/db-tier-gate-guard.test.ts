import { describe, it, expect } from 'vitest';
import { withDb } from '../helpers/db';

describe('db-tier-gate-guard', () => {
  it('max(minimum_tier_required) <= 3 so tier 4 = unlimited by construction', async () => {
    await withDb(async (client) => {
      const r = await client.query(
        "SELECT COALESCE(MAX(minimum_tier_required),0)::int AS m FROM module_definitions WHERE is_active = TRUE"
      );
      expect(r.rows[0].m).toBeLessThanOrEqual(3);
    });
  });

  it('check_module_access still contains the tier gate comparison', async () => {
    await withDb(async (client) => {
      const r = await client.query(
        "SELECT prosrc FROM pg_proc WHERE proname = 'check_module_access' LIMIT 1"
      );
      expect(r.rows.length).toBe(1);
      expect(r.rows[0].prosrc).toContain('v_bu_tier < v_module.minimum_tier_required');
    });
  });
});