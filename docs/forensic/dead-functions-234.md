# 234 fungsi database kategori DEAD-CODE (P3-F14-BZ)

> Sumber: `.agents/logs/audit-46-noexec-2026-10-18.json` (audit P1-POST-HARDENING, 2026-10-18).
> Kriteria: fungsi `public` tanpa `EXECUTE authenticated` dan tanpa rujukan di
> `src/`, `supabase/functions/`, `cron.job`, view/attrdef, maupun body fungsi lain.
> "Guna" di bawah DISIMPULKAN DARI NAMA fungsi, bukan dari dokumentasi — fungsi ini
> tidak punya pemanggil, jadi tidak ada kontrak yang bisa dibaca.
> Keputusan user: **jangan DROP massal**. Daftar ini bahan sesi pembersihan bertahap.
> Total: **234** (triage: A_NEEDS_GRANT 9, B_INTENTIONAL 44, C_DEAD_CODE 234).
>
> **Audit ulang live 2026-12-31:** 431 fungsi public tersisa; 62/62 nama keluarga berisiko sudah tidak ada; 23/24 nama `review25` sudah tidak ada; sisa 1 nama `admin_set_role` (butuh keputusan produk). Lihat `docs/forensic/p3-bz-risky-families-2026-12-11.md` bagian audit ulang.

| # | Fungsi | Argumen | Guna (dari nama) | Bukti 0 rujukan |
|---|---|---|---|---|
| 1 | `activate_license` | `(p_license_key text)` | mengaktifkan license | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 2 | `add_perf_note` | `(p_nrp text, p_type text, p_text text)` | menambah perf note | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 3 | `admin_broadcast_announcement` | `(p_ann_id text)` | RPC admin: broadcast announcement | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 4 | `admin_bulk_approve` | `(p_ids integer[])` | RPC admin: bulk approve | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 5 | `admin_bulk_approve_pending` | `(p_ids integer[])` | RPC admin: bulk approve pending | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 6 | `admin_bulk_reject_pending` | `(p_ids integer[], p_note text)` | RPC admin: bulk reject pending | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 7 | `admin_candidate_pipeline` | `(p_vacancy_id text)` | RPC admin: candidate pipeline | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 8 | `admin_get_certifications` | `()` | RPC admin membaca certifications | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 9 | `admin_get_headcount_plan` | `()` | RPC admin membaca headcount plan | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 10 | `admin_get_kpi_by_division` | `()` | RPC admin membaca kpi by division | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 11 | `admin_get_payroll_secure` | `(p_period text)` | RPC admin membaca payroll secure | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 12 | `admin_get_pending` | `()` | RPC admin membaca pending | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 13 | `admin_get_whistleblower` | `()` | RPC admin membaca whistleblower | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 14 | `admin_logout` | `()` | RPC admin: logout | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 15 | `admin_manage_vacancies` | `(p_action text, p_id text, p_pos text, p_dept text, p_quota integer, p_qual text)` | RPC admin: manage vacancies | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 16 | `admin_pusat_manage_admin` | `(p_action text, p_nrp text, p_role_code text)` | RPC admin: pusat manage admin | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 17 | `admin_reset_mfa` | `(p_nrp text)` | RPC admin: reset mfa | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 18 | `admin_reset_password` | `(p_nrp text)` | RPC admin: reset password | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 19 | `admin_set_role` | `(p_nrp text, p_level integer, p_scope text, p_plan text)` | RPC admin: set role | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 20 | `ai_detect_anomalies` | `()` | analitik AI: detect anomalies | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 21 | `ai_flight_risk` | `(p_nrp text)` | analitik AI: flight risk | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 22 | `ai_summarize_employee` | `(p_nrp text)` | analitik AI: summarize employee | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 23 | `apply_data_retention` | `()` | menerapkan data retention | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 24 | `ask_copilot` | `(p_nrp text, p_question text)` | fungsi ask copilot | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 25 | `authz_get_scope` | `()` | authz helper: get scope | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 26 | `authz_has_role` | `(p_role_code text)` | authz helper: has role | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 27 | `auto_coaching` | `(p_nrp text, p_topic text, p_reason text)` | otomatisasi: coaching | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 28 | `auto_deactivate_expired_pkwt` | `()` | otomatisasi: deactivate expired pkwt | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 29 | `auto_learn` | `(p_nrp text, p_skill_code text)` | otomatisasi: learn | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 30 | `billing_module_enabled` | `(p_module_code text, p_bu_id text)` | billing: module enabled | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 31 | `cache_invalidate` | `(p_pattern text)` | cache: invalidate | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 32 | `calculate_ltifr` | `(p_periode text)` | menghitung ltifr | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 33 | `calculate_preview_data` | `()` | menghitung preview data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 34 | `check_access_` | `(p_nrp text, p_min_level integer, p_min_tier text)` | validasi/cek access | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 35 | `check_action_permission` | `(p_module text, p_action text)` | validasi/cek action permission | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 36 | `check_api_rate_limit` | `(p_key_hash text)` | validasi/cek api rate limit | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 37 | `check_contract_expiry` | `()` | validasi/cek contract expiry | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 38 | `check_mfa_status` | `(p_nrp text)` | validasi/cek mfa status | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 39 | `check_module_entitlement` | `(p_module_code text, p_business_unit_id text)` | validasi/cek module entitlement | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 40 | `check_rate_limit` | `(p_identifier text, p_action text, p_max_count integer, p_window_minutes integer)` | validasi/cek rate limit | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 41 | `check_rate_limit` | `(p_identifier text, p_endpoint text, p_max_requests integer)` | validasi/cek rate limit | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 42 | `cleanup_ai_rate_limits` | `()` | membersihkan data lama (retensi): ai rate limits | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 43 | `cleanup_api_rate_limits` | `()` | membersihkan data lama (retensi): api rate limits | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 44 | `cleanup_circuit_breakers` | `(p_older_than_hours integer)` | membersihkan data lama (retensi): circuit breakers | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 45 | `cleanup_dashboard_cache` | `()` | membersihkan data lama (retensi): dashboard cache | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 46 | `cleanup_expired_cache` | `()` | membersihkan data lama (retensi): expired cache | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 47 | `cleanup_expired_data` | `()` | membersihkan data lama (retensi): expired data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 48 | `complete_onboarding_task` | `(p_task_id integer)` | menyelesaikan onboarding task | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 49 | `create_exit_interview` | `(p_nrp text, p_score integer, p_reason text, p_feedback text)` | membuat exit interview | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 50 | `create_overtime_request` | `(p_nrp text, p_date date, p_hours numeric, p_reason text)` | membuat overtime request | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 51 | `create_reimbursement` | `(p_nrp text, p_travel_id text, p_category text, p_amount numeric)` | membuat reimbursement | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 52 | `create_session` | `(p_nrp text, p_role text, p_role_level integer, p_business_unit text, p_data jsonb, p_ttl_hours integer)` | membuat session | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 53 | `create_shift_swap` | `(p_req text, p_tgt text, p_date date, p_req_shift text, p_tgt_shift text)` | membuat shift swap | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 54 | `create_travel_request` | `(p_nrp text, p_dest text, p_purpose text, p_start date, p_end date, p_cost numeric)` | membuat travel request | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 55 | `create_vendor` | `(p_name text, p_type text, p_contact text, p_email text, p_phone text)` | membuat vendor | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 56 | `create_webhook` | `(p_event text, p_url text, p_secret text)` | membuat webhook | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 57 | `delete_my_data` | `(p_nrp text)` | menghapus my data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 58 | `delete_session` | `(p_token text)` | menghapus session | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 59 | `download_payslip` | `(p_nrp text, p_periode text)` | mengunduh payslip | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 60 | `download_tax_form` | `(p_nrp text, p_year integer)` | mengunduh tax form | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 61 | `encrypt_existing_pii` | `()` | enkripsi: existing pii | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 62 | `export_my_data` | `(p_nrp text)` | mengekspor my data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 63 | `export_sheet` | `(p_sheet text)` | mengekspor sheet | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 64 | `generate_license` | `(p_business_unit_id text, p_tier integer, p_licensee_name text)` | membuat license | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 65 | `generate_narrative` | `(p_tab text, p_nrp text)` | membuat narrative | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 66 | `get_action_center` | `()` | RPC membaca action center | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 67 | `get_active_system_announcements` | `()` | RPC membaca active system announcements | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 68 | `get_ai_tasks` | `()` | RPC membaca ai tasks | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 69 | `get_anomaly_details` | `()` | RPC membaca anomaly details | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 70 | `get_approval_config` | `(p_type text)` | RPC membaca approval config | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 71 | `get_assets` | `(p_category text)` | RPC membaca assets | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 72 | `get_audit_chain` | `()` | RPC membaca audit chain | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 73 | `get_badges` | `(p_nrp text)` | RPC membaca badges | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 74 | `get_badges_leaderboard` | `()` | RPC membaca badges leaderboard | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 75 | `get_benefit_catalog` | `()` | RPC membaca benefit catalog | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 76 | `get_benefit_data` | `(p_nrp text)` | RPC membaca benefit data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 77 | `get_bu_tier` | `(p_business_unit_id text)` | RPC membaca bu tier | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 78 | `get_budget_allocation` | `(p_year integer)` | RPC membaca budget allocation | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 79 | `get_calendar_holidays` | `(p_year integer)` | RPC membaca calendar holidays | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 80 | `get_capability_gap` | `(p_nrp text)` | RPC membaca capability gap | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 81 | `get_ceo_command_data` | `()` | RPC membaca ceo command data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 82 | `get_ceo_command_data` | `(p_nrp text)` | RPC membaca ceo command data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 83 | `get_ceo_email` | `()` | RPC membaca ceo email | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 84 | `get_certifications` | `(p_nrp text)` | RPC membaca certifications | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 85 | `get_coaching_catalog` | `()` | RPC membaca coaching catalog | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 86 | `get_compensation_intelligence` | `(p_nrp text)` | RPC membaca compensation intelligence | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 87 | `get_competency_matrix` | `()` | RPC membaca competency matrix | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 88 | `get_compliance_catalog` | `()` | RPC membaca compliance catalog | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 89 | `get_compliance_rate` | `(p_divisi text)` | RPC membaca compliance rate | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 90 | `get_config_value` | `(p_category text, p_key text)` | RPC membaca config value | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 91 | `get_continuous_performance` | `(p_nrp text)` | RPC membaca continuous performance | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 92 | `get_conversation_stats` | `()` | RPC membaca conversation stats | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 93 | `get_corporate_licenses` | `()` | RPC membaca corporate licenses | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 94 | `get_cost_per_unit` | `()` | RPC membaca cost per unit | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 95 | `get_dashboard_cached` | `()` | RPC membaca dashboard cached | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 96 | `get_dashboard_data` | `()` | RPC membaca dashboard data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 97 | `get_disciplinary_records` | `()` | RPC membaca disciplinary records | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 98 | `get_document_types` | `()` | RPC membaca document types | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 99 | `get_edp_data` | `(p_nrp text)` | RPC membaca edp data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 100 | `get_emergency_procedures` | `()` | RPC membaca emergency procedures | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 101 | `get_employee_custom_fields` | `(p_nrp text)` | RPC membaca employee custom fields | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 102 | `get_employee_documents` | `(p_nrp text)` | RPC membaca employee documents | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 103 | `get_employee_mutations` | `(p_nrp text)` | RPC membaca employee mutations | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 104 | `get_employee_pii` | `(p_nrp text)` | RPC membaca employee pii | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 105 | `get_enps_score` | `()` | RPC membaca enps score | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 106 | `get_equipment_util` | `(p_machine text, p_from date, p_to date)` | RPC membaca equipment util | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 107 | `get_estate_field` | `(p_date date)` | RPC membaca estate field | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 108 | `get_estate_harvest` | `(p_date date)` | RPC membaca estate harvest | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 109 | `get_estate_irrigation` | `(p_date date)` | RPC membaca estate irrigation | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 110 | `get_estate_nursery` | `(p_page integer, p_limit integer)` | RPC membaca estate nursery | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 111 | `get_estate_transport` | `(p_date date)` | RPC membaca estate transport | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 112 | `get_estate_yield` | `(p_month text)` | RPC membaca estate yield | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 113 | `get_executive_brief` | `()` | RPC membaca executive brief | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 114 | `get_exit_interviews` | `(p_nrp text)` | RPC membaca exit interviews | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 115 | `get_final_settlement` | `(p_nrp text)` | RPC membaca final settlement | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 116 | `get_financial_stats` | `()` | RPC membaca financial stats | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 117 | `get_financial_trend` | `()` | RPC membaca financial trend | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 118 | `get_flight_risk_details` | `()` | RPC membaca flight risk details | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 119 | `get_headcount_plans` | `(p_year integer)` | RPC membaca headcount plans | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 120 | `get_hr_command_data` | `()` | RPC membaca hr command data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 121 | `get_hr_leave` | `(p_nrp text)` | RPC membaca hr leave | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 122 | `get_hr_overtime` | `(p_nrp text)` | RPC membaca hr overtime | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 123 | `get_hr_payroll` | `(p_nrp text)` | RPC membaca hr payroll | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 124 | `get_irrigation_data` | `()` | RPC membaca irrigation data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 125 | `get_kpi_calc_log` | `()` | RPC membaca kpi calc log | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 126 | `get_kpi_calc_log_all` | `()` | RPC membaca kpi calc log all | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 127 | `get_kpi_config_all` | `()` | RPC membaca kpi config all | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 128 | `get_learning_recommendations` | `(p_nrp text)` | RPC membaca learning recommendations | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 129 | `get_legal_documents` | `()` | RPC membaca legal documents | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 130 | `get_manager_command_data` | `(p_nrp text)` | RPC membaca manager command data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 131 | `get_master_data` | `()` | RPC membaca master data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 132 | `get_mill_boiler` | `(p_date date)` | RPC membaca mill boiler | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 133 | `get_mill_breakdown` | `(p_page integer, p_limit integer)` | RPC membaca mill breakdown | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 134 | `get_mill_maintenance` | `(p_page integer, p_limit integer)` | RPC membaca mill maintenance | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 135 | `get_mill_packing` | `(p_date date)` | RPC membaca mill packing | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 136 | `get_mill_press` | `(p_date date)` | RPC membaca mill press | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 137 | `get_mill_qc` | `(p_date date)` | RPC membaca mill qc | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 138 | `get_mill_shift` | `(p_date date)` | RPC membaca mill shift | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 139 | `get_mill_summary` | `()` | RPC membaca mill summary | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 140 | `get_mining_equipment` | `(p_page integer, p_limit integer)` | RPC membaca mining equipment | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 141 | `get_mining_fatigue` | `(p_page integer, p_limit integer)` | RPC membaca mining fatigue | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 142 | `get_mining_fuel` | `(p_date date)` | RPC membaca mining fuel | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 143 | `get_mining_jsa` | `(p_page integer, p_limit integer)` | RPC membaca mining jsa | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 144 | `get_mining_production` | `(p_date date)` | RPC membaca mining production | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 145 | `get_mining_safety` | `(p_date date)` | RPC membaca mining safety | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 146 | `get_mining_simper` | `(p_page integer, p_limit integer)` | RPC membaca mining simper | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 147 | `get_monthly_snapshot_trend` | `(p_divisi text)` | RPC membaca monthly snapshot trend | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 148 | `get_my_admin_modules` | `(p_nrp text)` | RPC membaca my admin modules | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 149 | `get_my_compensation_intelligence` | `(p_nrp text)` | RPC membaca my compensation intelligence | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 150 | `get_my_consents` | `(p_nrp text)` | RPC membaca my consents | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 151 | `get_my_continuous_performance` | `(p_nrp text)` | RPC membaca my continuous performance | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 152 | `get_my_documents` | `(p_nrp text)` | RPC membaca my documents | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 153 | `get_my_letters` | `(p_nrp text)` | RPC membaca my letters | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 154 | `get_my_pending_syncs` | `()` | RPC membaca my pending syncs | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 155 | `get_my_plan` | `(p_nrp text)` | RPC membaca my plan | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 156 | `get_my_reimbursements` | `(p_nrp text)` | RPC membaca my reimbursements | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 157 | `get_my_requests` | `(p_nrp text)` | RPC membaca my requests | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 158 | `get_my_role` | `(p_nrp text)` | RPC membaca my role | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 159 | `get_my_tasks` | `(p_nrp text)` | RPC membaca my tasks | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 160 | `get_my_training_requests` | `(p_nrp text)` | RPC membaca my training requests | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 161 | `get_my_travels` | `(p_nrp text)` | RPC membaca my travels | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 162 | `get_near_miss_data` | `(p_nrp text)` | RPC membaca near miss data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 163 | `get_penalty_matrix` | `()` | RPC membaca penalty matrix | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 164 | `get_pending_approvals` | `(p_approver_nrp text)` | RPC membaca pending approvals | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 165 | `get_people_search` | `(p_query text)` | RPC membaca people search | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 166 | `get_plantation_harvest` | `(p_nrp text, p_from date, p_to date)` | RPC membaca plantation harvest | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 167 | `get_preview_data` | `(p_section text)` | RPC membaca preview data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 168 | `get_production_output` | `(p_nrp text, p_from date, p_to date)` | RPC membaca production output | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 169 | `get_realtime_alerts` | `()` | RPC membaca realtime alerts | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 170 | `get_realtime_notifications` | `(p_nrp text, p_since timestamp with time zone)` | RPC membaca realtime notifications | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 171 | `get_referrals` | `(p_nrp text)` | RPC membaca referrals | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 172 | `get_safety_summary` | `()` | RPC membaca safety summary | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 173 | `get_salary_adjustments` | `()` | RPC membaca salary adjustments | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 174 | `get_shift_swaps` | `(p_nrp text)` | RPC membaca shift swaps | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 175 | `get_subtree_data` | `(p_nrp text)` | RPC membaca subtree data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 176 | `get_succession_matrix` | `()` | RPC membaca succession matrix | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 177 | `get_tier_pricing` | `()` | RPC membaca tier pricing | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 178 | `get_timesheets` | `(p_nrp text)` | RPC membaca timesheets | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 179 | `get_training_catalog` | `()` | RPC membaca training catalog | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 180 | `get_travel_requests` | `(p_nrp text)` | RPC membaca travel requests | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 181 | `get_turnover_data` | `()` | RPC membaca turnover data | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 182 | `get_user_bu_id` | `()` | RPC membaca user bu id | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 183 | `get_vacancy_list` | `()` | RPC membaca vacancy list | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 184 | `get_work_schedule` | `(p_divisi text)` | RPC membaca work schedule | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 185 | `get_worker_capability` | `(p_nrp text)` | RPC membaca worker capability | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 186 | `get_worker_career` | `(p_nrp text)` | RPC membaca worker career | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 187 | `get_worker_exit` | `(p_nrp text)` | RPC membaca worker exit | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 188 | `get_worker_medical` | `(p_nrp text)` | RPC membaca worker medical | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 189 | `get_worker_notifications` | `(p_nrp text)` | RPC membaca worker notifications | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 190 | `get_worker_relations` | `(p_nrp text)` | RPC membaca worker relations | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 191 | `get_worker_skills` | `(p_nrp text)` | RPC membaca worker skills | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 192 | `get_workforce_health_score` | `()` | RPC membaca workforce health score | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 193 | `grant_consent` | `(p_nrp text, p_type text, p_given boolean)` | memberi akses: consent | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 194 | `list_vendors` | `()` | RPC mendaftar vendors | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 195 | `list_webhooks` | `()` | RPC mendaftar webhooks | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 196 | `log_access_denial` | `(p_rpc text, p_reason text)` | mencatat log access denial | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 197 | `log_conversation` | `(p_user_id uuid, p_user_message text, p_assistant_message text, p_context text, p_tokens_used integer, p_documents_used integer)` | mencatat log conversation | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 198 | `log_simulation_event` | `(p_event_type text, p_payload jsonb)` | mencatat log simulation event | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 199 | `match_documents` | `(query_embedding vector, match_count integer, filter_context text)` | mencocokkan documents | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 200 | `mfa_check_status` | `(p_nrp text)` | MFA: check status | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 201 | `mfa_disable` | `(p_nrp text, p_code text)` | MFA: disable | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 202 | `mfa_enroll` | `(p_nrp text, p_label text)` | MFA: enroll | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 203 | `mfa_verify_and_activate` | `(p_nrp text, p_factor_id text, p_code text)` | MFA: verify and activate | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 204 | `offline_sync_push` | `(p_payload jsonb)` | mode offline: sync push | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 205 | `owner_create_changelog` | `(p_version text, p_title text, p_description text, p_changes jsonb)` | khusus owner: create changelog | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 206 | `owner_delete_admin_role` | `(p_role_id integer)` | khusus owner: delete admin role | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 207 | `owner_logout` | `()` | khusus owner: logout | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 208 | `owner_override_context` | `(p_admin_action text, p_module text, p_record_id text)` | khusus owner: override context | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 209 | `owner_update_employee` | `(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer)` | khusus owner: update employee | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 210 | `record_failure` | `(p_identifier text, p_endpoint text, p_threshold integer, p_cooldown_seconds integer)` | mencatat failure | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 211 | `record_login_attempt` | `(p_identifier text, p_attempt_type text, p_success boolean, p_ip_address text, p_user_agent text)` | mencatat login attempt | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 212 | `request_letter` | `(p_nrp text, p_type text, p_purpose text, p_notes text)` | mengajukan letter | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 213 | `request_password_reset` | `(p_nrp text)` | mengajukan password reset | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 214 | `request_shift_swap` | `(p_requester text, p_target text, p_req_date date, p_target_date date)` | mengajukan shift swap | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 215 | `request_training` | `(p_nrp text, p_code text, p_reason text)` | mengajukan training | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 216 | `reset_circuit_breaker` | `(p_identifier text, p_endpoint text)` | mereset circuit breaker | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 217 | `run_monthly_intelligence` | `()` | menjalankan monthly intelligence | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 218 | `run_workforce_simulation` | `(p_years integer, p_pct numeric, p_division text)` | menjalankan workforce simulation | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 219 | `send_recognition` | `(p_to_nrp text, p_message text, p_badge text)` | mengirim recognition | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 220 | `submit_exit_interview` | `(p_nrp text, p_score integer, p_reason text, p_feedback text)` | mengirim exit interview | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 221 | `submit_referral` | `(p_nrp text, p_name text, p_email text, p_position text)` | mengirim referral | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 222 | `submit_reimbursement` | `(p_nrp text, p_category text, p_amount numeric, p_description text, p_receipt_url text)` | mengirim reimbursement | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 223 | `submit_resignation` | `(p_nrp text, p_resign_date date, p_last_work_date date, p_reason text, p_notes text)` | mengirim resignation | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 224 | `submit_survey_response` | `(p_survey_id text, p_nrp text, p_score integer, p_response text)` | mengirim survey response | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 225 | `submit_travel_request` | `(p_nrp text, p_destination text, p_purpose text, p_start_date date, p_end_date date, p_estimated_cost numeric)` | mengirim travel request | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 226 | `submit_voice` | `(p_type text, p_nrp text, p_title text, p_details text, p_anonymous boolean)` | mengirim voice | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 227 | `tier_msg_` | `(p_feature text, p_min_tier text)` | tier: msg | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 228 | `trigger_webhook` | `(p_event text, p_payload jsonb)` | memicu webhook | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 229 | `update_ai_task_status` | `(p_id text, p_status text)` | memperbarui ai task status | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 230 | `update_company_config_bulk` | `(p_updates jsonb)` | memperbarui company config bulk | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 231 | `upload_document` | `(p_nrp text, p_doc_type text, p_doc_name text, p_file_url text)` | mengunggah document | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 232 | `upsert_document` | `(p_title text, p_content text, p_context text, p_embedding vector, p_metadata jsonb)` | menulis (upsert) document | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 233 | `validate_license` | `(p_business_unit_id text)` | memvalidasi license | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
| 234 | `validate_session` | `(p_token text)` | memvalidasi session | 0 hit src/ · 0 edge · 0 cron · 0 view · 0 pemanggil fungsi |
