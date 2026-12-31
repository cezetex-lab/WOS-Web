# P3-F14-BZ — klasifikasi keluarga berisiko (2026-12-11)

> Sumber daftar: `docs/forensic/dead-functions-234.md`. Probe live: `.agents/scripts/p3-bz-risky-families-probe.mjs`,
> output mentah `.agents/logs/p3-bz-risky-families-probe.log`.
> Semua nama di bawah: **0 rujukan** di 7 sumber (src/ · edge · cron · pg_views · pg_matviews · pg_policy ·
> pg_trigger · prosrc fungsi lain · pg_depend) dan `auth_exec=false` untuk `authenticated`.
> 61 dari 62 `secdef=true`; satu `secdef=false` (`get_conversation_stats`).

## Hasil per keluarga

| Keluarga | Live | Klasifikasi | Alasan ringkas |
|---|---|---|---|
| MFA | 6 | **JANGAN DI-DROP dulu** | Jalur MFA yang hidup adalah edge `mfa-service` (tabel `mfa_factors` langsung). Fungsi DB ini duplikat. `admin_reset_mfa` satu-satunya jalur reset admin. Perlu keputusan produk: pakai edge saja atau simpan cadangan. |
| AI/RAG | 11 | **JANGAN DI-DROP** | `match_documents` (pgvector retrieval), `ask_copilot`, analitik `ai_*` adalah inti roadmap AI/RAG. 0 pemanggil hari ini, tapi dihapus = fitur dibuang. |
| Owner | 4 | **JANGAN DI-DROP** | `owner_delete_admin_role` + `owner_override_context` menyentuh role dan override keamanan. `owner_create_changelog` pasangan dari reader live `owner_get_changelog`. `owner_update_employee` tumpang tindih dengan `owner_update_role`. Butuh keputusan owner. |
| PDP | 5 | **JANGAN DI-DROP** | Kewajiban UU PDP: `get_employee_pii`, `grant_consent`, `delete_my_data`, `encrypt_existing_pii`, `apply_data_retention`. Retensi versi owner masih hidup (`owner_get_retention_rules`). Catatan: `export_my_data` sudah di-DROP di batch 8 — perlu ditinjau ulang bila jalur PDP dipertahankan. |
| Lisensi/billing | 8 | **JANGAN DI-DROP** | Kerangka fitur komersial (`activate_license`, `generate_license`, `check_module_entitlement`, `billing_module_enabled`, `get_corporate_licenses`, `get_tier_pricing`, `get_bu_tier`, `tier_msg_`). Belum dipakai; perlu keputusan produk. |
| Authz | 4 | **JANGAN DI-DROP** | Helper keamanan (`authz_get_scope`, `authz_has_role`, `check_access_`, `check_action_permission`). 0 rujukan literal, tetapi SQL dinamis (`EXECUTE '<nama>'`) tidak bisa dibuktikan lewat prosrc. |
| Webhook/vendor | 5 | **AMAN** | Duplikat lama. UI Integrations memakai `admin_get_webhooks`, `admin_create_webhook`, `admin_get_webhook_logs`. Vendor tidak punya UI sama sekali. |
| Penulis alur HR | 19 | **AMAN, bertahap** | 0 rujukan; UI memakai reader/approval lain (`get_onboarding_tasks`, `admin_approve_shift_swap`, `RequestsList`). Cocokkan dulu penulis pengganti per alur, lalu DROP per kelompok kecil. |

## Rincian bukti probe (live 2026-12-11)

- MFA: `admin_reset_mfa(text)`, `check_mfa_status(text)`, `mfa_check_status(text)`, `mfa_disable(text,text)`, `mfa_enroll(text,text)`, `mfa_verify_and_activate(text,text,text)` — semua ada, `secdef=true`, `auth_exec=false`, `refs={}`.
- AI: `ai_detect_anomalies()`, `ai_flight_risk(text)`, `ai_summarize_employee(text)`, `ask_copilot(text,text)`, `match_documents(vector,integer,text)`, `get_ai_tasks()`, `get_anomaly_details()`, `get_flight_risk_details()`, `get_conversation_stats()` (`secdef=false`), `generate_narrative(text,text)`, `run_monthly_intelligence()`. `cleanup_ai_rate_limits` MISSING.
- Owner: `owner_create_changelog(text,text,text,jsonb)`, `owner_delete_admin_role(integer)`, `owner_override_context(text,text,text)`, `owner_update_employee(...)`.
- PDP: `get_employee_pii(text)`, `grant_consent(text,text,boolean)`, `delete_my_data(text)`, `encrypt_existing_pii()`, `apply_data_retention()`. `get_my_consents` MISSING.
- Lisensi: `activate_license(text)`, `billing_module_enabled(text,text)`, `check_module_entitlement(text,text)`, `generate_license(text,integer,text)`, `get_corporate_licenses()`, `get_tier_pricing()`, `get_bu_tier(text)`, `tier_msg_(text,text)`.
- Authz: `authz_get_scope()`, `authz_has_role(text)`, `check_access_(text,integer,text)`, `check_action_permission(text,text)`. `get_my_role` MISSING.
- Webhook/vendor: `create_vendor(text,text,text,text,text)`, `list_vendors()`, `create_webhook(text,text,text)`, `list_webhooks()`, `trigger_webhook(text,jsonb)`.
- Penulis HR: `create_overtime_request`, `create_reimbursement`, `create_travel_request`, `submit_resignation`, `submit_reimbursement`, `submit_travel_request`, `request_letter`, `request_shift_swap`, `request_training`, `submit_exit_interview`, `create_exit_interview`, `submit_referral`, `submit_voice`, `send_recognition`, `record_login_attempt`, `offline_sync_push`, `complete_onboarding_task`, `add_perf_note`, `create_shift_swap`. `request_password_reset` MISSING.

## Bukti konsumen di kode (bukan klaim)

- MFA: `src/features/platform/auth/MfaSetup.tsx` dan `Home.tsx` memanggil edge `mfa-service`; `supabase/functions/mfa-service/index.ts` membaca/menulis tabel `mfa_factors` langsung. 0 rujukan ke fungsi DB MFA di `src/` dan `supabase/functions/`.
- Webhook: `src/features/platform/integrations/Integrations.tsx` memakai `admin_get_webhooks` / `admin_create_webhook` / `admin_get_webhook_logs`.
- Owner: `OwnerDashboard.tsx` memakai `owner_get_*` dan `owner_update_role`/`owner_set_tier`/`owner_toggle_lock`; 0 rujukan ke 4 fungsi owner yang mati.
- HR: `OnboardingWorkflow.tsx` memakai `get_onboarding_tasks`; `DetailPageFactory.tsx` memakai `admin_approve_shift_swap`/`admin_reject_shift_swap`.

## Audit ulang 2026-12-31 (live)

- Dari 62 nama keluarga berisiko di tabel ini, **0 masih ada di live** — semuanya sudah di-DROP (batch 14/migrasi 375 dan batch sebelumnya).
- Dari 24 nama `review25` (setelah 5 nama di-DROP di migrasi 372), **23 sudah tidak ada di live**; hanya `admin_set_role` yang tersisa (`secdef=true`, `auth_exec=false`, 0 rujukan).
- Live saat audit: 431 fungsi public, 303 migrasi (max 380), 202 tabel non-partisi.
- Sisa P3-F14-BZ: **1 nama** `admin_set_role` (role/akses admin, butuh keputusan produk).

## Batas bukti

- SQL dinamis yang menyusun nama fungsi dari variabel tidak terlihat di `prosrc`/`pg_depend`. Ini risiko sisa untuk keluarga Authz, Owner, dan MFA.
- Fungsi `auth_exec=false` berarti `authenticated` tidak bisa memanggilnya; `service_role` masih bisa. Pemanggil edge dengan `service_role` sudah dicek 0.
