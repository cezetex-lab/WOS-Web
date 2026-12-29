```
=== uji end-to-end installer baseline: db=wos_replay_install_e2e ===
database scratch dibuat (kosong, seperti project Supabase baru)
prereq platform disiapkan (schema auth/extensions, auth.*(), stub cron, default privilege)

--- 1) dry run (project kosong) → exit 0
    tabel di public: 0

--- 2) --apply → exit 0
--- PREFLIGHT ---
  role   : postgres
  postgres: 17.6
  tabel di public: 0
--- APPLY 000_baseline_schema.sql ... ok (24653ms)
--- APPLY 010_baseline_config_data.sql ... ok (5656ms)
--- IDENTITAS PERUSAHAAN ---
  branding.company_name → "PT Uji Instalasi Otomatis" (1 baris)
  company_config.owner_email → owner@uji-instalasi.test (baris baru dibuat, 1)
--- VERIFIKASI ---
  tabel non-partisi         : 202
  fungsi project            : 312
  policy RLS                : 281
  trigger                   : 29
  partisi absensi           : 0
  menu (module_definitions) : 155
  cap schema_migrations     : 302
  branding (nama perusahaan): PT Uji Instalasi Otomatis
  owner_email               : owner@uji-instalasi.test
  check_migrations()        : bersih (0 issue)
--- SELESAI ---
  1. Buat akun OWNER pertama  → supabase/baseline/README.md §5
     (owner_email sudah diisi, tetapi system_owner_identity BELUM dibuat)
  2. Set nama/logo perusahaan → OwnerDashboard → tab 🎨 Branding
  3. Isi business_units + pemetaan modul sesuai perusahaan
  4. Arahkan frontend (env VITE_SUPABASE_*) ke project ini, lalu deploy

--- 3) metrik: live vs hasil instalasi lewat installer ---
  SAMA  tabel_non_partisi  live=  202  install=  202
  SAMA  partisi            live=    0  install=    0
  SAMA  view               live=    1  install=    1
  SAMA  fungsi_project     live=  312  install=  312
  SAMA  policy             live=  281  install=  281
  SAMA  trigger            live=   29  install=   29
  SAMA  sequence           live=   93  install=   93
  SAMA  cron_job           live=    5  install=    5
  SAMA  migration_cap      live=  302  install=  302

--- 4) identitas perusahaan hasil instalasi ---
  branding.company_name   : "PT Uji Instalasi Otomatis"  (dari --company-name)
  company_config.owner_email : "owner@uji-instalasi.test"  (dari --owner-email)
  get_owner_email() sebelum owner identity : null  (harus null — fail-closed sejak 341)
  ceo_email (tidak diwariskan) : 0 baris
  module_definitions       : 155
  merek DB sumber (tidak boleh muncul) : "Perusahaan Anda"
  get_owner_email() sesudah owner identity : "owner@uji-instalasi.test"  (harus sama dengan owner_email)

--- 5) jalankan ulang dengan --force (uji idempoten) → exit 0
    --- APPLY 000_baseline_schema.sql ... ok (44409ms)
    --- APPLY 010_baseline_config_data.sql ... ok (13514ms)
  tabel non-partisi : sebelum=202 sesudah=202 (harus sama)
  cap migrasi       : sebelum=302 sesudah=302 (harus sama)

database scratch wos_replay_install_e2e di-drop (pakai --keep untuk menyimpannya)

=== HASIL: PASS — installer siap dipakai ===
```
