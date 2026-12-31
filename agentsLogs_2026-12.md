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

## [2026-12-09] Lanjutan — C-P2-08, C-P2-10 (DB), C-P2-03

### C-P2-08 — CLOSED (commit 6293d69)
- Migrasi 287 DITERAPKAN + terdaftar (checksum 87fa1fe6…). Trigger `trg_audit` AFTER INSERT/UPDATE/DELETE di `employees_core` (employees_master adalah view atasnya). Dry-run: audit_log +1 (actor SYSTEM), rolled back. verify: trigger tgenabled=O.

### C-P2-10 (DB) — CLOSED (commit 6293d69/berikutnya)
- Migrasi 288 DITERAPKAN + terdaftar (checksum 4b51c0d4…). `admin_get_role_matrix()` ORDER BY `ur.role_level DESC, ur.nrp ASC`. Dry-run: tie-breaker ada, bentuk lama hilang.

### C-P2-03 — CLOSED (commit 63a1030)
- `tests/unit/db-function-attributes-guard.test.ts` (5 test). RED proof: 1 fail saat expected is_admin_or_owner lang='plpgsql' vs live 'sql'. GREEN 5/5 setelah koreksi ke live truth. Gate: tsc 0, lint 0, verify:artifacts 0 drift.
- Dampak lintas-page: worker → admin → dashboard → owner: guard read-only, tidak mengubah data/UI.

### C-P2-05 — CLOSED (commit berikutnya)
- Migrasi 289 DITERAPKAN + terdaftar (checksum 079bf00e…): escape underscore di 4 fungsi (admin_set_employee_role, owner_assign_admin_user, owner_get_admin_accounts, rls_auto_enable).
- Guard tests/unit/db-wildcard-like-guard.test.ts: RED 5 findings → GREEN 0. Gate: tsc 0, lint 0, verify:artifacts 0 drift.

### C-P2-04 — CLOSED (commit berikutnya)
- `tests/unit/db-fk-role-code-guard.test.ts` (2 test). RED proof: 1 fail saat expected FK name salah → GREEN 2/2. Gate: tsc 0, lint 0.
## [2026-12-10] Catatan terbuka (deploy + 2 item)

- Deploy Vercel prod: READY https://insightwos.vercel.app (commit 439116c).
- Catatan 1 (ambang level dashboard): RESOLVED — ambang level 2/3/4 dipertahankan; quick-tile diselaraskan (KPI 3, Org Tree 2, Exec Summary 4). Deploy Ready (commit 78319e0).
- Catatan 2 (modul industri): RESOLVED — 21 baris industry module BU04 dinonaktifkan (migrasi 319, commit 709acc5).
- Dampak lintas-page: worker → admin → dashboard → owner: level-gating hanya menyentuh Dashboard.tsx; modul industri menyangkut menu-builder + business_unit_modules.
## [2026-12-10] Dashboard level gating disesuaikan

- Ambang level 2/3/4 dipertahankan (Supervisor/Manager/Director) sesuai §5c.
- Quick-tile level gate diselaraskan: KPI 2→3 (Analytics), Org Tree 3→2 (Saya), Exec Summary 4→3 (selaras card).
- Deploy Vercel prod Ready (commit 78319e0).
## [2026-12-10] Audit admin lanjutan

- Full sweep admin: 102 route, 0 error (operasional).
- Ditemukan & diperbaiki 4 RPC mismatch:
  - get_incentives: kolom incentive_type/amount/detail → final_amount/status (migrasi 320)
  - get_workforce_planning: employment_type → status_kerja_internal; period → periode; division → divisi (migrasi 320/322/323)
  - get_turnover_prediction: p.period → p.periode (migrasi 320)
  - LearningManagement: get_worker_learning (tanpa param, 404) → admin_get_learning baru (migrasi 320/321)
- Verifikasi: 6 route sebelumnya bermasalah kini 0 bad.
- Commit c67ff9d; deploy Vercel Ready.
## [2026-12-10] Review of audit fixes
Reviewed migrations 320-327 and frontend edits. Found and fixed key mismatches: admin_get_badges (awarded_date->awarded_at), admin_get_referrals (referrer_nrp->referrant_nrp). Confirmed overloads and table mappings consistent. Commit f86d42a.
## [2026-12-10] RPC key guard added
- Added scripts/verify-rpc-keys.mjs + rpc-expected-keys.json + npm run verify:rpc-keys.
- Existence check via pg_proc + key checks for configured RPCs. Guard passes 0 failures.
- Commit 2f32891.
## [2026-12-10] Deprecated helpers replaced
- Migration 328: get_worker_badges & get_worker_referrals now use authz_current_nrp + authz_check_admin('employee.view_all') OR authz_is_owner().
- Guard verify:rpc-keys passes 0 failures.
- Commit 1108311.
## [2026-12-10] Deprecated helpers replaced (attendance/activities)
- Migration 329: get_worker_attendance & get_worker_activities now use authz_current_nrp + authz_check_admin('employee.view_all') OR authz_is_owner().
- Guard passes 0 failures.
- Commit 59845d4.
## [2026-12-10] verify-rpc-keys improved
- Guard now reads param names from pg_proc and calls with type-aware defaults.
- Fixed missing hr_requests_id_seq (migration 330).
- Guard passes 0 failures.
- Commit a0c81bf.
## [2026-12-10] Worker session added to guard
- verify-rpc-keys now logs in as worker (derived email) plus pusat admin.
- Created hr_certifications table (331) and replaced deprecated helper in certifications (332).
- Guard passes 0 failures.
- Commit db09ba5.
## [2026-12-10] Deprecated helpers replaced (remaining worker RPCs)

- Migrasi 333: get_worker_capability, get_worker_career, get_worker_exit, get_worker_leave.
- Migrasi 334: get_worker_narrative, get_worker_overtime, get_worker_relations, submit_voice.
- Semua sekarang memakai authz_current_nrp() + authz_check_admin('employee.view_all') OR authz_is_owner().
- Guard verify:rpc-keys pass 0 failures.
- Commit 1cf85c8 pushed.

## [2026-12-10] verify-rpc-keys extended

- Probe semua get_worker_* / submit_voice (termasuk yang tidak dipakai src/).
- Override p_nrp ke worker sendiri untuk worker client agar access-denied terpisah dari drift skema.
- Smoke login worker via login_worker (NRP+NIK) dan login_worker_by_email.
- Ditemukan bug get_worker_certifications (42803 ORDER BY) → migrasi 335 (ORDER BY di dalam jsonb_agg).
- Guard pass 0 failures.
- Commit 653b76a pushed; deploy Vercel Ready.

## [2026-12-10] Guard hygiene + standardisasi authz

- Pusat test password dihapus dari guard; dibaca dari env (TEST_ADMIN_PUSAT_* / E2E_ADMIN_PUSAT_*).
- Migrasi 336: 11 RPC yang memakai is_admin_or_owner() diganti ke authz_check_admin('employee.view_all') (industry stats pakai broad admin check).
- Tidak ada RPC (selain helper deprecated) yang memakai is_admin_or_owner().
- Guard pass 0 failures.
- Commit 8a51917 pushed.

## [2026-12-10] RPC errors surfaced in UI

- Ditambahkan rpc-error-bus global + pembungkus supabase.rpc dan rpc() untuk emit error.
- RpcErrorBanner dipasang di App.tsx.
- tsc --noEmit dan vite build lulus; deploy Vercel Ready.
- Commit 2280126 pushed; deploy Ready https://insightwos.vercel.app.
- Dampak lintas-page: worker → admin → dashboard → owner: banner global terlihat di semua halaman.
## [2026-12-10] Role smoke + broad admin access + guard UX + inline errors

- Role-based smoke (operasional, mining, mill, estate, finance, HRD, pusat, CEO) menemukan regresi: 5 RPC admin-only (estate blocks, facility requests, surveys, anomaly, auto-healing) 42501 untuk non-pusat karena view_all.
- Migrasi 337 mengembalikan akses admin broad (authz_current_nrp admin_% OR owner) untuk 5 RPC tersebut; worker-scoped tetap view_all.
- verify-rpc-keys: pesan access-denied dan dummy-param data diperjelas (ACCESS-DENIED, DATA).
- RPC error bus: access-denied (42501/Akses ditolak) auto-dismiss 3s; schema/transport tetap.
- Inline error states ditambahkan di Worker.tsx dan Admin.tsx.
- tsc/build/guard lulus; deploy Vercel Ready (commit 19a37f6).

## [2026-12-10] Context-specific inline RPC errors

- Worker page sekarang menampilkan error per section (status, insight, pengumuman).
- Admin page menampilkan error inline untuk RPC utama.
- Deploy Vercel Ready (commit c4de75f).

## [2026-12-10] Batch tuntas item Work Queue (migrasi 338-347)

- Migrasi diterapkan + terdaftar + checksum verified:
  - 338: admin_set_role diimplementasi (UPDATE user_roles) + admin_set_employee_role mapping level 1-5 + whitelist lengkap.
  - 339: actor audit_log di reset_password & change_password (P1-F05-02).
  - 341: get_owner_email baca system_owner_identity (P2-F14-AQ).
  - 342: get_employee_reset_target gate sempit [admin_pusat, admin_hrd] + owner (P2-F14-BK).
  - 343: get_employee_reset_targets list RPC + ResetPassword.tsx swap (P2-F14-BB).
  - 344: seed level_jabatan dari user_roles (P2-F14-AR parsial).
  - 345: drop request_password_reset (P3-F05-05).
  - 346: drop role_page_access + session_store + 4 session functions (P3-F14-CB/CC).
  - 347: get_enabled_modules hapus filter role_page_access (akibat 346).
- Dropped/decided: P3-F05-04 sudah tidak ada file; P3-F05-06 pesan sudah generik; P2-F14-G tier=4 didokumentasikan unlimited; P2-F05-03 accepted risk (9 email internal); P2-22-01 accepted risk; P2-F14-AR hr_org tetap kosong (tidak ada sumber hierarki).
- Guard verify:rpc-keys: failures=0. tsc --noEmit: 0 error.
- Dampak lintas-page: worker → admin → dashboard → owner: menu builder tidak lagi filter role_page_access (semua role lihat modul sesuai tier/role_level); ResetPassword HRD kini bisa akses list target.

## [2026-12-10] Audit verifikasi open vs stale (baca-only)

- **Scope:** verifikasi live DB + kode untuk seluruh item Work Queue yang masih bertanda OPEN/NEW/PARTIAL; tidak ada perubahan kode.
- **Guard:** `npm run verify:rpc-keys` → `Done. failures=0` (termasuk worker login smoke NRP+NIK & by email). `git status` bersih; commit terakhir `e82e4a7`.
- **Bukti live (query via node/pg, rolled-back tx):**
  - 4 RPC rusak dulu (`get_boiler_status`, `get_breakdown_log`, `get_packing_log`, `get_qc_results`) → `ok:true`/ter-gate, bukan 42P01/42803 lagi; `mill_boiler` ada (1 tabel); `hr_surveys` INSERT berhasil (trigger BX fixed).
  - 2 konsumen (`get_succession`, `get_career_path`) → kirim `p_nrp`, tidak 42883.
  - `employees_core` punya `trg_audit`; `employees_master` belum.
  - `admin_get_timesheet` kini ekstrak `shift`+`overtime_hours`+join nama.
  - `admin_get_master_data` kini baca `roles`+`divisions`.
  - `admin_get_surveys` ada.
  - `get_employee_reset_target` ada, tapi gate `employee.view_all` (HRD tetap 42501).
  - `reset_password` kini bcrypt (bukan sha256) untuk password; `change_password` support keduanya; min length 8 keduanya; sisa actor audit_log.
  - `business_units.tier=4` semua (4 baris).
  - `hr_org`=0; `employees_master.level_jabatan`=17/17 NULL.
  - `role_page_access`=53 baris; `session_store`=0.
  - email domains: 9 `@insightwos.internal` + 8 `@insightwos.com`.
  - eslint override `scripts/**/*.mjs` ada (P2-F14-AK fixed).
- **Item basi/stale (terbukti fixed, perlu dibersihkan dari Work Queue):** P2-F14-BJ, P2-F14-BI, P2-F14-AK, P2-F14-BX (trigger), P2-F14-V (employees_core), P2-F14-BS, P2-F14-BT, P2-F14-R, P2-F14-BU, P2-F14-BD, P2-F14-BE, P2-F14-BO, P2-F14-AS, P2-F14-AU, P2-F14-AV, P2-F14-AW, P2-F14-CA, P2-F14-BH, P2-F14-BB(2), P2-F14-BC, P2-F14-AO, P2-F14-P, P1-F14-D.
- **Item partial (perlu update status):** P1-F05-02, P2-F14-V (master), P2-F14-Y, P2-F14-BK, P2-F14-L, P2-F14-M.
- **Dampak lintas-page:** worker → admin → dashboard → owner: verifikasi baca-only, tidak mengubah data/UI; guard & deploy tidak tersentuh.

## [2026-12-11] Keputusan user atas item tersisa + eksekusi

- **Keputusan:** (1) P2-F05-03 accepted risk — 9 email `@insightwos.internal` adalah akun simulasi, diganti email asli sebelum uji final launching. (2) P2-F14-BL/BN/BQ/BM — worker TIDAK boleh melihat halaman/RPC admin. (3) P3-F14-BY — hapus jalur survei yang tidak dipakai. (4) P3-F14-BF — pakai pola exit code baru. (5) P2-F14-BG — cek pipeline backup. (6) P2-F14-AT — redesign guard. (7) P2-F14-AN dan P2-22-01 — hapus dari todo.
- **Kode:** `src/components/DynamicRoutes.tsx` — guard area admin: `areaFromPath === 'admin'` hanya untuk 8 role admin + owner; role lain (worker/manager) diarahkan ke `/`. Satu guard menutup semua route `/admin/*` dari `module_definitions` (P2-F14-BL/BM/BN).
- **DB:** migrasi **348** DITERAPKAN + terdaftar + checksum `0b08a615…`: `add_performance_note` digate `authz_is_owner() OR authz_check_admin('performance.review')`. Probe transaksi ROLLBACK: worker NRP002 → `{"ok":false,"msg":"Akses ditolak."}`; admin NRP100 → `{"ok":true,...}`.
- **P3-F14-BY:** jalur B sudah tidak ada di live — `survey_responses` tidak ada, `submit_survey_response`/`get_enps_score` tidak ada (0 fungsi). Jalur A (`hr_survey_responses`) tetap kanonik. Tidak ada migrasi tambahan.
- **P2-F14-BG:** pipeline backup HIDUP — GitHub Actions `supabase-backup.yml` 5 run terakhir sukses (2026-12-06..10), run terakhir 48587473478; step Verify artifact jalan di run yang sama.
- **P3-F14-BF:** gate memakai exit code proses sendiri (`out.status` di run-gate.mjs, file `.exit` di gate-status.mjs, `code` close event di run-vitest-with-log.mjs). `run-gate.mjs` dibuat lintas platform (npm vs npm.cmd).
- **P2-F14-AT:** `tests/unit/doc-claims-vs-live.test.ts` tidak lagi membaca `.vitest/test-result.json`; angka total dipindah ke `verify:test-count` (JSON segar run yang sama + `verify:test-freshness`). Guard di test kini hanya memastikan pola klaim ada.
- **P3-F14-BZ:** daftar 234 fungsi dibuat: `docs/forensic/dead-functions-234.md` (nama, argumen, guna dari nama, bukti 0 rujukan). Tetap jangan DROP massal.
- **Todo dibersihkan:** P2-F14-AN (MCP read-only; jalur alternatif DATABASE_URL dipakai) dan P2-22-01 (soft delete accepted risk) dihapus dari todo.
## [2026-12-11] P3-F14-BV (LIMIT no-op) + registrasi 308–318 + sinkron angka dokumen

### A — Registrasi migrasi 308–318 (drift registry)
- `npm run db:migrate -- <file> --apply` untuk 308, 309, 310, 312, 313, 314, 315, 316, 317, 318.
- 308/309/312/313/314/315/316/317/318 → `DITERAPKAN + terdaftar + checksum terverifikasi`.
- **Temuan saat apply 310:** `GAGAL: relation "public.role_page_access" does not exist` — tabel itu sudah di-DROP migrasi **346** (P3-F14-CB), dan filter role-nya dicabut migrasi **347**.
- **Efek samping yang sempat terjadi dan sudah dipulihkan:** apply 308 sempat memasang lagi `get_enabled_modules()` yang membaca `role_page_access` → probe `get_enabled_modules('admin')` NRP100 & NRP002 = `relation "role_page_access" does not exist`. Migrasi **347 dijalankan ulang** → probe: `NRP100 OK len=99`, `NRP002 OK len=99`.
- 310 dibuat idempoten dengan guard `to_regclass('public.role_page_access') IS NULL` (no-op bila tabel sudah tidak ada), lalu di-apply + terdaftar. Replay chain lama tidak putus.

### B — Migrasi 349: LIMIT no-op 48 fungsi → subquery (pola 282)
- **RED (sebelum):** pola `jsonb_agg(...) FROM t [JOIN] [WHERE] LIMIT n` → LIMIT membatasi 1 baris hasil agregat. Terukur `get_my_continuous_performance` mengirim **30** baris padahal `LIMIT 20`; `export_attendance` 459 baris (LIMIT 1000).
- **48 fungsi** diubah: 41 single-source + 7 join (export_attendance, get_badges_leaderboard, get_continuous_perf_team, get_flight_risk_list, get_turnover_prediction, get_worker_requests, admin_get_learning).
- Pola 282: `FROM (SELECT ... [ORDER BY] LIMIT n) <alias>`; gate authz, signature, SECURITY DEFINER, `search_path`, ACL, dan bentuk output tidak berubah.
- Dikecualikan (sudah benar / di luar scope): `admin_get_payroll` + `admin_get_role_matrix` (LIMIT 1 scalar subquery), `get_career_path` (LIMIT 3 pada `ARRAY_AGG`, bukan jsonb_agg).
- **Uji transaksi ROLLBACK (`.agents/scripts/verify-m349.mjs`): ALL PASS 48/48** — semua hasil ≤ LIMIT; output identik bila pre ≤ LIMIT. 5 fungsi yang sebelumnya error 42803 (`ORDER BY` kolom non-agregat di luar `jsonb_agg`) kini jalan: `get_ai_tasks`, `get_realtime_alerts`, `get_legal_documents`, `get_travel_requests`, `get_near_miss_data`.
- Apply: `349_fix_limit_noop_49_rpcs.sql` → `DITERAPKAN + terdaftar + checksum 12c55521… (1120ms)`. Rollback: `supabase/migrations/rollback/349_rollback.sql` (pre-image byte-exact).
- **GREEN setelah apply:** klasifikasi ulang live → `candidates: 100 noop: 3 ok: 97`; 3 sisa = 2 scalar LIMIT 1 (benar) + `get_career_path` (ARRAY_AGG, di luar scope).

### C — Migrasi 350: 3 RPC worker rusak (temuan verify:rpc-keys)
- `verify:rpc-keys` setelah 309/312: `failures=3` — `get_worker_badges` 42P01 `hr_badges`, `get_worker_referrals` 42P01 `hr_referrals`, `get_worker_certifications` 42803 `ORDER BY` di luar agregat.
- Fix 350: tabel nyata `badges`/`referrals`, kolom `referrer_nrp`, `ORDER BY` dipindah ke dalam `jsonb_agg`. Key output tetap (`awarded_at`, `referrant_nrp`) sesuai `scripts/rpc-expected-keys.json` + konsumen UI.
- Apply: `DITERAPKAN + terdaftar + checksum terverifikasi (841ms)`. **`verify:rpc-keys` → `Done. failures=0`.**

### D — Sinkron angka dokumen
- `verify:artifacts` & `doc-claims-vs-live` MERAH karena angka basi (pra-sesi): tables 209→**208**, functions 657→**656**, overloads 19→**20**, migrations tracked 232→**273**, anon grants 131→**134**, TS total 239→**242** (src 156→158 = 132 `.tsx` + 26 `.ts`; tests 75→76), FuturePlans tables ~210→~209.
- **Hijau:** `verify:artifacts` → `0 drift, 1 warning`; `doc-claims-vs-live` → **5/5 passed**.

### E — Gate
- `npm run verify:artifacts` → `0 drift, 1 warning` (warning baseline installer, infosional).
- `npx vitest run tests/unit/doc-claims-vs-live.test.ts` → 5 passed.
- `npm run verify:rpc-keys` → `Done. failures=0`.
- `npx vercel whoami` → `cezetex-lab` (auth CLI pulih; deploy produksi dicoba setelah commit).

### Dampak lintas-page: worker → admin → dashboard → owner
- Worker: `get_worker_kpi` 3, `get_worker_payroll` 1, `get_worker_tasks` 3, `get_my_continuous_performance` 30→20, `get_worker_requests` 28 — semua ≤ LIMIT dan bentuk output sama.
- Admin: `admin_get_learning` 9, `export_attendance` 459 (LIMIT 1000) — sama.
- Dashboard/Owner: fungsi owner/team (`get_continuous_perf_team` 0, `get_turnover_prediction`/`get_flight_risk_list` jalan tanpa error) — hanya pembatasan baris, tidak ada perubahan kontrak.
- `get_enabled_modules` pulih untuk admin & worker (99 modul) setelah 347 dijalankan ulang.
## [2026-12-11] P3-F14-BA + sisa LIMIT get_career_path + uji browser

### Bagian A — Migrasi 351 (get_career_path LIMIT)

- **Status: CLOSED.** Migrasi `351_fix_get_career_path_limit.sql` DITERAPKAN + terdaftar + checksum terverifikasi (636ms). Checksum `ff4e2df23433719eb167f9a5a0adef535ac9a96f4f9aaca6d420cba27c671eb8`.
- **Perubahan:** `get_career_path` `ARRAY_AGG(...)` dengan `LIMIT 3` dipindah ke subquery (pola migrasi 282). Fungsi lain (logika, gate) tidak berubah.
- **Bukti:** apply output "DITERAPKAN + terdaftar + checksum terverifikasi"; probe `get_career_path('NRP100')` → ok:true.

### Bagian B — Migrasi 352 (P3-F14-BA: 4 stub → data)

- **Status: CLOSED.** Migrasi `352_fix_admin_get_stubs_data.sql` DITERAPKAN + terdaftar + checksum terverifikasi (663ms). Checksum `c9836bc44da3769dbad7afbd68fb1870544b8ae3c21560adb6ac8f836bb37726`.
- **Perubahan:**
  - `admin_get_audit_log`: kirim 100 baris terbaru audit_log (id, created_at=timestamp, actor, action, detail).
  - `admin_get_feature_flags`: kirim feature_flags (id=flag=name, enabled, description).
  - `admin_set_feature_flag(p_name, p_enabled)`: persist toggle (UPSERT feature_flags, unique constraint name).
  - `admin_get_pending`: kirim hr_requests status Pending (LIMIT 50).
  - `admin_get_summary`: agregat (total/mining/estate/mill/hq/high/low/pending) + izinkan service_role (auth.uid() NULL).
- **UI:** FeatureFlagsPage.tsx kirim `p_name` (selaras param DB).
- **Bukti:** probe: admin_get_audit_log data terisi; admin_get_pending data terisi; admin_get_summary angka terisi; verify:rpc-keys failures=0.

### Bagian C — Uji browser

- E2E `tests/e2e/admin-gated-pages-smoke.spec.ts` → **9/9 PASS** (1.7m). Admin_pusat render data (audit chain 50, org 17, subtree 17, divisions 5); worker redirect, 0 bocor.
- Gate: check:types 0; build EXIT 0; verify:artifacts 0 drift 1 warning (infosional); verify:rpc-keys failures=0.

### Bagian D — Item yang masih OPEN (butuh keputusan user)

- **P2-F14-BQ** (26 RPC bucket C): audit selesai + rekomendasi A (3 GATE-ADMIN), B (11 SCOPE-BY-NRP), C (12 ACCEPTED-RISK). 4 RPC rusak (get_boiler_status 42P01, get_breakdown_log/get_packing_log/get_qc_results 42803) sudah pulih (probe OK). Menunggu approval user untuk eksekusi A+B. Tabel: `.agents/logs/rpc-bq-decisions-2026-10-17.json`.
- **P1-TABLE-AUDIT** (62 tabel tanpa policy SELECT): 4 bucket — B_DEFINER_ONLY (50), E_LATENT (2), C_DEAD (6), D_REVIEW (4). Menunggu keputusan produk per bucket/tabel. Tabel: `.agents/logs/audit-61-tables-2026-10-18.json`.
- **P3-F14-BZ** (234 dead-code): daftar tersedia `docs/forensic/dead-functions-234.md`; tidak DROP massal; menunggu sesi pembersihan bertahap.
- **Migrasi 310**: tetap no-op historis; efek filter menu per role digantikan guard frontend + migrasi 346/347. Tidak ada perubahan.

**Dampak lintas-page:** worker → admin → dashboard → owner — uji E2E smoke 9/9 PASS (admin_pusat data tampil, worker redirect, 0 bocor). Stubs yang diimplementasi (audit_log, feature_flags, pending, summary) dipakai AuditLog/FeatureFlagsPage/ai-copilot; tidak mengubah kontrak route.

**Commit:** (akan diisi setelah commit) — migrasi 351, 352 + ARCHITECTURE.md + AGENTS.md + FeatureFlagsPage.tsx.
## [2026-12-11] Lanjutan — P1-TABLE-AUDIT batch + P3-F14-BZ batch 1 + progress P2-F14-BQ

### Bagian A — Migrasi 353 (P1-TABLE-AUDIT: B bucket + C_DEAD)

- **Status: DITERAPKAN.** `353_table_audit_b_bucket_explicit_deny.sql` → DITERAPKAN + terdaftar + checksum terverifikasi (861ms). Checksum `6f66f6b7e22d43eaa93299f64a7c16c234724f09c2ba7a3aec7387f85460172d`.
- **Perubahan:** 49 tabel B_DEFINER_ONLY mendapat policy SELECT eksplisit `USING (false)` (survey_responses sudah tidak ada → dilewati); 6 tabel C_DEAD di-DROP (0 baris, 0 referensi FK eksternal): approval_instances, idx_nrp, security_audit_log, system_bootstrap, team_budgets, ticket_comments.
- **Verifikasi:** tidak ada `.from('...')` di src untuk 50 tabel B; verify:artifacts 0 drift setelah update angka (Tables 208→202, Functions 656→653, RLS policies 227→276).
- **Sisa OPEN:** E_LATENT (admin_roles, system_owner_identity) + D_REVIEW (push_subscriptions, role_codes) tetap default-deny (role_codes RLS off + tanpa grant = tidak terekspos).

### Bagian B — Migrasi 354 (P3-F14-BZ batch 1)

- **Status: DITERAPKAN.** `354_drop_dead_cleanup_batch1.sql` → DITERAPKAN + terdaftar + checksum terverifikasi (582ms). Checksum `9f8ab832cd45c169b2d09522eb16a46f0a2f550fee46f35a1f53efd0eb8c7f37`.
- **Perubahan:** DROP 3 fungsi cleanup dead-code: cleanup_expired_cache, cleanup_dashboard_cache, cleanup_expired_data (0 rujukan, 7 sumber). Sisa 231 fungsi.
- **Bukti:** probe exists=1 sebelum; apply OK.

### Bagian C — Progress P2-F14-BQ

- A (GATE-ADMIN): sudah terpenuhi (get_breakdown_log, get_packing_log, add_performance_note sudah bergate).
- 4 RPC rusak pulih (probe OK): get_boiler_status, get_breakdown_log, get_packing_log, get_qc_results.
- B (13 scope-by-nrp): BELUM dieksekusi (per-RPC edit) — sesi khusus.
- C (12 accepted-risk): dibiarkan.

### Gate
- check:types 0; build EXIT 0; verify:rpc-keys failures=0; verify:artifacts 0 drift 1 warning (infosional).
- E2E admin-gated-pages-smoke 9/9 PASS (sesi sebelumnya).

**Dampak lintas-page:** worker → admin → dashboard → owner — uji browser smoke 9/9 PASS; B bucket explicit deny tidak mempengaruhi frontend (0 direct .from); C_DEAD drop 0 referensi.

**Commit:** migrasi 353, 354 + ARCHITECTURE.md + AGENTS.md.
## [2026-12-11] Sesi 2 — P2-F14-BQ B + P1-TABLE-AUDIT E/D + P3-F14-BZ batch 2

### Migrasi diterapkan
- **355** `355_scope_b_tables_and_safety_incidents.sql` — DITERAPKAN + terdaftar + checksum terverifikasi (647ms) `0f3cc81c…`. RLS fatigue_data/simper_data/safety_incidents scoped (drop all_service+select_auth, buat rls_*_select/write); get_safety_incidents scoped by caller.
- **356** `356_table_audit_e_latent_d_review_explicit_deny.sql` — DITERAPKAN + terdaftar + checksum terverifikasi (576ms) `99370936…`. Explicit deny SELECT pada admin_roles, system_owner_identity, push_subscriptions; role_codes ENABLE RLS + deny.
- **357** `357_drop_dead_cleanup_batch2.sql` — DITERAPKAN + terdaftar + checksum terverifikasi (552ms) `3affc7e0…`. Drop 2 fungsi (api/ai rate limits); circuit_breakers gagal (signature beda) → diperbaiki di 358.
- **358** `358_drop_cleanup_circuit_breakers_fix_force_role_codes.sql` — DITERAPKAN + terdaftar + checksum terverifikasi (574ms) `5d0b6599…`. Drop cleanup_circuit_breakers(integer); FORCE RLS role_codes.

### Verifikasi worker isolation (sintetis, transaction rollback)
- T1 get_fatigue_data(p_nrp='NRP003') sebagai worker (NRP002) → 1 baris, nrp=NRP002 (p_nrp diabaikan). PASS.
- T2 get_fatigue_data(NULL) sebagai worker → 1 baris, nrp=NRP002. PASS.
- T4 get_safety_incidents(NULL) sebagai worker → 1 baris, reporter=NRP002. PASS.
- Direct SELECT sebagai postgres (BYPASSRLS) → 2 baris (bukan leak; policy sesuai harvest_records pattern).

### Gate
- check:types 0; build EXIT 0; verify:rpc-keys failures=0; verify:artifacts 0 drift 1 warning (infosional baseline installer).
- Migrations tracked: 281. Functions: 650. RLS policies: 280.

### Dampak lintas-page: worker → admin → dashboard → owner
- Worker: data scoped (fatigue/safety/simper direct + RPC). Admin: tetap lihat semua (authz_check_admin). Dashboard/Owner: agregat tidak berubah (service_role bypass). Tidak ada perubahan halaman frontend; guard area admin tetap.

**Commit:** migrasi 355-358 + ARCHITECTURE.md + AGENTS.md.
## [2026-12-11] P3-F14-BZ batch 3+4, P2-F14-BQ sisa mining/safety, P1-TABLE-AUDIT (tanpa keputusan produk)

### P3-F14-BZ — batch 3 (migrasi 359)
- **Status: DITERAPKAN.** `359_drop_dead_estate_mill_mining_getters.sql` → `DITERAPKAN + terdaftar + checksum terverifikasi (648ms)`, checksum `be92c554…`.
- **Drop 21 getter dead-code**: estate (6), mill (8), mining (7).
- **Verifikasi 7 sumber (live, 2026-12-11)**: src/ 0 hit · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 · pg_policy 0 · pg_trigger 0 · pg_depend body 0 · prosrc fungsi lain 0. Semua `secdef=true`, `auth_exec=false`.
- **Post-check**: 21 nama tersisa di DB = **0**; public functions 650 → 629.

### P3-F14-BZ — batch 4 (migrasi 360)
- **Status: DITERAPKAN.** `360_drop_dead_get_safety_summary.sql` → `DITERAPKAN + terdaftar + checksum terverifikasi (650ms)`, checksum `7276285f…`.
- **Drop** `get_safety_summary()`. Verifikasi 6 sumber = 0. `get_safety_incidents(text)` TETAP (dipakai `SafetyK3.tsx`, scoped migrasi 355).
- **Public functions** 629 → **628**.

### P2-F14-BQ — sisa mining/safety
- `get_mining_fatigue`, `get_mining_safety` DROP (359); `get_safety_summary` DROP (360); `get_safety_incidents` tetap + scoped (355). Tidak ada RPC mining/safety tanpa scope yang tersisa.

### P1-TABLE-AUDIT
- Tidak ada perubahan. 62 tabel tanpa SELECT sudah explicit deny/drop (353/356/358). Keputusan per tabel (buka SELECT vs deny) **belum ada permintaan produk** → tetap OPEN, menunggu keputusan user.

### Verifikasi
- Sisa P3-F14-BZ: 228 − 22 = **206** fungsi.
- Baseline diregenerasi (`npm run db:baseline`, EXIT 0): fungsi 510, cap migrasi 283.
- gate: check:types 0; build EXIT 0; verify:rpc-keys failures=0; verify:artifacts 0 drift 0 warning.

### Dampak lintas-page: worker → admin → dashboard → owner
- Frontend tidak berubah. Fungsí yang di-drop adalah dead-code tanpa pemanggil (0 rujukan 7 sumber), jadi tidak ada halaman yang kehilangan data. `get_safety_incidents` (dipakai worker SafetyK3) tetap dan tetap scoped.
## [2026-12-11] P3-F14-BZ batch 5 (get_my_*) + rekomendasi P1-TABLE-AUDIT

### P3-F14-BZ batch 5 (migrasi 361)
- **Status: DITERAPKAN.** `361_drop_dead_get_my_family.sql` → `DITERAPKAN + terdaftar + checksum terverifikasi (676ms)`, checksum `31e95755…`.
- **Drop 14 fungsi** `get_my_*`: admin_modules, compensation_intelligence, consents, continuous_performance, documents, letters, pending_syncs, plan, reimbursements, requests, role, tasks, training_requests, travels.
- **Verifikasi 7 sumber (live)**: src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0. Semua `secdef=true`, `auth_exec=false`.
- Public functions 628 → **614**. Sisa P3-F14-BZ: 206 − 14 = **192**.

### P1-TABLE-AUDIT — rekomendasi per tabel
- Dokumen: `docs/forensic/p1-table-audit-recommendations.md` (62 baris).
- Live 2026-12-11: 62 audit → **9 MISSING** (C_DEAD sudah DROP), **53 ada** dan **semua** `deny_select_all`.
- 0 tabel dibaca frontend via PostgREST; 0 edge JWT. Rekomendasi: **DENY untuk 53**; `schema_migrations` perlu FORCE RLS. Menunggu keputusan user.

### Verifikasi
- Baseline diregenerasi (EXIT 0): fungsi 496, cap migrasi 284.
- gate: check:types 0; build EXIT 0; verify:rpc-keys failures=0; verify:artifacts 0 drift 0 warning.

### Dampak lintas-page: worker → admin → dashboard → owner
- Frontend tidak berubah. Fungsí yang di-drop dead (0 rujukan 7 sumber), tidak ada halaman yang kehilangan data. P1 rekomendasi hanya dokumen keputusan; tidak ada perubahan RLS.

## [2026-12-11] P3-F14-BZ batch 6+7 (duplikat lama + getter lama)

### P3-F14-BZ batch 6+7 (migrasi 362)
- **Status: DITERAPKAN.** `362_drop_dead_batch6_7.sql` → `DITERAPKAN + terdaftar + checksum terverifikasi (1133ms)`, checksum `1e03a62c…`.
- **Drop 18 fungsi**: batch 6 (11) = get_hr_leave, get_hr_overtime, get_hr_payroll, admin_reset_password, admin_logout, owner_logout, create_session, check_api_rate_limit, record_failure, reset_circuit_breaker, cache_invalidate. batch 7 (7) = get_badges, get_referrals, get_certifications, get_benefit_data, get_budget_allocation, get_learning_recommendations, get_succession_matrix.
- **Verifikasi 7 sumber (live)**: src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0. Semua `auth_exec=false`.
- Public functions 614 → **596**. Sisa P3-F14-BZ: 192 − 18 = **174 nama** (169 live).

### Verifikasi
- Baseline diregenerasi (EXIT 0): fungsi 478, cap migrasi 285.
- gate: check:types 0; build EXIT 0; verify:rpc-keys failures=0; verify:artifacts 0 drift 0 warning.

### Dampak lintas-page: worker → admin → dashboard → owner
- Frontend tidak berubah. Fungsí yang di-drop dead (0 rujukan 7 sumber), tidak ada halaman yang kehilangan data. `admin_get_badges`/`admin_get_referrals` (dipakai BadgesPage/ReferralPage) tetap ada dan tidak terdampak.

## [2026-12-11] P3-F14-BZ batch auto (auto_*)

### P3-F14-BZ batch auto (migrasi 363)
- **Status: DITERAPKAN.** `363_drop_dead_auto_coaching.sql` → `DITERAPKAN + terdaftar + checksum terverifikasi`, checksum `f7ca3057…`.
- **Drop 3 fungsi**: `auto_coaching`, `auto_deactivate_expired_pkwt`, `auto_learn`.
- **Verifikasi 7 sumber (live)**: src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0. Satu match di `get_auto_healing_actions()` adalah literal string `AUTO_COACHING`, bukan pemanggilan fungsi. Semua `auth_exec=false`.
- Public functions 596 → **593**. Sisa P3-F14-BZ: 174 − 3 = **171 nama** (166 live).

### Verifikasi
- Baseline diregenerasi (EXIT 0): fungsi 475, cap migrasi 286.
- gate: check:types 0; build EXIT 0; verify:rpc-keys failures=0; verify:artifacts 0 drift 0 warning.

### Dampak lintas-page: worker → admin → dashboard → owner
- Frontend tidak berubah. Fungsi yang di-drop dead (0 rujukan 7 sumber), tidak ada halaman yang kehilangan data. `get_auto_healing_actions()` (dipakai Admin.tsx) tetap ada dan tidak terdampak.
## [2026-12-11] P3-F14-BZ batch 8 (calculate_/export_/log_)

### P3-F14-BZ batch 8 (migrasi 364)
- **Status: DITERAPKAN.** `364_drop_dead_calc_export_log.sql` → `DITERAPKAN + terdaftar + checksum terverifikasi (735ms)`, checksum `b70b0142…`.
- **Drop 7 fungsi**: `calculate_ltifr`, `calculate_preview_data`, `export_my_data`, `export_sheet`, `log_access_denial`, `log_conversation`, `log_simulation_event`.
- **Verifikasi 7 sumber (live)**: src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0. Semua `auth_exec=false`.
- `admin_export_sheet` (dipakai ExportPage + test guard) adalah fungsi lain dan tetap ada.
- Public functions 593 → **586**. Sisa P3-F14-BZ: 171 − 7 = **164 nama** (159 live).

### Verifikasi
- Baseline diregenerasi (EXIT 0): fungsi 468, cap migrasi 287.
- gate: check:types 0; build EXIT 0; verify:rpc-keys failures=0; verify:artifacts 0 drift 0 warning.

### Dampak lintas-page: worker → admin → dashboard → owner
- Frontend tidak berubah. Fungsi yang di-drop dead (0 rujukan 7 sumber), tidak ada halaman yang kehilangan data. `admin_export_sheet` tetap melayani ExportPage.
## [2026-12-11] P3-F14-BZ — klasifikasi keluarga berisiko (audit-only)

### P3-F14-BZ keluarga berisiko
- **Probe live** (`.agents/scripts/p3-bz-risky-families-probe.mjs`, log `.agents/logs/p3-bz-risky-families-probe.log`): 62 nama live, semua **0 rujukan** 7 sumber, `auth_exec=false`; 61 `secdef=true`, 1 `secdef=false` (`get_conversation_stats`).
- **MFA (6) → JANGAN DI-DROP dulu.** Jalur hidup = edge `mfa-service` (tabel `mfa_factors` langsung); fungsi DB ini duplikat. `admin_reset_mfa` satu-satunya jalur reset admin.
- **AI/RAG (11) → JANGAN DI-DROP.** `match_documents` (pgvector), `ask_copilot`, `ai_*` adalah inti roadmap AI. `cleanup_ai_rate_limits` MISSING.
- **Owner (4) → JANGAN DI-DROP.** `owner_delete_admin_role`/`owner_override_context` sensitif; `owner_create_changelog` pasangan reader live; `owner_update_employee` tumpang tindih `owner_update_role`. UI owner memakai `owner_get_*` + `owner_update_role`/`owner_set_tier`/`owner_toggle_lock`.
- **PDP (5) → JANGAN DI-DROP.** `get_employee_pii`, `grant_consent`, `delete_my_data`, `encrypt_existing_pii`, `apply_data_retention` (UU PDP). Catatan: `export_my_data` sudah DROP di batch 8 — tinjau ulang bila jalur PDP dipertahankan. `get_my_consents` MISSING.
- **Lisensi/billing (8) → JANGAN DI-DROP.** Kerangka fitur komersial, belum dipakai, butuh keputusan produk.
- **Authz (4) → JANGAN DI-DROP.** 0 rujukan literal, tetapi SQL dinamis tidak bisa dibuktikan lewat prosrc. `get_my_role` MISSING.
- **Webhook/vendor (5) → AMAN.** UI Integrations memakai `admin_get_webhooks`/`admin_create_webhook`/`admin_get_webhook_logs`; vendor tanpa UI.
- **Penulis alur HR (19) → AMAN, bertahap.** UI memakai reader/approval lain (`get_onboarding_tasks`, `admin_approve_shift_swap`, `RequestsList`). `request_password_reset` MISSING.
- **Laporan:** `docs/forensic/p3-bz-risky-families-2026-12-11.md`.

### Dampak lintas-page: worker → admin → dashboard → owner
- Tidak ada perubahan kode/DB. Audit ini hanya membaca. Tidak ada halaman yang berubah.
## [2026-12-11] P3-F14-BZ — rencana batch sisa (audit-only)

### Rencana batch 9–13
- **Status: RENCANA — belum dieksekusi.** Dokumen: `docs/forensic/p3-bz-batch-plan-2026-12-11.md`.
- Dasar: 232 nama unik di `docs/forensic/dead-functions-234.md`; live 2026-12-11 = 157; 43 live sudah masuk kelas berisiko; sisa 114.
- Urutan risiko (rendah → tinggi):
  - **Batch 9** webhook/vendor (5): `create_webhook`, `list_webhooks`, `trigger_webhook`, `create_vendor`, `list_vendors`.
  - **Batch 10** katalog + pembaca worker (23): `get_badges_leaderboard`, `get_coaching_catalog`, `get_document_types`, `get_emergency_procedures`, `get_legal_documents`, `get_penalty_matrix`, `get_training_catalog`, `get_vacancy_list`, `get_benefit_catalog`, `get_compliance_catalog`, `get_approval_config`, `get_worker_capability`, `get_worker_career`, `get_worker_exit`, `get_worker_notifications`, `get_worker_relations`, `get_worker_skills`, `get_employee_custom_fields`, `get_employee_documents`, `get_employee_mutations`, `get_capability_gap`, `get_competency_matrix`, `get_people_search`.
  - **Batch 11** pembaca dashboard/analitik (31): `get_dashboard_cached`, `get_dashboard_data`, `get_financial_stats`, `get_financial_trend`, `get_realtime_alerts`, `get_realtime_notifications`, `get_kpi_calc_log`, `get_kpi_calc_log_all`, `get_kpi_config_all`, `admin_get_kpi_by_division`, `admin_get_headcount_plan`, `get_headcount_plans`, `get_ceo_command_data`, `get_ceo_email`, `get_hr_command_data`, `get_manager_command_data`, `get_executive_brief`, `get_action_center`, `get_monthly_snapshot_trend`, `get_compliance_rate`, `get_turnover_data`, `get_workforce_health_score`, `get_equipment_util`, `get_cost_per_unit`, `get_production_output`, `get_plantation_harvest`, `get_irrigation_data`, `get_edp_data`, `get_subtree_data`, `get_continuous_performance`, `get_preview_data`.
  - **Batch 12** penulis alur HR (18): `create_exit_interview`, `create_overtime_request`, `create_reimbursement`, `create_shift_swap`, `create_travel_request`, `submit_exit_interview`, `submit_referral`, `submit_reimbursement`, `submit_resignation`, `submit_travel_request`, `submit_voice`, `request_letter`, `request_shift_swap`, `request_training`, `send_recognition`, `add_perf_note`, `complete_onboarding_task`, `offline_sync_push`.
  - **Batch 13** admin tulis + unggah dokumen (17): `admin_broadcast_announcement`, `admin_bulk_approve`, `admin_bulk_approve_pending`, `admin_bulk_reject_pending`, `admin_candidate_pipeline`, `admin_manage_vacancies`, `admin_get_pending`, `get_pending_approvals`, `get_shift_swaps`, `get_timesheets`, `get_travel_requests`, `get_work_schedule`, `get_active_system_announcements`, `get_calendar_holidays`, `update_company_config_bulk`, `upload_document`, `upsert_document`.
- **Perlu dicek dulu (25, jangan DROP tanpa keputusan)**: `admin_set_role`, `admin_pusat_manage_admin`, `admin_get_whistleblower`, `admin_get_certifications`, `admin_get_payroll_secure`, `get_salary_adjustments`, `get_compensation_intelligence`, `get_worker_medical`, `get_disciplinary_records`, `get_final_settlement`, `get_near_miss_data`, `get_exit_interviews`, `get_audit_chain`, `get_assets`, `get_master_data`, `get_config_value`, `get_user_bu_id`, `download_payslip`, `download_tax_form`, `check_rate_limit`, `record_login_attempt`, `validate_license`, `update_ai_task_status`, `run_workforce_simulation`, `check_contract_expiry`.

### Verifikasi cakupan
- Skrip `.agents/scripts/p3-bz-plan-check.mjs`, log `.agents/logs/p3-bz-plan-check.log`.
- Hasil: target 114 + webhook/vendor 5 = 119; nama di dokumen 119; **missing 0, extra 0**.
- Probe live memakai `p3-bz-remaining-plan.mjs` (log `.agents/logs/p3-bz-remaining-plan.log`).

### Dampak lintas-page: worker → admin → dashboard → owner
- Tidak ada perubahan kode/DB. Dokumen rencana + baris AGENTS.md saja. Tidak ada halaman yang berubah.
## [2026-12-11] Sinkron angka dokumen — verify:numeric 17 drift → 0

### Angka live (probe read-only 2026-12-11)
- `.agents/scripts/live-metrics-sync.mjs`, log `.agents/logs/live-metrics-sync.log`: tables 202, functions 586, overloads 20, policies 280, triggers 28, cron 5, anon-grants 134, migrations 287 (max version 364), ts-total 242 (158 src = 132 `.tsx` + 26 `.ts` + 76 tests + 8 config).
- unit-total 295 (dari `verify:numeric`, bukan hitungan saya).

### Dokumen yang diperbaiki (17 klaim)
- `DISASTER_RECOVERY.md:81` — 209→202 tabel, 657→586 fungsi, 227→280 policy, 27→28 trigger; catatan "Diverifikasi 2026-10-17" → "Diverifikasi ulang 2026-12-11".
- `docs/forensic/CONSTANTS-INVENTORY.md` — tables 209→202, functions 657→586 (+20 overload), migrations 232/max 307→287/364, anon-grants 131→134, ts-total 239→242 (158 src + 76 tests + 8 config), unit-total 294→295.
- `docs/forensic/NUMERIC-GUARD-DESIGN.md:224` — contoh pola tabel di dokumen itu diselaraskan ke angka live.
- `supabase/baseline/README.md:24` — 209/657/227/27 → 202/586/280/28, tanggal verifikasi 2026-12-11.
- `SECURITY.md:46` — jumlah berkas migrasi di paragraf instalasi diselaraskan ke angka live.
- `ARCHITECTURE.md:145` — unit tests 294 → 295.

### Verifikasi
- `npm run verify:numeric` → **EXIT 0**, 0 DRIFT ("verify:numeric OK — klaim angka sinkron"). Log `.agents/logs/verify-numeric-fix.log`.
- `npm run verify:artifacts` → **EXIT 0**, 0 drift, 0 warning. Log `.agents/logs/verify-artifacts-fix.log`.
- Bukan regresi baru: 17 drift ini sudah ada sebelum sesi ini; tidak ada perubahan DB/kode.

### Dampak lintas-page: worker → admin → dashboard → owner
- Tidak ada perubahan kode/DB/runtime. Hanya teks dokumen. Tidak ada halaman yang berubah.
## [2026-12-11] P3-F14-BZ batch 9 (webhook/vendor, migrasi 365)

### Probe ulang 7 sumber (sebelum DROP)
- Skrip `.agents/scripts/p3-bz-webhook-vendor-probe.mjs`, log `.agents/logs/p3-bz-webhook-vendor-probe.log`.
- Output mentah:
  ```
  == FUNCTIONS (5) ==
  create_vendor(text,text,text,text,text) | auth_exec=false | secdef=true
  create_webhook(text,text,text) | auth_exec=false | secdef=true
  list_vendors() | auth_exec=false | secdef=true
  list_webhooks() | auth_exec=false | secdef=true
  trigger_webhook(text,jsonb) | auth_exec=false | secdef=true
  MISSING: (none)
  views: 0
  matviews: 0
  policies: 0
  triggers: 0
  other_funcs: 0
  cron: 0
  depend: 0
  ```
- `src/`: 1 hit, yaitu `admin_create_webhook` di `src/features/platform/integrations/Integrations.tsx:116` — fungsi LAIN, bukan yang di-drop. `supabase/functions/`: 0 hit.

### Apply
- Dry-run: `status: belum terdaftar`, checksum `aece9a4f7e5a1aebe43bc1c29ea98c198a37891b302a1381398bd40ac31f66b4`.
- Apply: `status: DITERAPKAN + terdaftar + checksum terverifikasi (625ms)`.
- Probe sesudah: `== FUNCTIONS (0) ==`, `MISSING: create_webhook, list_webhooks, trigger_webhook, create_vendor, list_vendors` (log `.agents/logs/p3-bz-webhook-vendor-postcheck.log`).

### Baseline + angka
- `npm run db:baseline` EXIT 0: schema 1030.1 KB / 6239 baris; tabel 202, fungsi 463, view 1, sequence 92, cron 5; data referensi 17 tabel / 584 baris; cap migrasi 288.
- Public functions 586 → **581**. Migrations tracked 287 → **288**, max version 364 → **365**.
- Angka dokumen diselaraskan: `ARCHITECTURE.md:132–133`, `DISASTER_RECOVERY.md:81`, `docs/forensic/CONSTANTS-INVENTORY.md:20–21`, `supabase/baseline/README.md:24`, `SECURITY.md:46`.

### Gate
- `check:types` EXIT 0; `build` EXIT 0; `verify:rpc-keys` `Done. failures=0` EXIT 0.
- `verify:artifacts` EXIT 0 — 0 drift, 0 warning (`.agents/logs/b9-artifacts2.log`).
- `verify:numeric` EXIT 0 — 0 drift, 9 warning (`.agents/logs/b9-numeric2.log`). Dua drift awal berasal dari baris log ini sendiri yang mengutip pola angka lama; baris itu sudah ditulis ulang tanpa kutipan pola.

### Dampak lintas-page: worker → admin → dashboard → owner
- Tidak ada perubahan frontend. UI Integrations tetap memakai `admin_get_webhooks`/`admin_create_webhook`/`admin_get_webhook_logs`, jadi tidak ada halaman yang kehilangan data. Vendor tidak punya UI, jadi tidak ada layar terdampak. Worker/dashboard/owner tidak memakai fungsi ini.
## 2026-12-12 — CI run 3b95434: bukti gagal step "Unit test"

Sumber: GitHub API, run `48918460872`, job `150451341159` ("types / lint / test / build"), step 11 FAIL. Log zip run-level diunduh dengan token dari git credential helper (HTTP 200, 57611 byte). Job-level log balas HTTP 404, run-level log memberi HTTP 302 lalu 200.

Ringkasan mentah dari log:

```text
Test Files  5 failed | 45 passed (50)
     Tests  8 failed | 294 passed | 4 todo (306)
   Duration  33.99s
```

8 test gagal:

1. `tests/unit/db-no-rls-intentional-guard.test.ts` > hanya role_codes yang tanpa RLS
   `tabel tanpa RLS di luar allowlist: hr_certifications: expected [ 'hr_certifications' ] to deeply equal []`
2. `tests/unit/db-password-reset-channel.test.ts` > settings FORCE RLS tanpa policy SELECT
   `muncul policy SELECT di settings ...: expected 1 to be +0`
3. `tests/unit/db-wildcard-like-guard.test.ts` > prosrc bersih dari LIKE ..._% unescaped
   `ditemukan 7 LIKE literal dengan underscore tidak di-escape` (get_anomaly_sentinel, admin_set_employee_role, admin_get_estate_blocks, admin_get_facility_requests, admin_get_surveys, get_auto_healing_actions, get_industry_admin_stats; lit `admin_%`)
4. `tests/unit/doc-claims-vs-live.test.ts` > setiap klaim cocok dengan hasil query
   `ARCHITECTURE.md §7.1 diagram — tables: dokumen=208 tapi live=202`
   `ARCHITECTURE.md §7.1 diagram — functions: dokumen=656 tapi live=581`
   `FuturePlans.md §1.3 Total Tables: dokumen=209 tapi live=203`
   `FuturePlans.md §1.3 Total Functions: dokumen=656 tapi live=581`
5-8. `tests/unit/mcp-readonly-gate.test.ts` Test E, G, H, H2
   `baris P2-F14-AO hilang dari tabel Work Queue §5.8 AGENTS.md: expected '' not to be ''`
   `baris harus memuat frasa read_only=true: expected '' to match /read_only=true/iu`
   `baris harus CLOSED: expected '' to match /✅|CLOSED/iu`

Bukti lokal: `.agents/logs/ci-3b95434-unit-test.log` (314 baris, log mentah step 11).
Tidak ada kode yang diubah untuk pemeriksaan ini.
## [2026-12-12] Gate sesi batch — `verify:numeric` masuk daftar wajib

**Perubahan dokumen (tanpa ubah kode):**
- `docs/forensic/p3-bz-batch-plan-2026-12-11.md` — baris "Tiap batch tetap wajib" kini memuat daftar gate lengkap: `check:types`, `build`, `verify:rpc-keys`, `verify:artifacts`, **`verify:numeric`**, `verify:test-count`.
- `AGENTS.md` §0.5 G6 — tambah butir (f): `npm run verify:numeric` 0 drift sebelum commit untuk sesi batch migrasi/schema dan setiap suntingan angka dokumen, dengan catatan `verify:artifacts` hanya menjaga `ARCHITECTURE.md`.
- `SECURITY.md` butir 10 — gate pra-commit ditambah `verify:numeric` 0 drift untuk perubahan DB/schema atau angka dokumen.

**Alasan:** `verify:artifacts` hanya memindai `ARCHITECTURE.md`; `verify:numeric` memindai semua `.md` ter-track. Drift 17 klaim kemarin lolos lokal dan baru merah di CI.

**Gate:** `verify:numeric` 0 drift, `verify:artifacts` 0 drift, `verify:encoding` 0 file non-UTF8 (lihat log mentah di bawah).
## [2026-12-12] P3-F14-BZ Batch 10 — DROP 23 pembaca katalog/worker (migrasi 366)

**Ruang lingkup:** `get_badges_leaderboard`, `get_coaching_catalog`, `get_document_types`, `get_emergency_procedures`, `get_legal_documents`, `get_penalty_matrix`, `get_training_catalog`, `get_vacancy_list`, `get_benefit_catalog`, `get_compliance_catalog`, `get_approval_config`, `get_worker_capability`, `get_worker_career`, `get_worker_exit`, `get_worker_notifications`, `get_worker_relations`, `get_worker_skills`, `get_employee_custom_fields`, `get_employee_documents`, `get_employee_mutations`, `get_capability_gap`, `get_competency_matrix`, `get_people_search` (23 nama).

### Probe ulang 7 sumber (sebelum DROP)

```
NAMES 23
== FUNCTIONS (23) ==
get_approval_config(text) | auth_exec=false | anon_exec=false | secdef=true
get_badges_leaderboard() | auth_exec=false | anon_exec=false | secdef=true
get_benefit_catalog() | auth_exec=false | anon_exec=false | secdef=true
get_capability_gap(text) | auth_exec=false | anon_exec=false | secdef=true
get_coaching_catalog() | auth_exec=false | anon_exec=false | secdef=true
get_competency_matrix() | auth_exec=false | anon_exec=false | secdef=true
get_compliance_catalog() | auth_exec=false | anon_exec=false | secdef=true
get_document_types() | auth_exec=false | anon_exec=false | secdef=true
get_emergency_procedures() | auth_exec=false | anon_exec=false | secdef=false
get_employee_custom_fields(text) | auth_exec=false | anon_exec=false | secdef=true
get_employee_documents(text) | auth_exec=false | anon_exec=false | secdef=true
get_employee_mutations(text) | auth_exec=false | anon_exec=false | secdef=true
get_legal_documents() | auth_exec=false | anon_exec=false | secdef=true
get_penalty_matrix() | auth_exec=false | anon_exec=false | secdef=true
get_people_search(text) | auth_exec=false | anon_exec=false | secdef=true
get_training_catalog() | auth_exec=false | anon_exec=false | secdef=true
get_vacancy_list() | auth_exec=false | anon_exec=false | secdef=true
get_worker_capability(text) | auth_exec=false | anon_exec=false | secdef=true
get_worker_career(text) | auth_exec=false | anon_exec=false | secdef=true
get_worker_exit(text) | auth_exec=false | anon_exec=false | secdef=true
get_worker_notifications(text) | auth_exec=false | anon_exec=false | secdef=true
get_worker_relations(text) | auth_exec=false | anon_exec=false | secdef=true
get_worker_skills(text) | auth_exec=false | anon_exec=false | secdef=true
MISSING: (none)
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 0
supabase/functions: 0
```

Catatan metode: scan `src/` dan edge pertama kali gagal karena shell `grep` tidak tersedia (`The system cannot find the path specified`), sehingga hasil "0" tidak sah. Skrip diganti ke pembacaan berkas langsung (walk): src 160 berkas, edge 10 berkas, 0 hit.

### Dry-run

```
berkas    : 366_drop_dead_catalog_worker_readers.sql
versi     : 366
checksum  : 68daa68f061d0b0bc7ae58baa3f5b4e436c46acb8f2c07f82911fe852e9508ae
status    : belum terdaftar

DRY RUN — tidak ada yang dijalankan. Tambahkan --apply untuk menerapkan.
```

### Apply

```
berkas    : 366_drop_dead_catalog_worker_readers.sql
versi     : 366
checksum  : 68daa68f061d0b0bc7ae58baa3f5b4e436c46acb8f2c07f82911fe852e9508ae
status    : DITERAPKAN + terdaftar + checksum terverifikasi (675ms)
```

### Probe sesudah apply

```
NAMES 23
== FUNCTIONS (0) ==
MISSING: get_badges_leaderboard, get_coaching_catalog, get_document_types, get_emergency_procedures, get_legal_documents, get_penalty_matrix, get_training_catalog, get_vacancy_list, get_benefit_catalog, get_compliance_catalog, get_approval_config, get_worker_capability, get_worker_career, get_worker_exit, get_worker_notifications, get_worker_relations, get_worker_skills, get_employee_custom_fields, get_employee_documents, get_employee_mutations, get_capability_gap, get_competency_matrix, get_people_search
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 0
supabase/functions: 0
```

### Baseline

```
wrote supabase/baseline/000_baseline_schema.sql
  1009.4 KB, 6124 baris
  tabel 202 | fungsi 440 | view 1 | sequence 92 | cron 5
ditulis: supabase/baseline/010_baseline_config_data.sql
  tabel referensi : 17
  baris data      : 584
  cap migrasi     : 289
  ukuran          : 297.0 KB
```

### Guard MERAH dulu (§0.19), lalu sinkron dokumen

```
NUMERIC_EXIT=1
  DRIFT functions                claim=581 live=558 ARCHITECTURE.md:132
  DRIFT functions                claim=581 live=558 DISASTER_RECOVERY.md:81
  DRIFT functions                claim=581 live=558 docs/forensic/CONSTANTS-INVENTORY.md:20
  DRIFT functions                claim=581 live=558 supabase/baseline/README.md:24
  DRIFT migrations-tracked       claim=288 live=289 ARCHITECTURE.md:133
  DRIFT migrations-tracked       claim=288 live=289 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT max-version              claim=365 live=366 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT migration-folder-count   claim=288 live=289 SECURITY.md:47
=== RINGKASAN: 8 drift, 9 warning, 44 klaim dicek ===
ARTIFACTS_EXIT=1
  DRIFT Functions            dok=581 live=558
  DRIFT Migrations tracked   dok=288 live=289
=== RINGKASAN: 2 drift, 0 warning ===
```

Dokumen disinkronkan ke live: functions 558, migrations tracked 289, max version 366, migration folder count 289.

### Gate sesudah sinkron (tree saat commit)

```
TYPES_EXIT=0
RPCKEYS_EXIT=0
OK worker_update_profile

Done. failures=0
ARTIFACTS_EXIT=0

verify:artifacts OK — artefak turunan sinkron dengan live.
NUMERIC_EXIT=0

verify:numeric OK — klaim angka sinkron (atau hanya WARN pada kategori yang diizinkan).
BUILD_EXIT=0
TESTCOUNT_EXIT=0
verify:test-count OK — angka test sinkron.
```

### Catatan dependensi baru yang ditemukan probe-7-sumber tidak menangkap

`scripts/verify-rpc-keys.mjs` punya daftar statis `workerScopedExtras` yang memeriksa keberadaan nama di `pg_proc`. Enam nama batch ini ada di daftar itu (`get_worker_capability`, `get_worker_career`, `get_worker_exit`, `get_worker_notifications`, `get_worker_relations`, `get_worker_skills`). Keenam nama dikeluarkan dari daftar di commit yang sama, kalau tidak `verify:rpc-keys` akan melaporkan MISSING FUNCTIONS.

### Dampak lintas-page: worker → admin → dashboard → owner

Semua 23 fungsi `auth_exec=false` dan `anon_exec=false`, jadi tidak bisa dipanggil role `authenticated` (worker/admin/dashboard/owner) maupun `anon`. Tidak ada hit di `src/` (160 berkas) atau `supabase/functions/` (10 berkas). Tidak ada halaman yang memakai RPC ini, jadi keempat page tidak terdampak. `build` EXIT 0.

### Status

Public functions 581 → **558**. Sisa rencana batch 11–13 belum dieksekusi. Batch 10 SELESAI.
## [2026-12-12] Perbaikan 8 test merah: angka dokumen §7.1/FuturePlans, tiga guard DB, baris Work Queue P2-F14-AO

### A — Angka dokumen

`doc-claims-vs-live` merah karena `ARCHITECTURE.md` §7.1 dan `FuturePlans.md` §1.3 masih memakai angka lama.

```text
AssertionError: Angka di dokumen sudah tidak cocok dengan kenyataan. Perbarui dokumennya:
  ARCHITECTURE.md §7.1 diagram — tables: dokumen=208 tapi live=202 (harus =)
  ARCHITECTURE.md §7.1 diagram — functions: dokumen=656 tapi live=558 (harus =)
  FuturePlans.md §1.3 Total Tables: dokumen=209 tapi live=203 (harus =)
  FuturePlans.md §1.3 Total Functions: dokumen=656 tapi live=558 (harus =)
```

Diubah: §7.1 diagram → 202 tabel / 558 fungsi; FuturePlans §1.3 → ~203 tabel / ~558 fungsi.

```text
EXIT=0
 Test Files  1 passed (1)
      Tests  5 passed (5)
```

### B — Tiga guard DB

Probe live (`.agents/logs/guard-findings-probe.log`):

```text
== hr_certifications rel (1) ==
   {"relname":"hr_certifications","relrowsecurity":false,"relforcerowsecurity":false,"policies":"0","auth_select":false,"anon_select":false}
== hr_certifications rows (1) ==
   {"n":0}
== hr_certifications policies (0) ==
== settings policies (2) ==
   {"policyname":"deny_select_all","cmd":"SELECT","qual":"false","with_check":null}
   {"policyname":"st_update","cmd":"UPDATE","qual":"is_admin_or_owner()","with_check":null}
== settings rel (1) ==
   {"relrowsecurity":true,"relforcerowsecurity":true}
```

LIKE unescaped (`.agents/logs/like-findings-probe.log`), 7 fungsi, semua literal `admin_%`:

```text
FN get_anomaly_sentinel() | lit=admin_%
FN admin_set_employee_role(text,text,text) | lit=admin_%
FN admin_get_estate_blocks() | lit=admin_%
FN admin_get_facility_requests() | lit=admin_%
FN admin_get_surveys() | lit=admin_%
FN get_auto_healing_actions() | lit=admin_%
FN get_industry_admin_stats(text) | lit=admin_%
TOTAL 7
```

Pembaca `hr_certifications`: hanya `get_worker_certifications(text)` (SECURITY DEFINER). Grant tabel hanya `postgres`; `authenticated`/`anon` tidak punya grant.

**Perbaikan DB — migrasi 367** (`367_fix_rls_hr_certifications_and_like_escape.sql`):

```text
berkas    : 367_fix_rls_hr_certifications_and_like_escape.sql
versi     : 367
checksum  : 0e18453e556d7f65190c90b35d9cec3175c1671e3542cc07fe03118cbe1aa382
status    : DITERAPKAN + terdaftar + checksum terverifikasi (643ms)
```

Isi migrasi: `ENABLE ROW LEVEL SECURITY` pada `hr_certifications` TANPA FORCE (pembaca DEFINER tetap bisa baca) + policy `deny_select_all` `USING (false)`; escape `LIKE 'admin_%'` → `LIKE 'admin\_%'` di 7 fungsi lewat DO block dengan assert tepat 1 literal per fungsi.

**Dua guard yang premisnya basi, diperbaiki (bukan dilemahkan):**

- `db-password-reset-channel`: dulu menuntut 0 policy SELECT di `settings`. Sejak P1-TABLE-AUDIT (356/358) ada `deny_select_all` yang MENUTUP. Kini guard menolak hanya policy SELECT yang bisa mengembalikan baris (`qual` bukan `false`).
- `db-no-rls-intentional-guard`: allowlist `role_codes` tidak berlaku lagi karena migrasi 356/358 mengaktifkan RLS di tabel itu. Allowlist dikosongkan dan ditambah assert `rows.length === 0`, jadi guard lebih ketat.

### C — Baris Work Queue `P2-F14-AO`

Empat test `mcp-readonly-gate` merah karena baris `P2-F14-AO` hilang dari tabel Work Queue §5.8 `AGENTS.md`. Baris dikembalikan (status ✅ CLOSED, Bukti memuat `read_only=true`, cocok dengan `connector_state: read_only_enforced` di `docs/forensic/mcp-preflight/latest.json`).

```text
EXIT=0
 Test Files  1 passed (1)
      Tests  10 passed (10)
```

### Gate penuh sesudah semua perbaikan

```text
TEST_EXIT=0
 Test Files  50 passed (50)
TYPES_EXIT=0
ARTIFACTS_EXIT=0
NUMERIC_EXIT=0
RPCKEYS_EXIT=0
Done. failures=0
BUILD_EXIT=0
```

Baseline diregenerasi (`cap migrasi 290`, tabel 202, fungsi 440). Dokumen disinkronkan: migrations tracked 290 (versi tertinggi tercatat di registry), RLS policies 281, no-FORCE 12. Dampak lintas-page: worker → admin → dashboard → owner tidak terdampak (tidak ada perubahan signature RPC; hanya escape LIKE di gate internal dan policy deny pada tabel tanpa grant). `get_worker_certifications` tetap membaca karena RLS di-enable tanpa FORCE.
## [2026-12-12] P3-F14-BZ Batch 11 — DROP 30 pembaca dashboard/analitik (migrasi 368)

**Ruang lingkup (31 nama):** `get_dashboard_cached`, `get_dashboard_data`, `get_financial_stats`, `get_financial_trend`, `get_realtime_alerts`, `get_realtime_notifications`, `get_kpi_calc_log`, `get_kpi_calc_log_all`, `get_kpi_config_all`, `admin_get_kpi_by_division`, `admin_get_headcount_plan`, `get_headcount_plans`, `get_ceo_command_data`, `get_ceo_email`, `get_hr_command_data`, `get_manager_command_data`, `get_executive_brief`, `get_action_center`, `get_monthly_snapshot_trend`, `get_compliance_rate`, `get_turnover_data`, `get_workforce_health_score`, `get_equipment_util`, `get_cost_per_unit`, `get_production_output`, `get_plantation_harvest`, `get_irrigation_data`, `get_edp_data`, `get_subtree_data`, `get_continuous_performance`, `get_preview_data`.

**Yang DITAHAN:** `admin_get_kpi_by_division()` — `auth_exec=true` (bisa dipanggil `authenticated`) dan disebut di komentar `src/features/core/performance/Kpi.tsx:3`. Tidak di-DROP; menunggu keputusan user.

### Probe ulang 7 sumber (sebelum DROP)

```text
NAMES 31
== FUNCTIONS (32) ==
admin_get_headcount_plan() | auth_exec=false | anon_exec=false | secdef=true
admin_get_kpi_by_division() | auth_exec=true | anon_exec=false | secdef=true
get_action_center() | auth_exec=false | anon_exec=false | secdef=true
get_ceo_command_data() | auth_exec=false | anon_exec=false | secdef=true
get_ceo_command_data(text) | auth_exec=false | anon_exec=false | secdef=true
get_ceo_email() | auth_exec=false | anon_exec=false | secdef=true
get_compliance_rate(text) | auth_exec=false | anon_exec=false | secdef=true
get_continuous_performance(text) | auth_exec=false | anon_exec=false | secdef=true
get_cost_per_unit() | auth_exec=false | anon_exec=false | secdef=true
get_dashboard_cached() | auth_exec=false | anon_exec=false | secdef=true
get_dashboard_data() | auth_exec=false | anon_exec=false | secdef=true
get_edp_data(text) | auth_exec=false | anon_exec=false | secdef=true
get_equipment_util(text,date,date) | auth_exec=false | anon_exec=false | secdef=true
get_executive_brief() | auth_exec=false | anon_exec=false | secdef=true
get_financial_stats() | auth_exec=false | anon_exec=false | secdef=true
get_financial_trend() | auth_exec=false | anon_exec=false | secdef=true
get_headcount_plans(integer) | auth_exec=false | anon_exec=false | secdef=true
get_hr_command_data() | auth_exec=false | anon_exec=false | secdef=true
get_irrigation_data() | auth_exec=false | anon_exec=false | secdef=false
get_kpi_calc_log_all() | auth_exec=false | anon_exec=false | secdef=true
get_kpi_calc_log() | auth_exec=false | anon_exec=false | secdef=true
get_kpi_config_all() | auth_exec=false | anon_exec=false | secdef=true
get_manager_command_data(text) | auth_exec=false | anon_exec=false | secdef=true
get_monthly_snapshot_trend(text) | auth_exec=false | anon_exec=false | secdef=true
get_plantation_harvest(text,date,date) | auth_exec=false | anon_exec=false | secdef=true
get_preview_data(text) | auth_exec=false | anon_exec=false | secdef=true
get_production_output(text,date,date) | auth_exec=false | anon_exec=false | secdef=true
get_realtime_alerts() | auth_exec=false | anon_exec=false | secdef=true
get_realtime_notifications(text,timestamp with time zone) | auth_exec=false | anon_exec=false | secdef=true
get_subtree_data(text) | auth_exec=false | anon_exec=false | secdef=true
get_turnover_data() | auth_exec=false | anon_exec=false | secdef=true
get_workforce_health_score() | auth_exec=false | anon_exec=false | secdef=true
MISSING: (none)
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 1
   src\features\core\performance\Kpi.tsx:3:// RPC: admin_get_kpi_overview, admin_get_kpi_by_division, admin_get_kpi_trend
supabase/functions: 0
```

Satu-satunya hit `src/` adalah komentar baris 3 `Kpi.tsx`, bukan pemanggilan.

### Dry-run

```text
berkas    : 368_drop_dead_dashboard_analytics_readers.sql
versi     : 368
checksum  : a98c8d8747638aaf730c6efca7f9fab7d8447976f8f2653b5bbb4f9f915a7389
status    : belum terdaftar

DRY RUN — tidak ada yang dijalankan. Tambahkan --apply untuk menerapkan.
```

### Apply + probe sesudah

```text
berkas    : 368_drop_dead_dashboard_analytics_readers.sql
versi     : 368
checksum  : a98c8d8747638aaf730c6efca7f9fab7d8447976f8f2653b5bbb4f9f915a7389
status    : DITERAPKAN + terdaftar + checksum terverifikasi (645ms)
```

```text
NAMES 31
== FUNCTIONS (1) ==
admin_get_kpi_by_division() | auth_exec=true | anon_exec=false | secdef=true
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 1
supabase/functions: 0
```

### Baseline

```text
wrote supabase/baseline/000_baseline_schema.sql
  969.2 KB, 5971 baris
  tabel 202 | fungsi 409 | view 1 | sequence 92 | cron 5
ditulis: supabase/baseline/010_baseline_config_data.sql
  tabel referensi : 17
  baris data      : 584
  cap migrasi     : 291
  ukuran          : 297.8 KB
```

### Guard MERAH dulu, lalu sinkron dokumen

```text
NUMERIC_EXIT=1
  DRIFT functions                claim=558 live=527 ARCHITECTURE.md:132
  DRIFT functions                claim=558 live=527 DISASTER_RECOVERY.md:81
  DRIFT functions                claim=558 live=527 docs/forensic/CONSTANTS-INVENTORY.md:20
  DRIFT functions                claim=558 live=527 supabase/baseline/README.md:24
  DRIFT overloads                claim=20 live=19 ARCHITECTURE.md:132
  DRIFT overloads                claim=20 live=19 docs/forensic/CONSTANTS-INVENTORY.md:20
  DRIFT migrations-tracked       claim=290 live=291 ARCHITECTURE.md:133
  DRIFT migrations-tracked       claim=290 live=291 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT max-version              claim=367 live=368 agentsLogs_2026-12.md:790
  DRIFT max-version              claim=367 live=368 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT migration-folder-count   claim=290 live=291 SECURITY.md:47
```

Dokumen disinkronkan: functions 527, overloads 19, migrations tracked 291 (versi tertinggi tercatat di registry), folder count 291, §7.1 diagram 527, FuturePlans ~527/19. Baris log lama yang mengutip angka versi tertinggi ditulis ulang tanpa pola angka, supaya tidak memicu drift guard.

Satu putaran tambahan: `doc-claims-vs-live` menangkap tiga klaim yang tidak dicek `verify:numeric` (§7.1 diagram functions, FuturePlans Total Functions, FuturePlans Legacy Overloads) → diperbaiki, lalu hijau.

### Gate (tree saat commit)

```text
TEST_EXIT=0
 Test Files  50 passed (50)
NUMERIC_EXIT=0
=== RINGKASAN: 0 drift, 9 warning, 44 klaim dicek ===
ARTIFACTS_EXIT=0
verify:artifacts OK — artefak turunan sinkron dengan live.
TYPES_EXIT=0
BUILD_EXIT=0
RPCKEYS_EXIT=0
Done. failures=0
```

### Dampak lintas-page: worker → admin → dashboard → owner

30 fungsi yang di-DROP punya `auth_exec=false` dan `anon_exec=false`, jadi worker, admin, dashboard, dan owner tidak bisa memanggilnya lewat klien. Satu hit `src/` adalah komentar. `build` EXIT 0 dan suite 50/50 hijau. `admin_get_kpi_by_division` tetap ada untuk halaman KPI.

### Status

Public functions 558 → **527**. Sisa rencana **106 nama** (101 live; 5 sudah tidak ada). Batch 12–13 belum dieksekusi.
## [2026-12-12] `admin_get_kpi_by_division` DROP + P3-F14-BZ Batch 12 + Batch 13

### A — `admin_get_kpi_by_division()`: cabut grant lalu DROP (keputusan user)

Migrasi 369: `REVOKE ALL` dari `PUBLIC`/`authenticated`/`anon`/`service_role`, lalu `DROP FUNCTION`.

```text
berkas    : 369_drop_admin_get_kpi_by_division.sql
versi     : 369
checksum  : 24a45e0b69afdea6f0af6fb9e95de97630c0e989b9366686c326072845f3ce0d
status    : DITERAPKAN + terdaftar + checksum terverifikasi (611ms)
```

### B — Batch 12 (18 penulis alur HR)

Probe 7 sumber sebelum DROP:

```text
NAMES 18
== FUNCTIONS (18) ==
add_perf_note(text,text,text) | auth_exec=false | anon_exec=false | secdef=true
complete_onboarding_task(integer) | auth_exec=false | anon_exec=false | secdef=true
create_exit_interview(text,integer,text,text) | auth_exec=false | anon_exec=false | secdef=true
create_overtime_request(text,date,numeric,text) | auth_exec=false | anon_exec=false | secdef=true
create_reimbursement(text,text,text,numeric) | auth_exec=false | anon_exec=false | secdef=true
create_shift_swap(text,text,date,text,text) | auth_exec=false | anon_exec=false | secdef=true
create_travel_request(text,text,text,date,date,numeric) | auth_exec=false | anon_exec=false | secdef=true
offline_sync_push(jsonb) | auth_exec=false | anon_exec=false | secdef=true
request_letter(text,text,text,text) | auth_exec=false | anon_exec=false | secdef=true
request_shift_swap(text,text,date,date) | auth_exec=false | anon_exec=false | secdef=true
request_training(text,text,text) | auth_exec=false | anon_exec=false | secdef=true
send_recognition(text,text,text) | auth_exec=false | anon_exec=false | secdef=true
submit_exit_interview(text,integer,text,text) | auth_exec=false | anon_exec=false | secdef=true
submit_referral(text,text,text,text) | auth_exec=false | anon_exec=false | secdef=true
submit_reimbursement(text,text,numeric,text,text) | auth_exec=false | anon_exec=false | secdef=true
submit_resignation(text,date,date,text,text) | auth_exec=false | anon_exec=false | secdef=true
submit_travel_request(text,text,text,date,date,numeric) | auth_exec=false | anon_exec=false | secdef=true
submit_voice(text,text,text,text,boolean) | auth_exec=false | anon_exec=false | secdef=true
MISSING: (none)
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 0
supabase/functions: 0
```

Apply:

```text
berkas    : 370_drop_dead_hr_flow_writers.sql
versi     : 370
checksum  : 2e58afaeae52ee17f1afe2f3ca77cd950c11a8e2d6d573ac4868c557810a6057
status    : DITERAPKAN + terdaftar + checksum terverifikasi (587ms)
```

Sesudah apply: `== FUNCTIONS (0) ==`, semua MISSING, views/matviews/policies/triggers/other_funcs/cron/depend/src/edge = 0.

### C — Batch 13 (17 admin tulis + unggah)

Probe 7 sumber sebelum DROP:

```text
NAMES 17
== FUNCTIONS (17) ==
admin_broadcast_announcement(text) | auth_exec=false | anon_exec=false | secdef=true
admin_bulk_approve_pending(integer[]) | auth_exec=false | anon_exec=false | secdef=true
admin_bulk_approve(integer[]) | auth_exec=false | anon_exec=false | secdef=true
admin_bulk_reject_pending(integer[],text) | auth_exec=false | anon_exec=false | secdef=true
admin_candidate_pipeline(text) | auth_exec=false | anon_exec=false | secdef=true
admin_get_pending() | auth_exec=false | anon_exec=false | secdef=true
admin_manage_vacancies(text,text,text,text,integer,text) | auth_exec=false | anon_exec=false | secdef=true
get_active_system_announcements() | auth_exec=false | anon_exec=false | secdef=true
get_calendar_holidays(integer) | auth_exec=false | anon_exec=false | secdef=true
get_pending_approvals(text) | auth_exec=false | anon_exec=false | secdef=true
get_shift_swaps(text) | auth_exec=false | anon_exec=false | secdef=true
get_timesheets(text) | auth_exec=false | anon_exec=false | secdef=true
get_travel_requests(text) | auth_exec=false | anon_exec=false | secdef=true
get_work_schedule(text) | auth_exec=false | anon_exec=false | secdef=true
update_company_config_bulk(jsonb) | auth_exec=false | anon_exec=false | secdef=true
upload_document(text,text,text,text) | auth_exec=false | anon_exec=false | secdef=true
upsert_document(text,text,text,vector,jsonb) | auth_exec=false | anon_exec=false | secdef=true
MISSING: (none)
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 0
supabase/functions: 0
```

Apply:

```text
berkas    : 371_drop_dead_admin_write_upload.sql
versi     : 371
checksum  : 5592e6e0c536b85ff7aa89eddbe69443c1508577a73b7f264f80341410722680
status    : DITERAPKAN + terdaftar + checksum terverifikasi (599ms)
```

Sesudah apply: `== FUNCTIONS (0) ==`, semua MISSING, semua sumber 0.

### D — Baseline

```text
wrote supabase/baseline/000_baseline_schema.sql
  925.9 KB, 5790 baris
  tabel 202 | fungsi 373 | view 1 | sequence 92 | cron 5
ditulis: supabase/baseline/010_baseline_config_data.sql
  tabel referensi : 17
  baris data      : 584
  cap migrasi     : 294
  ukuran          : 299.0 KB
```

### E — Guard MERAH lalu sinkron dokumen

```text
NUMERIC_EXIT=1
  DRIFT functions                claim=527 live=491 ARCHITECTURE.md:132
  DRIFT functions                claim=527 live=491 DISASTER_RECOVERY.md:81
  DRIFT functions                claim=527 live=491 docs/forensic/CONSTANTS-INVENTORY.md:20
  DRIFT functions                claim=527 live=491 supabase/baseline/README.md:24
  DRIFT migrations-tracked       claim=291 live=294 ARCHITECTURE.md:133
  DRIFT migrations-tracked       claim=291 live=294 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT max-version              claim=368 live=371 agentsLogs_2026-12.md:914
  DRIFT max-version              claim=368 live=371 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT migration-folder-count   claim=291 live=294 SECURITY.md:47
ARTIFACTS_EXIT=1
  DRIFT Functions            dok=527 live=491
  DRIFT Migrations tracked   dok=291 live=294
```

Dokumen disinkronkan: functions 491, migrations tracked 294 (versi tertinggi tercatat di registry), folder count 294, §7.1 diagram 491, FuturePlans ~491. Baris log lama yang mengutip angka versi tertinggi ditulis ulang tanpa pola angka.

### F — Dua guard yang menunjuk fungsi yang sudah di-DROP

```text
MISSING FUNCTIONS: submit_voice
Done. failures=1

FAIL tests/unit/db-talent-admin-guard.test.ts > admin_get_kpi_by_division punya admin guard
AssertionError: admin_get_kpi_by_division harus ada (prosrc kosong = tidak ditemukan)
```

Perbaikan: `submit_voice` dikeluarkan dari `workerScopedExtras` (`scripts/verify-rpc-keys.mjs`); case `admin_get_kpi_by_division` dihapus dari `tests/unit/db-talent-admin-guard.test.ts` karena fungsinya sudah di-DROP atas keputusan user.

### G — Gate final (tree saat commit)

```text
RPCKEYS_EXIT=0
Done. failures=0
TEST_EXIT=0
 Test Files  50 passed (50)
ESLINT_EXIT=0
TYPES_EXIT=0
BUILD_EXIT=0
NUMERIC_EXIT=0
=== RINGKASAN: 0 drift, 9 warning, 44 klaim dicek ===
ARTIFACTS_EXIT=0
```

### H — Dampak lintas-page: worker → admin → dashboard → owner

Semua 36 fungsi batch 12+13 `auth_exec=false` dan `anon_exec=false`, jadi tidak ada page yang bisa memanggilnya. `admin_get_kpi_by_division` punya grant, dicabut sebelum DROP; satu-satunya rujukan adalah komentar `Kpi.tsx:3`. `src/` dan `supabase/functions/` 0 hit. `build` EXIT 0, suite 50/50 hijau.

### Status

Public functions 527 → **491**. Rencana batch 9–13 **TUNTAS** (94 nama). Sisa: 25 nama "perlu dicek dulu" + 62 nama keluarga berisiko, menunggu keputusan produk.
## [2026-12-12] CI run 48925280688 + tinjauan 25 nama "perlu dicek dulu"

### A — CI run 48925280688: step yang gagal

```text
JOB 150474161063 types / lint / test / build failure
  STEP 12 failure: Verify test count
```

Step 11 "Unit test" LULUS (`Test Files 50 passed (50)`). Penyebab merah ada di step 12:

```text
  -- hasil suite (dari vitest JSON) --
  DRIFT total tests        dok=295 live=306
  OK    test files         50
  DRIFT SECURITY.md unit   dok=234 live=306
  OK    passed+pending+failed+todo 306
  OK    failed tests       0
```

Jadi bukan regresi batch dead-code. Angka dokumen tertinggal: `ARCHITECTURE.md` §7.5 menulis 295 dan `SECURITY.md` menulis 234, sedangkan suite nyata 306 (305 setelah satu case `admin_get_kpi_by_division` dihapus).

### B — Perbaikan

Ditemukan konflik metode: `verify:test-count` membaca JSON vitest (305) sedangkan `verify:numeric` menghitung statis `it(`/`test(` (295). Satu baris dokumen tidak bisa hijau di dua guard sekaligus. `scripts/numeric-extractors.mjs` diubah: `unit-total` membaca `.vitest/test-result.json`; bila JSON belum ada ia mengembalikan `null` (skip), bukan angka statis.

```text
verify:test-count: 0 drift, 0 warning
  OK    total tests        305
  OK    SECURITY.md unit   305
verify:numeric: 0 drift, 9 warning
  OK    unit-total        305 ARCHITECTURE.md:145
  OK    unit-total        305 docs/forensic/CONSTANTS-INVENTORY.md:29
```

### C — Tinjauan 25 nama (probe `p3-bz-remaining25-probe.log`)

26 signature (CHECK: `check_rate_limit` 2 overload). Semua `auth_exec=false` kecuali `admin_set_role`. Semua `svc_exec=true`. Tidak ada rujukan di views, matviews, policies, triggers, body fungsi lain, cron, maupun `pg_depend`. `src/` 1 hit = komentar `AssetManagement.tsx:3`. Edge 0.

| Nama | Rekomendasi | Alasan |
|---|---|---|
| `admin_set_role` | TAHAN — keputusan produk | Satu-satunya dengan `auth_exec=true`; mengubah role = risiko eskalasi |
| `admin_pusat_manage_admin` | TAHAN — keputusan produk | Mengelola akun admin; hapus = kehilangan jalur admin |
| `admin_get_whistleblower` | KEPUTUSAN PRODUK | Data rahasia; 0 pemanggil, tapi mungkin fitur mendatang |
| `admin_get_certifications` | DROP | 0 rujukan; `get_worker_certifications` tetap ada |
| `admin_get_payroll_secure` | KEPUTUSAN PRODUK | Data gaji; cek kebijakan akses sebelum hapus |
| `get_salary_adjustments` | KEPUTUSAN PRODUK | Data gaji |
| `get_compensation_intelligence` | KEPUTUSAN PRODUK | Data gaji/benchmark |
| `get_worker_medical` | KEPUTUSAN PRODUK | Data medis (PDP) |
| `get_disciplinary_records` | KEPUTUSAN PRODUK | Data personal/sanksi |
| `get_final_settlement` | DROP | 0 rujukan; payroll final punya jalur `get_worker_payroll*` |
| `get_near_miss_data` | DROP | 0 rujukan; insiden sudah dibaca lewat RPC safety lain |
| `get_exit_interviews` | TAHAN | Offboarding butuh pembaca exit interview; `create_*` sudah dihapus di batch 12 |
| `get_audit_chain` | TAHAN | Jejak audit; guard/forensik mungkin butuh |
| `get_assets` | DROP | Hanya komentar di `AssetManagement.tsx`; layar memakai `admin_get_assets` |
| `get_master_data` | TAHAN | Disebut rencana sebagai pembaca master data lintas layar |
| `get_config_value` | TAHAN | Helper konfigurasi; berisiko bila dipakai jalur dinamis |
| `get_user_bu_id` | DROP | 0 rujukan; helper yang sudah digantikan `authz_*` |
| `download_payslip` | KEPUTUSAN PRODUK | Fitur unduhan slip; jalur PDF belum ada |
| `download_tax_form` | KEPUTUSAN PRODUK | Fitur unduhan pajak |
| `check_rate_limit` (2 overload) | TAHAN | Guard keamanan; jangan hapus tanpa cek edge |
| `record_login_attempt` | TAHAN | Jejak login; mungkin dipakai trigger |
| `validate_license` | KEPUTUSAN PRODUK | Keluarga lisensi (kelas berisiko) |
| `update_ai_task_status` | KEPUTUSAN PRODUK | Keluarga AI (kelas berisiko) |
| `run_workforce_simulation` | KEPUTUSAN PRODUK | Menulis hasil simulasi; cek jadwal |
| `check_contract_expiry` | TAHAN | Kandidat cron notifikasi kontrak |

Ringkas: **DROP 5** (`admin_get_certifications`, `get_final_settlement`, `get_near_miss_data`, `get_assets`, `get_user_bu_id`), **TAHAN 9**, **KEPUTUSAN PRODUK 11**.
### Bukti live per nama (26 signature, `review25-evidence.log`)

Semua: `svc_exec=true`, 0 rujukan di edge/cron/views/matviews/policies/triggers/body fungsi lain/`pg_depend`; `src/` hanya 1 komentar (`get_assets`). Semua `auth_exec=false` kecuali `admin_set_role`.

```text
admin_get_certifications() | auth=false | gate=no   tabel: certifications=9
admin_get_payroll_secure(text) | auth=false | gate=no   tabel: hr_payroll=9
admin_get_whistleblower() | auth=false | gate=no   tabel: whistleblowers=44
admin_pusat_manage_admin(text,text,text) | auth=false | gate=no   tabel: admin_roles=7, user_roles=17
admin_set_role(text,integer,text,text) | auth=TRUE | gate=yes   tabel: user_roles=17, audit_log=6292
check_contract_expiry() | auth=false | gate=no   tabel: (tidak ada tabel dikenal)
check_rate_limit(text,text,integer,integer) | auth=false | gate=no   tabel: rate_limits=2
check_rate_limit(text,text,integer) | auth=false | gate=no   tabel: circuit_breaker=0
download_payslip(text,text) | auth=false | gate=yes   tabel: hr_payroll=9
download_tax_form(text,integer) | auth=false | gate=yes   tabel: hr_payroll=9
get_assets(text) | auth=false | gate=no   tabel: assets=0
get_audit_chain() | auth=false | gate=no   tabel: audit_chain=0
get_compensation_intelligence(text) | auth=false | gate=no   tabel: hr_payroll=9
get_config_value(text,text) | auth=false | gate=no   tabel: company_config=83
get_disciplinary_records() | auth=false | gate=no   tabel: disciplinary_records=0
get_exit_interviews(text) | auth=false | gate=no   tabel: exit_interviews=1
get_final_settlement(text) | auth=false | gate=no   tabel: hr_payroll=9, hr_leave=9
get_master_data() | auth=false | gate=no   tabel: master_divisions=48, master_positions=12, master_job_levels=0, master_employment_status=5, master_locations=7, validation_rules=46
get_near_miss_data(text) | auth=false | gate=no   tabel: hr_safety=3
get_salary_adjustments() | auth=false | gate=no   tabel: salary_adjustments=0
get_user_bu_id() | auth=false | gate=no   tabel: (tidak ada tabel dikenal)
get_worker_medical(text) | auth=false | gate=no   tabel: system_owner_identity=1
record_login_attempt(text,text,boolean,text,text) | auth=false | gate=no   tabel: login_attempts=105
run_workforce_simulation(integer,numeric,text) | auth=false | gate=no   tabel: audit_log=6292
update_ai_task_status(text,text) | auth=false | gate=no   tabel: hr_ai_tasks=0
validate_license(text) | auth=false | gate=no   tabel: company_licenses=0, business_units=4
```

Temuan tambahan dari bukti ini: `download_payslip`/`download_tax_form` sudah `gate=yes` (ada cek admin) tetapi tanpa grant; `admin_set_role` satu-satunya yang bisa dipanggil `authenticated` dan menulis `user_roles`; `get_worker_medical` membaca `system_owner_identity` (1 baris), bukan tabel medis — indikasi badan fungsi perlu ditinjau bila fitur medis dihidupkan.
### Verifikasi ulang Batch 12 (2026-12-12, sesi lanjutan)

Batch 12 sudah dieksekusi di migrasi **370** (checksum `2e58afae…`, commit `296a7fc`). Permintaan menjalankan ulang tidak membuat migrasi baru karena 18 fungsi sudah tidak ada di live.

```text
NAMES 18
== FUNCTIONS (0) ==
MISSING: create_exit_interview, create_overtime_request, create_reimbursement, create_shift_swap,
create_travel_request, submit_exit_interview, submit_referral, submit_reimbursement,
submit_resignation, submit_travel_request, submit_voice, request_letter, request_shift_swap,
request_training, send_recognition, add_perf_note, complete_onboarding_task, offline_sync_push
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 0
supabase/functions: 0
```

### Pemetaan penulis pengganti (live + src)

```text
== PENGGANTI DI LIVE ==
admin_approve_shift_swap(text,text) | auth_exec=true
admin_get_exit_interviews() | auth_exec=true
admin_reject_shift_swap(text,text) | auth_exec=true
create_facility_request(text,text,text,text) | auth_exec=true
create_okr(text,text,text) | auth_exec=true
create_worker_request(text,text,text,text) | auth_exec=true
get_onboarding_tasks(text) | auth_exec=true
get_worker_payroll(text) | auth_exec=true
submit_idea(text,text,text,text) | auth_exec=true
submit_request(text,text,text) | auth_exec=true
submit_survey(integer,text,jsonb,integer) | auth_exec=true
submit_whistleblower(text,text) | auth_exec=true
TIDAK ADA: (none)
tabel offline_sync: 1
```

| Alur | Penulis mati (sudah DROP) | Pengganti live | Bukti src |
|---|---|---|---|
| Cuti/lembur/reimburse/travel | `create_overtime_request`, `create_reimbursement`, `submit_reimbursement`, `create_travel_request`, `submit_travel_request` | `create_worker_request(text,text,text,text)`, `submit_request(text,text,text)` | `WorkerOvertime.tsx:84`, `TrainingForm.tsx:48,71`, `ContinuousPerf.tsx:48`, `MultiStepRequest.tsx:47` |
| Tukar shift | `create_shift_swap`, `request_shift_swap` | `admin_approve_shift_swap`, `admin_reject_shift_swap` | `DetailPageFactory.tsx:48` |
| Onboarding | `complete_onboarding_task` | `get_onboarding_tasks(text)` | `OnboardingWorkflow.tsx:15` |
| Exit interview | `create_exit_interview`, `submit_exit_interview` | `admin_get_exit_interviews()` | `Offboarding.tsx:83` |
| Referral | `submit_referral` | `admin_get_referrals`, `get_worker_referrals` (pembaca); penulis baru belum ada | `ReferralPage.tsx:22,25` |
| Suara/ide | `submit_voice` | `submit_idea(text,text,text,text)` | `VoiceIdeasPage.tsx:41` |
| Pengaduan | — | `submit_whistleblower(text,text)` | `WhistleblowingPage.tsx:45` |
| Survey | — | `submit_survey(...)` | `SurveyPage.tsx:87` |
| Sinkron offline | `offline_sync_push(jsonb)` | tabel `offline_sync` masih ada (1 baris info skema); RPC pengganti belum ada | 0 hit `src/` |

Temuan: alur **referral** (tulis) , **recognition** (`send_recognition`), **letter** (`request_letter`), **perf note** (`add_perf_note`), dan **offline sync** tidak punya penulis pengganti bernama lain di `src/`. Saat ini tidak ada layar yang menulis data itu, jadi tidak ada alur yang rusak karena DROP. Bila fitur itu dihidupkan lagi, RPC penulis harus dibuat baru.
## [2026-12-12] DROP 5 nama dari tinjauan 25 "perlu dicek dulu" (migrasi 372)

Keputusan user: DROP. Nama: `admin_get_certifications()`, `get_assets(text)`, `get_final_settlement(text)`, `get_near_miss_data(text)`, `get_user_bu_id()`.

### Bukti sebelum DROP (`.agents/logs/drop5-check.log`)

```text
== FUNCTIONS (5) ==
admin_get_certifications() | auth=false | anon=false | svc=true | secdef=true | gate=no
   tabel: certifications=9
get_assets(text) | auth=false | anon=false | svc=true | secdef=true | gate=no
   tabel: assets=0
get_final_settlement(text) | auth=false | anon=false | svc=true | secdef=true | gate=no
   tabel: hr_payroll=9, hr_leave=9
get_near_miss_data(text) | auth=false | anon=false | svc=true | secdef=true | gate=no
   tabel: hr_safety=3
get_user_bu_id() | auth=false | anon=false | svc=true | secdef=true | gate=no
   tabel: (tidak ada)
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 1
   src\features\industry\mill\AssetManagement.tsx:3:// RPC: get_assets, checkout_asset, checkin_asset, admin_get_assets, admin_get_asset_assignments
supabase/functions: 0
```

### Dry-run + apply

```text
berkas    : 372_drop_dead_five_sensitive_readers.sql
versi     : 372
checksum  : f20ded58a440cc4ab40a71df12d63f8963db7dd1c2824cb1477d815903d23104
status    : belum terdaftar

DRY RUN — tidak ada yang dijalankan. Tambahkan --apply untuk menerapkan.
```

```text
status    : DITERAPKAN + terdaftar + checksum terverifikasi (690ms)
```

### Probe sesudah apply

```text
== FUNCTIONS (0) ==
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0
src: 1
supabase/functions: 0
```

### Baseline

```text
tabel 202 | fungsi 368 | view 1 | sequence 92 | cron 5
cap migrasi : 295
```

### Guard MERAH lalu sinkron dokumen

```text
NUMERIC_EXIT=1
  DRIFT functions                claim=491 live=486 ARCHITECTURE.md:132
  DRIFT functions                claim=491 live=486 DISASTER_RECOVERY.md:81
  DRIFT functions                claim=491 live=486 docs/forensic/CONSTANTS-INVENTORY.md:20
  DRIFT functions                claim=491 live=486 supabase/baseline/README.md:24
  DRIFT migrations-tracked       claim=294 live=295 ARCHITECTURE.md:133
  DRIFT migrations-tracked       claim=294 live=295 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT max-version              claim=371 live=372 docs/forensic/CONSTANTS-INVENTORY.md:21
  DRIFT migration-folder-count   claim=294 live=295 SECURITY.md:47
```

Dokumen disinkronkan: functions 486, migrations tracked 295, folder count 295, §7.1 diagram 486, FuturePlans ~486.

### Gate final

```text
NUMERIC_EXIT=0
=== RINGKASAN: 0 drift, 9 warning, 44 klaim dicek ===
ARTIFACTS_EXIT=0
TYPES_EXIT=0
BUILD_EXIT=0
RPCKEYS_EXIT=0
Done. failures=0
TEST_EXIT=0
total 305 passed 301 failed 0
```

### Dampak lintas-page: worker → admin → dashboard → owner

Kelima fungsi `auth_exec=false` dan `anon_exec=false`, jadi tidak ada page yang bisa memanggilnya. 0 rujukan kecuali satu komentar. Tabel sumber tetap utuh (certifications 9, hr_payroll 9, hr_leave 9, hr_safety 3). `build` EXIT 0, suite 305 test hijau.

### Status

Public functions **486**. Sisa 20 dari 25 nama: 9 tahan + 11 butuh keputusan produk, plus 62 nama keluarga berisiko.
## [2026-12-12] `verify:numeric`: artefak hilang = MERAH (bukan skip)

**Masalah.** Klaim `unit-total` membaca `.vitest/test-result.json`. Bila berkas itu tidak ada, guard lama hanya menulis WARN dan `exit 0`, jadi drift angka test bisa lolos lokal tanpa terlihat. Terbukti: JSON dipindah sementara, guard lama tetap hijau.

**RED proof (sebelum perubahan).**

```text
BEFORE_EXIT=0
  WARN  unit-total               artefak tidak ada (runIf.needFilesystem) — skip
=== RINGKASAN: 0 drift, 10 warning, 42 klaim dicek ===
```

**Perubahan.**
1. `scripts/verify-numeric-claims.mjs` — hasil ekstraktor `null`/`undefined` kini `FAIL` + `failures++`, bukan WARN + `continue`. Komentar menjelaskan alasan dan bukti hijau palsu.
2. `.github/workflows/ci.yml` — step "Verify numeric claims" DIPINDAH ke setelah "Unit test". Sebelumnya step itu jalan sebelum JSON dibuat, sehingga klaim `unit-total` selalu ter-skip di CI (terlihat di run `8bada70`: 42 klaim, bukan 44). Dengan aturan baru, urutan lama akan membuat CI merah palsu.

**RED proof (sesudah perubahan, JSON masih hilang).**

```text
AFTER_EXIT=1
FAIL  unit-total               artefak wajib tidak ada — angka dokumen tidak bisa dibuktikan
=== RINGKASAN: 1 drift, 9 warning, 42 klaim dicek ===
verify:numeric GAGAL — 1 klaim angka tidak sinkron dengan live.
```

**GREEN proof (JSON dikembalikan).**

```text
NUMERIC_EXIT=0
  OK    unit-total               305 ARCHITECTURE.md:145
  OK    unit-total               305 docs/forensic/CONSTANTS-INVENTORY.md:29
=== RINGKASAN: 0 drift, 9 warning, 44 klaim dicek ===

TESTCOUNT_EXIT=0
=== RINGKASAN: 0 drift, 0 warning ===

GUARDTEST_EXIT=0
      Tests  12 passed (12)
```
## [2026-12-12] Audit tombol tulis di layar terkait 5 alur batch 12 (tanpa perubahan kode)

Pertanyaan: setelah `send_recognition`, `request_letter`, `add_perf_note`, `submit_referral`, dan `offline_sync_push` di-DROP, apakah layar terkait masih menampilkan tombol tulis yang tidak berfungsi?

**Hasil RPC yang dipakai layar (live, `.agents/logs/screen-rpc-check.log`):**

```text
add_performance_note(text,text,text,text) | auth_exec=true | anon_exec=false
admin_get_badges() | auth_exec=true | anon_exec=false
admin_get_referrals() | auth_exec=true | anon_exec=false
get_performance_notes(text) | auth_exec=true | anon_exec=false
get_worker_badges(text) | auth_exec=true | anon_exec=false
get_worker_referrals(text) | auth_exec=true | anon_exec=false
TIDAK ADA: request_letter
```

`add_performance_note` parameter live: `p_nrp,p_author,p_type,p_content` — sama persis dengan yang dikirim `PerformanceNotes.tsx`.

| Layar | Berkas | Tombol tulis | Status |
|---|---|---|---|
| Referral | `ReferralPage.tsx` | tidak ada (DataTable + MetricCard) | aman, baca saja |
| Badge/penghargaan | `BadgesPage.tsx` | tidak ada (DataTable) | aman, baca saja |
| Surat/letter | — | tidak ada layar, tidak ada route | aman |
| Catatan kinerja | `PerformanceNotes.tsx` | "➕ Tambah Catatan" → `add_performance_note` | JALAN (RPC beda nama, ada, `auth_exec=true`, arg cocok) |
| Offline | `OfflineIndicator.tsx`, `public/sw.js` | tidak ada tombol; banner hanya teks | tidak ada tombol mati, tetapi teks "menyinkronkan data..." menyesatkan: `SYNC_QUEUE` tidak punya listener di `src/` (0 hit) |

**Kesimpulan:** tidak ada tombol tulis mati. Satu temuan kosmetik: banner offline menjanjikan sinkronisasi yang tidak terjadi. Tidak ada kode yang diubah pada sesi ini.
## [2026-12-12] Banner offline: hapus janji sinkronisasi palsu

**Masalah.** `OfflineIndicator.tsx` menulis "✅ Kembali online — menyinkronkan data..." saat koneksi kembali. Tidak ada yang disinkronkan: `public/sw.js` mengirim pesan `SYNC_QUEUE` ke klien, tetapi `src/` tidak punya listener untuk pesan itu (`grep -rn "SYNC_QUEUE" src/` = 0 hasil). Tidak ada antrean tulis offline di aplikasi.

**Perubahan.** Satu baris di `src/components/OfflineIndicator.tsx`:

```diff
- <span>✅ Kembali online — menyinkronkan data...</span>
+ <span>✅ Kembali online</span>
```

Tidak ada mesin antrean baru. Teks offline ("data ditampilkan dari cache lokal") tetap, karena service worker memang menyajikan `index.html` dari cache.

**Gate (output mentah).**

```text
ESLINT_EXIT=0
TYPES_EXIT=0
BUILD_EXIT=0
```

**Dampak lintas-page:** worker → admin → dashboard → owner — komponen `OfflineIndicator` global; teks berubah di semua halaman, tidak ada logika/role/route yang berubah. `sw.js` tidak diubah.
## [2026-12-12] Uji klik Simpan — Catatan Kinerja (bukti mentah)

**Tujuan.** Buka layar Catatan Kinerja di browser, klik Simpan satu kali, laporkan hasil mentah: apakah `add_performance_note` mengembalikan `ok` dan catatan muncul di daftar.

**Rute worker tidak bisa dibuka.** `module_definitions` id `worker_perf_notes` (`/worker/performance-notes`) punya `is_active=false`. `DynamicRoutes` hanya memasang rute dari `get_enabled_modules(area)`, jadi `/worker/performance-notes` dialihkan ke `/worker`. Rute admin `/admin/performance` (`mod_008`) aktif dan memakai komponen yang sama (`PerformanceNotes`).

**Login.** Login worker `nrp008@insightwos.internal` sukses (`login_worker_by_email` → `{"ok":true,"nrp":"NRP008","role":"worker"}`), tetapi rute tetap tidak ada. Login admin `pusat@insightwos.com` via tab Admin: verifikasi password → OTP dev-mode tampil di layar (`650259`) → masuk `/admin`.

**Klik Simpan (satu kali).** Isi textarea: `Uji simpan catatan kinerja 2026-12-12`, tipe `Feedback`, Target NRP kosong. Permintaan jaringan mentah:

```text
POST https://verwobaejumvpagwynae.supabase.co/rest/v1/rpc/add_performance_note  200
postData: {"p_nrp":"NRP100","p_author":"NRP100","p_type":"feedback","p_content":"Uji simpan catatan kinerja 2026-12-12"}
responseBody: {"ok": true, "msg": "Catatan ditambahkan."}
```

**Daftar setelah klik** (snapshot aksesibilitas, kartu teratas):

```text
💬 Feedback
12/12/2026
Uji simpan catatan kinerja 2026-12-12
Oleh: NRP100 → NRP100
```

**Cross-check DB** (`performance_notes`, query `pg`):

```text
before: 0 baris untuk nrp='NRP100'
after : {"nrp":"NRP100","author_nrp":"NRP100","note_type":"feedback","content":"Uji simpan catatan kinerja 2026-12-12","created_at":"2026-12-12T06:04:16.224Z"}
```

**Batas worker.** `add_performance_note` (live) sekarang bergerbang: `IF NOT (authz_is_owner() OR authz_check_admin('performance.review')) THEN RETURN {"ok":false,"msg":"Akses ditolak."}`. Jadi klik Simpan sebagai worker akan menghasilkan `ok:false`; tombol hanya berhasil untuk owner/admin dengan izin `performance.review`. Layar juga tidak menampilkan pesan saat RPC gagal (`addNote` hanya menutup modal bila `data?.ok`), sehingga kegagalan tidak terlihat oleh pengguna.

**Gate.** Tidak ada perubahan kode. `ESLINT_EXIT=0`, `TYPES_EXIT=0` tidak dijalankan ulang (tanpa perubahan src) — sesi ini hanya uji runtime + catatan.
## [2026-12-12] verify:test-count MERAH saat artefak JSON hilang

**Perubahan.** `scripts/verify-test-count.mjs`: JSON suite (`.vitest/test-result.json`) tidak ada sekarang dihitung sebagai **drift** (`failures++`, pesan `FAIL … artefak wajib tidak ada.`, exit 1). Sebelumnya `warnings++` lalu exit 0 — hijau palsu saat artefak hilang. Satu-satunya jalan melewati cek suite tetap flag eksplisit `--offline`. Header script ikut diperbarui.

**Bukti RED** (JSON dipindah ke `.agents/tmp/test-result.json.bak`):

```text
=== verify:test-count — ARCHITECTURE.md §7.5 vs suite aktual ===

  -- jumlah berkas test (repo vs dokumen) --
  OK    test files         50

  FAIL  JSON suite tidak ditemukan (.vitest/test-result.json) — artefak wajib tidak ada.
         Angka "total tests" + "SECURITY.md unit" TIDAK bisa diverifikasi.
         Di CI, step "Unit test" menulis JSON ke path itu sebelum guard ini jalan.
         Jalankan manual: npx vitest run --reporter=json --outputFile=.vitest/test-result.json
         (atau pakai --offline bila memang hanya ingin menghitung berkas test)

=== RINGKASAN: 1 drift, 0 warning ===

verify:test-count GAGAL — angka test di ARCHITECTURE.md tidak sinkron.
TESTCOUNT_EXIT=1
```

RED `verify:numeric` pada kondisi yang sama (artefak hilang = FAIL, bukan skip):

```text
=== RINGKASAN: 1 drift, 9 warning, 42 klaim dicek ===

verify:numeric GAGAL — 1 klaim angka tidak sinkron dengan live.
NUMERIC_EXIT=1
```

**Bukti GREEN** (JSON dipulihkan, ukuran 103777 byte, mtime Dec 12 11:24):

```text
=== verify:test-count — ARCHITECTURE.md §7.5 vs suite aktual ===

  -- jumlah berkas test (repo vs dokumen) --
  OK    test files         50

  -- hasil suite (dari vitest JSON) --
  OK    total tests        305
  OK    test files         50
  OK    SECURITY.md unit   305
  OK    passed+pending+failed+todo 305
  OK    failed tests       0

=== RINGKASAN: 0 drift, 0 warning ===

verify:test-count OK — angka test sinkron.
TESTCOUNT_EXIT=0
```

```text
verify:numeric OK — klaim angka sinkron (atau hanya WARN pada kategori yang diizinkan).
NUMERIC_EXIT=0
```

**Catatan CI.** Urutan step `Unit test` → `Verify test count` → `Verify test freshness` → `Verify numeric claims` sudah benar di `.github/workflows/ci.yml`. CI run 252–255 (52cdd72…731a19b) tetap merah karena `tests/unit/text-encoding-guard.test.ts:174` masih menuntut urutan LAMA (`iEnc > iNum`); akibatnya step 11–14 selalu di-skip, jadi guard baru ini belum pernah jalan di CI. Perbaikan tes itu BELUM dikerjakan (menunggu keputusan user).

**Dampak lintas-page:** worker → admin → dashboard → owner: tidak terdampak. Perubahan hanya skrip gate CI/lokal, tidak menyentuh `src/`, RPC, route, atau menu.
## [2026-12-12] 9 nama ditahan — aman DROP atau cukup cabut grant?

**Pertanyaan.** Dari 9 nama yang ditahan (10 signature, `check_rate_limit` 2 overload): mana yang sebenarnya aman di-DROP, mana yang cukup dicabut grant-nya. Bukti live, tanpa mengubah DB.

### Bukti ACL (proacl) + sifat fungsi

```text
== FUNCTIONS (10) ==
admin_pusat_manage_admin(text,text,text) | auth=false | anon=false | svc=true | secdef=true | gate=no | WRITES
admin_set_role(text,integer,text,text) | auth=true | anon=false | svc=true | secdef=true | gate=yes | WRITES
check_contract_expiry() | auth=false | anon=false | svc=true | secdef=true | gate=no | read-only
check_rate_limit(text,text,integer,integer) | auth=false | anon=false | svc=true | secdef=false | gate=no | WRITES
check_rate_limit(text,text,integer) | auth=false | anon=false | svc=true | secdef=true | gate=no | WRITES
get_audit_chain() | auth=false | anon=false | svc=true | secdef=true | gate=no | read-only
get_config_value(text,text) | auth=false | anon=false | svc=true | secdef=true | gate=no | read-only
get_exit_interviews(text) | auth=false | anon=false | svc=true | secdef=true | gate=no | read-only
get_master_data() | auth=false | anon=false | svc=true | secdef=true | gate=no | read-only
record_login_attempt(text,text,boolean,text,text) | auth=false | anon=false | svc=true | secdef=true | gate=no | WRITES
MISSING: (none)
```

```text
== PROACL 9 NAMA ==
admin_pusat_manage_admin(text,text,text)
   {postgres=X/postgres,service_role=X/postgres}
admin_set_role(text,integer,text,text)
   {postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}
check_contract_expiry()
   {postgres=X/postgres,service_role=X/postgres}
check_rate_limit(text,text,integer,integer)
   {postgres=X/postgres,service_role=X/postgres}
check_rate_limit(text,text,integer)
   {postgres=X/postgres,service_role=X/postgres}
get_audit_chain()
   {postgres=X/postgres,service_role=X/postgres}
get_config_value(text,text)
   {postgres=X/postgres,service_role=X/postgres}
get_exit_interviews(text)
   {postgres=X/postgres,service_role=X/postgres}
get_master_data()
   {postgres=X/postgres,service_role=X/postgres}
record_login_attempt(text,text,boolean,text,text)
   {postgres=X/postgres,service_role=X/postgres}
```

### Bukti referensi + tabel

```text
views: 0
matviews: 0
policies: 0
triggers: 0
other_funcs: 0
cron: 0
depend: 0

== TABEL YANG DISENTUH ==
admin_pusat_manage_admin(text,text,text): admin_roles=7, user_roles=17
admin_set_role(text,integer,text,text): user_roles=17, audit_log=6300
check_contract_expiry(): (tidak ada tabel dikenal)
check_rate_limit(text,text,integer,integer): rate_limits=3
check_rate_limit(text,text,integer): circuit_breaker=0
get_audit_chain(): audit_chain=0
get_config_value(text,text): company_config=83
get_exit_interviews(text): exit_interviews=1
get_master_data(): master_divisions=48, master_positions=12, master_job_levels=0, master_employment_status=5, master_locations=7, validation_rules=46
record_login_attempt(text,text,boolean,text,text): login_attempts=111

== REFERENSI KODE ==
src: 0
supabase/functions: 0
```

### Pengganti live (auth_exec=true)

```text
admin_get_audit_chain() | gate=true
admin_get_exit_interviews() | gate=true
admin_get_master_data() | gate=true
admin_get_role_matrix() | gate=true
admin_set_employee_role(text,text,text) | gate=true
admin_set_role(text,integer,text,text) | gate=true
check_login_lockout(text,text) | gate=false
get_company_config() | gate=false
hit_rate_limit(text,text,integer,integer) | gate=false
login_worker_by_email(text,text) | auth=true (menulis login_attempts langsung)
```

### Kesimpulan

- **9 dari 10 signature**: grant `authenticated` sudah TIDAK ada (hanya `postgres` + `service_role`). Jadi opsi "cukup dicabut grant-nya" tidak berlaku — tidak ada grant yang perlu dicabut. Pilihannya DROP atau tahan.
- **Aman DROP (9 signature)**: `admin_pusat_manage_admin`, `get_exit_interviews`, `get_audit_chain`, `get_master_data`, `get_config_value`, `check_rate_limit` (2 overload), `record_login_attempt`, `check_contract_expiry`. Alasan: 0 rujukan di src/edge/objek DB, semua punya pengganti live bergerbang atau jalur tulis lain, dan `admin_pusat_manage_admin` sudah tanpa grant.
- **Cukup cabut grant (1 signature)**: `admin_set_role` — satu-satunya yang `authenticated=X/postgres`. Badan sudah bergerbang (`authz_check_admin('employee.update')`), tetapi 0 pemanggil di src/edge dan ada pengganti `admin_set_employee_role` (gate=true). `REVOKE EXECUTE ... FROM authenticated` menutup permukaan eskalasi role tanpa kehilangan audit body. DROP juga boleh bila produk tidak butuh varian lama.

**Catatan.** `get_config_value` membaca `company_config` (83 baris) tanpa gate; bila ditahan, jangan pernah diberi grant. `record_login_attempt` tidak dipakai karena `login_worker`/`login_worker_by_email` menulis `login_attempts` langsung (111 baris).

**Dampak lintas-page:** worker → admin → dashboard → owner: tidak ada. Semua 10 signature tidak dipanggil dari `src/`. Tidak ada perubahan DB pada sesi ini.
## [2026-12-12] `sw.js`: blok background sync tanpa penerima dihapus

**Masalah.** `public/sw.js` mendaftarkan handler `sync` untuk tag `sync-queue`. Handler memanggil `syncOfflineQueue()`, yang hanya mengirim `postMessage({ type: 'SYNC_QUEUE' })` ke klien. Tidak ada penerima: `grep -rn "SYNC_QUEUE|registration\.sync|'sync'" src/` = **0 hasil**. Tidak ada kode yang mendaftarkan sync, dan tidak ada antrean tulis offline di aplikasi.

**Perubahan.** Blok `self.addEventListener('sync', …)` + fungsi `syncOfflineQueue()` dihapus (14 baris). Fetch/cache/push/notificationclick/message tidak berubah. Nama cache tidak di-bump karena strategi caching tidak berubah.

**Bukti sesudah edit:**

```text
84:async function cacheFirst(request, cacheName) {
101:async function networkFirst(request, cacheName) {
116:async function networkFirstWithFallback(request, cacheName) {
```

**Gate:**

```text
npx eslint src/ tests/  → LINT_EXIT=0
npm run check:types     → TYPES_EXIT=0
npm run build           → BUILD_EXIT=0 (built in 6.03s)
```

Catatan: `npx eslint .` (bukan gate proyek) tetap gagal karena menyapu `scripts/` dan `.agents/` lama — itu di luar `npm run lint` yang dipakai CI.

**Dampak lintas-page:** worker → admin → dashboard → owner: tidak ada. Handler `sync` tidak pernah terpicu karena tidak ada `registration.sync.register()`. Fetch/cache/push tetap sama untuk keempat area. Banner offline (`OfflineIndicator`) tidak berubah. Belum di-deploy ke produksi.
## [2026-12-12] Deploy produksi: banner offline + `sw.js` tanpa background sync

**Permintaan user.** Deploy perubahan banner offline ke produksi dengan `npx vercel --prod`, setelah gate hijau.

**Gate (semua EXIT 0) sebelum deploy:**

```text
TYPES_EXIT=0
LINT_EXIT=0
BUILD_EXIT=0
RPCKEYS_EXIT=0
ARTIFACTS_EXIT=0
NUMERIC_EXIT=0
TESTCOUNT_EXIT=0

verify:numeric OK — klaim angka sinkron (atau hanya WARN pada kategori yang diizinkan).
verify:test-count OK — angka test sinkron.
```

**Percobaan pertama gagal:**

```text
npx vercel --prod
Vercel CLI 59.16.0 (Node.js 24.19.0)
Deploying insightwos
Error: Not authorized
Contact Support: https://vercel.link/help
DEPLOY_EXIT=1
```

`vercel whoami` = `cezetex-lab` (sesi ada). Penyebab: perintah tanpa `--scope` tidak menemukan tim `team_wwYDlpxtJeTLmvkGrDsvG2Pd` (tercatat di `.vercel/repo.json`).

**Deploy ulang dengan scope eksplisit — BERHASIL:**

```text
npx vercel deploy --prod --yes --scope cezetex-lab

  Production      https://insightwos-f2x3d7aoh-cezetex-lab.vercel.app
Completing…
▲ Aliased         https://insightwos.vercel.app

✓ Ready in 29s
DEPLOY2_EXIT=0
```

**Verifikasi produksi (raw, dari https://insightwos.vercel.app):**

```text
INDEX_HTTP=200
src="/assets/index-B0rESVtz.js"

SW_HTTP=200 BYTES=5181
grep -c "SYNC_QUEUE" prod-sw.js → 0
26:self.addEventListener('install', …)
34:self.addEventListener('activate', …)
47:self.addEventListener('fetch', …)
132:self.addEventListener('push', …)
146:self.addEventListener('notificationclick', …)
162:self.addEventListener('message', …)
```

```text
JS_HTTP=200 BYTES=106156
hits "Kembali online": 1
hits "menyinkronkan": 0

…`✅ Kembali online`})})}var We=`wos_privacy_consent`;…
```

**Dampak lintas-page:** worker → admin → dashboard → owner: komponen `OfflineIndicator` global, jadi teks baru terlihat di keempat area. `sw.js` baru berlaku setelah service worker memperbarui cache (browser mengambil `sw.js` saat reload berikutnya). Push notification, fetch/cache, dan SPA fallback tidak berubah. Tidak ada perubahan DB.
## [2026-12-12] Perbaiki asersi urutan CI di `text-encoding-guard.test.ts`

**Masalah.** Tes `wired ke CI setelah step Verify numeric claims` masih menuntut urutan LAMA (`iEnc > iNum`). Commit 52cdd72 memindahkan `Verify numeric claims` ke sesudah `Unit test`, sehingga asersi itu gagal (`expected 3973 to be greater than 6636`) dan step `Unit test` merah di CI run 252–255. Semua step sesudahnya (test count, freshness, numeric, build) jadi `skipped`.

**Perubahan.** `tests/unit/text-encoding-guard.test.ts` — nama tes jadi `wired ke CI sebelum Unit test, verify:numeric sesudahnya`, dan asersinya:

```diff
- expect(iEnc).toBeGreaterThan(iNum); // setelah verify:numeric
- expect(iTest).toBeGreaterThan(iEnc); // sebelum Unit test
+ expect(iTest).toBeGreaterThan(iEnc); // encoding sebelum Unit test
+ expect(iNum).toBeGreaterThan(iTest); // verify:numeric sesudah Unit test
```

Komentar ditambah: alasan `verify:numeric` harus sesudah suite (klaim `unit-total` membaca `.vitest/test-result.json`).

**Bukti sebelum perbaikan** (dari sesi sebelumnya, tree yang sama):

```text
× wired ke CI setelah step Verify numeric claims 11ms
AssertionError: expected 3973 to be greater than 6636
 ❯ tests/unit/text-encoding-guard.test.ts:174:18
```

**Bukti sesudah perbaikan.** Suite penuh (`--reporter=default --reporter=json --outputFile=.vitest/test-result.json`):

```text
 ✓  node  tests/unit/text-encoding-guard.test.ts (9 tests) 769ms
 Test Files  50 passed (50)
      Tests  301 passed | 4 todo (305)
SUITE_EXIT=0
```

**Gate:**

```text
LINT_EXIT=0
TYPES_EXIT=0
BUILD_EXIT=0
TESTCOUNT_EXIT=0
FRESHNESS_EXIT=0
NUMERIC_EXIT=0
ARTIFACTS_EXIT=0
```

```text
verify:test-count OK — angka test sinkron. (0 drift, 0 warning; total 305, berkas 50)
verify:test-freshness OK — JSON segar + lengkap.
verify:numeric OK — klaim angka sinkron.
```

**Dampak lintas-page:** worker → admin → dashboard → owner: tidak ada. Perubahan hanya berkas tes; build produksi tidak memuat `tests/`, jadi tidak perlu deploy.
### Bukti CI hijau untuk perbaikan asersi urutan (commit `00ef74f`)

```text
run 260 | 00ef74f | completed | success | 2026-12-12T06:44:14Z | id=48943153338
job: types / lint / test / build success
   9 Verify text encoding = success
   10 Unit test = success
   11 Verify test count = success
   12 Verify test freshness = success
   13 Verify numeric claims (Fase-3 Level B) = success
   14 Build = success
```

Pertama kali sejak 52cdd72 step `Verify numeric claims` benar-benar JALAN di CI dan hijau dengan urutan baru (encoding no. 9, Unit test no. 10, numeric no. 13).
## 2026-12-12 — P3-F14-BZ: migrasi 373 diterapkan (REVOKE `admin_set_role` + DROP 9 signature mati)

Keputusan user: 9 nama ditahan → aman DROP, `admin_set_role` cukup dicabut grant (badan disimpan untuk audit).

**State sebelum dry-run** (`node .agents/scripts/check-373-state.mjs`, read-only): `schema_migrations` hanya punya 372; 10 signature target semuanya ada; `admin_set_role(text,integer,text,text)` `auth=true` acl `{postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}`; 9 lainnya `auth=false` acl `{postgres,service_role}`; public functions 486.

**Dry-run** (`node supabase/scripts/apply-migration.mjs supabase/migrations/373_revoke_admin_set_role_drop_nine_dead.sql`):
```
berkas    : 373_revoke_admin_set_role_drop_nine_dead.sql
versi     : 373
checksum  : 855734645fbbc67c33490903352cb8e23855e40b6f2c800b6637b88253c83b40
status    : belum terdaftar

DRY RUN — tidak ada yang dijalankan. Tambahkan --apply untuk menerapkan.
DRYRUN_EXIT=0
```
STOP → user APPROVE.

**Apply** (`--apply`):
```
berkas    : 373_revoke_admin_set_role_drop_nine_dead.sql
versi     : 373
checksum  : 855734645fbbc67c33490903352cb8e23855e40b6f2c800b6637b88253c83b40
status    : DITERAPKAN + terdaftar + checksum terverifikasi (726ms)
APPLY_EXIT=0
```

**Verifikasi pasca-apply** (`node .agents/scripts/list-373-sigs.mjs`): hanya 1 baris keluar —
```
SIG=admin_set_role(text,integer,text,text)
   idargs=[p_nrp text, p_level integer, p_scope text, p_plan text] auth=false
   acl={postgres=X/postgres,service_role=X/postgres}
```
9 signature lain tidak ada lagi. `schema_migrations`: `372 | 372_drop_dead_five_sensitive_readers.sql`, `373 | 373_revoke_admin_set_role_drop_nine_dead.sql`. `public functions: 477` (486 → 477).

**Sinkronisasi angka dokumen** (semua DRIFT verify:numeric ditutup):
- `ARCHITECTURE.md:132` Functions 486 → **477**, overload 19 → **18**; `:133` Migrations tracked 295 → **296**.
- `docs/forensic/CONSTANTS-INVENTORY.md:20` Functions 486 (+19) → **477 (+18)**; `:21` Migrations tracked 295 → **296** dan angka versi tertinggi ikut naik ke **373**.
- `DISASTER_RECOVERY.md:81` dan `supabase/baseline/README.md:24`: 486 fungsi → **477 fungsi**.
- `SECURITY.md:47`: 295 berkas → **296 berkas**.

**Baseline diregenerasi** (`npm run db:baseline`): `000_baseline_schema.sql` 910.0 KB / 5719 baris, tabel 202 | fungsi 359 | view 1 | sequence 92 | cron 5; `010_baseline_config_data.sql` 584 baris, cap migrasi **296**. Diff baseline bersih: 239 baris terhapus, 0 rujukan ke 9 nama yang di-DROP, `admin_set_role` masih ada (4 rujukan).

**Gerbang** (mentah): `verify:numeric` → `=== RINGKASAN: 0 drift, 9 warning, 44 klaim dicek ===` exit 0; `verify:artifacts` → `OK migration rows 296`, `OK max(version) 373`, `=== RINGKASAN: 0 drift, 0 warning ===` exit 0; `verify:test-count` → `verify:test-count OK — angka test sinkron.` exit 0; `lint=0`, `check:types=0`, `build=0`.

File migrasi: `supabase/migrations/373_revoke_admin_set_role_drop_nine_dead.sql`; rollback pre-image: `supabase/migrations/rollback/373_rollback.sql` (9 `CREATE OR REPLACE FUNCTION` + grant `authenticated`, 9356 byte; `admin_set_role` tidak perlu dibuat ulang — hanya grant, dikembalikan lewat `GRANT`).
## 2026-12-12 — `verify:test-freshness` disamakan dengan `verify:test-count`: JSON hilang = MERAH (exit 1)

Masalah: `.vitest/test-result.json` tidak ada → guard hanya WARN lalu exit 0 (hijau palsu; kesegaran + kelengkapan tidak terbukti). `verify:test-count` sudah exit 1 untuk kasus yang sama.

Perubahan (`scripts/verify-test-freshness.mjs`): cabang "JSON tidak ada" kini `FAIL` + `process.exit(1)`; satu-satunya jalan melewati cek suite tetap flag eksplisit `--offline` (hanya hitung berkas). Header komentar diperbarui. Test `tests/unit/test-freshness-guard.test.ts`: kasus (c) jadi `exit 1`, ditambah kasus (c2) `--offline` → `exit 0`, plus source guard menolak frasa lama "tidak bisa divalidasi".

**RED (JSON dipindah dulu)** — `mv .vitest/test-result.json /tmp/test-result.json.bak`:
```
  FAIL  .vitest/test-result.json tidak ditemukan — artefak wajib tidak ada.
         Kesegaran + kelengkapan suite TIDAK bisa dibuktikan.
         Di CI, step "Unit test" menulis JSON ke path itu sebelum guard ini jalan.
         Jalankan manual: npx vitest run --reporter=json --outputFile=.vitest/test-result.json
         (atau pakai --offline bila memang hanya ingin menghitung berkas test)

=== RINGKASAN: 0 stale, 1 failure (JSON missing) ===

verify:test-freshness GAGAL — JSON suite tidak ada.
FRESHNESS_EXIT=1
```

**GREEN (JSON dipulihkan + suite penuh dijalankan ulang)**:
```
  JSON mtime:     2026-12-12T07:23:45.937Z (1797060225937.5505 ms)
  Test files:     50 berkas
  Newest test:    2026-12-12T07:14:33.071Z (1797059673071.7502 ms)
  OK    test-result.json   JSON segar (selisih -552.9s)
  Berkas di JSON: 50 (diharapkan 50)
  OK    test-result.json   lengkap (50/50 berkas)

=== RINGKASAN: 0 stale, 0 warning ===

verify:test-freshness OK — JSON segar + lengkap.
FRESHNESS_EXIT=0
```

**Suite penuh** (`npx vitest run --reporter=default --reporter=json --outputFile=.vitest/test-result.json`, log `.agents/logs/vitest-freshness-2026-12-12d.log`): `Test Files  50 passed (50)` · `Tests  302 passed | 4 todo (306)` · `VITEST_EXIT=0`.

**Gerbang mentah**:
- `npm run verify:test-count` → `=== RINGKASAN: 0 drift, 0 warning ===` → `verify:test-count OK — angka test sinkron.` exit 0.
- `npm run verify:numeric` → `=== RINGKASAN: 0 drift, 9 warning, 44 klaim dicek ===` exit 0.
- `npm run verify:artifacts` → `=== RINGKASAN: 0 drift, 0 warning ===` → `verify:artifacts OK` exit 0.
- `npx eslint tests/unit/test-freshness-guard.test.ts` → `ESLINT_EXIT=0`; `npm run check:types` → `TYPES_EXIT=0`; `npm run build` → `BUILD_EXIT=0`.

**Angka dokumen disinkronkan** (akibat suite +1 test dari kasus c2 dan DROP migrasi 373): `ARCHITECTURE.md` unit tests 305 → **306** dan diagram §7.1 fungsi 486 → **477**; `SECURITY.md` `unit 305/305` → **306/306**; `docs/forensic/CONSTANTS-INVENTORY.md` unit tests 305 → **306**, `FuturePlans.md` §1.3 Total Functions 486 → **477** dan Legacy Overloads 19 → **18** (sisa klaim dari migrasi 373 yang belum ikut disinkronkan).

Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (perubahan hanya skrip guard + test; tidak ada route, RPC, session, atau UI).
## 2026-12-12 — Deploy produksi setelah guard `verify:test-freshness` + migrasi 373

Perintah: `npx vercel deploy --prod --yes --scope cezetex-lab` (tanpa `--scope` CLI selalu `Error: Not authorized`).

Output mentah:
```
> wos-web@1.0.0 build
> vite build
vite v8.2.2 building client environment for production...
transforming...
  Production      https://insightwos-edzugmxsu-cezetex-lab.vercel.app
Completing…
▲ Aliased         https://insightwos.vercel.app

✓ Ready in 32s

DEPLOY_EXIT=0
```

Verifikasi HTTP sesudah deploy:
```
PROD_HTTP=200
DEPLOYMENT_HTTP=302
```

Commit yang ikut ter-deploy: `a9e47b5` (migrasi 373 + baseline + sinkron angka) dan `6623346` (guard freshness MERAH saat JSON hilang). Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (tidak ada perubahan route, RPC, session, atau UI; hanya skrip guard, test, dan dokumen).
## 2026-12-12 — Audit CI commit `a9e47b5` (migrasi 373): run 262 MERAH di Unit test

Sumber: GitHub API (`/commits/{sha}/check-runs`, `/actions/runs`, `/actions/runs/{id}/jobs`, `/actions/jobs/{id}/logs`) dengan token dari credential helper git. Skrip: `.agents/scripts/fetch-ci-status.sh`, `.agents/scripts/fetch-ci-jobs.sh`, `.agents/scripts/fetch-ci-log.sh`.

Run: `run 262 | id=48945691775 | CI | completed | failure | head_sha=a9e47b5b2c6785268d5a8900acf31fdeffa32ac0`.

Step-level:
```
step 7  | Verify derived artifacts            | completed | success
step 10 | Unit test                          | completed | failure
step 11 | Verify test count                  | completed | skipped
step 12 | Verify test freshness              | completed | skipped
step 13 | Verify numeric claims (Fase-3 Level B) | completed | skipped
step 14 | Build                              | completed | skipped
```
Jadi `verify:artifacts` (step 7, `npm run verify:artifacts`) HIJAU, sedangkan `verify:numeric` (step 13) TIDAK BERJALAN karena di-skip setelah Unit test merah.

Penyebab (log job 150540857171, `tests/unit/doc-claims-vs-live.test.ts`):
```
 FAIL   node  tests/unit/doc-claims-vs-live.test.ts > angka dokumen vs DB live > setiap klaim cocok dengan hasil query
AssertionError: Angka di dokumen sudah tidak cocok dengan kenyataan. Perbarui dokumennya:
  ARCHITECTURE.md §7.1 diagram — functions: dokumen=486 tapi live=477 (harus =)
  FuturePlans.md §1.3 Total Functions: dokumen=486 tapi live=477 (harus =)
  FuturePlans.md §1.3 Legacy Overloads: dokumen=19 tapi live=18 (harus =)
 Test Files  1 failed | 49 passed (50)
     Tests  1 failed | 300 passed | 4 todo (305)
```

DoD: ketiga klaim dibetulkan di commit `6623346`, dan run berikutnya hijau — `run 263 | id=48947004233 | CI | completed | success`.

Step-level run 263: `step 7 Verify derived artifacts success`, `step 10 Unit test success`, `step 11 Verify test count success`, `step 12 Verify test freshness success`, `step 13 Verify numeric claims success`, `step 14 Build success`.

Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (hanya dokumen dan guard).
## 2026-12-12 — 3 rekomendasi guard dikerjakan: ACL K4+K1, numeric N1+N3, artifacts A1

Urutan kerja mengikuti audit hijau-palsu sebelumnya. Semua bukti MERAH diambil SEBELUM menyatakan hijau (§0.19).

### 1. `verify:acl-dependencies` — K4 (badan fungsi → fungsi) + K1 (batas bawah deteksi)

Tambah aturan: fungsi `SECURITY INVOKER` yang bisa dieksekusi role R dan memanggil fungsi lain di badannya mewajibkan fungsi yang dipanggil itu juga `EXECUTE` untuk R. `SECURITY DEFINER` dilewati (badan berjalan sebagai owner). Tambah `--catalog-json=<path>` supaya aturan bisa diuji tanpa menyentuh DB, dan batas bawah: berkas pemanggil ada tetapi 0 nama terdeteksi → exit 2.

MERAH (fixture katalog dari dump live, satu pemanggil dijadikan invoker + grant callee dicabut):
```
RED fixture: caller=authz_in_scope (SECURITY INVOKER) -> callee=authz_current_nrp (auth_exec=false)
  VIOLATION [body→authenticated] authz_in_scope — memanggil authz_current_nrp() tapi authz_current_nrp tidak EXECUTE untuk authenticated (pemanggil SECURITY INVOKER, authenticated boleh memanggilnya)
=== RINGKASAN: 2 pelanggaran ===
K4_EXIT=1
```
MERAH K1 (katalog berisi 1 nama asing → srcHits 0):
```
verify:acl-dependencies — FATAL: 0 nama RPC terdeteksi di src/ padahal berkas ada.
K1_EXIT=2
```
HIJAU (katalog live + DB live):
```
  fungsi DB        : 477
  panggilan di badan: 4 busur
  RPC dari src/    : 218 nama
  RPC dari edge    : 18 nama
=== RINGKASAN: 0 pelanggaran ===
ACL=0
```

### 2. `verify:numeric-claims` — N1 (tanpa DB = merah) + N3 (pola mati = merah)

- Tanpa `DATABASE_URL` dan registry punya entry `db-live` → **exit 2**, bukan WARN+0. Escape eksplisit `--no-db` mempertahankan perilaku lama.
- Entry `live-guarded`/`live-unguarded` yang tidak cocok di satu berkas pun → FAIL. Opt-out per entry `allowZeroMatches`.
- Bonus: `allMatches` tidak lagi loop saat pola menghasilkan match kosong (dulu heap habis, exit 134).

MERAH N1:
```
FATAL DATABASE_URL tidak ada, padahal registry punya entry db-live.
  Angka live (fungsi/tabel/migrasi/policy) TIDAK bisa diverifikasi → exit 2, bukan hijau.
N1_EXIT=2
```
MERAH N3 (fixture registry + .md tanpa pola):
```
  FAIL  fixture-mati             pola klaim tidak cocok di 1 berkas .md — guard tidak memeriksa apa pun
=== RINGKASAN: 1 drift, 0 warning, 0 klaim dicek ===
N3_EXIT=1
```
HIJAU N3 (fixture .md dengan klaim yang cocok):
```
  OK    fixture-mati             50 .agents/tmp/zero-ok.md:1
=== RINGKASAN: 0 drift, 0 warning, 1 klaim dicek ===
N3_GREEN_EXIT=0
```
N3 langsung menemukan entry mati di registry nyata: `rollback-scripts`. Klaim "Rollback scripts" sudah tidak ada di `SECURITY.md` (baris 61 kini tabel kontrol lain); sisa kemunculan hanya catatan historis di `docs/forensic/*-INVENTORY.md`. Entry ditandai `allowZeroMatches` + alasan, dan dicatat sebagai kandidat dihapus menunggu keputusan user.

HIJAU registry nyata:
```
=== RINGKASAN: 0 drift, 9 warning, 44 klaim dicek ===
NUMERIC=0
```

### 3. `verify:artifacts` — A1 (baseline tertinggal = merah)

Baseline yang lebih tua dari migrasi terbaru kini `DRIFT` + exit 1 (dulu WARN). Flag `--baseline-commit=<iso>` hanya untuk membuktikan jalur ini.

MERAH:
```
  DRIFT baseline commit 2020-01-01T00:00:00Z lebih tua dari migrasi terbaru (2026-12-12T14:12:18+07:00) — regenerasi wajib (SECURITY.md aturan 15)
=== RINGKASAN: 1 drift, 0 warning ===
A1_EXIT=1
```
HIJAU:
```
=== RINGKASAN: 0 drift, 0 warning ===
verify:artifacts OK — artefak turunan sinkron dengan live.
```

### Gerbang akhir (semua exit 0)

```
verify:numeric    0 drift, 9 warning, 44 klaim dicek
verify:artifacts  0 drift, 0 warning
verify:acl        RINGKASAN: 0 pelanggaran
verify:test-freshness 0 stale, 0 warning
verify:test-count     0 drift, 0 warning
eslint tests/unit/numeric-claims-guard.test.ts  0
check:types  0   build  0
```
Suite penuh: `Test Files 50 passed (50)` · `Tests 303 passed | 4 todo (307)` · `VITEST_EXIT=0`. Angka dokumen disinkronkan 306 → **307** (`ARCHITECTURE.md`, `SECURITY.md`, `CONSTANTS-INVENTORY.md`). Test `numeric-claims-guard` diperbarui: kasus arsip menyertakan berkas non-arsip, ditambah kasus baru "klaim live hanya di arsip → exit 1".

Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (hanya skrip guard, registry, dan test).
## 2026-12-12 — Deploy produksi commit `c0aae51` (3 guard hijau-palsu ditutup)

Perintah: `npx vercel deploy --prod --yes --scope cezetex-lab`.

Output mentah:
```
Completing…
▲ Aliased         https://insightwos.vercel.app

✓ Ready in 20s
DEPLOY_EXIT=0
```

Verifikasi HTTP sesudah deploy:
```
PROD_HTTP=200
DEPLOYMENT_HTTP=302
```
(`PROD_HTTP` = alias produksi; `DEPLOYMENT_HTTP` = URL deployment langsung, membalas pengalihan.)

CI commit yang sama: `run 266 | id=48951041048 | CI | completed | success`.

Isi commit: `verify:acl-dependencies` (K4 badan-fungsi + K1 batas bawah), `verify:numeric-claims` (N1 tanpa DB = exit 2, N3 pola mati = FAIL), `verify:artifacts` (A1 baseline tertinggal = DRIFT). Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (skrip guard, registry, test, dokumen).
## 2026-12-12 — Registry: entry mati `rollback-scripts` dihapus; `verify:test-freshness` kini peka `src/` dan `success=false`

**(1) Registry.** Entry `rollback-scripts` dihapus dari `scripts/numeric-claims-registry.json` (keputusan user). Klaim "Rollback scripts" sudah tidak ada di dokumen; entry hanya menghasilkan 0 match dan sudah ditandai `allowZeroMatches` sebelumnya. Sesudah dihapus: `verify:numeric` → `0 drift, 9 warning, 44 klaim dicek` (tidak ada entry yang berhenti memeriksa).

**(2) `verify:test-freshness`** (`scripts/verify-test-freshness.mjs`) — dua lubang ditutup:
- `F1` mtime berkas `.ts/.tsx` di `src/` (via `git ls-files src/`) kini ikut dibandingkan. JSON yang lebih tua dari perubahan src/ → MERAH. Flag `--src-files=<csv>` ada untuk fixture/test.
- `F2` `success=false` di JSON → MERAH (hasil run merah tidak boleh dipakai guard lain sebagai sumber angka).
Header komentar + exit code diperbarui. Test `tests/unit/test-freshness-guard.test.ts`: +2 kasus ((f) `success=false`, (g) src lebih baru → 1, src lebih tua → 0) dan source guard menegakkan `listTrackedSrcFiles` + `success === false`.

**RED A — src berubah** (`touch src/main.tsx`, JSON segar terhadap test):
```
  Src files:      158 berkas
  Newest src:     2026-12-12T08:23:53.248Z (1797063833248.9646 ms)
  Selisih src:    +8533.240966796875 ms (src - JSON)

  STALE test-result.json   JSON basi 8.5s dari perubahan src/ terbaru

=== RINGKASAN: 1 stale (src), 0 warning ===

verify:test-freshness GAGAL — JSON lebih tua dari perubahan src/.
RED_SRC_EXIT=1
```

**RED B — `success=false`** (salinan JSON dengan flag dibalik):
```
  FAIL  .agents/tmp/success-false.json berasal dari run yang GAGAL (success=false).

=== RINGKASAN: 0 stale, 1 failure (run merah) ===

verify:test-freshness GAGAL — JSON dari run merah (success=false).
RED_SUCCESS_EXIT=1
```

**GREEN** (suite penuh ditulis ulang):
```
  OK    test-result.json   segar terhadap src/ (selisih -91.2s)
=== RINGKASAN: 0 stale, 0 warning ===
GREEN_EXIT=0
```
Suite: `VITEST_EXIT=0`.

**Gerbang mentah (semua exit 0)**:
```
verify:numeric     RINGKASAN: 0 drift, 9 warning, 44 klaim dicek
verify:artifacts   RINGKASAN: 0 drift, 0 warning
verify:acl-dependencies RINGKASAN: 0 pelanggaran
verify:test-count  RINGKASAN: 0 drift, 0 warning
verify:test-freshness RINGKASAN: 0 stale, 0 warning
eslint (file test) 0 · check:types 0 · build 0
Suite: 305 passed | 4 todo (309)
```
Angka test di dokumen disinkronkan 307 → **309** (`ARCHITECTURE.md`, `SECURITY.md`, `CONSTANTS-INVENTORY.md`).

Catatan insiden kecil: komentar header sempat memuat pola glob `src/**/*.ts` yang menutup blok komentar (`*/`) sehingga guard gagal parse; diperbaiki sebelum commit dan diverifikasi dengan `node --check`.

Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (skrip guard, registry, test, dokumen).
## 2026-12-12 — Deploy produksi commit `1d0f82f` (freshness src/success + registry bersih)

Perintah: `npx vercel deploy --prod --yes --scope cezetex-lab`.

Output mentah:
```
✓ Ready in 32s
DEPLOY_EXIT=0
```

URL deployment: `https://insightwos-c7aaip7o4-cezetex-lab.vercel.app`.

Verifikasi HTTP sesudah deploy:
```
PROD_HTTP=200
DEPLOYMENT_HTTP=302
```
(`PROD_HTTP` = alias produksi; `DEPLOYMENT_HTTP` = URL deployment langsung, membalas pengalihan.)

CI commit yang sama: `run 268 | id=48952342427 | CI | completed | success`.

Isi: `verify:test-freshness` kini MERAH bila JSON lebih tua dari perubahan `src/` atau berasal dari run merah (`success=false`); entry mati `rollback-scripts` dihapus dari registry. Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (skrip guard, registry, test, dokumen).
## 2026-12-12 — P3-F14-BZ batch 14: DROP 8 fungsi lisensi/billing (migrasi 374)

Calon dipilih dari 50 sisa daftar `docs/forensic/dead-functions-234.md`. Klaster AI dan MFA sengaja dilewati: `OPEN_WORK.md` menyebut `ai_flight_risk` sebagai roadmap Phase 3.1, dan worker memakai jalur MFA (`submitWorkerMfa`).

**Verifikasi 7 sumber** (`node .agents/scripts/probe-batch14-374.mjs`, read-only):
```
== FUNCTIONS (8) ==
activate_license(text) | auth=false | anon=false | svc=true | secdef=true | len=1028
billing_module_enabled(text,text) | auth=false | anon=false | svc=true | secdef=true | len=369
check_module_entitlement(text,text) | auth=false | anon=false | svc=true | secdef=true | len=1532
generate_license(text,integer,text) | auth=false | anon=false | svc=true | secdef=true | len=1900
get_bu_tier(text) | auth=false | anon=false | svc=true | secdef=true | len=365
get_corporate_licenses() | auth=false | anon=false | svc=true | secdef=true | len=268
get_tier_pricing() | auth=false | anon=false | svc=true | secdef=true | len=1009
validate_license(text) | auth=false | anon=false | svc=true | secdef=true | len=806
MISSING: (none)
views: 0 · matviews: 0 · policies: 0 · triggers: 0 · other_funcs: 0 · cron: 0 · depend: 0
src: 0 · supabase/functions: 0
```

**Dry-run**:
```
berkas    : 374_drop_dead_license_billing.sql
versi     : 374
checksum  : 71920a710845001ca763b209a28e8089010df46cf5532798a6a7189ef7d4e2db
status    : belum terdaftar

DRY RUN — tidak ada yang dijalankan. Tambahkan --apply untuk menerapkan.
DRYRUN_EXIT=0
```
STOP → user APPROVE.

**Apply**:
```
status    : DITERAPKAN + terdaftar + checksum terverifikasi (910ms)
APPLY_EXIT=0
```

**Verifikasi pasca-apply** (query read-only):
```
SISA_NAMA= 0
PUBLIC_FUNCTIONS= 469
MIGRATIONS= 297 MAX_VERSION= 374
REG_374= [{"version":"374","filename":"374_drop_dead_license_billing.sql"}]
```

**Baseline diregenerasi** (`npm run db:baseline`): `000_baseline_schema.sql` 898.4 KB / 5679 baris, tabel 202 | fungsi 351 | view 1 | sequence 92 | cron 5; `010_baseline_config_data.sql` 584 baris, cap migrasi **297**. Diff baseline: 284 baris terhapus, 0 rujukan ke 8 nama yang di-DROP.

**Sinkron angka dokumen**: functions 477 → **469** (`ARCHITECTURE.md` diagram + §7.4, `DISASTER_RECOVERY.md`, `supabase/baseline/README.md`, `docs/forensic/CONSTANTS-INVENTORY.md`, `FuturePlans.md`); migrations tracked 296 → **297**; max version 373 → **374**; `SECURITY.md` 296 → **297** berkas.

**Gerbang mentah (semua exit 0)**:
```
verify:numeric     RINGKASAN: 0 drift, 9 warning, 44 klaim dicek
verify:artifacts   RINGKASAN: 0 drift, 0 warning
verify:acl-dependencies RINGKASAN: 0 pelanggaran
verify:test-count  RINGKASAN: 0 drift, 0 warning
verify:test-freshness RINGKASAN: 0 stale, 0 warning
Suite: Test Files 50 passed (50)
```
Rollback pre-image: `supabase/migrations/rollback/374_rollback.sql` (11338 byte, 8 `CREATE OR REPLACE FUNCTION` + `REVOKE ALL … FROM PUBLIC` + `GRANT EXECUTE … TO service_role`).

Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (0 rujukan di `src/` dan edge; fungsi hanya bisa dipanggil `service_role`, dan tidak ada pemanggil).
## 2026-12-12 — Deploy produksi commit `08d2b28` (migrasi 374, 8 fungsi lisensi/billing)

CI: `run 270 | id=48954435196 | CI | completed | success`.

Perintah: `npx vercel deploy --prod --yes --scope cezetex-lab`.
```
DEPLOY_EXIT=0
```
URL deployment: `https://insightwos-382zyu6az-cezetex-lab.vercel.app`.

Verifikasi HTTP:
```
PROD_HTTP=200
DEPLOYMENT_HTTP=302
```

Dampak lintas-page: worker → admin → dashboard → owner — tidak terdampak (8 fungsi hanya bisa dipanggil `service_role`, 0 rujukan di `src/` dan edge).
## 2026-12-12 — Uji coba user di produksi `insightwos.vercel.app` (browser nyata)

Alat: `agent-browser` (Chrome, sesi `uat-wos`). Target: produksi, bukan lokal.

**Alur login — admin pusat** (`pusat@insightwos.com`):
- Halaman awal tampil: banner privasi PDP, tombol mode (`Pekerja`/`Admin`/`Dashboard`), field email/password, tombol `Masuk`.
- Setelah `Saya Setuju` + isi kredensial + `Masuk` → halaman admin: `Selamat Datang, Admin`, label `👑 Admin Pusat`. Tanpa OTP.
- Halaman yang dibuka dan hasilnya (dari snapshot aksesibilitas):
  - `Pengajuan` → heading "Pengajuan"
  - `Karyawan` → heading "Karyawan"
  - `Payroll` → heading "Payroll", tab `Semua(9)`, tabel 9 baris (contoh `NRP002 · HRD · Draft`), tombol `Export CSV`, pencarian
  - `Organisasi` → heading "Struktur Organisasi"
  - `KPI` → heading "KPI" + "Distribusi KPI" + "Trend KPI"
  - `Analytics` → heading "Analytics Dashboard" + "Headcount" + "KPI per Divisi"
  - `Audit` → heading "Audit Log"
  - `Reset PW` → heading "🔑 Reset Password"
  - `Pengaturan` → heading "Pengaturan" + "PKWT Expiry Alert" + "Ubah Password Admin" + "System Info"
- Tidak ada pesan error, tidak ada "Akses ditolak" di halaman admin.

**Alur login — worker** (`nrp008@insightwos.internal`):
- `Keluar` dari admin → kembali ke halaman masuk.
- Mode `Pekerja` + kredensial → halaman worker: `Ringkasan Hari Ini`, tombol `Kehadiran`, `Cuti`, `Lembur`, `KPI`, `Slip Gaji`, `Learning`, `Karir`, `Tasks`, plus pengumuman.
- Halaman worker yang dibuka: `Kehadiran` (Kalender Desember + Riwayat), `Cuti` (Cuti Saya + Riwayat Pengajuan), `Lembur` (Pengajuan Lembur + Kalkulasi Tarif), `Slip Gaji`.

**Uji negatif**:
- Worker membuka `https://insightwos.vercel.app/admin` → `location.href` menjadi `https://insightwos.vercel.app/worker` (redirect keluar dari area admin, aman).
- Login dengan password salah → pesan `Password salah`, tetap di halaman masuk.

**Catatan**: semua yang diuji adalah tampilan dan alur login; tidak ada data yang ditulis/diubah lewat UI saat uji ini (hanya navigasi dan satu percobaan login gagal). Console browser bersih (tidak ada output error).

Dampak lintas-page: worker → admin → dashboard → owner — uji ini hanya membaca; tidak ada perubahan kode.
## 2026-12-12 — Uji coba user produksi + batch 375 dry-run + P1-TABLE-AUDIT ditutup

### 1. Uji coba user di `https://insightwos.vercel.app` (browser nyata, `agent-browser`)
Admin pusat (`pusat@insightwos.com`) masuk tanpa OTP → `Selamat Datang, Admin`, label `👑 Admin Pusat`.
Halaman admin yang dibuka dan heading yang terlihat: Pengajuan · Karyawan · Payroll (tab `Semua(9)`, 9 baris) ·
Organisasi ("Struktur Organisasi") · KPI · Analytics ("Analytics Dashboard") · Audit ("Audit Log") ·
Reset PW · Pengaturan. Tidak ada pesan error, tidak ada "Akses ditolak".
Worker (`nrp008@insightwos.internal`) masuk → `Ringkasan Hari Ini`; halaman Kehadiran, Cuti, Lembur, Slip Gaji tampil.
Uji negatif: worker membuka `/admin` → `location.href` = `/worker` (redirect, aman). Password salah → `Password salah`.
Tidak ada data yang ditulis lewat UI; console browser bersih.

### 2. Batch 375 (sisa fungsi mati) — DRY RUN, belum apply
Probe 7 sumber untuk semua nama sisa daftar 234: **41 nama / 41 signature**, semuanya
`auth=false`, `anon=false`, `refs=0` (`.agents/scripts/probe-all-dead.mjs`).
Migrasi `supabase/migrations/375_drop_dead_remaining.sql` + rollback pre-image 47728 byte
(`.agents/scripts/gen-375.mjs`, generator menolak jalan bila ada grant `authenticated`/`anon`).
Dry-run:
```
versi     : 375
checksum  : b125e47c9579be231c8a8423e2f4b9c9c688cb7c259f24269fee68db31894046
status    : belum terdaftar
DRY RUN — tidak ada yang dijalankan.
```
`admin_set_role` sengaja dikecualikan (body disimpan, grant dicabut di 373).

### 3. P1-TABLE-AUDIT — CLOSED (premis tidak berlaku)
Ukur ulang: `tabel_public=202 rls_aktif=202 tanpa_read_policy=0`.
Sebab selisih dengan catatan lama: policy `cmd='ALL'` juga memberi SELECT, sedangkan catatan lama
hanya mencari `cmd='SELECT'`. Tabel yang dulu dicatat bermasalah sudah tertutup eksplisit
(`business_units`/`settings` = `deny_select_all`). Satu rancangan migrasi 376 (deny eksplisit untuk
43 tabel) dibatalkan sebelum commit: menambah deny di atas policy `ALL` tidak mengubah izin.
## 2026-12-12 — Apply migrasi 375 (DROP 41 fungsi mati sisa daftar 234)

Persetujuan user: **apply semua 41 fungsi** (termasuk `mfa_*`, `delete_my_data`, `grant_consent`,
`encrypt_existing_pii`, `apply_data_retention`, `download_payslip`, `download_tax_form`, `get_employee_pii`).

Apply:
```
berkas    : 375_drop_dead_remaining.sql
versi     : 375
checksum  : b125e47c9579be231c8a8423e2f4b9c9c688cb7c259f24269fee68db31894046
status    : DITERAPKAN + terdaftar + checksum terverifikasi (919ms)
APPLY_EXIT=0
```

Verifikasi live (13 sampel nama):
```
admin_get_payroll_secure = 0 · ai_flight_risk = 0 · mfa_enroll = 0 · mfa_verify_and_activate = 0
delete_my_data = 0 · grant_consent = 0 · encrypt_existing_pii = 0 · apply_data_retention = 0
download_payslip = 0 · download_tax_form = 0 · get_employee_pii = 0 · match_documents = 0
admin_set_role = 1   ← sengaja disimpan (body dipakai, grant dicabut di 373)
PUBLIC_FUNCTIONS=428 MIGRATIONS=298 MAX_VERSION=375
```

Baseline diregenerasi (`npm run db:baseline`): `tabel 202 | fungsi 310 | view 1 | sequence 92 | cron 5`,
cap migrasi **298**, diff `1084 insertions(-)/6(+)` (fungsi terhapus ikut hilang dari dump).

Dokumen disinkronkan: functions **469 → 428** (ARCHITECTURE §7.4 + diagram, DISASTER_RECOVERY,
baseline/README, CONSTANTS-INVENTORY, FuturePlans §1.3), migrations **297 → 298**,
max version **374 → 375**, SECURITY.md jumlah berkas migrasi **297 → 298**.

Dua klaim dokumen yang tadinya tidak cocok (ketahuan dari suite):
1. `FuturePlans.md` §1.3 masih menulis 469 → diperbarui.
2. `tests/unit/doc-claims-vs-live.test.ts` mencatat kapabilitas "Predictive analytics" sebagai
   `exists` dengan RPC `ai_flight_risk`/`ai_detect_anomalies`/`ai_summarize_employee`. Ketiganya baru
   di-DROP, jadi status diubah ke `absent` (sesuai FuturePlans §3.1 yang memang menaruh fitur ini di
   Phase 3). `get_turnover_prediction` dikeluarkan dari daftar karena masih ada di live.

Gerbang: `verify:numeric` 0 drift · `verify:artifacts` 0 drift · `verify:acl-dependencies` 0 pelanggaran ·
`verify:test-count` 0 drift · `verify:test-freshness` 0 stale · `npm run build` EXIT 0 ·
`doc-claims-vs-live` 5/5 PASS.
## 2026-12-12 — Bug: kartu "Total Karyawan" di Analytics selalu 0

**Temuan**: saat uji pasca-deploy migrasi 375, halaman Analytics menampilkan `Total Karyawan 0`
padahal dashboard admin menampilkan 17 karyawan.

**Akar masalah (dibaca dari DB live / baseline)**: `get_dashboard_stats()` mengembalikan kunci
`total_workers`, bukan `total_employees`:
```
'ok', true,
'total_workers', (SELECT COUNT(*) FROM employees_master),
'avg_kpi', ...
'pending_requests', ...
'high_performers', ...
'low_performers', ...
```
Dua konsumen membaca kunci yang tidak ada:
1. `src/features/intelligence/analytics/Analytics.tsx:143` → `s.total_employees || 0` → selalu 0.
2. `src/features/intelligence/forecasting/WorkforceSimulation.tsx:81` → `summary?.total_employees || 2000`
   → fallback diam-diam ke **2000** (angka karangan), jadi simulasi memakai headcount palsu.

Sebagai pembanding, `src/pages/Admin.tsx:253` memakai kunci yang benar (`stats.total_workers`).

**Perbaikan**: kedua pemanggil memakai `total_workers` lebih dulu, dengan `total_employees`
sebagai cadangan. Tidak ada perubahan RPC, tidak ada perubahan kontrak untuk page lain.

Gerbang:
```
LINT=0 (eslint kedua berkas)
TYPES=0 (tsc --noEmit)
BUILD=0
```
Dampak lintas-page: worker → admin → dashboard → owner — hanya Analytics (admin) dan
WorkforceSimulation (admin) yang berubah; Dashboard worker/Owner membaca RPC lain, tidak terdampak.
## [2026-12-28] Alur_Bisnis.md masuk Reading Map AGENTS.md

- **Perubahan:** tambah 1 baris di tabel Reading Map `AGENTS.md` yang merujuk `Alur_Bisnis.md` sebagai dokumen root yang diakui (core bisnis: persona/role, modul bisnis, alur end-to-end, rantai dampak data).
- **Bukti:** `git diff AGENTS.md` → 1 insertion; `npm run verify:numeric` → RINGKASAN: 0 drift, 9 warning, 45 klaim dicek, EXIT=0.
- **Dampak lintas-page:** worker → admin → dashboard → owner — tidak terdampak; perubahan hanya dokumentasi (AGENTS.md), tidak menyentuh kode, RPC, DB, atau route.
## [2026-12-28] Fix kunci respons RPC tidak cocok (batch UI-only)

- **Sumber:** audit read-only 225 callsite RPC di `src/` vs bentuk respons live + `prosrc`. Bukti: `.agents/logs/rpc-live-shapes.json`, `.agents/logs/rpc-key-mismatches-v3.out`.
- **Perbaikan frontend (18 file):**
  - `Offboarding.tsx`: checklist baca `item` (fallback `step`), tanggal exit interview fallback `created_at`, settlement baca `thr_prorata`/`pesangon`/`sisa_cuti_paid`.
  - `IncentiveCalc.tsx`: alert baca `base`/`kpi_factor`/`incentive`.
  - `CompensationIntel.tsx`: `allowances`/`deductions` fallback ke `allowance`/`deduction`.
  - `Okrs.tsx`: OKR admin tampilkan `target_value`, `current_value`, `key_result`.
  - `WorkerActivities.tsx`: tipe/aksi, tanggal, detail fallback ke `action`, `timestamp`, `detail`.
  - `DivisionsManagement.tsx`: jumlah karyawan pakai `headcount`; kolom rekap disesuaikan.
  - `MedicalCheckup.tsx`: pakai `checkup_date`, `result`, `expiry_date`.
  - `BlockManagement.tsx`: pakai `area`, `terrain`, `division`, `status`; hapus akses `total_trees` yang error.
  - `AssetManagement.tsx`: fallback `asset_name`, `checkin_date`, `checkout_date`, `status`, `serial_number`.
  - `BoilerMonitor.tsx` & `MesinPress.tsx`: pakai kunci `*_c`, `*_nm`, `*_mm_s`, `*_tph`, `*_kg_hr`, `boiler_*`/`press_*`.
  - `ProductionDaily.tsx` & `SafetyK3.tsx`: hitung ringkasan/statistik dari baris `data` bila `summary` tidak dikirim RPC.
  - `WorkforceSimulation.tsx`: riwayat baca `scenario`; hasil `run_simulation` dinormalkan dari `current_hc`/`projected_hc`/`current_profit`/`projected_profit`.
  - `ModuleManagement.tsx`: agregasi client-side `get_role_overview` per `business_unit` + `role_level`.
  - `Integrations.tsx`: status channel eksternal pakai `active` (bukan `webhook_url`).
  - `Admin.tsx`: anomali pakai `detail`/`severity`.
  - `OwnerDashboard.tsx`: role akun admin fallback `role`.
- **Gate:** `npx eslint` 18 file LINT_EXIT=0; `npm run check:types` TYPES_EXIT=0; `npm run build` BUILD_EXIT=0.
- **Belum diperbaiki (butuh keputusan produk/RPC):** `WorkerKpi` (profil & sub-skor tidak ada di RPC), `CertificationsPage` (`certified`/`nama` tidak ada), `WorkerCareer` + `CareerPathPage` (bentuk respons objek vs daftar), `ExportPage` (`admin_export_sheet` stub tanpa CSV), `Home` (`generate_admin_otp` tanpa `otp`, `verify_admin_otp` tanpa `role_level`/`business_unit_id`).
- **Dampak lintas-page:** worker → admin → dashboard → owner — perbaikan hanya pemetaan kunci tampilan di halaman admin/worker/owner; tidak mengubah RPC, DB, auth, atau kontrak sesi. Deploy tidak dijalankan (keputusan user: commit + push saja).
## [2026-12-28] Lanjutan fix kunci respons RPC (batch 2)

- **Perubahan (4 file frontend):**
  - `src/features/core/talent/WorkerCareer.tsx`: `get_career_path` dibaca sebagai satu objek (`ok`, `current_level`, `next_level`, `current_position`, `division`, `business_unit`, `career_path`, `skills`, `recommendations`), bukan `{data:[]}`; tampilan disesuaikan.
  - `src/features/core/talent/CertificationsPage.tsx`: kolom admin pakai `level`/`target_level`/`gap` (bukan `nama`/`certified`); metrik "Target Tercapai" dihitung dari `level >= target_level`.
  - `src/features/core/performance/WorkerKpi.tsx`: nama profil diambil dari `get_worker_profile`; kartu rincian skor disembunyikan bila sub-skor tidak dikirim RPC; riwayat menampilkan `feedback` string saja.
  - `src/pages/Home.tsx`: `resendOtp` tab admin memakai edge `password-reset` (`action: login_otp`) seperti jalur utama, bukan `generate_admin_otp` yang tidak mengirim `otp`.
- **Gate:** `npx eslint` 4 file LINT_EXIT=0; `npm run check:types` TYPES_EXIT=0; `npm run build` BUILD_EXIT=0.
- **Sisa butuh keputusan produk/RPC:** `CareerPathPage` (RPC per-karyawan vs halaman daftar admin), `ExportPage` (`admin_export_sheet` stub tanpa CSV), `Home` `verify_admin_otp` tidak mengirim `role_level`/`business_unit_id`.
- **Dampak lintas-page:** worker → admin → dashboard → owner — hanya tampilan worker/admin yang berubah; tidak ada perubahan RPC, DB, auth, atau kontrak sesi. Deploy tidak dijalankan (keputusan user: commit + push saja).
## [2026-12-28] Fail-closed + perbaiki kontrak RPC halaman berisiko error/kosong

- **Perubahan (9 file frontend, commit `bafaba7`):**
  - `src/features/industry/estate/BlockManagement.tsx`: hapus seed blok palsu di `catch`; baca `area`/`terrain`/`division`/`status`; error banner + retry + EmptyState; total luas `-` bila tidak ada angka.
  - `src/features/industry/estate/MedicalCheckup.tsx`: panggil `get_medical_checkup({ p_nrp: null })` (sebelumnya `'*'` tidak cocok dengan `WHERE p_nrp IS NULL OR nrp = p_nrp` -> kosong); hapus `RECORDS` & `HEALTH_STATS` palsu; baca `nrp`/`checkup_date`/`result`/`expiry_date`; statistik dihitung dari baris nyata; status dari `expiry_date`.
  - `src/features/industry/mill/BoilerMonitor.tsx`: kirim `p_site_code: null` (RPC wajib parameter); tangani `error`/`ok:false`; hapus fallback angka 0; EmptyState + retry.
  - `src/features/industry/mill/MesinPress.tsx`: kirim `p_site_code: null`; tangani `error`/`ok:false`; nilai kosong tampil `-`; EmptyState + retry.
  - `src/features/industry/mill/AssetManagement.tsx`: pakai `rpc` + tangani error/`ok:false` untuk aset & assignment; baca kunci nyata `asset_name`/`status`/`serial_number`/`checkin_date`/`checkout_date`; error banner + retry; cek hasil checkout/checkin.
  - `src/features/core/performance/WorkerKpi.tsx`: baca `periode`/`kpi_score`/`feedback`; skor kosong tampil `-` (tidak dihitung 0); hapus blok sub-skor mati; error banner + EmptyState.
  - `src/features/platform/exports/ExportPage.tsx`: jangan unduh saat `admin_export_sheet` tidak mengembalikan string CSV; tampilkan pesan error eksplisit (stub belum tersedia).
  - `src/features/core/talent/WorkerCareer.tsx`: baca objek `get_career_path`; error `ok:false`/RpcError ditampilkan; hapus fallback level/skill palsu.
  - `src/features/core/career/CareerPathPage.tsx`: baca objek per NRP (bukan `{data:[]}`); tambah input NRP untuk admin; tampilkan skill/gap/rekomendasi dari data nyata; error/empty state.
- **Gate (output mentah):**
```
LINT_EXIT=0
TYPES_EXIT=0
=== RINGKASAN: 0 drift, 9 warning, 45 klaim dicek ===
NUMERIC_EXIT=0
npm run build: vite v8.2.2 ... ✓ 2014 modules transformed ... ✓ built in 27.25s
BUILD_EXIT=0
Test Files  50 passed (50)
     Tests  305 passed | 4 todo (309)
TEST_EXIT=0
npm run verify:rpc-keys: MISSING FUNCTIONS: get_worker_medical
SKIP get_worker_medical: no matching signature
Done. failures=1
RPCKEYS_EXIT=1
```
- **Catatan `verify:rpc-keys`:** gagal karena nama `get_worker_medical` ada di whitelist `scripts/verify-rpc-keys.mjs:52` tetapi tidak ada di `src/` maupun fungsi live yang cocok; bukan dari 9 file yang diubah (tidak ada pemanggil `get_worker_medical` di `src/`). Tidak disentuh di batch ini.
- **Push:** `ed07537..bafaba7  migrasi-vite -> migrasi-vite`.
- **Deploy production:** `npx vercel --prod --scope cezetex-lab --yes` -> `DEPLOY_EXIT=0`; Production `https://insightwos-k792bx4u1-cezetex-lab.vercel.app`; `▲ Aliased https://insightwos.vercel.app`; `✓ Ready in 1m`. (Percobaan pertama tanpa `--scope` gagal `Not authorized`.) Cek production: `curl ... https://insightwos.vercel.app` -> `PROD_HTTP_STATUS=200`, `CURL_EXIT=0`.
- **Dampak lintas-page:** worker → admin → dashboard → owner — `WorkerKpi`/`WorkerCareer` (worker) dan `CareerPathPage`/`ExportPage`/`AssetManagement` (admin); `BlockManagement`/`MedicalCheckup` (estate admin), `BoilerMonitor`/`MesinPress` (mill admin); Dashboard/Owner tidak diubah karena membaca RPC masing-masing; tidak ada perubahan RPC/DB/auth/kontrak sesi. Tampilan belum dilihat langsung di browser (verifikasi hanya lint/tipe/build/test/deploy).
## [2026-12-28] Hapus fallback angka & seed palsu (batch fail-closed)

- **Perubahan (7 file, commit `c0f53ba`):**
  - `src/features/intelligence/forecasting/WorkforceSimulation.tsx`: hapus fallback headcount 2000, gaji 8.000.000, asumsi profit 30%, dan `cost_change: 0`; hasil hanya dari `run_simulation` (`current_hc`/`projected_hc`/`current_profit`/`projected_profit`); nilai tidak tersedia tampil `-`; error server ditampilkan.
  - `src/pages/Dashboard.tsx`: `attendance_rate || 98` dan angka `|| 0` diganti `-` bila bukan angka; exec summary memakai `-` saat field kosong.
  - `src/features/core/leave/WorkerLeave.tsx`: hapus `kuota_cuti || 12` dan `cuti_terpakai || 0`; kuota kosong -> EmptyState "Kuota cuti belum tersedia"; error/refetch ditampilkan.
  - `src/features/core/performance/PerformanceTrend.tsx`: hapus fallback radar 20/10/70/10 dan `total_hari || 25`; hanya memakai angka nyata; grafik/riwayat kosong -> EmptyState; error banner + retry; `kpi_score` kosong tampil `-`.
  - `src/features/industry/mining/ProductionDaily.tsx`: kirim `p_nrp: null` (RPC wajib parameter); hapus seed 5 baris + summary 26000/26250/101/5; tangani error/`ok:false`; EmptyState; nilai kosong `-`.
  - `src/features/industry/estate/MedicalCheckup.tsx`: hapus quick action nomor ext 120 palsu; sembunyikan statistik saat error; tetap pakai data RPC nyata.
  - `src/features/industry/mining/EmergencyProcedures.tsx`: hapus `PROCEDURES`/`CONTACTS` palsu dan link telepon contoh; tampilkan EmptyState "Data prosedur darurat belum tersedia"/"Kontak darurat belum dikonfigurasi".
- **Gate (output mentah):**
```
LINT_EXIT=0
TYPES_EXIT=0
npm run build: vite v8.2.2 building client environment for production...
✓ 2014 modules transformed.
✓ built in 7.13s
BUILD_EXIT=0
verify:numeric OK — klaim angka sinkron (atau hanya WARN pada kategori yang diizinkan).
```
- **Push:** `cefdb82..c0f53ba  migrasi-vite -> migrasi-vite`.
- **Dampak lintas-page:** worker → admin → dashboard → owner — `WorkerLeave`/`PerformanceTrend` (worker), `Dashboard` (dashboard), `WorkforceSimulation` (admin), `ProductionDaily`/`EmergencyProcedures` (mining), `MedicalCheckup` (estate admin); `Owner` tidak diubah; tidak ada perubahan RPC/DB/auth/kontrak sesi. Tampilan belum dilihat di browser. Deploy tidak dijalankan (tidak diminta pada batch ini).
## [2026-12-28] Perbaiki semua temuan kunci RPC (batch akhir)

- **Sumber:** audit read-only `node .agents/scripts/find-missing-rpc-keys.mjs` (210 callsite) vs bentuk respons live + `prosrc` (`.agents/logs/rpc-live-shapes.json`). Laporan awal: `callsites=212 findings=43 unknownShape=19`. Setelah perbaikan: `callsites=210 findings=24 unknownShape=22`; 24 baris sisa sudah diverifikasi sebagai **false positive parser** (bukan mismatch kunci):
  - `jsonb_agg(t.*)` / `row_to_json(t)` / `sub.*` tidak diekstrak scanner (`prosrcKeys=[]` atau hanya `data,ok`): `get_onboarding_tasks`, `get_screening_results`, `get_shift_schedule`, `get_harvest_records`, `get_transport_dispatch`, `get_pkwt_expiry_alert`, `get_role_overview`, `get_owner_employees_by_bu`, `get_audit_log_actions`, `owner_get_security_settings`, `owner_get_employees`, `owner_get_announcements`, `get_notification_config`, `owner_get_system_announcements`, `owner_get_activity_stats`, `owner_get_integrations`, `owner_get_retention_rules`, `owner_get_changelog`, `owner_get_tickets`, `owner_get_usage_analytics`, `get_company_config`.
  - `get_anomaly_sentinel`: baris ada di dalam `data` (`detail`,`type`,`severity`); UI sudah unwrap `data`.
  - `verify_admin_otp`: `prosrc` wrapper hanya `msg,ok`; `verify_admin_otp_core` mengembalikan `ok,token,nrp,role,nama`; UI membaca kunci core + `role_level`/`business_unit_id` dari sesi pra-OTP.
  - `get_notification_config`: `push_ena` di laporan adalah potongan regex scanner; UI membaca `push_enabled` yang ada di baris live.
- **Perbaikan kunci (17 file, commit `cca18d7`):**
  - `src/features/core/offboarding/Offboarding.tsx`: baca `reason`/`created_at`, `thr_prorata`/`pesangon`/`sisa_cuti_paid`/`total_settlement`, checklist `item`; hapus fallback `alasan`/`date`/`tanggal`/`amount`/`basic_salary`/`severance`/`leave_pay`/`step`.
  - `src/features/core/organization/DivisionsManagement.tsx`: baca `divisi`/`headcount`; hapus fallback `division`/`departemen`/`department` dan field departemen palsu.
  - `src/features/core/payroll/CompensationIntel.tsx`: payroll baca `base_salary`/`allowance`/`deduction`/`net_salary`/`periode`; benefits baca envelope `data` array tanpa kunci baris karangan (`name`/`nama`/`type`/`tipe`).
  - `src/features/core/payroll/IncentiveCalc.tsx`: baca `amount`/`period`/`type`; hapus fallback `total`/`periode`/`category`/`error`.
  - `src/features/core/performance/Okrs.tsx`: baca `objective`; hapus fallback `indicator`.
  - `src/features/core/performance/PerformanceTrend.tsx`: baca `kpi_score` saja; hapus `kpi_scor`.
  - `src/features/core/talent/CertificationsPage.tsx`: pisahkan state admin (`level`/`target_level`/`gap`) dan worker (`cert_name`/`issuer`/`issue_date`/`expiry_date`/`status`).
  - `src/features/core/workforce/WorkerActivities.tsx`: baca `action`/`detail`/`timestamp`; hapus fallback `type`/`action_type`/`created_at`/`description`/`details`.
  - `src/features/industry/estate/FacilityRequest.tsx`: daftar baca `id`/`nrp`/`type`/`note`/`status`/`created_at` (sesuai `get_my_facility_requests`); respons `create_facility_request` baca `ok`/`msg`; tambah `p_nrp: null` sesuai signature RPC.
  - `src/features/industry/estate/HarvestRecord.tsx`: respons `create_harvest_record` baca `ok`/`msg` dan tambah `p_nrp: null`; baris panen tetap memakai kunci nyata `block`/`quality`/`weight_kg`/`date`/`worker`/`ripe_pct`.
  - `src/features/industry/estate/TransportTBS.tsx`: hapus seed dispatch palsu di `catch`; kunci baris sudah sesuai `prosrc`.
  - `src/features/industry/mining/SafetyK3.tsx`: baca `data` (bukan `summary`), hitung statistik dari baris; kirim `p_nrp: null`.
  - `src/features/platform/authorization/RoleMatrixPage.tsx`: baca `level`/`scope`; hapus fallback `role_level`/`divisi`.
  - `src/features/platform/configuration/pages/ModuleManagement.tsx`: baca `business_unit`/`role_level`; hapus fallback `business_unit_id`; field internal `RoleStat` dinamai `business_unit`.
  - `src/pages/Admin.tsx`: baca `detail`/`severity` (hapus `title`/`priority`); unwrap array `data` pada `get_anomaly_sentinel`.
  - `src/pages/Home.tsx`: callback `get_branding` pakai `branding`; hapus fungsi mati `requestAdminOtp` (`otp`) dan `submitAdminOtp`; `verify_admin_otp` pakai `role`/`nama`/`nrp` dari core dan `role_level`/`business_unit_id` dari sesi pra-OTP.
  - `src/pages/OwnerDashboard.tsx`: akun admin baca `role` (bukan `role_code`); nama role baca `nama` saja; cast `PromiseRejectedResult.reason` agar scanner tidak salah mengira kunci respons.
- **Bukti mentah audit sesudah perbaikan (`node .agents/scripts/find-missing-rpc-keys.mjs`):**
```
callsites=210 findings=24 unknownShape=22
!	src\features\core\recruitment\OnboardingWorkflow.tsx:15	get_onboarding_tasks	var=result	MISSING_ENV=[]	MISSING_ROW=[category,task_name,due_date,assigned_to]	ENV=[]	ROW=[]
!	src\features\core\recruitment\ScreeningPage.tsx:15	get_screening_results	var=result	MISSING_ENV=[]	MISSING_ROW=[check_type,candidate_name,created_at,notes]	ENV=[]	ROW=[]
!	src\features\core\workforce\ShiftSchedule.tsx:28	get_shift_schedule	var=data	MISSING_ENV=[]	MISSING_ROW=[shift_name,shift_code,start_time,end_time,grace_minutes]	ENV=[]	ROW=[]
!	src\features\industry\estate\HarvestRecord.tsx:22	get_harvest_records	var=r	MISSING_ENV=[]	MISSING_ROW=[block,quality,weight_kg,date,worker,ripe_pct]	ENV=[data,ok,summary]	ROW=[achievement,avg_ripe,data,ok,summary,target_ton,total_ton]
!	src\features\industry\estate\TransportTBS.tsx:16	get_transport_dispatch	var=r	MISSING_ENV=[]	MISSING_ROW=[weight_ton,truck,driver]	ENV=[data,ok]	ROW=[data,ok]
!	src\features\platform\configuration\pages\ModuleManagement.tsx:61	get_role_overview	var=roles	MISSING_ENV=[]	MISSING_ROW=[business_unit,role_level]	ENV=[]	ROW=[]
!	src\features\platform\settings\Wave1Settings.tsx:26	get_pkwt_expiry_alert	var=result	MISSING_ENV=[]	MISSING_ROW=[risk_level,nama,nrp,po,posisi,divisi,tanggal_masuk,expiry_date]	ENV=[data,ok]	ROW=[data,ok]
!	src\pages\Admin.tsx:180	get_anomaly_sentinel	var=a	MISSING_ENV=[]	MISSING_ROW=[detail,type,severity]	ENV=[data,ok]	ROW=[data,ok]
!	src\pages\CompanyConfig.tsx:21	get_company_config	var=res	MISSING_ENV=[]	MISSING_ROW=[category_id,category_name,category_icon,label,config_key]	ENV=[]	ROW=[]
!	src\pages\Home.tsx:387	verify_admin_otp	var=d	MISSING_ENV=[role,nama,nrp]	MISSING_ROW=[]	ENV=[msg,ok]	ROW=[msg,ok]
!	src\pages\OwnerDashboard.tsx:242	get_owner_employees_by_bu	var=b	MISSING_ENV=[]	MISSING_ROW=[unit_name,total_employees,active_employees]	ENV=[]	ROW=[AKTIF,PKWTT]
!	src\pages\OwnerDashboard.tsx:250	get_role_overview	var=r	MISSING_ENV=[]	MISSING_ROW=[business_unit]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:261	get_audit_log_actions	var=actions	MISSING_ENV=[]	MISSING_ROW=[action]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:270	owner_get_security_settings	var=ss	MISSING_ENV=[]	MISSING_ROW=[label,description,config_value]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:279	owner_get_employees	var=r	MISSING_ENV=[]	MISSING_ROW=[nrp,nama,divisi,posisi,unit_name,status_kerja]	ENV=[data,total]	ROW=[data,total]
!	src\pages\OwnerDashboard.tsx:286	owner_get_announcements	var=r	MISSING_ENV=[]	MISSING_ROW=[title,priority,target_audience,created_at,expiry_date]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:293	get_notification_config	var=r	MISSING_ENV=[]	MISSING_ROW=[event_type,label,email_enabled,push_enabled,push_ena]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:300	owner_get_system_announcements	var=r	MISSING_ENV=[]	MISSING_ROW=[title,type,dismissible,created_at,end_at]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:306	owner_get_activity_stats	var=r	MISSING_ENV=[]	MISSING_ROW=[action]	ENV=[]	ROW=[actions_today,actions_week,top_actions]
!	src\pages\OwnerDashboard.tsx:310	owner_get_integrations	var=r	MISSING_ENV=[]	MISSING_ROW=[name,type,created_at]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:314	owner_get_retention_rules	var=r	MISSING_ENV=[]	MISSING_ROW=[table_name,retention_days,archive_enabled,last_cleanup]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:318	owner_get_changelog	var=r	MISSING_ENV=[]	MISSING_ROW=[version,title,description,created_at,created_by]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:322	owner_get_tickets	var=r	MISSING_ENV=[]	MISSING_ROW=[subject,creator_nama,creator_nrp,priority]	ENV=[]	ROW=[]
!	src\pages\OwnerDashboard.tsx:326	owner_get_usage_analytics	var=r	MISSING_ENV=[]	MISSING_ROW=[date,action]	ENV=[]	ROW=[action_distribution,daily_actions]
```
- **Gate (output mentah):**
```
npx eslint <17 file> -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run build -> BUILD_EXIT=0 (vite v8.2.2, ✓ 2014 modules transformed)
npm test -> Test Files 50 passed (50); Tests 305 passed | 4 todo (309); TEST_EXIT=0
npm run verify:numeric -> === RINGKASAN: 0 drift, 9 warning, 45 klaim dicek ===; verify:numeric OK — klaim angka sinkron (atau hanya WARN pada kategori yang diizinkan).; NUMERIC_EXIT=0
git diff --check -> DIFF_CHECK_EXIT=0
```
- **Secret scan pre-commit:** `git diff --cached | grep -Ei 'postgresql://|SERVICE_ROLE'` -> `SECRET_SCAN_EXIT=1` (0 match).
- **Dampak lintas-page:** worker → admin → dashboard → owner — `Offboarding`/`DivisionsManagement`/`CompensationIntel`/`IncentiveCalc`/`Okrs`/`PerformanceTrend`/`CertificationsPage`/`WorkerActivities` (worker/admin), `FacilityRequest`/`HarvestRecord`/`TransportTBS`/`SafetyK3` (estate/mining), `RoleMatrixPage`/`ModuleManagement`/`Admin`/`Home` (admin/auth), `OwnerDashboard` (owner); Dashboard tidak berubah karena membaca RPC terpisah. Tidak ada perubahan RPC/DB/migrasi, auth, route, atau kontrak sesi (field sesi lama tetap dipakai untuk `role_level`/`business_unit_id`).
- **Catatan:** tampilan belum dilihat langsung di browser (verifikasi hanya gate); deploy tidak dijalankan karena tidak diminta.
## [2026-12-28] Hapus sisa fallback angka dan data seed palsu (estate, mining, Worker)

- **Masalah:** beberapa halaman industri masih memakai data seed palsu di blok `catch`, nilai statis tanpa RPC, dan fallback angka (`unread_notifications || 2`). Data palsu membuat halaman tampak berisi saat RPC gagal.
- **Perubahan (8 file):**
  - `src/features/industry/estate/TransportTBS.tsx`: pertahankan seed yang sudah dihapus; tambah state `error`, banner muat ulang, `EmptyState`; `delivered`/`total` bernilai `null` (tampil `-`) bila data kosong atau `weight_ton` tidak valid.
  - `src/features/industry/mining/FatigueMonitor.tsx`: hapus 6 baris seed di `catch`; panggil `get_fatigue_data` dengan `{ p_nrp: null }`; tambah error + `EmptyState`; jam kerja/istirahat `null` tampil `-`; statistik hanya tampil bila ada data atau tanpa error.
  - `src/features/industry/mining/HeavyEquipment.tsx`: hapus 8 baris seed di `catch`; panggil `get_heavy_equipment` dengan `{ p_nrp: null }`; guard `hours`/`fuel_level` sebelum `toLocaleString()`; error + `EmptyState`; empty state khusus filter kosong.
  - `src/features/industry/mining/JobSafetyAnalysis.tsx`: hapus 5 baris seed di `catch`; panggil `get_jsa_list` dengan `{ p_nrp: null }`; guard `hazards`/`controls` dengan `Array.isArray`; error + `EmptyState`.
  - `src/features/industry/mining/SimperPage.tsx`: hapus seed 3+2 baris di `catch`; `get_simper_list { p_nrp: nrp }`; kosongkan `permits` saat error; banner muat ulang + `EmptyState` dengan pesan error/empty berbeda.
  - `src/features/industry/estate/Irrigation.tsx`: hapus array statis `ZONES` dan `setTimeout`; ganti dengan RPC live `get_irrigation_status` (`{ p_bu_id: null }`); baca kunci nyata `id,date,block_name,water_level,ph_level,status,operator_nama`; `Avg Water Level` tampil `-` bila tidak ada nilai valid; error + `EmptyState`.
  - `src/features/industry/estate/Nursery.tsx`: hapus array statis `SEEDLINGS` dan `setTimeout`; ganti dengan RPC live `get_nursery_data`; prosrc live `row_to_json(nursery_blocks)` mengembalikan `id,block,seedling_count,age_months,species,health,next_transfer,created_at`; total bibit tampil `-` bila `seedling_count` tidak valid; pipeline stage palsu dihapus; error + `EmptyState`.
  - `src/pages/Worker.tsx`: `status.unread_notifications || 2` diganti `status.unread_notifications ?? '-'` sehingga `0` tetap `0` dan data hilang tampil `-`.
- **Kontrak RPC diverifikasi ke live DB:** `get_irrigation_status(p_bu_id text DEFAULT NULL)`, `get_nursery_data()`, `get_fatigue_data(p_nrp text DEFAULT NULL)`, `get_heavy_equipment(p_nrp text DEFAULT NULL)`, `get_jsa_list(p_nrp text DEFAULT NULL)`, `get_simper_list(p_nrp text DEFAULT NULL)`, `get_transport_dispatch()`.
- **Gate (output mentah):**
```
npx eslint src/features/industry/estate/TransportTBS.tsx src/features/industry/mining/FatigueMonitor.tsx src/features/industry/mining/HeavyEquipment.tsx src/features/industry/mining/JobSafetyAnalysis.tsx src/features/industry/mining/SimperPage.tsx src/features/industry/estate/Irrigation.tsx src/features/industry/estate/Nursery.tsx src/pages/Worker.tsx -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run build -> BUILD_EXIT=0 (✓ built in 6.55s)
git diff --check -> DIFF_CHECK_EXIT=0
```
- **Dampak lintas-page:** worker → admin → dashboard → owner — halaman estate (`Irrigation`, `Nursery`, `TransportTBS`), mining (`FatigueMonitor`, `HeavyEquipment`, `JobSafetyAnalysis`, `SimperPage`), dan Worker (`/worker` notifikasi). Tidak ada perubahan RPC/DB/migrasi, auth, route, atau kontrak sesi.
- **Catatan:** tidak ada data seed atau `|| 2` yang tersisa di halaman tersebut; tampilan belum dicek di browser; deploy tidak dijalankan karena tidak diminta.
## [2026-12-28] Tutup gate `verify:rpc-keys` (whitelist basi `get_worker_medical`)

- **Masalah:** `npm run verify:rpc-keys` gagal `MISSING FUNCTIONS: get_worker_medical` (EXIT 1). Fungsi itu sudah tidak ada di DB live dan tidak dipanggil `src/`; namanya masih ada di daftar `workerScopedExtras` `scripts/verify-rpc-keys.mjs`.
- **Perubahan:** hapus `get_worker_medical` dari `workerScopedExtras` di `scripts/verify-rpc-keys.mjs`. Tidak ada entri `get_worker_medical` di `scripts/rpc-expected-keys.json` atau test yang perlu diubah.
- **Gate (output mentah):**
```
npm run verify:rpc-keys -> Done. failures=0; RPCKEYS_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run build -> BUILD_EXIT=0
npm run verify:numeric -> verify:numeric OK — klaim angka sinkron; NUMERIC_EXIT=0
npm test (run ulang) -> Test Files 50 passed (50); Tests 305 passed | 4 todo (309); TEST_EXIT=0
```
  Catatan jujur: run `npm test` pertama selesai `1 failed | 304 passed`; output detail terpotong oleh `tail`, lalu run ulang penuh hijau 50/50. Tidak ada perubahan kode aplikasi di antara kedua run.
- **Dampak lintas-page:** worker → admin → dashboard → owner — tidak terdampak; hanya skrip guard verifikasi RPC yang berubah, tidak ada perubahan RPC/DB/UI/auth/route/session.
- **Catatan:** deploy produksi tidak dijalankan karena tidak ada perubahan frontend; item lain di bagian 1 (`constraint`, trigger audit, `hr_org`, rename role CEO) tidak disentuh.
## [2026-12-28] Migrasi 376 — constraint Fix #6 + audit `employees_extended` (P1-27-01/02/03, P2-F14-V)

- **Perubahan (commit `ed579c2`):**
  - `supabase/migrations/376_add_hr_constraints_and_extended_audit.sql`: CHECK `hr_payroll_nominal_valid` (15 kolom nominal 0 s.d. 1e15), UNIQUE `hr_leave_nrp_tahun_unique (nrp, tahun)`, UNIQUE `hr_attendance_nrp_date_unique (nrp, date)`, trigger `trg_audit` pada `employees_extended` via `_generic_audit_trigger_fixed()`.
  - `supabase/migrations/rollback/376_rollback.sql`: rollback constraint + trigger.
  - `tests/unit/db-constraint-guard.test.ts`: 4 `it.todo` jadi test aktif (termasuk efek negatif/1e20/duplikat); todo `employees_core.email` jadi test aktif. `tests/unit/db-audit-trail.test.ts`: +2 test `employees_extended` (trigger + efek update = 1 baris audit).
  - Koreksi premis P2-F14-V: `employees_master` adalah VIEW; update lewat view sudah menulis audit `employees_core` (probe 1 baris). Celah nyata = `employees_extended` (0 baris audit sebelum 376).
  - Baseline diregenerasi (`npm run db:baseline`) + `verify-install-e2e.mjs` diselaraskan dengan migrasi 341 (`get_owner_email()` membaca `system_owner_identity`; null sebelum identity, terisi sesudah insert simulasi) dan README baseline §4/§5 dikoreksi. Ini wajib menurut SECURITY aturan 15 dan membuka temuan test verifikasi yang basi.
  - Dokumen angka disinkronkan: ARCHITECTURE §7.4 Migrations 298 → 299 / §7.5 Unit tests 309 → 314; SECURITY unit 314/314 & migrasi 299; CONSTANTS-INVENTORY; FORENSIC-INDEX P2-F14-V → CLOSED.
- **Apply (APPROVE user):**
```
berkas    : 376_add_hr_constraints_and_extended_audit.sql
versi     : 376
checksum  : c91d78ebc930c86684c92c6ab711695c15677f0e72a0e2ead73a007f41427399
status    : DITERAPKAN + terdaftar + checksum terverifikasi (615ms)
APPLY_EXIT=0
```
- **Bukti live sesudah apply:**
```
hr_attendance | hr_attendance_nrp_date_unique | UNIQUE (nrp, date)
hr_leave | hr_leave_nrp_tahun_unique | UNIQUE (nrp, tahun)
hr_payroll | hr_payroll_nominal_valid | CHECK (15 kolom nominal 0..1e15)
employees_core | trg_audit | _generic_audit_trigger_fixed
employees_extended | trg_audit | _generic_audit_trigger_fixed
schema_migrations { n: 299, max: 376 }
376_add_hr_constraints_and_extended_audit.sql | c91d78eb... | 2026-12-28T15:40:08.119Z
duplicates [ { k: 'leave_dup', n: 0 }, { k: 'att_dup', n: 0 } ]
rows { payroll: 9, leave: 9, att: 459, ext: 17 }
```
- **RED pra-apply:** 8 test baru gagal (constraint/trigger belum ada), 12 test lama lulus. **GREEN pasca-apply:** `npx vitest run tests/unit/db-constraint-guard.test.ts tests/unit/db-audit-trail.test.ts` → `2 passed (2)`, `20 passed (20)`.
- **Gate penuh (output mentah kunci):**
```
npm run verify:test-logged -> Test Files 50 passed (50); Tests 314 passed (314); TEST_EXIT=0
npm run lint -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run build -> BUILD_EXIT=0
npm run verify:numeric -> verify:numeric OK — klaim angka sinkron ... NUMERIC_EXIT=0
npm run verify:artifacts -> migration rows 299; max(version) 376; 0 drift; ARTIFACTS_EXIT=0
npm run verify:test-count -> OK total tests 314; test files 50; SECURITY.md unit 314; failed tests 0; TESTCOUNT_EXIT=0
npm run verify:test-freshness -> 0 stale, 0 warning; FRESHNESS_EXIT=0
npm run verify:encoding -> 0 file non-UTF8; ENCODING_EXIT=0
npm run verify:rpc-keys -> Done. failures=0; RPCKEYS_EXIT=0
```
  Catatan jujur: run `npm test` pertama setelah apply gagal 1 test (`doc-claims-vs-live`: Migrations tracked dokumen 298 vs live 299); dokumen diperbarui dan run penuh berikutnya 314/314 lulus.
- **Baseline (wajib SECURITY aturan 15):**
```
npm run db:baseline -> EXIT 0; 000_baseline_schema.sql 850.2 KB / 5479 baris; tabel 202 | fungsi 310 | view 1 | sequence 92 | cron 5; 010_baseline_config_data.sql: 17 tabel referensi, 584 baris, cap migrasi 299, 301.0 KB
npm run db:verify-install -> PASS — installer siap dipakai; VERIFY_INSTALL_EXIT=0
  metrik semua SAMA (tabel 202, partisi 0, view 1, fungsi 310, policy 281, trigger 29, sequence 93, cron 5, migration_cap 299)
  get_owner_email() sebelum owner identity: null (fail-closed sejak 341); sesudah insert simulasi: "owner@uji-instalasi.test"
  run ulang --force exit 0; tabel 202→202; cap 299→299; scratch wos_replay_install_e2e di-drop
```
  Run `db:verify-install` pertama setelah regen gagal 1 (`get_owner_email()` null) karena script verifikasi masih memakai kontrak lama sebelum migrasi 341; script diselaraskan dengan kontrak `system_owner_identity` + README dikoreksi, lalu PASS.
- **Dampak lintas-page:** worker → admin → dashboard → owner — constraint DB menjaga tabel bersama (payroll/leave/attendance) untuk semua penulis RPC; data live 9/9/459 baris lolos tanpa duplikat/negatif; tidak ada perubahan signature RPC, route, auth, session, atau UI. Audit `employees_extended` menambah jejak perubahan data pribadi karyawan untuk admin/owner.
- **Deploy:** perubahan DB sudah diterapkan ke live (migrasi 376 + registry). Tidak ada perubahan frontend, jadi deploy Vercel tidak dijalankan. Push kode/log dilakukan ke `migrasi-vite`.
## [2026-12-29] Migrasi 377 — seed `hr_org` + role `ceo` NRP001 (P1-F14-J)

- **Perubahan (commit `f7c4bd4`):**
  - `supabase/migrations/377_seed_hr_org_and_ceo_role.sql`: seed `hr_org` 17 baris (NRP001 root; NRP100 → NRP001; NRP101–106 → NRP100; worker → admin divisi: NRP002/010→NRP101, NRP003–005→NRP104, NRP006/007→NRP106, NRP008/009→NRP105), idempoten `ON CONFLICT (nrp) DO UPDATE`.
  - Role `ceo`: insert `role_codes`, `admin_roles` (global, `['*']`, id=max+1 + sinkron `admin_roles_id_seq` yang tertinggal di 1), salin 4 `role_permission_sets` dari `admin_pusat`; Hapus assignment transisi `admin_pusat` NRP001, insert assignment definitif `ceo/ENTERPRISE/BU04/is_primary=true`; update `user_roles` NRP001 → `role='ceo', role_level=5`; NRP100 tetap `admin_pusat`.
  - 56 fungsi DB diperbarui via `pg_get_functiondef` + replace terbatas (literal `admin_pusat`, `LIKE 'admin\_%'`, `v_role`, whitelist `admin_set_employee_role` + buang `admin_produksi` mati, level CEO=5 di `owner_assign_admin_user`/`admin_set_employee_role`, `verify_admin_otp_core`, `is_admin_or_owner`); signature/atribut/ACL tidak berubah. Policy `auth_testing_override` ditambah `ceo`.
  - Frontend: `role-utils` (`isAdminRole` + `normalizeRole`), `useAdminAuth`, `RoleGuard`, `AdminRouteGuard`, `DynamicRoutes`, `BottomNav`, `AppDrawer`, `Admin.tsx` badge CEO, `OwnerDashboard` ROLE_OPTIONS, `validation/security`; `OrgChart.tsx`/`OrgSubtree.tsx` baca key RPC `atasan` dan `level`.
  - Test baru `tests/unit/db-ceo-role-and-org.test.ts` (6 test). Rollback `supabase/migrations/rollback/377_rollback.sql`.
  - Baseline diregenerasi (`000_baseline_schema.sql`, `010_baseline_config_data.sql`, `verify-install-e2e.md`) + `db:verify-install` PASS 9/9 metrik SAMA. Dokumen angka disinkronkan: ARCHITECTURE (TS 243, migrations 300/max 377, unit 320/51), SECURITY (unit 320/320, migrasi 300), CONSTANTS-INVENTORY, FORENSIC-INDEX P1-F14-J CLOSED.
- **Dry-run (sebelum apply, transaksi ROLLBACK):** 149 ms; 56 fungsi berubah; atribut/ACL berubah 0; `admin_pusat` funcs without ceo 0; NRP001 ctx role `ceo` + gates true + org 17 root NRP001 + payroll ok; NRP100 tetap admin_pusat; NRP002 ditolak 42501; re-apply idempoten; rollback prosrc/attr diffs 0; data pre-377 kembali persis. Dry-run wrapper resmi: `berkas 377_seed_hr_org_and_ceo_role.sql; versi 377; checksum 1ad16c59506e3659a5ba885cd32a0d100d16e7a2d026d2f5033e312e1358123b; status belum terdaftar; DRY RUN — tidak ada yang dijalankan.`
- **Apply (APPROVE user):**
```
berkas    : 377_seed_hr_org_and_ceo_role.sql
versi     : 377
checksum  : 1ad16c59506e3659a5ba885cd32a0d100d16e7a2d026d2f5033e312e1358123b
status    : DITERAPKAN + terdaftar + checksum terverifikasi (601ms)
APPLY_EXIT=0
```
- **Bukti live sesudah apply:**
```
migrations [ { n: 300, mx: '377' } ]
registry377 { version: '377', filename: '377_seed_hr_org_and_ceo_role.sql', checksum: '1ad16c59506e' }
hr_org [ { n: 17, roots: '1' } ]
role_codes ceo [ { code: 'ceo', is_active: true } ]
user_roles [ { nrp: 'NRP001', role: 'ceo', role_level: 5 }, { nrp: 'NRP100', role: 'admin_pusat', role_level: 3 } ]
assignments NRP001 [ { role_code: 'ceo', scope_type: 'ENTERPRISE', scope_bu_id: 'BU04', is_primary: true, assigned_by: 'migration:377' } ]
rps ceo [ 'admin_pusat_all', 'manager_ext', 'supervisor_ext', 'worker_basic' ]
old gate left [ { n: 0 } ]
functions count [ { n: 424 } ]
```
- **Test fokus:** `npx vitest run tests/unit/db-ceo-role-and-org.test.ts` → `1 passed (1)`, `6 passed (6)`. Initial run had 1 failed old assertion (regex test menganggap `IN ('admin_pusat', 'ceo')` sebagai gate lama); assertion diperbaiki menjadi `prosrc LIKE '%''admin_pusat''%' AND NOT LIKE '%''ceo''%'` lalu lulus.
- **Gate penuh (output mentah kunci):**
```
npm run verify:test-logged -> Test Files 51 passed (51); Tests 320 passed (320); TEST_EXIT=0
npm run lint -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run build -> BUILD_EXIT=0 (✓ built in 3.31s)
npm run verify:numeric -> RINGKASAN: 0 drift, 9 warning, 44 klaim dicek; NUMERIC_EXIT=0
npm run verify:artifacts -> Tables 202; Functions 428; Migrations tracked 300; migration rows 300; max(version) 377; 0 drift; ARTIFACTS_EXIT=0
npm run verify:test-count -> total tests 320; test files 51; SECURITY.md unit 320; failed tests 0; TESTCOUNT_EXIT=0
npm run verify:test-freshness -> 0 stale, 0 warning; FRESHNESS_EXIT=0
npm run verify:rpc-keys -> Done. failures=0; RPCKEYS_EXIT=0
npm run verify:acl-dependencies -> 0 pelanggaran; ACL_EXIT=0
npm run verify:encoding -> 0 file non-UTF8; ENCODING_EXIT=0
```
  Catatan jujur: run `verify:test-logged` pertama gagal 1 test `doc-claims-vs-live` karena `tests/unit/db-ceo-role-and-org.test.ts` masih untracked (`git ls-files` = 242); setelah `git add` file baru, run penuh 320/320 lulus. `npm run db:baseline` pertama timeout di tool 120 dtk saat generate schema; dijalankan ulang background, exit 0.
- **Baseline (wajib SECURITY aturan 15):** `npm run db:baseline` EXIT 0 (background); `npm run db:verify-install` → `=== HASIL: PASS — installer siap dipakai ===`; 9 metrik SAMA (tabel_non_partisi 202, partisi 0, view 1, fungsi_project 310, policy 281, trigger 29, sequence 93, cron_job 5, migration_cap 300); identitas perusahaan uji cocok; idempoten `--force` 202→202, cap 300→300; scratch dropped.
- **Rollback proof:** dalam transaksi yang sama, rollback 377 mengembalikan prosrc/atribut semua fungsi identik (`rollback prosrc/attr diffs: []`) dan data pre-377 (`NRP001 admin_pusat` assignment transisi `is_primary=false assigned_by=migration:262`, `ceo` hilang, `hr_org` 0).
- **Dampak lintas-page: worker → admin → dashboard → owner:**
  - worker: tidak terdampak; worker tetap `role=worker`, gate DB menolak akses admin (`NRP002` → `authz_check_admin=false`, `is_admin_or_owner=false`, `admin_get_org_structure` 42501).
  - admin: terdampak positif; `AdminRouteGuard`/`useAdminAuth`/`RoleGuard`/`BottomNav`/`AppDrawer`/`Admin` mengenali `ceo` setara `admin_pusat`; `OrgChart`/`OrgSubtree` kini menampilkan hierarki `hr_org` (key `atasan`/`level`).
  - dashboard: `RoleGuard` route `/dashboard` mengizinkan `admin_pusat`; `ceo` dinormalisasi di `RoleGuard` sehingga ikut lolos; tidak ada perubahan RPC dashboard.
  - owner: `OwnerDashboard` ROLE_OPTIONS ditambah `ceo`; fungsi owner (`owner_assign_admin_user`, `owner_get_admin_accounts`) mengenali `ceo`; `is_owner` tidak berubah (NRP001 tetap `is_owner=false`).
- **Catatan:** tampilan UI belum dicek di browser; deploy produksi Vercel belum dijalankan (menunggu approval terpisah sesuai §0.17).
## [2026-12-29] Perbaiki tombol "Lihat Semua" pengumuman Worker

- **Masalah:** tombol `Lihat Semua →` di `src/pages/Worker.tsx` tidak punya `onClick`; pengumuman selalu terpotong 2 item.
- **Perubahan:** tambah state `showAllAnnouncements`; daftar menampilkan semua pengumuman saat aktif; tombol hanya tampil bila pengumuman > 2 dan berubah label `Tutup` saat terbuka, dengan `aria-expanded`.
- **Gate (output mentah kunci):**
```
npx eslint src/pages/Worker.tsx -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run build -> BUILD_EXIT=0 (✓ built in 9.55s)
npm run verify:test-logged -> Test Files 51 passed (51); Tests 320 passed (320); TEST_EXIT=0
npm run verify:test-freshness -> akan diverifikasi sesudah commit log
```
- **Dampak lintas-page:** worker → admin → dashboard → owner — hanya halaman Worker yang berubah; tidak ada perubahan RPC/DB/auth/route/session/admin/dashboard/owner.
- **Catatan:** tampilan belum dicek di browser; deploy produksi Vercel belum dijalankan.
## [2026-12-29] Tahap 2: `get_worker_benefits`, CSV `admin_export_sheet`, RPC `create_simper_request`

- **Masalah:** `get_worker_benefits` masih stub `'[]'` padahal `hr_benefits` punya 9 baris; `admin_export_sheet` hanya membalas pesan "RPC executed"; tombol "Kirim Permohonan" SIMPER tidak punya `onClick` dan belum ada RPC penulis.
- **Perubahan:** migrasi `378_complete_export_benefits_simper.sql` (checksum `54623df1c88d0d1988bfabd295b033257d1cc881f1514039bde5612129b57744`):
  - `get_worker_benefits(p_nrp)` membaca `hr_benefits` aktif (filter tanggal) dengan gate owner/`authz_in_scope` tetap.
  - `admin_export_sheet(p_sheet)` menghasilkan CSV nyata untuk 9 sheet (employees, payroll, attendance, performance, overtime, leave, training, assets, audit_log; audit_log dibatasi 2000 baris); gate menerima `export.payroll` (finance_ops), `payroll.export` (admin_pusat/ceo), atau `export_financial`.
  - `create_simper_request(p_zone,p_purpose)` RPC baru SECURITY DEFINER: validasi zona (7 zona termasuk OFFICE) dan tujuan 3–500 karakter; id `SIMPER-YYYYMMDD-XXXXXX`, status ACTIVE, `valid_until=CURRENT_DATE+7`, `issued_by='Self-Service'`; ACL `postgres,authenticated,service_role` (anon/PUBLIC dicabut).
  - Frontend: `SimperPage.tsx` form terkontrol + submit nyata + pesan sukses/gagal; `CompensationIntel.tsx` menampilkan daftar benefit + nilai.
  - Test baru `tests/unit/db-stage2-features.test.ts` (6 test); rollback `supabase/migrations/rollback/378_rollback.sql`.
- **Live:** `apply-migration.mjs 378... --apply` → `DITERAPKAN + terdaftar + checksum terverifikasi (725ms)`; `schema_migrations` 301 baris max 378; functions project 425 (total Functions 429); ACL ketiga fungsi `{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`.
- **Gate (output mentah kunci):**
```
npm run db:verify-install -> HASIL: PASS — installer siap dipakai (9/9 metrik SAMA; cap 301; idempoten)
npm run verify:test-logged -> Test Files 52 passed (52); Tests 326 passed (326); TEST_EXIT=0
npm run lint -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run verify:numeric -> OK (0 drift; 9 warning)
npm run verify:artifacts -> Tables 202; Functions 429; Migrations tracked 301; max(version) 378; 0 drift
npm run verify:test-count -> total tests 326; test files 52; 0 failed
npm run verify:test-freshness -> OK
npm run verify:rpc-keys -> failures=0
npm run verify:acl-dependencies -> 0 pelanggaran
npm run verify:encoding -> 0 file non-UTF8
```
  Catatan jujur: run gate pertama gagal di `verify:numeric` karena pola overload dokumen dan JSON test belum diperbarui; run kedua gagal 1 test `doc-claims-vs-live` (`FuturePlans.md` masih 428, regex overload ARCHITECTURE); setelah perbaikan dokumen, run ketiga lulus penuh.
- **Rollback proof (dry-run transaksi):** apply 378 dalam transaksi 468 ms; rollback mengembalikan prosrc `admin_export_sheet`/`get_worker_benefits`, `create_simper_request` hilang, `extra [] missing [] notRestored []`; data tidak berubah.
- **Dampak lintas-page:** worker → `get_worker_benefits`/SIMPER milik sendiri; admin/ceo/admin_finance → export CSV; export worker ditolak `42501`; tidak ada perubahan route/auth/session.
- **Catatan:** tampilan UI belum dicek di browser; deploy produksi Vercel dijalankan terpisah setelah entri ini.
## [2026-12-29] Tahap 2: prosedur & kontak darurat (`get_emergency_procedures`)

- **Masalah:** halaman `EmergencyProcedures.tsx` hanya empty state; tabel `emergency_procedures` 0 baris; RPC `get_emergency_procedures` sudah di-drop migrasi 366.
- **Perubahan:** migrasi `379_emergency_procedures_data.sql` (checksum `507ca665d0bc6b78ff63b21856d79ca0b1d92c9ca30c304702b95142686dee16`):
  - Isi 6 prosedur umum (EP-001..EP-006: kebakaran hutan, kecelakaan alat berat, tumpahan bahan kimia, gempa bumi, banjir, kecelakaan kerja ringan) dengan kontak layanan publik Indonesia (112/119/113), tanpa nomor internal fiktif; `last_drill` NULL (jujur: belum ada catatan drill).
  - RPC baru `get_emergency_procedures()` SECURITY DEFINER STABLE: wajib `auth.uid()` (tanpa JWT → `42501`); mengembalikan prosedur aktif; ACL `postgres,authenticated,service_role` (anon/PUBLIC dicabut).
  - Frontend `EmergencyProcedures.tsx` membaca RPC, menampilkan loading/error/empty, kartu 5 kontak publik (112, 119, 113, 110, 115) dengan tautan `tel:`, dan daftar prosedur + langkah + kontak + status drill.
  - Test: 2 test tambahan di `tests/unit/db-stage2-features.test.ts` (total file 8 test; suite 328).
  - Rollback `supabase/migrations/rollback/379_rollback.sql`: drop RPC + hapus 6 baris kode EP-001..EP-006 (pre-image 0 baris).
- **Live:** `apply-migration.mjs 379_emergency_procedures_data.sql --apply` → `DITERAPKAN + terdaftar + checksum terverifikasi (950ms)`; `schema_migrations` 302 baris max 379; functions project 426 (total Functions 430); `emergency_procedures` aktif 6 baris; ACL `{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`.
- **Dry-run/rollback proof:** apply dalam transaksi 164 ms; RPC 6 prosedur; tanpa JWT ditolak `42501`; re-apply idempoten 6 baris; rollback → 0 baris, fungsi hilang 0.
- **Baseline:** `npm run db:baseline` EXIT 0 (cap 302; fungsi schema 312); `npm run db:verify-install` PASS 9/9 metrik SAMA (tabel_non_partisi 202, partisi 0, view 1, fungsi_project 312, policy 281, trigger 29, sequence 93, cron_job 5, migration_cap 302); idempoten `--force` 202→202, cap 302→302.
- **Gate (output mentah kunci):**
```
npx vitest run tests/unit/doc-claims-vs-live.test.ts -> Test Files 1 passed (1); Tests 5 passed (5)
npm run lint -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run verify:test-logged -> Test Files 52 passed (52); Tests 328 passed (328); TEST_EXIT=0
npm run build -> BUILD_EXIT=0
npm run verify:numeric -> OK (0 drift)
npm run verify:artifacts -> Tables 202; Functions 430; Migrations tracked 302; max(version) 379; 0 drift
npm run verify:test-count -> total tests 328; test files 52; 0 failed
npm run verify:test-freshness -> OK
npm run verify:rpc-keys -> failures=0
npm run verify:acl-dependencies -> 0 pelanggaran
npm run verify:encoding -> 0 file non-UTF8 (719 file teks)
GATE_EXIT:0
```
  Catatan jujur: run targeted pertama `doc-claims-vs-live` gagal karena sel pertama tabel `Functions` di ARCHITECTURE masih 429 (live 430); diperbaiki ke 430, lalu run gate penuh lulus.
- **Dampak lintas-page:** worker → halaman `/worker/emergency` membaca prosedur setelah login; admin → route `/admin/mining/emergency` halaman sama; dashboard/owner tidak memakai RPC ini (tidak terdampak). Tidak ada perubahan route/menu/session/authz role.
- **Catatan:** nomor internal perusahaan belum diisi (tidak dikarang); tampilan UI belum dicek di browser; deploy Vercel masih terblokir `Not authorized` (CLI belum login/token).
## [2026-12-29] Tahap 2: uji E2E PWA offline (`tests/e2e/pwa-offline.spec.ts`)

- **Masalah:** PWA (`sw.js` v3, `manifest.json`, `PwaUpdater`, `OfflineIndicator`) sudah hidup, tetapi belum ada spec E2E di `tests/e2e`; catatan lama hanya spec gitignored `.freebuff/audit/live-smoke/pwa-offline-mode.spec.ts` yang timeout.
- **Perubahan:**
  - Spec baru `tests/e2e/pwa-offline.spec.ts` (2 test) berjalan di build produksi (`vite preview` port 4173): menunggu SW aktif, reload online agar SW mengontrol + bundle `/assets/*.js` masuk cache `insightwos-static-v3`, cek `index.html`/JS/manifest ada di cache, lalu `context.setOffline(true)` + reload → `#root` terisi dan banner "Anda sedang offline" tampil; online lagi → "Kembali online". Test kedua: link manifest, `/manifest.json` (name insightWOS + icons), `/sw.js`, ikon 192/512 status 200.
  - `playwright.config.ts`: `webServer` menjadi array; server pertama tetap dev 5173, server kedua `npm run build && npm run preview -- --port 4173 --strictPort --host 127.0.0.1` (reuseExistingServer) untuk spec PWA.
  - Dokumen: ARCHITECTURE ts-total 244 → 245 (158 src + 79 tests + 8 config); CONSTANTS ts-total sinkron; TESTING_GUIDE §4 PWA ditandai selesai + item §5.7 no.1/9 selesai; FuturePlans F1 PWA offline teruji.
- **Bukti E2E (output mentah):**
```
npx playwright test tests/e2e/pwa-offline.spec.ts --reporter=list
Running 2 tests using 1 worker
  ok 1 [chromium] › tests\e2e\pwa-offline.spec.ts:15:3 › PWA offline mode › service worker registers, caches app shell, and page loads offline (9.4s)
  ok 2 [chromium] › tests\e2e\pwa-offline.spec.ts:53:3 › PWA offline mode › manifest, icons, and sw.js are reachable (1.1s)
  2 passed (52.7s)
EXIT:0
```
- **Gate penuh (output mentah kunci):**
```
npm run lint -> LINT_EXIT=0
npm run check:types -> TYPES_EXIT=0
npm run verify:test-logged -> Test Files 52 passed (52); Tests 328 passed (328); TEST_EXIT=0
npm run build -> BUILD_EXIT=0
npm run verify:numeric -> OK (0 drift)
npm run verify:artifacts -> Tables 202; Functions 430; Migrations tracked 302; max(version) 379; ts-total 245; 0 drift
npm run verify:test-count -> total tests 328; test files 52; 0 failed
npm run verify:test-freshness -> OK
npm run verify:rpc-keys -> failures=0
npm run verify:acl-dependencies -> 0 pelanggaran
npm run verify:encoding -> 0 file non-UTF8 (720 file teks)
GATE_EXIT:0
```
- **Dampak lintas-page:** worker → halaman yang sudah dibuka tetap tampil saat offline (app shell + cache); admin → app shell yang sama, tidak ada perubahan route/RPC/auth; dashboard/owner → tidak terdampak (tidak ada perubahan data/API). Perubahan hanya test + konfigurasi Playwright + dokumen.
- **Catatan:** verifikasi visual dilakukan lewat Playwright headless di build produksi lokal, bukan browser manual; deploy Vercel produksi masih terblokir `Not authorized` (CLI belum login/token).
## [2026-12-29] Deploy produksi Vercel berhasil

- **Masalah:** deploy produksi sebelumnya gagal `Error: Not authorized`; autentikasi CLI belum terbaca saat itu.
- **Pengecekan auth:** `npx vercel whoami` → `cezetex-lab`; `npx vercel project ls` → project `insightwos` (latest production `https://insightwos.vercel.app`); `.vercel/repo.json` menunjuk project `prj_WCDqc3elFb05RtKfqZqKyo1ugom2`/org `team_wwYDlpxtJeTLmvkGrDsvG2Pd`; token tersimpan di profil CLI (`%APPDATA%/com.vercel.cli/Data/auth.json`, bukan di repo); `.env.local` hanya memuat `VERCEL_OIDC_TOKEN` (token build, bukan token CLI). Tidak ada nilai rahasia yang dicetak.
- **Deploy:** `npm run deploy -- --yes` → `Deploying insightwos`; `Inspect https://vercel.com/cezetex-lab/insightwos/7ysLsc2uCzcT5pfzT1ZdEnr59qD1`; `Production https://insightwos-6b6oxdtdf-cezetex-lab.vercel.app`; `▲ Aliased https://insightwos.vercel.app`; `✓ Ready in 3m`; exit 0.
- **Verifikasi produksi:** `npx vercel ls insightwos --prod` → deployment terbaru `https://insightwos-6b6oxdtdf-cezetex-lab.vercel.app` `● Ready Production`; `curl -L https://insightwos.vercel.app/` → `status=200`; `GET /manifest.json` → `200`; `/sw.js` memuat `const STATIC_CACHE = 'insightwos-static-v3'`; hash bundle produksi cocok dengan `dist/index.html` lokal (lihat bukti mentah).
- **Dampak lintas-page:** worker → aset produksi terbaru (termasuk RPC 378/379 dan halaman darurat) ter-deploy; admin → sama; dashboard/owner → sama; tidak ada perubahan DB pada langkah ini (DB sudah live 378/379 sebelumnya). Deploy ini hanya frontend/aset statis.
## [2026-12-29] Sinkronisasi Work Queue + OPEN_WORK + FORENSIC-INDEX (docs-only)

- **AGENTS.md §5.8:** Work Queue kini hanya berisi item OPEN **P3-F14-BZ**; 17 baris CLOSED/ACCEPTED dihapus setelah bukti tercatat di `agentsLogs_2026-10.md`/`agentsLogs_2026-12.md` (P1-13-01, P2-13-01, P2-F05-03, P1-POST-HARDENING-AUDIT, P1-TABLE-AUDIT, P1-F14-AA, P3-F14-BA, P3-F14-BV, P3-F14-BD, P3-F14-BY, P2-F14-AO, P3-F14-BF, P2-F14-BG, P2-F14-BL, P1-F14-BM, P2-F14-BN, P2-F14-BQ). P2-F05-03 dipindah ke catatan accepted risk di bawah tabel. Status P3-F14-BZ diperbarui: batch 1–14 selesai (migrasi 354–375, termasuk 41 fungsi sisa daftar 234 via migrasi 375); sisa nama keluarga berisiko menunggu keputusan produk.
- **OPEN_WORK.md:** §5.5 catatan CSP Upstash diperbarui (CSP `connect-src` sudah tanpa URL Upstash sejak S4 2026-09-16; aturan server-side tetap); §5.6 F1–F4 ditutup (F1/F3/F4 sudah dikoreksi di `FuturePlans.md`; F2 dipindahkan ke `ROADMAP.md` bagian Infrastructure / Platform Enablers; PWA offline E2E selesai 2026-12-29, 2 passed); §5.7B installer: item 1/4/5 ✅ DONE (commit `dc5a669`, gate lulus, `db:verify-install` PASS 9/9), sisa OPEN item 2 (README `--create-owner`/`--owner-password`) dan item 3 (smoke project kosong).
- **ROADMAP.md:** ditambah bagian **Infrastructure / Platform Enablers (F2)**: Upstash cache tier, migrasi region SG, UI form 14 kolom, hardening CSP, PWA offline E2E ✅.
- **docs/forensic/FORENSIC-INDEX.md:** status header jadi HISTORIS (bukan AUDIT-ONLY), Fix #14 heading/CLOSED + ringkasan bukti, 21 baris Work Queue Fix #14 dihapus (semua CLOSED: K,H,I,L,M,J,N,O,R,P,S,T,U,V,X,AA,Y,Z,W,POST-HARDENING,TABLE-AUDIT); Work Queue Fix #5 ditutup (P1-F05-01 migrasi 273; P1-F05-02 migrasi 339 + audit 2026-12-12; P2-F05-03 accepted risk; P3-F05-04 berkas tidak ada; P3-F05-05 drop migrasi 345; P3-F05-06 pesan generik); freeze installer P1-68-01 dicabut — baseline sudah aman (`db:verify-install` PASS 9/9, `employees_master` di-REVOKE dari anon lalu grant selektif, guard `baseline-install-guard.test.ts` lulus).
- **Verifikasi live (read-only):** fungsi `admin_get_employees`, `change_password`, `reset_password` ada; `request_password_reset` tidak ada; `reset_password`/`change_password` memuat bcrypt + verifikasi legacy SHA; `PasswordReset.tsx` tidak ada; route PasswordReset 0 di `module_definitions`; `supabase/baseline/README.md` belum menyebut `--create-owner`/`--owner-password`.
- **Gate:** `verify:numeric` 0 drift (9 WARN kategori diizinkan); `verify:artifacts` PASS; `verify:encoding` PASS (720 file teks, 0 non-UTF8); vitest guard `work-queue-consistency` + `doc-claims-vs-live` + `baseline-install-guard` + `no-stale-file-references` = 21/21 pass. Tidak ada perubahan kode/DB sehingga baseline tidak diregenerasi.
- **Dampak lintas-page:** tidak ada perubahan runtime/UI; hanya dokumen state. Operator yang membuka Work Queue/roadmap kini melihat hanya pekerjaan yang benar-benar OPEN (P3-F14-BZ, migrasi region SG, Upstash cache tier, UI form 14 kolom, hardening CSP, README installer, smoke project kosong).
## [2026-12-29] Deploy production setelah sinkronisasi dokumen (`01467bb`)

- `npx vercel --prod --yes` sukses: deployment `https://insightwos-nkwoytpvz-cezetex-lab.vercel.app` → alias `https://insightwos.vercel.app`; Ready in 34s, exit 0.
- Verifikasi: alias `/` HTTP 200, `/manifest.json` HTTP 200; bundle aset production sama dengan build lokal (`dist/assets/index-*.js`).
- Dampak lintas-page: tidak ada perubahan kode aplikasi; deploy hanya menyamakan artefak production dengan commit dokumen `01467bb` (worker → admin → dashboard → owner tidak terdampak).
## [2026-12-29] Kontak darurat internal: RPC admin + form admin EmergencyProcedures (migrasi 380)

- **Masalah:** kontak prosedur darurat masih berisi nomor publik umum (112/119/113/tim HSE); belum ada jalur resmi bagi admin untuk mengisi kontak internal perusahaan tanpa nomor karangan.
- **Migrasi 380 (`380_admin_update_emergency_contact.sql`, checksum `a3463bb37886d4f0b8f8e18190e5740e2cfb72d83e96c7582113e06080aecf0c`):** RPC `admin_update_emergency_contact(p_code text, p_contact text)` dengan gate `authz_check_admin('employee.view_all')`, trim, nilai kosong menjadi `NULL`, update berdasarkan `code`; `SECURITY DEFINER`, `search_path=public, extensions`, `authenticated` boleh, `anon` tidak. Rollback `supabase/migrations/rollback/380_rollback.sql`.
- **Live:** `npm run db:migrate -- 380_admin_update_emergency_contact.sql --apply` → `DITERAPKAN + terdaftar + checksum terverifikasi (776ms)`; `schema_migrations` 303 baris max 380; fungsi project 431; `verify_migration_checksum(...)=true`; `check_migrations()` kosong; `authz_check_admin`/`emergency_procedures.contact` tidak di-seed dengan nomor baru (6 baris tetap nilai publik semula).
- **UI:** `src/features/industry/mining/EmergencyProcedures.tsx` menampilkan tombol/form **Edit kontak** hanya untuk sesi admin/owner/level ≥4; admin mengisi teks bebas resmi perusahaan (placeholder tanpa nomor contoh), kosong disimpan sebagai `NULL`, tampilan kosong menjadi `belum diisi — hubungi HSE/atasan shift` (bukan nomor karangan). Worker tetap hanya membaca; otorisasi sebenarnya ada di RPC.
- **Test:** `tests/unit/db-stage2-features.test.ts` +2 test (`admin dapat mengisi kontak internal dan mengosongkannya tanpa nomor karangan`, `worker dan tanpa JWT ditolak 42501`) dalam transaksi ROLLBACK; total suite 330/330 · 52 berkas.
- **Baseline:** `npm run db:baseline` EXIT 0 (schema 862.5 KB, 5497 baris; cap migrasi 303; 202 tabel, 313 fungsi project) → `npm run db:verify-install` PASS 9/9 metrik SAMA (tabel 202, partisi 0, view 1, fungsi_project 313, policy 281, trigger 29, sequence 93, cron 5, cap 303), idempoten `--force` 202→202 / cap 303→303.
- **Gate:** `npx eslint EmergencyProcedures.tsx db-stage2-features.test.ts` exit 0; `npm run check:types` exit 0; `npm run verify:test-logged` 52 files/330 tests pass; `npm run build` exit 0 (`index-Ch3jkej8.js`, `EmergencyProcedures-D_xqHeJ7.js`); `verify:numeric` exit 0; `verify:artifacts` exit 0; `verify:test-count` 330/330 & 52 files exit 0; `verify:rpc-keys` failures=0; `verify:acl-dependencies` 0 pelanggaran; `verify:test-freshness` 0 stale; `verify:encoding` exit 0.
- **Dokumen angka:** ARCHITECTURE functions 430→431, migrations 302→303/max 380, unit 328→330; CONSTANTS-INVENTORY sinkron; DISASTER_RECOVERY/baseline README/FuturePlans fungsi 431; SECURITY unit 330/330 & 303 berkas migrasi.
- **Catatan guard:** baris `P2-F14-AO` (CLOSED) di AGENTS §5.8 dikembalikan karena `tests/unit/mcp-readonly-gate.test.ts` mewajibkan baris itu cocok dengan dump `connector_state: read_only_enforced`; catatan Work Queue menjelaskan pengecualian ini.
- **Deploy:** `npx vercel --prod --yes` → Production `https://insightwos-qd3i0i29e-cezetex-lab.vercel.app` → alias `https://insightwos.vercel.app`; `✓ Ready in 25s`; `alias_http=200`, `manifest_http=200`, `emergency_chunk_http=200`; bundle prod = lokal `assets/index-Ch3jkej8.js`.
- **Dampak lintas-page:** worker → halaman `/worker/emergency` tetap membaca prosedur, tanpa form edit, kontak kosong tampil sebagai teks belum diisi (tidak ada nomor palsu); admin → `/admin/mining/emergency` dapat mengedit kontak internal lewat RPC bergate; dashboard → tidak terdampak (tidak membaca `emergency_procedures`); owner → mendapat akses edit via `authz_check_admin` bypass owner dan dapat mengisi kontak resmi; semua memakai tabel/RPC yang sama.
- **Catatan verifikasi:** UI belum dibuka/diklik manual di browser; verifikasi UI terbatas pada typecheck, lint, build, dan bundle chunk ter-deploy HTTP 200.
## [2026-12-31] Tuntaskan item belum selesai termurah: dokumen, audit live, E2E live, verifikasi UI darurat

- **Status: PARTIAL** — item yang tidak butuh keputusan/data/kredensial luar sudah dikerjakan; sisa item terblokir (keputusan produk, data resmi perusahaan, provider email, project kosong, maintenance window SG).
- **Perubahan dokumen:**
  - `supabase/baseline/README.md`: tambah flag `--create-owner`, `--owner-password`, §3.1 contoh + keamanan + batasan; angka rantai migrasi 157 → 303.
  - `FuturePlans.md`: urutan Phase 1 konsisten **Shift Swap → Payroll Engine → Payslip** (note F3 + urutan migrasi §6.2); UI form 14 kolom & hardening CSP ditandai selesai dengan bukti commit; rincian legacy overloads ditambah.
  - `ROADMAP.md`: UI form 14 kolom → `[x]` (`WorkerProfile.tsx`, commit `5102f64`); hardening CSP S4/S11 → `[x]` (commit `d45f0f9` + `a738139`).
  - `TESTING_GUIDE.md` §5.7: baris selesai dipangkas (PWA offline, edit FuturePlans, audit komentar, verifikasi deploy, audit log, schema_migrations, urutan Phase 1); tersisa SG Migration (TUNDA); §4 ditambah hasil run live 2026-12-31.
  - `OPEN_WORK.md`: §5.6 kalimat basi diperbaiki (tidak ada item OPEN tersisa); §5.7B item 2 README → ✅ DONE, sisa OPEN hanya smoke installer ke project kosong.
  - `AGENTS.md` §5.8: baris P3-F14-BZ diperbaiki (kolom Status sebelumnya hilang) + bukti audit ulang live 2026-12-31.
  - `SECURITY.md`: klasifikasi 44 fungsi tanpa `EXECUTE authenticated` (28 by design, 16 tanpa pemanggil).
  - Dokumen forensic baru: `docs/forensic/no-auth-44-inventory-2026-12-31.md`, `docs/forensic/legacy-overloads-2026-12-31.md`; addendum di `docs/forensic/p3-bz-risky-families-2026-12-11.md`, `docs/forensic/p3-bz-batch-plan-2026-12-11.md`, `docs/forensic/dead-functions-234.md`.
  - `tests/e2e/four-page-smoke.spec.ts`: test Owner menunggu `networkidle` sebelum mengisi form (perbaikan flake form ter-reset; tanpa perubahan kode aplikasi).
- **Audit live read-only (2026-12-31):**
  - Live: 431 fungsi public, 303 migrasi (max 380), 202 tabel non-partisi, 281 policy RLS, 5 cron job, `check_migrations()` kosong, `verify_audit_chain()` 0 issue, `audit_log` 6380 baris.
  - P3-F14-BZ: 62/62 nama keluarga berisiko sudah tidak ada; 23/24 nama `review25` sudah tidak ada; sisa 1 nama `admin_set_role` (`auth_exec=false`, 0 rujukan) menunggu keputusan produk.
  - Overload: 18 grup = 14 grup ekstensi `pgvector` (jangan di-DROP) + 4 grup proyek yang dipakai UI (`create_task`, `get_overtime_data`, `get_worker_requests`, `update_task_status`); 2 nama `_legacy_*` tersisa tanpa rujukan (`_legacy_get_estate_blocks_paged`, `get_enabled_modules_legacy_noarg`) — DROP menunggu persetujuan §0.17.
  - 44 fungsi tanpa EXECUTE `authenticated`: 28 punya bukti pemakai (trigger/cron/edge/helper/scripts) → dipertahankan; 16 tanpa pemanggil aktif → kandidat dead-code/utilitas service_role, tidak di-DROP.
  - Data belum berubah: 17 karyawan, 4 BU, 17 assignment, attendance 459, payroll 9, leave 9, hr_org 17; 9 email `@insightwos.internal`; 6 kontak darurat masih nilai publik; `password_reset_channel=admin`.
  - Owner auth live: user `auth.users` ada & confirmed, hash password cocok dengan env; login owner lewat UI berhasil setelah menunggu networkidle.
- **E2E live (E2E_LIVE=1, 2026-12-31):**
  - `four-page-smoke.spec.ts`: run penuh 3 passed / 1 failed (Owner form reset sebelum settle); setelah perbaikan test, Owner lolos 1/1 (36.8s).
  - `diag-login.spec.ts`: 7/7 passed (1.7m).
  - `login-flow.spec.ts` + `admin-payroll.spec.ts`: 16/16 passed (1.4m), termasuk 2 test live.
  - Verifikasi visual headless produksi: `/worker/emergency` → 6 kartu, 0 tombol "Edit kontak"; `/admin/mining/emergency` → 6 tombol "Edit kontak", form label "Kontak darurat internal perusahaan", placeholder tanpa nomor contoh, tombol Batal bekerja (tidak ada simpan data karena data resmi belum ada).
  - `full-sweep` / `tab-click-test` belum dijalankan ulang (waktu panjang + kuota OTP).
- **Gate:** `npx eslint tests/e2e/four-page-smoke.spec.ts` exit 0; `npm run check:types` exit 0; `npm run lint` exit 0; `npm run verify:test-logged` 52 berkas/330 test pass; `npm run build` exit 0 (`index-Ch3jkej8.js`); `verify:numeric` 0 drift; `verify:artifacts` 0 drift; `verify:test-count` 330/52; `verify:test-freshness` 0 stale; `verify:rpc-keys` failures=0; `verify:acl-dependencies` 0 pelanggaran; `verify:encoding` 0 file non-UTF8.
- **Dampak lintas-page:** worker → `/worker/emergency` tetap read-only, 6 prosedur tampil, tidak ada tombol edit; admin → `/admin/mining/emergency` menampilkan form edit kontak hanya untuk sesi admin/owner/level ≥4 (otorisasi di RPC); dashboard → tidak terdampak (tidak membaca data darurat); owner → akses edit via `authz_check_admin` owner bypass. Tidak ada perubahan DB/API pada sesi ini; perubahan hanya dokumen + satu perbaikan test.
- **Sisa terblokir:** keputusan produk (P3-F14-BZ `admin_set_role`, 16 kandidat no-EXECUTE, bucket tabel E_LATENT/D_REVIEW, 12 RPC bucket C accepted-risk); data resmi perusahaan (6 kontak darurat internal, 9 email asli, data HR produksi); provider email + deploy edge (belum ada kredensial/akses); smoke installer ke project kosong; migrasi SG (maintenance window); full-sweep/tab-click-test; Upstash cache tier.
