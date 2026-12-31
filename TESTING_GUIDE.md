# TESTING_GUIDE.md — GATE, E2E, DAN DAFTAR KERJA PASCAAUDIT

> **Pecahan dari `AGENTS.md` (2026-09-19).** Isi di bawah ini dipindahkan apa adanya —
> nomor bagian lama (`§5.7`, `§6.4`, `§7.4`, …) sengaja DIPERTAHANKAN agar rujukan lama tetap
> bisa ditelusuri. Peta bacanya ada di `AGENTS.md` (Reading Map). Jangan menaruh riwayat
> pekerjaan selesai di berkas ini — itu milik `agentsLogs.md`.

> **Satu sumber untuk §5.7** (termasuk butir 11 tentang `schema_migrations`) —
> `MIGRATION_GUIDE.md` merujuk ke sini, bukan menyalin. Jebakan vitest/worker ada di
> `ENVIRONMENT_TRAPS.md` §6.7. Gate lintas-page (§0.5 G6) tetap di `AGENTS.md` karena ia
> bagian dari alur kerja wajib, bukan sekadar teknik tes.

## 4. STATE OPEN — E2E Tests (Q5)

> 51/64 tests passed (13 skipped = live-backend tests yang butuh credentials).
> 7/7 items Q5 sudah ter-cover (PWA offline mode ditambahkan 2026-12-29).
>
> **Run live 2026-12-31 (E2E_LIVE=1):** four-page-smoke 3/4 lulus pada run penuh; Owner gagal karena form ter-reset sebelum settle, lalu lolos 1/1 setelah test menunggu `networkidle` (perbaikan test). diag-login **7/7 lulus**; login-flow + admin-payroll **16/16 lulus** (termasuk 2 test live). Verifikasi visual headless: `/worker/emergency` 6 kartu tanpa tombol edit; `/admin/mining/emergency` 6 tombol edit, label/placeholder valid, tombol Batal bekerja. Full-sweep/tab-click-test belum dijalankan ulang (butuh waktu panjang + kuota OTP).

- [x] Login → Dashboard load → Logout flow (`login-flow.spec.ts`)
- [x] Admin login → Payroll view → Filter by BU (`admin-payroll.spec.ts`)
- [x] Worker login → Check attendance → Request leave (`worker-attendance.spec.ts`)
- [x] Role change → Verify new permissions active immediately (`role-change.spec.ts`)
- [x] Concurrent session limit test (`concurrent-session.spec.ts`)
- [x] Dashboard rendering tests (`full-sweep.spec.ts`, `tab-click-test.spec.ts`)
- [x] **PWA offline mode tests** (Service Worker caching) — `tests/e2e/pwa-offline.spec.ts` (2 test, lulus 2026-12-29 di build produksi/preview 4173; SW register, cache app shell, reload offline, banner offline/online, manifest/ikon/sw.js)


## 5.7 STATE OPEN — POSTPONED / TUNDA (2026-09-17 — Perintah User)

> **Keputusan user (2026-09-17):** Migrasi region Singapore (`ap-southeast-1`) **DITUNDA** sampai diminta; mungkin **TIDAK DIPERLUKAN** (`FuturePlans.md` F2 item infra belum masuk roadmap — hanya catatan, bukan blocker). `FuturePlans.md` sudah diperbarui (`6d066b8`).
>
> Status SG migration: `supabase/scripts/migrasi-region-sg-plan.md` sudah dibuat (runbook lengkap: backup, apply migrations, restore, env update, smoke 4 page, cutover), tapi **BELUM DIEKSEKUSI** — user menunda.

### TO-DO LIST BERURUTAN (Aman — dari Ringkasan Status Terbaru)

| No | Item | Prioritas | Status | Catatan Aman |
|---|---|---|---|---|
| 1 | **SG Migration — Langkah 1: Verifikasi region Upstash** (`alive-robin-191313`) | P1 (besar — TUNDA) | TUNDA — user belum meminta | Non-disruptive — hanya verifikasi |
| 2 | **SG Migration — Langkah 2: Backup DB (`pg_dump`)** | P1 (besar — TUNDA) | TUNDA | Non-disruptive — hanya backup |
| 3 | **SG Migration — Langkah 3: Buat project SG (`ap-southeast-1`)** | P1 (besar — TUNDA) | TUNDA | Perlu persetujuan user (keputusan 2026-09-15 sudah dibuat, tapi belum dieksekusi) |

---

> **Catatan penting (dipangkas 2026-12-31 sesuai §0.4):** item yang sudah selesai (PWA offline, Edit FuturePlans, audit komentar, verifikasi deploy, audit log, schema_migrations, revisi urutan Phase 1) sudah dihapus dari tabel ini; bukti lengkap ada di `agentsLogs_2026-09.md` dan `agentsLogs_2026-12.md`. Tersisa hanya SG Migration (1–3, DITUNDA).
>
> **Catatan §5.7 no.11 — `check_migrations()` tidak akan pernah sepenuhnya bersih.** Fungsi itu melaporkan `DUPLICATE` untuk setiap `version` yang dipakai lebih dari satu berkas, padahal migration 219 sendiri menyatakan (dalam komentarnya) bahwa beberapa berkas boleh berbagi nomor versi: v176 (`176_fix_rownum_and_pgcrypto_path` + `176_fix_search_path_extensions`), v186, v208 (`208_fix_groupby` + `208_industry_tables_and_rpcs`), v215 (`215_ai_rag_access_and_rate_limits` + `215_gap_employee_fields`). Jadi 4 `DUPLICATE` itu ekspektasi, bukan drift. Yang benar-benar menandakan masalah adalah `UNAPPLIED` (sekarang 0).
>
> **Diperbaiki 2026-09-17 (migration 224).** Aturan `DUPLICATE` kini hanya menyala untuk duplikasi sungguh-sungguhan (versi **dan** slug sama), dan ditambah `VERSION_MISMATCH` (baris yang `version`-nya tidak cocok dengan prefiks nomor `filename` — kelas kesalahan yang muncul saat pendaftaran manual dan tidak terlihat oleh versi lama fungsi). Hasil: `check_migrations()` mengembalikan **0 issue** untuk berkas repo (150 saat itu; **152** setelah migrasi 225/226). `CREATE OR REPLACE` mempertahankan ACL, jadi REVOKE dari anon/PUBLIC (migration 221) tetap berlaku.
> Baris yang sudah selesai sudah dipangkas dari tabel §5.7 (2026-12-31).
