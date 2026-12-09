// @vitest-environment node
/**
 * db-wildcard-like-guard.test.ts — C-P2-05 (P2-F14-W).
 *
 * Guard: scan prosrc untuk LIKE literal dengan underscore tidak di-escape
 * (LIKE '<prefix>_%'). Underscore adalah wildcard LIKE, jadi pola role
 * 'admin_%' juga cocok dengan 'adminX...'. Wajib escaped: 'admin\_%'.
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

async function unescapedUnderscoreLike(): Promise<{ fn: string; lit: string }[]> {
  return withDb(async (client) => {
    const r = await client.query<{ proname: string; prosrc: string }>(
      `select p.proname, p.prosrc
         from pg_proc p
         join pg_namespace n on n.oid = p.pronamespace
        where n.nspname = 'public'`,
    );
    const re = /LIKE\s+'([^']*)'/gi;
    const out: { fn: string; lit: string }[] = [];
    for (const row of r.rows) {
      let mm;
      while ((mm = re.exec(row.prosrc)) !== null) {
        const lit = mm[1];
        for (let i = 0; i < lit.length; i++) {
          if (lit[i] === '_' && (i === 0 || lit[i - 1] !== '\\')) {
            out.push({ fn: row.proname, lit });
            break;
          }
        }
      }
    }
    return out;
  });
}

describe.skipIf(!hasDb())('C-P2-05: tidak boleh ada LIKE literal dengan underscore tidak di-escape', { timeout: 15000 }, () => {
  it('prosrc bersih dari LIKE ..._% unescaped', async () => {
    const bad = await unescapedUnderscoreLike();
    expect(bad, `ditemukan ${bad.length} LIKE literal dengan underscore tidak di-escape: ${JSON.stringify(bad)}`).toHaveLength(0);
  });
});