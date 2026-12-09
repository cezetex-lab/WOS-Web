// @vitest-environment node
/**
 * db-fk-role-code-guard.test.ts — C-P2-04 (P2-F14-L sisa guard).
 *
 * Guard: FK role_code ke role_codes harus tetap ada di
 * user_role_assignments (fk_ura_role_code) dan user_roles (fk_ur_role).
 * Tanpa guard, FK bisa dilepas dan sumber kebenaran berisi role asing.
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

async function fksFor(table: string): Promise<string[]> {
  return withDb(async (client) => {
    const r = await client.query<{ conname: string }>(
      `select tc.constraint_name as conname
         from information_schema.table_constraints tc
        where tc.table_schema = 'public'
          and tc.table_name = $1
          and tc.constraint_type = 'FOREIGN KEY'`,
      [table],
    );
    return r.rows.map((x) => x.conname);
  });
}

// Ekspektasi = FK yang terverifikasi live (2026-12-09).
const EXPECTED: Record<string, string[]> = {
  user_role_assignments: ['fk_ura_role_code'],
  user_roles: ['fk_ur_role'],
};

describe.skipIf(!hasDb())('C-P2-04: FK role_code ke role_codes harus ada', { timeout: 15000 }, () => {
  for (const table of Object.keys(EXPECTED)) {
    it(`${table} punya FK yang diharapkan`, async () => {
      const actual = await fksFor(table);
      for (const fk of EXPECTED[table]) {
        expect(actual, `${table} kehilangan FK ${fk}`).toContain(fk);
      }
    });
  }
});