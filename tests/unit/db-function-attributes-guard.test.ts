// @vitest-environment node
/**
 * db-function-attributes-guard.test.ts — C-P2-03 (P2-F14-M).
 *
 * Guard: bahasa (prolang) + volatilitas (provolatile) + SECURITY DEFINER
 * (prosecdef) + search_path (proconfig) untuk fungsi authz kunci.
 *
 * verify:artifacts hanya menghitung JUMLAH fungsi, jadi perubahan
 * LANGUAGE sql->plpgsql atau STABLE->VOLATILE tetap hijau. Guard ini
 * berteriak jika atribut berubah dari ekspektasi.
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

interface Attrs { lang: string; vol: string; secdef: boolean; searchPath: string | null; }

async function attrsFor(name: string): Promise<Attrs> {
  return withDb(async (client) => {
    const r = await client.query<{ lang: string; vol: string; secdef: boolean; cfg: string[] | null }>(
      `select l.lanname as lang, p.provolatile as vol, p.prosecdef as secdef, p.proconfig as cfg
         from pg_proc p
         join pg_namespace n on n.oid = p.pronamespace
         join pg_language l on l.oid = p.prolang
        where n.nspname = 'public' and p.proname = $1
        limit 1`,
      [name],
    );
    const row = r.rows[0];
    const sp = (row.cfg || []).find((c) => c.startsWith('search_path=')) || null;
    return { lang: row.lang, vol: row.vol, secdef: row.secdef, searchPath: sp };
  });
}

// Ekspektasi = kebenaran live (terverifikasi 2026-12-09).
// Ekspektasi = kebenaran live (terverifikasi 2026-12-09).
const EXPECTED: Record<string, Attrs> = {
  is_admin_or_owner: { lang: 'sql', vol: 's', secdef: true, searchPath: 'search_path=public, extensions' },
  authz_current_nrp: { lang: 'sql', vol: 's', secdef: true, searchPath: 'search_path=public, extensions' },
  authz_check_admin: { lang: 'plpgsql', vol: 's', secdef: true, searchPath: 'search_path=public, extensions' },
  authz_in_scope: { lang: 'plpgsql', vol: 's', secdef: true, searchPath: 'search_path=public, extensions' },
  authz_is_owner: { lang: 'sql', vol: 's', secdef: true, searchPath: 'search_path=public, extensions' },
};

describe.skipIf(!hasDb())('C-P2-03: atribut fungsi authz kunci harus stabil', { timeout: 15000 }, () => {
  for (const name of Object.keys(EXPECTED)) {
    it(`${name}: lang/vol/secdef/search_path sesuai ekspektasi`, async () => {
      const actual = await attrsFor(name);
      const exp = EXPECTED[name];
      expect(actual.lang, `${name} language berubah`).toBe(exp.lang);
      expect(actual.vol, `${name} volatility berubah`).toBe(exp.vol);
      expect(actual.secdef, `${name} SECURITY DEFINER berubah`).toBe(exp.secdef);
      expect(actual.searchPath, `${name} search_path berubah`).toBe(exp.searchPath);
    });
  }
});