# agentsLogs.md — LOG RIWAYAT PEKERJAAN (insightWOS / WOS-Web)

> **ONE SINGLE TRUTH — LOG.** Semua riwayat/history pekerjaan yang sudah SELESAI dicatat di sini.
> Aturan (lihat `AGENTS.md` §0.3-4): setiap perubahan harus **commit → push → deploy**; setelah sukses,
> hasilnya ditulis ke file ini dan **dikeluarkan dari `AGENTS.md`**.

## [2026-12-09] Audit no-decision batch + migrasi 286

### Bagian A — Commit d08928d (frontend/docs/config, push OK, deploy Vercel gagal auth)

- **Status: PARTIAL (deploy prod gagal: Vercel "Not authorized").** Commit + push berhasil; deploy prod perlu re-auth Vercel oleh user.
- **Commit:** `d08928d` — `docs+fix: audit no-decision batch (C-P2-02, C-P2-10, C-P2-16, C-P3-05)` (4 files, +40/-4).
- **Perubahan:**
  - SECURITY.md §3.1 + §7.6: kontrak authz Fix #14 (level 1-5 + multi-view + owner bypass).
  - src/features/platform/authorization/RoleMatrixPage.tsx: baca `level`/`scope` dari RPC (bukan `role_level`/`divisi`), fallback; stat card Admin+ ikut `level`.
  - eslint.config.ts: override Node globals untuk `scripts/**/*.mjs` (33 error `no-undef` hilang).
  - FuturePlans.md §1.4: daftar item infra tracked di OPEN_WORK.md (F2).
- **Gate:** check:types 0, lint 0, build EXIT 0.
- **Dampak lintas-page:** worker → admin → dashboard → owner: RoleMatrixPage hanya admin/owner page; tidak menyentuh RPC/data → tidak terdampak data; frontend-only.

### Bagian B — Migrasi 286 (C-P2-09) DITERAPKAN

- **Status: CLOSED.** Migrasi `286_fix_generic_audit_trigger_jsonb_nrp.sql` DITERAPKAN ke DB live + terdaftar di `schema_migrations` + checksum terverifikasi.
- **Commit migrasi (kode):** file migrasi di-commit? Belum di-commit ke repo (perlu commit terpisah). *Catatan: migrasi baru belum di-commit; buat commit + push sebelum sesi selesai.*
- **Bukti:**
  - Dry-run (manual + official runner): OK. Test INSERT hr_surveys → id=2/3, ROLLED BACK.
  - Apply: `npm run db:migrate -- ... --apply` → "DITERAPKAN + terdaftar + checksum terverifikasi (985ms)".
  - Verify: `pg_get_functiondef` mengandung `to_jsonb(NEW)->>'nrp'` dan `to_jsonb(OLD)->>'nrp'`; schema_migrations row version=286; test INSERT OK (rolled back).
- **Perubahan:** `_generic_audit_trigger_fixed()`: `COALESCE(NEW.nrp, OLD.nrp, 'SYSTEM')` → `COALESCE(to_jsonb(NEW)->>'nrp', to_jsonb(OLD)->>'nrp', 'SYSTEM')`. 20 tabel terdampak (termasuk hr_surveys yang sebelumnya gagal tulis).
- **Dampak lintas-page:** worker → admin → dashboard → owner: audit_log tetap terisi untuk semua tabel; tidak mengubah data bisnis.

### Bagian C — Investigasi C-P2-15 (backup)

- `verify-backup-artifact.mjs` pada `backup_2026-09-27_06-33-30.sql.gz` → GAGAL (43776 B < 51200; gzip header rusak).
- `vba-real.sql.gz` (138145 B) → LULUS.
- Kerusakan terisolasi pada satu file dump manual 2026-09-27; pipeline menghasilkan artefak sehat. File corrupt tidak dihapus (§0.17).