# FORENSIC INDEX — insightWOS

Tanggal: 2026-09-25
Total audit: 88 (batch 1-9)
Status: **HISTORIS — audit selesai; temuan sudah ditindaklanjuti/ditutup (sync 2026-12-29)**

> **Update 2026-12-29:** dokumen ini arsip forensik. State OPEN aktif ada di `AGENTS.md` §5.8 dan `OPEN_WORK.md`; item CLOSED dihapus dari tabel Work Queue di bawah.

> Protokol: read-only mutlak selama 88 audit. Tidak ada fix / commit (kecuali file
> index ini) / test yang menulis state. Temuan P0 TIDAK menghentikan audit.

## Batch Raw (.agents/reports/forensic/)
- [x] Batch 01 — Audit 01-10 → FORENSIC-RAW-batch-01.md ✅ **selesai**
- [x] Batch 02 — Audit 11-20 → FORENSIC-RAW-batch-02.md ✅ **selesai**
- [x] Batch 03 — Audit 21-30 → FORENSIC-RAW-batch-03.md ✅ **selesai** (baseline `9715fe8`)
- [x] Batch 04 — Audit 31-40 → FORENSIC-RAW-batch-04.md ✅ **selesai** (baseline `4609c80`)
- [x] Batch 05 — Audit 41-50 → FORENSIC-RAW-batch-05.md ✅ **selesai** (baseline `3229a02`)
- [x] Batch 06 — Audit 51-60 → FORENSIC-RAW-batch-06.md ✅ **selesai** (baseline `0528bb0`)
- [x] Batch 07 — Audit 61-70 → FORENSIC-RAW-batch-07.md ✅ **selesai** (baseline `86d47da`)
- [x] Batch 08 — Audit 71-80 → FORENSIC-RAW-batch-08.md ✅ **selesai** (baseline `fe8b153`)
- [x] Batch 09 — Audit 81-88 → FORENSIC-RAW-batch-09.md ✅ **selesai** (baseline `c98875d`)

## ✅ SELESAI — 9 BATCH AUDIT SELESAI (88 audit, 2026-09-25/26)

Semua 88 audit telah dijalankan dalam mode **read-only**. Siap untuk `FORENSIC-GLOBAL` +
`FORENSIC-FIXPLAN` (menunggu instruksi terpisah — **belum** dibuat).
Sisa: tidak ada.

## Global Analysis (docs/forensic/)
- [x] **FORENSIC-GLOBAL.md** — analisis relasi, root cause map, cakupan audit, prioritas risiko
- [x] **FORENSIC-FIXPLAN.md** — 13 batch fix berurutan dari akar (**#1** `5cd9ab3` · **#13 SELESAI** `727b835`+`347ba01`+`6594cb0`; sisanya RENCANA)
- Laporan mentah per batch: `.agents/reports/forensic/FORENSIC-RAW-batch-01..09.md`

## 🔢 Konstanta & Guard — Inventaris (🟡 B0, 2026-09-30)

- File: [`docs/forensic/CONSTANTS-INVENTORY.md`](CONSTANTS-INVENTORY.md) — peta semua konstanta hitungan
  di repo tracked (dokumen, guard scripts, test, baseline) + guard yang menjaganya.
- Prinsip: konstanta tanpa guard = drift diam-diam; guard yang tidak tahu konstanta yang dijaga = guard palsu.
- Bukti guard hidup @ `f81af1e`: `verify:artifacts` 0 drift, 1 warning (baseline commit → Fix #9).
- Konstanta TANPA guard yang teridentifikasi: SECURITY.md (kolom migrasi 141/215/220, "18 scripts (183–214)"),
  duplikat klaim migrasi Fix #4/#5 di file ini (179/254), total batch audit 88/122, snapshot supabase/baseline/*.md.
- Aturan: fix apa pun yang menambah migrasi/test/angka dokumen WAJIB cek + perbarui file itu.

## ✅ Fase-3 Level B CLOSED (commit d48169e, CI #59, 2026-10-09)

Status: CLOSED. Registry angka (scripts/numeric-claims-registry.json: 19 entry, 0 duplikat, semua extractor valid) + meta-guard verify:numeric (scan semua .md tracked, exit 0/1/2) diterapkan. Snapshot marker kanonik `[snapshot:<hash>]` (contoh: `[snapshot:7ada2d0]`) diterapkan ke 4 baris kutipan historis. 10 file, 880+/12-. verify:numeric 0 drift (sebelumnya 7 → 0 setelah 2a+2b+2c). Registry = data statis (tanpa Function/eval/string-code); SQL OK; kode JS = dilarang. Harness B2 fix: spawnSync + stderr + timeout 30s; 9/9 PASS. Fase-4 = verify:numeric masuk CI + cleanup guard lama + evaluasi AGENTS.md archive (campuran — R8). Angka dokumen sinkron (ARCHITECTURE:216/51/8; SECURITY:30 → 198/198; CONSTANTS:29 → 198/28). R8 dikoreksi: 19 entry (bukan 17 — desain §2.3 benar); SECURITY.md dikeluarkan dari archiveFiles (kontradiksi Fase-1 — file aktif); line shift DESIGN 214→225 dikonfirmasi (§5.x snapshot). G7 lintas-page: worker→admin→dashboard→owner = 0 perubahan runtime.

Bukti gate @ d48169e: verify:numeric 0 drift + 4 skip; verify:artifacts 0; verify:test-count 28/198; vitest 9/9; check:types 0; build 0; lint 0; `git rev-parse HEAD = d48169e...`; push `Everything up-to-date`; status kosong.

## Fix #14 — Peta Role/Level/Login (✅ CLOSED — sync 2026-12-29)

- File: [`docs/forensic/FIX14-ROLE-LEVEL-TOTAL.md`](FIX14-ROLE-LEVEL-TOTAL.md) — single source of truth Fix #14 (B1 §1–§4 diisi; §5–§6 selesai; Work Queue Fix #14 semua CLOSED; role `ceo` + `hr_org` 17 baris via migrasi 377; detail bukti historis di `agentsLogs_2026-10.md`/`agentsLogs_2026-12.md`).
- Fakta kunci DB live: `user_roles.role_level` flat=1 (17 baris) · `employees_core.role_level`=0 semua · `business_units` SEMUA tier=4 (gate tier tidak pernah memblokir) · `master_job_levels` kosong · `audit_log_owner` count=0 dan skema tidak cocok (`owner_auth_id`/`details` tidak ada) → `owner_update_role` broken · `admin_set_role` stub · `admin_set_employee_role` mapping level hardcoded 4/3/1 · set yatim `supervisor`/`manager`/`admin_produksi` (dipakai 0) · 0 FK pada tabel role · `get_my_role` percaya param `p_nrp`.
- Keputusan produk (user, 2026-09-30): level 1=worker, 2=supervisor, 3=manager, 4=admin, 5=CEO; owner = GOD terpisah; multi-view (/dashboard sesuai jabatan + /worker data diri); login email+password.
- Raw probes (gitignored): `.agents/scripts/fix14-b1-dbmap.mjs` (B1) + `.agents/scripts/fix14-dbmap.mjs` (peta awal B–I).
- **[2026-10-01] §8 CLOSED** — migrasi `255` (backfill `role_level` + hapus assignment NRP001) + `256` (selaraskan pemetaan level `owner_assign_admin_user`) DITERAPKAN ke live, commit `6ffc890`, sudah push. NRP001=5, NRP100–106=3, NRP002–010=1; assignments 17→16; `prosrc` 256 = semua `admin_*`→3. Detail + bukti di [`FIX14-ROLE-LEVEL-TOTAL.md` §8](FIX14-ROLE-LEVEL-TOTAL.md). **§9–§13 belum dieksekusi.**

## ✅ Work Queue Fix #14 — SEMUA CLOSED (disinkronkan 2026-12-29)

> Tidak ada item OPEN tersisa; semua baris CLOSED dihapus dari tabel. Ringkas penutupan: K (257), H (258), I (259+260), L (261 + guard `db-fk-role-code-guard`), M (guard `db-function-attributes-guard`), J (migrasi 377 ceo + `hr_org` 17), N (263), O (`rpcGetWorkerStatus` dihapus), R (`OwnerLogin` `htmlFor`/`id`, a11y 6/6), P (272), S/T/U (266), V (287/376), X (269), AA (274/275/278/279), Y (`RoleMatrixPage` baca `level`/`scope`), Z (288 tie-breaker `ur.nrp ASC`), W (289 escape + guard LIKE), POST-HARDENING (284 + `verify:acl-dependencies`), TABLE-AUDIT (CLOSED 2026-12-12; 202 tabel RLS aktif, 0 tanpa read policy). Bukti historis tetap di bawah dan di `agentsLogs_2026-10.md`/`agentsLogs_2026-12.md`.

> Item **wajib ditutup seperti item lain** — lihat `AGENTS.md` §5.8. Bukti di bawah dari probe
> READ ONLY `.agents/scripts/fix14-b221-wq-evidence.mjs` (2026-10-01) + `git grep src/`.
> Nomor P1/P2-F14-A…G sudah ada di `AGENTS.md` §5.8; yang baru di sini = K, H, I, J.

| ID | Prio | Masalah | Bukti (terverifikasi) | Definition of Done | Target |
|---|---|---|---|---|---|


**Bukti apply 263 (2026-10-03) — 6 policy RLS kembali hidup**

Sebelum 263, keenam policy yang memanggil `is_admin_or_owner()` gagal **42501 untuk SEMUA
user** — termasuk `admin_pusat` dan CEO, bukan hanya 4 admin industri:

```
[PRE ] NRP001..NRP106 + NRP002  SELECT hr_okrs              = 42501
[PRE ] NRP001..NRP106 + NRP002  SELECT offboarding_checklist = 42501
[PRE ] NRP001..NRP106 + NRP002  SELECT hr_succession_matrix = 42501
[PRE ] NRP105 SELECT ai_rate_limits = OK:0   ← pembanding: authz_check_admin punya grant
[POST] NRP105 6 policy = OK:0 … tanpa 42501
[POST] is_admin_or_owner: 8 admin + owner = true · worker = false · anon = 42501 (DENIED)
[POST] md5(pg_get_functiondef) 6c0fb3d3… → 18a97b91… → rollback 6c0fb3d3… (byte-identik)
```

Registry **188** / `max(version)=263**. `admin_operasional`/`admin_mining`/`admin_mill`/`admin_estate`
**false → true**. Worker **tidak berubah** (fail-closed). Owner **tidak berubah** (TRUE lewat
`authz_is_owner()`). Rincian penuh: blok `### 263` di `FIX14-ROLE-LEVEL-TOTAL.md` §9.

**Bukti apply 265 (2026-10-03) — rewiring `get_current_user_context` hybrid, netral 8/8**

```
[PRE ] oid 298319 · md5(def) 65c9b57823ffee398d45aaf4c3149e8b · prosrc 1032 · acl {postgres,authenticated,service_role} · anon=false
[APPLY] DITERAPKAN + terdaftar + checksum terverifikasi (1022ms) · checksum da1bb156859f2eca89bed144178ccaf56c5ec69a6778cfe5b69a2c654856482a
[POST] oid 298319 (preserved) · md5(def) 29f0f73211db6cd1092badd13af33725 · prosrc 1442 · attrs + ACL preserved · anon tetap tidak punya EXECUTE
[POST] registry 190 baris / max(version)=265 · Functions tetap 656
[C1  ] netralitas 8/8 byte-identik: NRP001 · NRP002 · NRP100 · NRP101 · NRP102 · NRP105 · OWNER · ZERO_UUID
[C2  ] owner bypass: {"nrp":"OWNER001","nama":"System Owner","role":"owner","email":"owner@insightwos.com","is_owner":true,"role_level":5,"business_unit_id":null}
[C3  ] NRP001: role=admin_pusat (assignment 262, is_primary=false) · role_level=5 (user_roles)
[C4  ] NRP002: role=worker · role_level=1
[D4  ] rollback byte-identik + ACL restore: md5(def) 29f0f732... -> 65c9b578... · oid preserved · D4a-D4g PASS
[E5  ] read-path proof: assignment NRP002 diubah -> role ikut berubah (admin_estate); role_level tetap 1; restore -> byte-identik
```

**Pelajaran proses baru (2026-10-03, dari 265) — komparator byte-identik wajib pakai teks in-tag**

> Dua `prosrc`-comparator pertama salah dan menghasilkan 3 FAIL palsu. `pg_get_functiondef()`
> mengembalikan trailing `\n` (file pre-image disimpan tanpa itu), dan `prosrc` adalah teks
> **di antara** tag dollar-quote termasuk newline pembuka+penutup — bukan line-slice.
> Ekstraksi line-slice kehilangan tepat 2 byte sehingga `md5(prosrc)` beda walau isinya identik.
> Gate byte-identik yang benar: bandingkan `def` terhadap file+`\n`, dan `prosrc` terhadap
> regex `/\$function\$([\s\S]*)\$function\$/`. Setelah komparator dibetulkan: 30/30 PASS.
> Ini perluasan **P7** (pre-image dari server) dan **P13** (kunci ke signature, bukan oid).

> **Pelajaran proses baru (2026-10-03, dari sync 265) — jangan pakai `String.replace` dengan
> string replacement untuk konten markdown.** Replacement string JavaScript memperlakukan
> `$&`, `` $` ``, `$'`, `$1` sebagai pola substitusi. Teks yang memuat `` `$function$` ``
> berakhiran `` $` `` = "seluruh prefix match" → seluruh isi file tersuntik ke tengah →
> file terduplikasi (FIX14-ROLE-LEVEL-TOTAL.md 1125 → 2239 baris). Wajib pakai FUNCTION
> replacer: `s.replace(old, () => newS)`. Kelas bug ini tidak terlihat di diff singkat.
**Bukti apply 266 (2026-10-04) — rewiring `get_user_context_by_auth_id`, netral 8/8 + auto-repair mati**

```
[PRE ] oid 298467 · md5(def) 13afaf040b523095c789877aa1d190bc · prosrc 1470 · acl {postgres,authenticated,service_role} · anon=false
[APPLY] DITERAPKAN + terdaftar + checksum terverifikasi (1230ms) · checksum 22c370546ad6bc9a7fecaf3cfab9b8d18852cf005cc138289b3268655d44d3a9
[POST] oid 298467 (preserved) · md5(def) 9cf0545763b7d57dd54270521913110c · prosrc 1726 · attrs + ACL preserved · anon tetap tanpa EXECUTE
[POST] registry 191 baris / max(version)=266 · Functions tetap 656
[POST] prosrc: v_assign_role + user_role_assignments ADA · 'UPDATE employees_master' TIDAK ada
[C1  ] netralitas 8/8 byte-identik: NRP001 · NRP002 · NRP100 · NRP101 · NRP102 · NRP105 · OWNER · ZERO_UUID
[C2  ] S1: NRP002 auth_id=NULL dalam tx -> repaired=false (auth_id tetap NULL) · ctx byte-identik baseline NRP002 · pasca-ROLLBACK auth_id kembali
[D4  ] rollback byte-identik + ACL: md5(def) 13afaf04… -> 9cf05457… -> 13afaf04… · oid preserved · registry 190/265 tak tersentuh
[U1a ] divisi?/posisi? dihapus (UserSession + CurrentUserContext + initSession) · 0 konsumen · check:types EXIT 0
```

T2 by-design: owner tetap `{"ok":false}` lewat `by_auth_id` (owner via `OwnerLogin`; `Home.tsx` tidak diubah).
P2-F14-S/T/U **CLOSED**; item baru **P2-F14-V** (coverage audit `employees_master`/`employees_core` — tanpa `trg_audit_*`).

**Bukti apply 267 (2026-10-05) — rewire OTP `verify_admin_otp_core` + `generate_admin_otp`, netral 5/5 + wildcard fix**

```
[PRE ] oid 298610 (verify, args 'p_code text') · md5(def) 5ec65ec8d66a1a50b2f7ee1b647a8adf · prosrc 2251
[PRE ] oid 298267 (generate, args '') · md5(def) 0605759c243854f7920d4c4c52ab668b · prosrc 2147
[PRE ] acl {postgres,authenticated,service_role} · anon=false · svc=true (keduanya)
[APPLY] DITERAPKAN + terdaftar + checksum terverifikasi (1022ms) · checksum 553ed3adb898ffcdb846c70d811629e0052fd5b48e19e7083ce16a181273316b
[POST] oid 298610 + 298267 (preserved) · md5(def) bcdfbaee… (verify) / cf00922d… (generate) · prosrc 2706 / 2644
[POST] registry 192 baris / max(version)=267 · Functions tetap 656 · attrs + ACL preserved · anon tetap tanpa EXECUTE
[POST] prosrc verify: v_assign_role ADA · pola escaped admin\_% ADA · LIKE 'admin%' polos TIDAK ada
[POST] prosrc generate: SELECT CASE ADA · escaped ×3 · LIKE 'admin%' polos TIDAK ada
[C1  ] netralitas 5/5 byte-identik: NRP001 · NRP100 · NRP105 · NRP002 · OWNER
[C2  ] T5 wildcard: 'admin' generik tanpa assignment pra-267 LOLOS (gen+ver) -> pasca REJECT (gen+ver)
[C2  ] T6 assignment admin_pusat + user_roles worker -> PASS (pra-267 DITOLAK) · T7 user_roles basi -> REJECT (pra LOLOS)
[C3  ] NRP100 regression identik simulasi · P9 nol residu (audit 587 / otp 0 / attempts 0 / session 357)
[D4  ] rollback byte-identik teruji pra-apply (F4 TRUE; oid+ACL+attrs preserved 3 stage; registry 191/266 tak tersentuh)
```

**Bukti apply 268 (2026-10-07) — rewire `admin_get_role_matrix` hybrid aditif, netral 4/4 + `role_code` 17/17**

```
[PRE ] oid 298139 · md5(def) 2693bca841a7c4e34171fb5f5d27344d (495 byte) · prosrc 319 byte · md5 e5db8c01…
[PRE ] acl {postgres,authenticated,service_role} · anon=false · auth=true · svc=true
[APPLY] DITERAPKAN + terdaftar + checksum terverifikasi (1021ms) · checksum a26327e8b268e0be77921b12378e8e928f7511fb946f0226bfe61ad313071ea4
[POST] oid 298139 (preserved) · md5(def) 6760b06856318ef8989c857b14a19d40 (660 byte) · prosrc 484 byte · md5 2a724d0fe31cbfbd7c44577610460e1d
[POST] registry 193 baris / max(version)=268 · Functions tetap 656 · attrs (plpgsql/v/SECDEF/search_path) + ACL preserved · anon tetap tanpa EXECUTE
[POST] prosrc: 'role_code' ADA · user_role_assignments ADA · field lama nrp/nama/level/scope/plan tetap · ORDER BY ur.role_level DESC tetap
[POST] in-tag def === prosrc TRUE · inverse proof: 1 hunk dibalik === pre-image persis
[C1  ] netralitas field lama 4/4 byte-identik: NRP100 · NRP001 · NRP002 · OWNER (urutan baris juga identik)
[C2  ] role_code 17/17 == user_role_assignments (NRP001/100 admin_pusat · 101 admin_hrd · 102 admin_finance · 103 admin_operasional · 104 admin_mining · 105 admin_mill · 106 admin_estate · 002–010 worker)
[C3  ] owner melihat 17 baris identik baseline (owner tidak punya baris user_roles)
[P9  ] residu: audit_log 587 · user_roles 17 · user_role_assignments 17 — nol drift
[D4  ] rollback byte-identik + def text === file pre-image · registry 192/267 tak tersentuh · dry-run EXIT 0
```

Konsumen tunggal `RoleMatrixPage.tsx` **tidak diubah** (netral). 3 temuan kandidat → Work Queue **P1-F14-X** (gate authz hilang), **P2-F14-Y** (salah-kontrak page), **P3-F14-Z** (tie-breaker `ORDER BY`); plus **P2-F14-W** (guard P15). Pelajaran **P16**: hybrid aditif = bentuk rewire paling aman ketika pemanggil belum siap.

**Bukti apply 269 (2026-10-07) — gate X1 `admin_get_role_matrix`, P1-F14-X CLOSED**

```
[PRE ] oid 298139 · md5(def) 6760b06856318ef8989c857b14a19d40 (660 byte) · prosrc 484 byte md5 2a724d0fe31cbfbd7c44577610460e1d
[PRE ] acl {postgres,authenticated,service_role} · anon=false · auth=true · svc=true
[BASE] pre-269 LEAK: NRP002 worker ok:true 17 baris md5 b4a6c150cf39441546f879c92f787483 (len 1727) IDENTIK output admin · UUID nol pun 17 baris
[APPLY] DITERAPKAN + terdaftar + checksum terverifikasi (583ms) · checksum 832a3419f7b001e641de6f9e7ce4432ef271db8d42c7a1daa137c1b473acf13b
[POST] oid 298139 (preserved) · md5(def) f811151354308a419662bb0b36d8d4a4 (896 byte) · prosrc 720 byte md5 6dd57b2f756ae440b0c5228429107c6a
[POST] registry 194 baris / max(version)=269 · Functions tetap 656 · attrs (plpgsql/v/SECDEF/search_path) + ACL preserved · anon tetap tanpa EXECUTE
[POST] prosrc: gate EXISTS assignment admin_pusat ADA · authz_is_owner() ADA · msg 'Akses ditolak. Hanya admin_pusat.' ADA · field lama nrp/nama/level/scope/plan + ORDER BY ur.role_level DESC tetap
[INV ] inverse proof: hunk dibalik === pre-image persis (compose sempat salah slice tag $function$ penutup → ketahuan via guard tag count, diperbaiki, semua check diulang)
[C1  ] positif 3/3: NRP100 · NRP001 (is_primary=false) · OWNER → 17 baris byte-identik baseline b4a6c150…
[C2  ] negatif 5/5: NRP002 (worker) · NRP101 (admin_hrd) · NRP103 (admin_operasional) · NRP105 (admin_mill) · UUID nol → {"ok":false,"msg":"Akses ditolak. Hanya admin_pusat."}
[C2b ] sintetis: assignment admin_pusat dipasang utk NRP002 (savepoint) → LULUS 17 baris — gate membaca user_role_assignments
[SIM ] simulasi pra-apply 14/14 ALL PASS · rollback byte-identik F4 TRUE · oid 298139 + ACL + attrs preserved 3 stage · registry 193/268 tak tersentuh · dry-run EXIT 0
[NEW ] P1-F14-AA: kelas admin_get_* tanpa authz_check_admin (C2 batch 269)
```

**Bukti apply 270B (2026-10-08) — RPC baru `get_my_permissions()`, B2-FULL batch 1 (fondasi additive `session.permissions`)**

```
[PRE ] get_my_permissions TIDAK ADA (0 baris pg_proc) · registry 194 / max 269 · Functions 656
[APPLY] DITERAPKAN + terdaftar + checksum terverifikasi (1020ms) · checksum 5f432438bbb4bf68e2680ce0b4751a572525de6be3938288c359e975d7bdca14
[POST] lang=sql · vol=s · secdef=true · proconfig ["search_path=public, extensions"] · ret text[]
[POST] proacl {postgres,authenticated,service_role} · authenticated=true · anon=false · service_role=true
[POST] registry 195 baris / max(version)=270 (checksum cocok file) · Functions 657
[C1  ] NRP100 admin_pusat → 47 permission (auth_id 023d3e58…)
[C2  ] NRP101 admin_hrd → 41 permission (auth_id 5774af60…)
[C3  ] NRP002 worker → 14 permission (auth_id 55f100d8…)
[C4  ] Owner → 74 permission (bypass authz_is_owner, auth_id a8a77284…)
[C5  ] anon (SET LOCAL ROLE) → 42501 permission denied for function get_my_permissions
[C6  ] UUID nol (auth.uid NULL) → [] array kosong TANPA error (fail-safe)
[SIM ] simulasi pra-apply 6/6 + attrs/ACL PASS · rollback Functions 656→656 + fungsi hilang + registry 194/269 tak tersentuh · dry-run wrapper EXIT 0 (checksum identik)
[P4  ] file migrasi TANPA BEGIN/COMMIT · rollback file BEGIN+COMMIT (pola 268)
[ZERO] fungsi BARU 0 pemanggil — nol dampak sampai 270C mengisikannya ke session
```

**Bukti apply 270C (2026-10-09) — session contract additive, B2-FULL batch 2/4 (TANPA DB)**

```
[PRE ] HEAD 86c4509 (270B CLOSED) · working tree bersih · 5 file target belum disentuh
[CODE] 995d2c40 — 6 file 257+/9−: UserSession.permissions?: string[] (3-state: undefined→fallback allowedRoles · []→fail-closed · string[]→sukses) · initSession fetch get_my_permissions try/catch (field setelah email) · RoleGuard prop permission (branch SETELAH owner bypass) · useAdminAuth dual-accept (string[] | { permission }) — OPS-12 8 dtk + bypass owner/admin_pusat utuh, return {role,isAllowed} bentuk tetap · session.test +3 (11 lama utuh, baris 76 toEqual) · auth-guards-270c.test.tsx +12 RTL
[GATE] check:types 0 · lint 0 · test 185|4 todo (27 file) · build 0 · verify:artifacts 0 drift · verify:test-count 0 drift — semua SETELAH git add (P14-ext)
[CI  ] run #53 MERAH (drift §7.3 214 vs 215 — gate dijalankan saat file test baru untracked, git ls-files tidak menghitung) → a54d069 sync §7.3 → run #54 MERAH (verify:test-count §7.5 26/174 vs 27/189) → 6fd54bf sync §7.5 + SECURITY §3.10 + CONSTANTS-INVENTORY → run #55 HIJAU. Baseline baru 6fd54bf
[DOCS] 3 file: ARCHITECTURE §7.3 (215/50) + §7.5 (189 tests/27 files) · SECURITY §3.10 (unit 189/189) · CONSTANTS-INVENTORY:49 (189/189)
[CAU ] verify:test-count baca .vitest/test-result.json (cache) — JSON basi 30 Sep (174/26) menyembunyikan drift + menutupi drift SECURITY §3.10; regenerasi memunculkan drift ke-3 (guard doc-claims §3.10 174≠189)
[SIM ] additive murni — 0 RPC/DB/migrasi diubah; sesi lama fail-open by-design 270C–D; owner bypass RoleGuard duluan → netral; 50 call site useAdminAuth aman (return shape tetap)
[P14e2] angka test di ≥3 dokumen + 2 guard; batch menyentuh tests/ wajib git grep angka lama + jalankan kedua guard SETELAH git add
```

**Pelajaran proses baru (2026-10-05, dari 267)**

> **P15 — wildcard `_` yang lolos review.** `LIKE 'admin_%'` "terlihat sama" dengan
> `LIKE 'admin\_%'`, tapi artinya beda satu karakter: `_` = wildcard 1 karakter vs literal
> underscore. Gate OTP memakai pola polos sejak lama dan role generik `'admin'` LOLOS;
> celah itu baru tertutup setelah pola di-escape mengikuti kanon 263:81. Aturan turunan:
> setiap whitelist pola role di `LIKE` wajib escaped + punya uji negatif sintetis
> (role generik tanpa assignment → REJECT).

**Pelajaran proses baru (2026-10-03, dari 263)**

> **P10 — whitelist grant yang melewatkan fungsi kritis.** `172_hardening_grants.sql` bermaksud
> "end-state deterministik: revoke semua, grant minimal", tapi daftar putih dipilih manual dan
> fungsi yang tidak masuk daftar **mati senyap**. Policy RLS tetap tertulis di `pg_policies`,
> jadi `verify:artifacts` menghitungnya sebagai policy yang ada — yang mati adalah *permission
> untuk mengevaluasinya*, dan tidak ada guard yang menangkapnya. Aturan turunan: setiap policy
> RLS yang memanggil helper `SECURITY DEFINER` WAJIB punya `EXECUTE` untuk role yang di-shadow.
> Menambah policy tanpa grant = policy mati. Item turunan: **P1-POST-HARDENING-AUDIT**
> (sisi a = grant yatim + guard CI tahap 1; sisi b dipisah jadi **P1-TABLE-AUDIT**).
>
> **P11 — grep substring menyesatkan untuk memetakan caller.**
> `prosrc ILIKE '%is_admin_or_owner%'` mengembalikan 5 pemanggil dan **salah 3**:
> `_is_admin_or_owner`/`_is_admin_or_owner_caller` hanya mengandung string itu sebagai
> *substring nama*, lalu `get_worker_leave`/`get_worker_overtime`/`submit_voice` memanggil
> *helper* itu, bukan `is_admin_or_owner`. Rantai sebenarnya lewat `authz_check_admin`.
> Verifikasi caller harus baca `pg_get_functiondef` per fungsi.

**Bukti apply 264 (2026-10-03) — DROP 2 overload dead `check_admin_access`**

`264` DITERAPKAN + terdaftar + checksum terverifikasi (`43eed6f5…`). Registry **189** /
`max(version)=264`. `Functions` **658 → 656**, overload **20 → 19**.

```
[PRE ] check_admin_access overload = 2   (oid 298204 (), oid 298205 (p_path text))
[PRE ] acl keduanya = {postgres=X/postgres, service_role=X/postgres}  (tanpa PUBLIC/anon/authenticated)
[POST] check_admin_access overload = 0
[POST] SELECT public.check_admin_access();        → 42883 function … does not exist
[POST] SELECT public.check_admin_access('/admin'); → 42883 function … does not exist
[POST] Functions 656 · policy 225 · tabel 209 · check_owner_identity() masih ada
[POST] is_admin_or_owner md5 18a97b91… + acl {postgres,service_role,authenticated} — utuh
```

Konfirmasi 0 caller di **7 sumber**: `src/` (0 hit) · `pg_proc.prosrc` (0) · `pg_policies`
(0) · `pg_trigger` → `tgfoid` (0) · `pg_views` + `pg_matviews` (0) · `pg_attrdef` (0) ·
`pg_constraint` (0) · seluruh schema (2 = definisinya sendiri). Rollback byte-identik
termasuk **ACL**: `0106fcb4…` → `0106fcb4…`, `5aeaa26c…` → `5aeaa26c…`, prosrc 210/2093,
privilege post-rollback `anon=false auth=false svc=true`.

**Pelajaran proses baru (2026-10-03, dari 264)**

> **P12 — rollback `DROP FUNCTION` WAJIB sertakan restore ACL.** Default privilege fungsi
> baru adalah EXECUTE untuk owner **dan PUBLIC**. ACL pre-264 sengaja tidak mengandung
> PUBLIC (migrasi 172 revoke-all lalu grant hanya service_role). Kalau rollback hanya
> `CREATE OR REPLACE`, hasilnya `proacl = {postgres, =}` — setiap role bisa memanggil fungsi
> `SECURITY DEFINER` itu, dan `role_page_access` / `admin_roles` ikut terekspos. Itu
> mengembalikan **security hole**, bukan pre-image. Aturan: untuk rollback berbasis
> `CREATE OR REPLACE`, **ACL adalah bagian dari definisi "byte-identik"**.
> `pg_get_functiondef` **tidak** memuat ACL sama sekali, jadi gate wajib menambah
> `proacl` + `has_function_privilege` per role — membandingkan functiondef saja tidak cukup.
>
> **P13 — OID berubah setelah DROP + CREATE; itu normal.** Simulasi 264: oid
> `298204` → `336335` dan `298205` → `336336`, meski transaksi di-`ROLLBACK`. **OID counter
> PostgreSQL tidak pernah di-rollback.** Konsekuensi untuk semua gate byte-identik: kunci
> perbandingan ke **signature** (`pg_get_function_identity_arguments`), **jangan** ke `oid` —
> kalau tidak, simulasi kedua akan melahukan gate yang sebenarnya hijau. Kelas yang sama
> seperti **P3-F04-01**.

**Catatan prioritas (bukan keputusan — §0.13)**

> P1-F14-J saya usulkan **P1**, bukan P2: selama NRP001 masih `admin_pusat`, gate mana pun yang
> memeriksa `role = 'admin_pusat'` (bukan `role_level`) akan memperlakukan CEO sebagai admin
> biasa — persis kelas bug yang §9 akan perbaiki. Tapi prioritas di-set **user**, jadi item
> ini menunggu konfirmasi.
>
> P1-F14-K saya usulkan **P1** karena tanpa trigger, §9 menulis ulang data otorisasi admin
> **tanpa jejak audit** — dan `audit_log` sudah jadi bahan investigasi §4/P1-13-01.

**Pelajaran proses baru (2026-10-02)**

> **P7 — pre-image timestamp untuk rollback WAJIB diambil dari sisi server.** `role_permission_sets.created_at`
> punya `datetime_precision = 6`, tapi driver `pg` truncate tampilan ke **3 digit** desimal, jadi probe
> membaca `10:00:41.036` padahal aslinya `10:00:41.**036520**`. Rollback versi pertama menulis `.036`
> → hash tabel tidak byte-identik. Simulasi pra-apply yang menangkapnya; kalau tidak disimulasikan,
> byte yang salah ini akan tersimpan permanen di DB sampai migrasi berikutnya. **Aturan:** pakai
> `created_at::text` atau `to_char(created_at, 'YYYY-MM-DD HH24:MI:SS.USOF')`.
>
> **P8 — `verify:artifacts` buta terhadap perubahan `LANGUAGE` / `provolatile`.** Gate hanya menghitung
> **jumlah** fungsi (658). Mengubah `LANGUAGE sql` → `plpgsql` atau `STABLE` → `VOLATILE` tidak
> mengubah hitungan, jadi gate tetap hijau padahal semantik authz bisa berubah. Migrasi 259 hampir
> kena (rencana tulis `plpgsql`; fact live `sql`+`STABLE`) — tertangkap karena definisi byte-exact
> `pg_get_functiondef` dipakai, bukan karena ada guard. Item: **P2-F14-M**.

**Dampak lintas-page**: worker → admin → dashboard → owner **tidak terdampak** untuk 257/258/259/260
(0 user dengan role `admin_produksi`, 0 assignment, scope `TEAM` = 0 baris — tidak ada perubahan
perilaku untuk siapa pun). Yang berubah hanya kemampuan audit (`user_role_assignments`) dan
penghapusan metadata role yang mustahil dipakai. Tidak ada yang menyentuh `src/` atau `tests/`.

## Status Temuan Backup & DR (P1-14 / P1-45) — ✅ SEMUA CLOSED (2026-09-27)

| Temuan | Status | Bukti |
|---|---|---|
| **P1-14-01** (`pg_restore` untuk plain SQL) | ✅ **CLOSED** | step "Sync to Neon" dihapus — commit `727b835`. Ditutup lewat **perubahan desain**, bukan patch: target restore (Neon free) tidak pernah setara Supabase. |
| **P1-14-02** (tidak ada restore test / DR drill) | ✅ **CLOSED** | (a) `scripts/verify-backup-artifact.mjs`, dijalankan sebagai step `Verify artifact` di `supabase-backup.yml` — commit `347ba01`, dipindah `08f74cb`; (b) workflow `.github/workflows/restore-test.yml` mingguan (`npm run db:replay` → replay baseline + bandingkan metrik & ACL vs DB live) — commit `6594cb0`. **Bukti eksekusi:** run hijau 2026-09-27 → <https://github.com/cezetex-lab/WOS-Web/actions/runs/36302850533> |
| **P1-45-01** (`DISASTER_RECOVERY.md` klaim palsu) | ✅ **CLOSED** | `DISASTER_RECOVERY.md` ditulis ulang 2026-09-27: hot standby dinyatakan **TIDAK ADA**, RPO 24 jam, RTO 1–2 jam manual, §9.6 mencantumkan tiap klaim lama yang dihapus + alasannya — commit `6594cb0`. |

**Riwayat commit Batch #13** (branch `migrasi-vite`):

> **Catatan akurasi bukti.** Angka `2/2 berkas sukses · 0 GAGAL · 12 metrik SAMA` berasal dari
> `supabase/baseline/replay-baseline.md` yang **bertimestamp 2026-09-18** — itu implementasi
> **manual**, satu hari sebelum workflow `restore-test.yml` dibuat. **Bukti eksekusi workflow**
> adalah link run di atas. Run CI berikutnya (Kamis 03:00 UTC) akan menimpa file itu dengan
> timestamp baru, dan angka saat itu **benar-benar** berasal dari workflow.

| Commit | Isi |
|---|---|
| `727b835` | hapus step "Sync to Neon" (−15 baris) — P1-14-01 tertutup |
| `347ba01` | `verify-backup-artifact.mjs` (5/5 exit code teruji lokal) + `npm run verify:backup` — **dipindah ke `supabase-backup.yml` di `08f74cb`** |
| `6594cb0` | `restore-test.yml` (mingguan) + rewrite `DISASTER_RECOVERY.md` — P1-14-02 & P1-45-01 tertutup |

**Kronologi kegagalan run #28–#32**: 5 run berturut gagal karena **premis** (dump Supabase →
restore ke Neon free), bukan karena bug per langkah. #26 dan #28 adalah bug NYATA (versi client,
tool restore); #29–#32 adalah gejala premis salah. Detail + pelajaran di `FORENSIC-FIXPLAN.md`
§13.7.

**Dampak lintas-page**: worker → admin → dashboard → owner **tidak terdampak** — perubahan hanya
di `.github/workflows/`, `scripts/`, dan dokumen. Tidak menyentuh `src/` maupun `supabase/`.

### Progres eksekusi FIXPLAN
| Batch | Status | Commit / Bukti |
|---|---|---|
| #1 CI DULU | ✅ **SELESAI** (2026-09-26) | `5cd9ab3` — run #1 `success`, 11/11 step hijau |
| #2 Sinkronisasi artefak | ⏳ RENCANA | menutup P1-31-01/56-01/68-01 + `continue-on-error` residual #1 |
| #13 Backup & DR | ✅ **SELESAI** (2026-09-27) | `727b835`+`347ba01`+`6594cb0` — P1-14-01/02 + P1-45-01 CLOSED; [run restore-test hijau](https://github.com/cezetex-lab/WOS-Web/actions/runs/36302850533) (2/2 replay, 12 metrik SAMA) |
| #4 Audit Trail | ✔ **SELESAI** (2026-09-27) | migrasi `251`/`252`/`253` — P1-13-01 (actor terisi: NRP asli / SYSTEM, dibuktikan uji JWT claim) · P2-13-01 (cron retensi 365 hari) · verify_audit_chain chain-aware · konsolidasi trigger (1 perubahan = 1 baris audit) · anon grants 131→130 (Opsi A) |
| #5 Auth + Identitas | ✔ **SELESAI** (2026-09-28) — *kecuali deploy edge* | migrasi `254` DITERAPKAN (live 179 baris, `max(version)=254`) — **P1-46-01** (kanal reset password jujur via `settings.password_reset_channel`, default `admin`) · **P1-74-01** (`employees_core_email_unique`; 17/17 terisi, 0 duplikat raw & case-insensitive, 0 NULL) · edge `password-reset` action=request membaca flag lewat `service_role` (settings FORCE RLS tanpa policy SELECT) · `tests/unit/db-password-reset-channel.test.ts` (7 test, 5 DB-live + 2 sumber) · guard `EMAIL_PROVIDER_READY` (2026-09-29): kanal `email` butuh env saat deploy, bukan cukup `UPDATE settings` |


> **Anomali OID (P3-F04-01, ⚠ NEW, bukan blocker):** overload `verify_audit_chain(integer, integer)`
> (OID 298611) hilang setelah migrasi 252 tanpa ada `DROP FUNCTION` di file mana pun — grep
> seluruh skrip bersih dan `grep verify_audit_chain src/` = **0 hit**, jadi dampaknya nol. Penyebabnya
> belum teridentifikasi; dicatat terbuka di `AGENTS.md` §5.8. Aktor DDL yang tidak kita understand
> adalah risiko tersisa yang harus jujur, bukan diabaikan.
> **Dokumen diringkas**: 122 temuan → **4 akar masalah** (sinkronisasi artefak, test keamanan vakuit,
> audit trail kosong, keputusan lama tak dire-evaluasi). Fix plan diurutkan dari akar, bukan gejala.


### ✅ Work Queue Fix #5 — SEMUA CLOSED / DECIDED (disinkronkan 2026-12-29)

> P1-F05-01 CLOSED (migrasi 273, data karyawan nyata) · P1-F05-02 CLOSED (migrasi 339 + audit 2026-12-12: reset/change password menulis bcrypt, verifikasi legacy didukung, min length 8, actor tercatat) · P2-F05-03 ACCEPTED RISK (9 email simulasi, diganti sebelum uji final launching) · P3-F05-04 CLOSED (berkas orphan sudah tidak ada) · P3-F05-05 CLOSED (fungsi di-drop migrasi 345) · P3-F05-06 CLOSED (pesan generik). Bukti di `agentsLogs_2026-12.md`.

> **Residual Fix #5:** tidak ada untuk baseline — `supabase/baseline/000_baseline_schema.sql` sudah diregenerasi dan `npm run db:verify-install` PASS 9/9 metrik SAMA (sync 2026-12-29).
>
> **Residual Fix #5 lanjutan (2026-09-29):** `EMAIL_PROVIDER_READY` adalah **izin, BUKAN bukti**.
> Kalau di-set `true` tanpa kode SMTP/Resend nyata, guard itu justru meloloskan kebohongan yang
> sama seperti P1-46-01. Jangan diset sebelum provider benar-benar ada; implikasi pengiriman email
> = batch berikutnya. Variabel didaftarkan di `.env.example` (bukan di `settings`, supaya tidak
> bisa dinyalakan lewat satu `UPDATE`).
> (freeze P1-68-01 sudah dicabut 2026-12-29; baseline sudah diverifikasi aman). Sumber bukti: probe `.agents/scripts/fix5-*.mjs` + log `.agents/logs/fix5-*.log`.

## ✅ FREEZE CONDITION DICABUT — INSTALLER (P1-68-01, sync 2026-12-29)

Baseline sudah diregenerasi dari DB live dan diverifikasi: `npm run db:verify-install` PASS 9/9 metrik SAMA (idempoten), `supabase/baseline/verify-install-e2e.md`, guard `tests/unit/baseline-install-guard.test.ts` lulus.
Di baseline, `employees_master` di-`REVOKE ALL ... FROM PUBLIC, anon, authenticated, service_role` lalu hanya diberi grant selektif (tanpa `anon`); grant lama yang bocor di L17327 sudah tidak ada.
Installer aman dipakai untuk project baru (`npm run install:baseline -- --target ... --owner-email ... --apply`), tetap dilarang ke DB live (guard menolak `DATABASE_URL` repo / target live).

## 🔁 POLA AKAR YANG MUNCUL 3× (P1-71-01)

Live DB berubah → artefak turunan **tidak** ikut tersinkron:

| Artefak | Temuan |
|---|---|
| `schema_migrations` | P1-31-01 (migrasi 250 apply di luar wrapper) |
| `ARCHITECTURE.md` §7.3/§7.4 | P1-56-01 (migrasi 249+250) |
| `supabase/baseline/000_*.sql` | P1-68-01 (migrasi 249+250) |

Satu root cause: **tidak ada langkah sinkronisasi artefak turunan** setelah perubahan DB.
→ Fix plan: guard otomatis (bukan manual) + checklist di §0.3.

## 🎭 LAPISAN TEST KEAMANAN FIKTIF (P1-58-02 + P1-63-01)

"Hijau ≠ aman". `rpc-security.test.sql` hanya cek **"tabel punya RLS aktif"**, bukan
**"anon/authenticated tak bisa baca/tulis"** — tepat celah yang membiarkan 2 P0 lolos.
Ditambah nol test untuk CHECK/UNIQUE constraint (P1-58-01) dan nol `to_regclass` fail-fast (P1-72-01).

## Temuan Summary (FINAL — 9 batch selesai)
| Severity | Jumlah | Catatan |
|---|---|---|
| **P0** | **2** | ✅ mitigated di live (migrasi 249 + 250) — **installer belum**, lihat ❄️ FREEZE |
| P1 | **38** | 36 (b1-8) + 2 (batch 09) |
| P2 | **44** | 43 (b1-8) + 1 (batch 09) |
| P3 | **38** | 36 (b1-8) + 2 (batch 09) |
| **TOTAL 88 AUDIT** | **122** | 9/9 batch selesai |

### Ringkasan batch
| Batch | Audit | P0 | P1 | P2 | P3 |
|---|---|---|---|---|---|
| 01 | 01-10 | 1* | 5 | 2 | 2 |
| 02 | 11-20 | 0 | 5 | 6 | 7 |
| 03 | 21-30 | 1* | 3 | 3 | 8 |
| 04 | 31-40 | 0 | 6 | 11 | 7 |
| 05 | 41-50 | 0 | 5 | 8 | 7 |
| 06 | 51-60 | 0 | 5 | 10 | 3 |
| 07 | 61-70 | 0 | 4 | 1 | 0 |
| 08 | 71-80 | 0 | 3 | 2 | 2 |
| 09 | 81-88 | 0 | 2 | 1 | 2 |
| **TOTAL** | **88** | **2*** | **38** | **44** | **38** |

`*` = keduanya sudah dimitigasi di live (migrasi 249 + 250) dan di baseline/installer (freeze P1-68-01 dicabut 2026-12-29; `db:verify-install` PASS 9/9).

### 🔴 Batas yang harus diakui (P1-88-01)
88 audit ini memverifikasi **struktur** (ACL, skema, kode, dokumen) — **tidak pernah memverifikasi
hasil**. Dengan `hr_attendance`/`hr_payroll`/`hr_leave` = **0 baris**, logika bisnis inti sistem HR
tempat kesalahan gaji berdampak uang asli **belum pernah diuji sama sekali**.

## 🚨 KNOWN-ISSUE PRIORITAS #1

**P1-46-01 — Alur lupa-password tidak pernah mengirim email.**
RPC `request_password_reset` + edge `password-reset` membuat token lalu mengembalikan
`"Jika email terdaftar, link reset sudah dikirim."` — **tetapi tidak ada satu pun kode yang
mengirim email** (tidak ada SMTP/Resend/SendGrid; semua hit di repo hanyalah komentar yang
mengonfirmasi ketidaktersediaan). Akibatnya user yang kehilangan password **mengunci dirinya
keluar tanpa jalan keluar** selain bantuan admin. Tidak terdeteksi karena belum ada pengguna
yang benar-benar kehilangan password, dan **tidak ada test** yang memanggil alur ini (P2-60-03).
→ Fix plan: kirim token lewat kanal yang benar, atau ubah pesannya jadi jujur
("Belum ada email; hubungi admin").

## 🔓 P0 — SUDAH DIMITIGASI
- **P0-01-01** — `employees_master` bocor PII ke `anon` (17 baris × 75 kolom) + bisa write/delete
  lewat 3 trigger `INSTEAD OF`. → **migrasi 249**, `REVOKE ALL … FROM anon/PUBLIC`.
  Verifikasi: GET/POST/PATCH/DELETE anon → HTTP 401 `42501`.
- **P0-03-01** — 3 trigger `employees_master_*` SECURITY DEFINER tanpa cek authz, executable
  `authenticated`. → **migrasi 250**, `REVOKE INSERT, UPDATE, DELETE … FROM authenticated`
  (checksum `90e1cbc7cf8d5ed82…`). Grants `authenticated` kini hanya
  `REFERENCES, SELECT, TRIGGER, TRUNCATE`. 3 trigger tetap `tgenabled='O'`, data 17/17 utuh,
  worker update profil + login ulang sukses.
- ⚠️ **Registry drift** yang menyertainya: SQL 250 sempat apply di luar wrapper sehingga tidak
  terdaftar (`max(version)` masih 249) — kelas bug 221/222/223 (§0.6). Ditutup lewat
  `apply_migration()` + `verify_migration_checksum()` **tanpa mengulang SQL**;
  dry-run wrapper sesudahnya `status: SUDAH terdaftar (checksum cocok)`.
  **Residu jujur**: `applied_at` = waktu registrasi, bukan waktu eksekusi SQL.

## 🚨 PRIORITAS FIX #1 — P1-68-01 (P0 latent di installer)

**Baseline resmi membatalkan kembali kedua mitigasi P0.**
`supabase/baseline/000_baseline_schema.sql` meng-`REVOKE` di **L16458**, lalu meng-`GRANT` semuanya
kembali di **L17327-17328** (`TO anon` + `TO authenticated`) — jadi **GRANT menang** dan hasilnya
persis kondisi bocor. PT baru berikutnya akan **mewarisi P0-01-01 + P0-03-01** secara penuh.
→ Fix: (1) regenerate baseline, (2) guard di `db:verify-install` yang menolak grant berbahaya.

## 🚨 PRIORITAS FIX #2 — P1-56-01 (utang kita sendiri)

`ARCHITECTURE.md` §7.3/§7.4 belum sinkron (migrasi 173→175, file TS 207→209, tests 42→44) →
`doc-claims-vs-live.test.ts` **MERAH** dan membuat tabel coverage tak tercetak.
→ Fix: perbarui ARCHITECTURE.md, lalu jalankan ulang `npx vitest run --coverage`.

## 🚨 PRIORITAS FIX #3 — P1-58-02 (kenapa 2 P0 lolos test)

Root cause kenapa P0-01-01 & P0-03-01 lolos: `rpc-security.test.sql` hanya cek
**"tabel punya RLS aktif"**, bukan **"anon/authenticated tak bisa baca/tulis"**.
→ Fix: tambah test nyata `GET /rest/v1/<tabel>?select=*` dgn anon key + JWT authenticated,
dan cek status 401/403. Lihat juga P1-58-01 (nol test CHECK/UNIQUE constraint).

## Kemajuan
- ✅ Batch 01 (Audit 01-10) — P0: 1 (mitigated), P1: 5, P2: 2, P3: 2
- ✅ Batch 02 (Audit 11-20) — P0: 0, P1: 5, P2: 6, P3: 7
- ✅ Batch 03 (Audit 21-30) — P0: 1 (mitigated 4609c80), P1: 3, P2: 3, P3: 8
- ✅ Batch 04 (Audit 31-40) — P0: 0, P1: 6, P2: 11, P3: 7
- ✅ Batch 05 (Audit 41-50) — P0: 0, P1: 5, P2: 8, P3: 7
- ✅ Batch 06 (Audit 51-60) — P0: 0, P1: 5, P2: 10, P3: 3
- ✅ Batch 08 (Audit 71-80) — P0: 0, P1: 3, P2: 2, P3: 2
- ⏳ Batch 09 (Audit 81-88) — menunggu

## Catatan lintas-batch
- **P1-31-02 + P1-32-01 saling mengunci** (UU PDP): NRP dikirim ke PostHog, tapi
  `user_consents` 0 baris → tidak ada bukti persetujuan.
- **P2-37-01 + P1-53-01 + P1-13-01 saling mengunci**: test menulis ke DB produksi, tanpa hook
  cleanup, dan 98,7% entri `audit_log` tanpa `actor` → audit **tidak bisa membedakan** tulisan
  E2E vs manusia vs exploit.
- **P1-18-01 (tanpa CI) menjelaskan P1-56-01**: guard `doc-claims-vs-live` menangkap drift, tapi
  tidak ada yang menjalankannya → unit suite diam-diam merah.

## Konteks Repo (penting untuk reading hasil audit)
- Branch audit: `migrasi-vite` @ HEAD saat audit
- WIP E2E fix #3 diparkir di branch `wip/e2e-fix3` (`2d28de7`)
- ⚠️ P1-56-01: `ARCHITECTURE.md` §7.3/§7.4 belum sinkron dengan live — `doc-claims-vs-live.test.ts` merah

---

## Utang di Luar 13 Batch (catatan, 2026-09-27)

> **Ini CATATAN, bukan fix plan.** Sesuai §0.9 setiap temuan harus punya Item + DoD; yang di
> bawah sengaja **tidak** diberi nomor batch, prioritas, atau DoD karena itu akan mengubah
> Batch Fix #1–#13 yang sudah ditutup. Tujuannya satu: supaya tidak hilang diam-diam.
> **Tidak ada pekerjaan di halaman ini yang sudah dikerjakan.**

### KATEGORI 1 — Bisa masuk batch kecil (terbatas, mandiri, low-risk)
| Utang | Rujukan |
|---|---|
| `esm.sh` pinning — 7 edge import `esm.sh@2` tanpa lock | P2-41-01 |
| Coverage threshold tidak di-enforce | P2-57-01 |
| gitleaks tidak jalan di CI | P3-15-01 |
| `npm audit signatures` belum dijalankan | — |

### KATEGORI 2 — Butuh batch baru (cakupan >> Fix #1–#13)
| Utang | Rujukan |
|---|---|
| Mutation testing nyata | audit 78 — dibatasi protokol read-only |
| Chaos / failure injection | audit 79 — tidak dijalankan penuh |
| Frontend analysis (`src/` substantive, bukan struktur) | 88 audit fokus DB, `src/` hanya dipindai struktur |
| Multi-tenancy verification | tidak terblokir — freeze P1-68-01 dicabut 2026-12-29 (installer aman); smoke multi-tenant belum dijalankan |
| Runtime edge behavior (`password-reset`, `mfa`) | 0 request nyata selama ini |
| Failover drill end-to-end | di luar Fix #13 — belum pernah dijalankan |

### KATEGORI 3 — Butuh akses non-kode (bukan batas kapasitas)
| Utang | Catatan |
|---|---|
| Branch protection | pernah `TOOL NOT AVAILABLE`; ruleset aktif per 2026-09-26 |
| Rotasi credential | butuh akses Dashboard |
| DPA cross-border | butuh keputusan legal, bukan kode |
| Config drift Vercel | butuh akses project Vercel |
| React render profile | butuh profiler/runtime nyata |
| Metrik edge (cold start, p95, error rate) | tidak ada telemetry terpasang |

### KATEGORI 4 — Manual test (di luar otomasi)
| Utang | Catatan |
|---|---|
| Stored XSS end-to-end | belum ada uji manualnya |
| Concurrent login & double-submit | belum ada uji manualnya |
| Fuzz form submit | belum ada uji manualnya |
| Tab order / focus trap / zoom 200% | belum ada uji manualnya |
| Mobile 375×667 | belum ada uji manualnya |
| Safari & Firefox | belum ada uji manualnya |

**Status**: semua item di atas **OPEN** dan belum dijadwalkan. Kalau salah satu dieksekusi,
tambahkan di `agentsLogs_2026-09.md` lalu pindahkan ke sini sebagai CLOSED — jangan biarkan
kategori "catatan" diisi item yang sebenarnya sudah dikerjakan.
