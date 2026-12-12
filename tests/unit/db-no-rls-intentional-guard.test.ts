// @vitest-environment node
/**
 * db-no-rls-intentional-guard.test.ts — C-P1-03 (bagian B).
 *
 * Live (2026-12-09): hanya `role_codes` yang tanpa RLS (13 baris, tanpa grant
 * authenticated/anon → tidak terekspos PostgREST). 4 tabel yang disebut audit
 * lama (session_tokens, worker_passwords, otp_store, audit_log) sebenarnya
 * punya RLS + policy rls_* (ALL, qual authz_check_admin('employee.view_all')).
 *
 * Guard:
 *  (1) Tabel dengan RLS mati WAJIB hanya role_codes (allowlist).
 *  (2) 4 tabel sensitif WAJIB tetap punya RLS + policy admin-gated.
 */
import { describe, it, expect } from 'vitest';
import { hasDb, withDb } from '../helpers/db';

// 2026-12-12: allowlist KOSONG. Migrasi 356/358 (P1-TABLE-AUDIT) mengaktifkan RLS di
// `role_codes` juga, jadi sekarang tidak ada tabel yang boleh tanpa RLS. Guard jadi lebih
// ketat, bukan lebih longgar: setiap tabel baru tanpa RLS langsung merah.
const NO_RLS_ALLOWLIST = new Set<string>([]);
const SENSITIVE_TABLES = ['session_tokens', 'worker_passwords', 'otp_store', 'audit_log'];

describe.skipIf(!hasDb())('C-P1-03 B: RLS intentional (no-RLS allowlist + sensitive admin-gated)', { timeout: 15000 }, () => {
  it('hanya role_codes yang tanpa RLS', async () => {
    const rows = await withDb(async (client) => {
      const r = await client.query<{ tablename: string }>(
        `select c.relname as tablename
           from pg_class c join pg_namespace n on n.oid=c.relnamespace
          where n.nspname='public' and c.relkind='r'
            and c.relrowsecurity = false`,
      );
      return r.rows.map((x) => x.tablename);
    });
    const unexpected = rows.filter((t) => !NO_RLS_ALLOWLIST.has(t));
    expect(unexpected, `tabel tanpa RLS di luar allowlist: ${unexpected.join(', ')}`).toEqual([]);
    expect(rows.length, `masih ada tabel tanpa RLS: ${rows.join(', ')}`).toBe(NO_RLS_ALLOWLIST.size);
    for (const t of NO_RLS_ALLOWLIST) {
      expect(rows, `${t} harus tetap tanpa RLS`).toContain(t);
    }
  });

  it('4 tabel sensitif punya RLS + policy admin-gated', async () => {
    const rows = await withDb(async (client) => {
      const r = await client.query<{ tablename: string; rls: boolean; policy: string | null; qual: string | null }>(
        `select c.relname as tablename, c.relrowsecurity as rls,
                p.policyname as policy, p.qual as qual
           from pg_class c
           join pg_namespace n on n.oid=c.relnamespace
           left join pg_policies p on p.schemaname='public' and p.tablename=c.relname
          where n.nspname='public' and c.relkind='r'
            and c.relname = any($1::text[])`,
        [SENSITIVE_TABLES],
      );
      return r.rows;
    });
    for (const t of SENSITIVE_TABLES) {
      const row = rows.find((x) => x.tablename === t);
      expect(row, `${t} tidak ada`).toBeDefined();
      expect(row!.rls, `${t} harus punya RLS`).toBe(true);
      expect(row!.policy, `${t} harus punya policy rls_*`).not.toBeNull();
      expect(row!.qual, `${t} policy harus admin-gated`).toContain("authz_check_admin");
    }
  });
});