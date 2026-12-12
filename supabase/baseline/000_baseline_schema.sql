-- ================================================================
-- BASELINE SKEMA — di-generate dari DB live
-- ================================================================
--
-- Sumber     : DB live (host, project ref & password sengaja TIDAK ditulis)
-- Generator  : supabase/scripts/generate-baseline.mjs (FULL)
-- Objek      : 202 tabel, 409 fungsi, 1 view,
--               92 sequence, trigger/policy sesuai tabel
--
-- JANGAN disunting tangan. Regenerate dengan generator di atas.
--
-- URUTAN PASANG (lihat supabase/baseline/README.md):
--   1. Buat project Supabase kosong (region sesuai keputusan user).
--   2. Jalankan berkas ini sebagai role `postgres`.
--   3. Tandai migrasi 000–228 sebagai sudah diterapkan di `schema_migrations`
--      (supaya migrasi BARU (>228) berjalan incremental, bukan mengulang).
--
-- CATATAN PENTING
--   * Berkas ini menggantikan replay 000–228 karena rangkaian migrasi repo
--     BUKAN histori utuh (79 nomor versi tanpa berkas — AGENTS.md §5.8 SQL-10)
--     dan 23 tabel + 14 fungsi live tidak punya sumber migrasi (SQL-02).
--   * hr_attendance kini TABEL BIASA (SQL-08, migrasi 240: drop
--     hr_attendance_partitioned + ensure_attendance_partitions), jadi tidak ada
--     blok partisi dinamis di baseline — generator tidak lagi memanggilnya.
--   * Schema/objek milik Supabase (`auth`, `storage`, `vault`, role
--     anon/authenticated/service_role) TIDAK dibuat di sini — sudah disediakan
--     platform. RLS memakai `auth.uid()` dari sana.

set client_min_messages = warning;
-- check_function_bodies = off: badan fungsi diperiksa saat DIPANGGIL, bukan saat
-- dibuat. Tanpa ini, urutan pembuatan menjadi rapuh: fungsi LANGUAGE sql
-- yang membaca objek yang belum dibuat akan menggagalkan seluruh instalasi.
-- Isi fungsi berasal dari DB live yang sudah terbukti jalan; kebenaran hasil
-- instalasi diverifikasi dengan membandingkan metrik + ACL ke DB live.
set check_function_bodies = off;

-- ── EXTENSIONS ──────────────────────────────────────────────────
-- Schema `extensions` disediakan platform Supabase; dibuat di sini agar
-- baseline tetap bisa dipasang pada project yang belum memilikinya.
CREATE SCHEMA IF NOT EXISTS extensions;
-- Tiap extension dibungkus exception-handler. Bila platform tidak mengizinkan
-- (mis. pg_cron hanya bisa dibuat di database `postgres`, atau tier tanpa
-- extension itu), instalasi LANJUT dengan WARNING — tidak menggagalkan seluruh
-- baseline. Aktifkan manual lewat Dashboard → Database → Extensions bila perlu.
DO $$ BEGIN
  CREATE EXTENSION IF NOT EXISTS pg_cron WITH SCHEMA pg_catalog;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'extension pg_cron dilewati: %', SQLERRM;
END $$;
DO $$ BEGIN
  CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'extension pg_stat_statements dilewati: %', SQLERRM;
END $$;
DO $$ BEGIN
  CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'extension pgcrypto dilewati: %', SQLERRM;
END $$;
DO $$ BEGIN
  CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'extension uuid-ossp dilewati: %', SQLERRM;
END $$;
DO $$ BEGIN
  CREATE EXTENSION IF NOT EXISTS vector;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'extension vector dilewati: %', SQLERRM;
END $$;
-- (dikelola platform, tidak dibuat di sini: supabase_vault)

-- ── SEQUENCES ───────────────────────────────────────────────────
CREATE SEQUENCE IF NOT EXISTS public.active_sessions_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.admin_division_access_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.admin_roles_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.ai_rate_limits_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.api_keys_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.api_rate_limits_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.approval_config_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.asset_assignments_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.audit_chain_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.audit_log_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.bu_divisions_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.bu_subscription_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.budget_allocation_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.daftar_baru_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.dashboard_cache_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.dispatch_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.emergency_procedures_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.employee_custom_fields_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.employee_custom_values_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.employee_mutations_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.external_notification_logs_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.external_notifications_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.fatigue_data_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.harvest_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.headcount_plans_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_attendance_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_audit_chain_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_capability_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_coaching_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_competency_matrix_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_critical_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_engagement_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_equipment_util_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_exit_clearance_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_finance_kpi_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_kpi_calc_log_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_kpi_config_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_learning_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_leave_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_medical_checkup_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_monthly_snapshot_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_okr_results_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_okrs_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_payroll_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_penalty_matrix_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_performance_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_plantation_harvest_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_position_skills_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_production_daily_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_production_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_relations_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_requests_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_safety_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_safety_incidents_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_shift_swaps_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_succession_matrix_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_survey_responses_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_surveys_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.hr_task_board_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.irrigation_blocks_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.login_attempts_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.master_divisions_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.master_employment_status_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.master_job_levels_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.master_locations_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.master_positions_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.mill_boiler_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.mill_breakdowns_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.mill_maintenance_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.mill_packing_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.mill_press_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.mill_qc_results_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.nursery_blocks_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.offboarding_checklist_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.performance_notes_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.permission_set_items_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.production_daily_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.push_subscriptions_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.rate_limits_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.role_permission_sets_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.schema_migrations_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.shift_assignments_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.simulation_logs_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.sso_providers_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.system_owner_identity_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.timesheets_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.user_consents_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.user_role_assignments_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.validation_rules_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.webhook_configs_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 9223372036854775807 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.webhook_logs_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;
CREATE SEQUENCE IF NOT EXISTS public.workforce_simulations_id_seq AS bigint START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 2147483647 CACHE 1 NO CYCLE;

-- ── TABLES ──────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.active_sessions (
  id integer DEFAULT nextval('active_sessions_id_seq'::regclass) NOT NULL,
  auth_id uuid NOT NULL,
  nrp text NOT NULL,
  session_id text NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  last_active timestamp with time zone DEFAULT now(),
  ip_address text,
  user_agent text
);

CREATE TABLE IF NOT EXISTS public.admin_division_access (
  id integer DEFAULT nextval('admin_division_access_id_seq'::regclass) NOT NULL,
  role text NOT NULL,
  module_key text NOT NULL,
  module_label text NOT NULL
);

CREATE TABLE IF NOT EXISTS public.admin_roles (
  id integer DEFAULT nextval('admin_roles_id_seq'::regclass) NOT NULL,
  role_code text NOT NULL,
  role_name text NOT NULL,
  scope_type text NOT NULL,
  scope_id text,
  permissions jsonb DEFAULT '[]'::jsonb,
  can_manage_users boolean DEFAULT false,
  can_manage_modules boolean DEFAULT false,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  created_by text
);

CREATE TABLE IF NOT EXISTS public.ai_conversations (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid,
  user_message text NOT NULL,
  assistant_message text NOT NULL,
  context text DEFAULT 'general'::text,
  tokens_used integer DEFAULT 0,
  documents_used integer DEFAULT 0,
  feedback smallint,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_documents (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  title text NOT NULL,
  content text NOT NULL,
  context text DEFAULT 'general'::text NOT NULL,
  category text,
  embedding vector(1536),
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ai_rate_limits (
  id integer DEFAULT nextval('ai_rate_limits_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  query_date date DEFAULT CURRENT_DATE,
  query_count integer DEFAULT 1,
  tokens_used bigint DEFAULT 0,
  created_at timestamp with time zone DEFAULT now(),
  role_level integer DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.announcements (
  id text NOT NULL,
  title text NOT NULL,
  message text,
  priority text DEFAULT 'NORMAL'::text,
  target_audience text DEFAULT 'ALL'::text,
  expiry_date date,
  created_by text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.api_keys (
  id integer DEFAULT nextval('api_keys_id_seq'::regclass) NOT NULL,
  key_name text NOT NULL,
  key_hash text NOT NULL,
  owner_nrp text,
  scope text DEFAULT 'read'::text,
  is_active boolean DEFAULT true,
  rate_limit_per_minute integer DEFAULT 60,
  rate_limit_per_hour integer DEFAULT 1000,
  created_at timestamp with time zone DEFAULT now(),
  expires_at timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.api_rate_limits (
  id integer DEFAULT nextval('api_rate_limits_id_seq'::regclass) NOT NULL,
  api_key_id integer,
  window_start timestamp with time zone DEFAULT date_trunc('minute'::text, now()) NOT NULL,
  request_count integer DEFAULT 1
);

CREATE TABLE IF NOT EXISTS public.approval_config (
  id integer DEFAULT nextval('approval_config_id_seq'::regclass) NOT NULL,
  request_type text NOT NULL,
  min_days integer DEFAULT 0,
  required_approvers integer DEFAULT 1,
  required_level integer DEFAULT 2,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.asset_assignments (
  id integer DEFAULT nextval('asset_assignments_id_seq'::regclass) NOT NULL,
  asset_id text,
  nrp text,
  checkout_date date,
  checkin_date date,
  condition_out text DEFAULT 'GOOD'::text,
  condition_in text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.assets (
  id text NOT NULL,
  asset_name text NOT NULL,
  category text,
  serial_number text,
  location text,
  status text DEFAULT 'AVAILABLE'::text,
  assigned_to text,
  purchase_date date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.audit_chain (
  id integer DEFAULT nextval('audit_chain_id_seq'::regclass) NOT NULL,
  prev_hash text,
  log_hash text,
  actor text,
  action text,
  detail text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.audit_log (
  id integer DEFAULT nextval('audit_log_id_seq'::regclass) NOT NULL,
  timestamp timestamp with time zone DEFAULT now(),
  actor text,
  action text,
  detail text,
  message text,
  prev_hash text,
  row_hash text
);

CREATE TABLE IF NOT EXISTS public.audit_log_owner (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  owner_nrp text NOT NULL,
  action text NOT NULL,
  target_type text NOT NULL,
  target_id text,
  old_value jsonb,
  new_value jsonb,
  ip_address text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.auth_testing_override (
  id integer GENERATED ALWAYS AS IDENTITY NOT NULL,
  nrp text NOT NULL,
  mfa_bypass boolean DEFAULT false NOT NULL,
  otp_bypass boolean DEFAULT false NOT NULL,
  updated_by_owner uuid NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.badges (
  id text NOT NULL,
  nrp text,
  badge_name text NOT NULL,
  badge_type text,
  points integer DEFAULT 0,
  awarded_date date DEFAULT CURRENT_DATE,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.branding (
  id text DEFAULT 'main'::text NOT NULL,
  company_name text DEFAULT 'insightWOS'::text,
  tagline text DEFAULT 'Workforce Intelligence Platform'::text,
  logo_url text,
  logo_dark_url text,
  primary_color text DEFAULT '#3b82f6'::text,
  favicon_url text,
  updated_at timestamp with time zone DEFAULT now(),
  updated_by text
);

CREATE TABLE IF NOT EXISTS public.bu_divisions (
  id integer DEFAULT nextval('bu_divisions_id_seq'::regclass) NOT NULL,
  business_unit text NOT NULL,
  division_code text NOT NULL,
  division_name text NOT NULL,
  description text,
  head_nrp text,
  status text DEFAULT 'ACTIVE'::text,
  effective_from date DEFAULT CURRENT_DATE,
  effective_to date,
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.bu_subscription (
  id integer DEFAULT nextval('bu_subscription_id_seq'::regclass) NOT NULL,
  bu_id text NOT NULL,
  plan text DEFAULT 'FREE'::text NOT NULL,
  enabled_modules text[] DEFAULT ARRAY[]::text[],
  activated_at timestamp with time zone DEFAULT now(),
  expires_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.budget_allocation (
  id integer DEFAULT nextval('budget_allocation_id_seq'::regclass) NOT NULL,
  divisi text,
  year integer,
  gaji_budget numeric(15,2) DEFAULT 0,
  training_budget numeric(15,2) DEFAULT 0,
  operational_budget numeric(15,2) DEFAULT 0,
  actual_gaji numeric(15,2) DEFAULT 0,
  actual_training numeric(15,2) DEFAULT 0,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.business_unit_modules (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text NOT NULL,
  module_code text NOT NULL,
  is_enabled boolean DEFAULT false,
  toggled_by text,
  toggled_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.business_units (
  id text NOT NULL,
  unit_code text NOT NULL,
  unit_name text NOT NULL,
  description text,
  is_active boolean DEFAULT true,
  effective_from date DEFAULT CURRENT_DATE,
  effective_to date,
  tier integer DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.candidate_pipeline (
  id text NOT NULL,
  vacancy_id text,
  nrp text,
  nama text,
  email text,
  stage text DEFAULT 'APPLIED'::text,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.certifications (
  id text NOT NULL,
  nrp text,
  cert_name text NOT NULL,
  issuer text,
  issue_date date,
  expiry_date date,
  status text DEFAULT 'ACTIVE'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.circuit_breaker (
  identifier text NOT NULL,
  endpoint text NOT NULL,
  state text DEFAULT 'CLOSED'::text NOT NULL,
  request_count integer DEFAULT 0 NOT NULL,
  window_start timestamp with time zone DEFAULT now() NOT NULL,
  failure_count integer DEFAULT 0 NOT NULL,
  opened_at timestamp with time zone,
  last_failure_at timestamp with time zone,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.company_config (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  category_id text NOT NULL,
  config_key text NOT NULL,
  config_value jsonb NOT NULL,
  data_type text NOT NULL,
  label text NOT NULL,
  description text,
  min_value numeric,
  max_value numeric,
  options jsonb,
  is_system boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.company_licenses (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  business_unit_id text NOT NULL,
  tier integer NOT NULL,
  licensee_name text,
  license_key_hash text NOT NULL,
  license_key_tail text NOT NULL,
  meta jsonb,
  status text DEFAULT 'ACTIVE'::text NOT NULL,
  is_active boolean DEFAULT true NOT NULL,
  activated_at timestamp with time zone,
  last_verified_at timestamp with time zone,
  created_by text,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.config_categories (
  id text NOT NULL,
  name text NOT NULL,
  description text,
  icon text,
  sort_order integer DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.corporate_licenses (
  id text NOT NULL,
  license_name text NOT NULL,
  license_number text,
  issuer text,
  issue_date date,
  expiry_date date,
  status text DEFAULT 'ACTIVE'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.daftar_baru (
  id integer DEFAULT nextval('daftar_baru_id_seq'::regclass) NOT NULL,
  nrp text,
  nik text,
  nama text,
  email text,
  divisi text,
  posisi text,
  status_kerja text,
  password_hash text,
  salt text,
  status text DEFAULT 'PENDING'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.dashboard_cache (
  id integer DEFAULT nextval('dashboard_cache_id_seq'::regclass) NOT NULL,
  cache_key text NOT NULL,
  cache_data jsonb NOT NULL,
  cached_at timestamp with time zone DEFAULT now(),
  ttl_seconds integer DEFAULT 300,
  hit_count integer DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.data_cache (
  key text NOT NULL,
  value jsonb NOT NULL,
  expires_at timestamp with time zone,
  hit_count integer DEFAULT 0 NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.data_retention_rules (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  table_name text NOT NULL,
  retention_days integer DEFAULT 90,
  archive_enabled boolean DEFAULT false,
  last_cleanup timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.disciplinary_records (
  id text NOT NULL,
  nrp text,
  sp_level text DEFAULT 'SP1'::text,
  reason text,
  issued_date date,
  issued_by text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.emergency_procedures (
  id integer DEFAULT nextval('emergency_procedures_id_seq'::regclass) NOT NULL,
  code text NOT NULL,
  title text NOT NULL,
  category text DEFAULT 'SAFETY'::text,
  severity text DEFAULT 'HIGH'::text,
  steps text,
  contact text,
  last_drill date,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.employee_custom_fields (
  id integer DEFAULT nextval('employee_custom_fields_id_seq'::regclass) NOT NULL,
  business_id text NOT NULL,
  field_key text NOT NULL,
  field_label text NOT NULL,
  field_type text DEFAULT 'text'::text NOT NULL,
  options jsonb,
  is_required boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.employee_custom_values (
  id integer DEFAULT nextval('employee_custom_values_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  field_id integer NOT NULL,
  value text,
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.employee_documents (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  nrp text NOT NULL,
  doc_type text NOT NULL,
  doc_name text NOT NULL,
  file_url text NOT NULL,
  file_size integer,
  mime_type text,
  status text DEFAULT 'ACTIVE'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.employee_mutations (
  id integer DEFAULT nextval('employee_mutations_id_seq'::regclass) NOT NULL,
  nrp text,
  from_position text,
  to_position text,
  effective_date date,
  reason text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.employees_core (
  nrp text NOT NULL,
  employee_id text,
  nik text,
  nama text NOT NULL,
  email text,
  divisi text,
  posisi text,
  status_kerja text,
  business_unit text,
  business_unit_id text,
  site_id text,
  role_level integer DEFAULT 0,
  auth_id uuid,
  is_active boolean DEFAULT true,
  jabatan text,
  divisi_code text,
  position_code text,
  level_jabatan text,
  tanggal_masuk date,
  contract_end_date date,
  resign_date date,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  lokasi_penempatan text,
  updated_by text,
  status_kerja_internal text
);

CREATE TABLE IF NOT EXISTS public.employees_extended (
  nrp text NOT NULL,
  tanggal_lahir date,
  jenis_kelamin text,
  alamat text,
  no_hp text,
  nik_encrypted bytea,
  npwp_encrypted bytea,
  alamat_encrypted bytea,
  no_hp_encrypted bytea,
  kk text,
  npwp text,
  tempat_lahir text,
  golongan_darah text,
  alamat_domisili text,
  darurat_nama text,
  darurat_hubungan text,
  darurat_no_hp text,
  status_pernikahan text,
  jumlah_tanggungan integer,
  status_ptkp text,
  nama_pasangan text,
  nik_pasangan text,
  nama_anak1 text,
  tgl_lahir_anak1 date,
  nik_anak1 text,
  nama_anak2 text,
  tgl_lahir_anak2 date,
  nik_anak2 text,
  nama_anak3 text,
  tgl_lahir_anak3 date,
  nik_anak3 text,
  jurusan text,
  institusi text,
  tahun_lulus integer,
  sertifikasi_pekerja text,
  masa_berlaku_sertifikasi date,
  ukuran_baju text,
  ukuran_celana integer,
  ukuran_sepatu integer,
  agama text,
  media_sosial jsonb,
  jenjang_pendidikan text,
  no_bpjs_kesehatan text,
  no_bpjs_ketenagakerjaan text,
  riwayat_penyakit text,
  komorbid text,
  alergi text,
  nama_bank text,
  no_rekening text,
  nama_rekening text
);

CREATE TABLE IF NOT EXISTS public.estate_blocks (
  id text NOT NULL,
  block_name text NOT NULL,
  area_hectare numeric(10,2),
  terrain text,
  division text,
  status text DEFAULT 'ACTIVE'::text,
  created_at timestamp with time zone DEFAULT now(),
  business_unit_id text
);

CREATE TABLE IF NOT EXISTS public.estate_field (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  activity_type text,
  block_name text,
  worker_count integer DEFAULT 0,
  description text,
  supervisor_nama text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.estate_harvest (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  block_name text,
  tonnage numeric DEFAULT 0,
  harvester_nrp text,
  harvester_nama text,
  quality text,
  status text DEFAULT 'RECORDED'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.estate_irrigation (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  block_name text,
  water_level numeric DEFAULT 0,
  ph_level numeric DEFAULT 7,
  status text DEFAULT 'NORMAL'::text,
  operator_nama text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.estate_nursery (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  nursery_name text,
  seedling_type text,
  quantity integer DEFAULT 0,
  age_weeks integer DEFAULT 0,
  health_status text DEFAULT 'GOOD'::text,
  target_date date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.estate_transport (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  vehicle_code text,
  driver_nama text,
  tonnage numeric DEFAULT 0,
  origin text,
  destination text,
  status text DEFAULT 'IN_TRANSIT'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.estate_yield (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  month text,
  block_name text,
  actual_tonnage numeric DEFAULT 0,
  target_tonnage numeric DEFAULT 0,
  achievement_pct numeric DEFAULT 0,
  status text DEFAULT 'ON_TRACK'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.exit_interviews (
  id text NOT NULL,
  nrp text,
  satisfaction_score integer,
  reason text,
  feedback text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.external_notification_logs (
  id bigint DEFAULT nextval('external_notification_logs_id_seq'::regclass) NOT NULL,
  channel text NOT NULL,
  event text NOT NULL,
  payload jsonb,
  success boolean DEFAULT false,
  error_message text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.external_notifications (
  id bigint DEFAULT nextval('external_notifications_id_seq'::regclass) NOT NULL,
  channel text NOT NULL,
  webhook_url text NOT NULL,
  event_types text[] DEFAULT '{}'::text[] NOT NULL,
  active boolean DEFAULT true,
  last_sent_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.facility_requests (
  id text NOT NULL,
  nrp text,
  facility_type text,
  description text,
  priority text DEFAULT 'NORMAL'::text,
  status text DEFAULT 'PENDING'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.fatigue_data (
  id integer DEFAULT nextval('fatigue_data_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  nama text NOT NULL,
  shift text DEFAULT 'Pagi'::text NOT NULL,
  hours_worked numeric DEFAULT 0 NOT NULL,
  hours_rest numeric DEFAULT 8 NOT NULL,
  fatigue_level text DEFAULT 'LOW'::text NOT NULL,
  status text DEFAULT 'FIT'::text NOT NULL,
  last_check text,
  business_unit_id text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.feature_flags (
  name text NOT NULL,
  enabled boolean DEFAULT true,
  description text,
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.final_settlements (
  id text NOT NULL,
  nrp text,
  sisa_cuti_paid numeric(15,2) DEFAULT 0,
  thr_prorata numeric(15,2) DEFAULT 0,
  pesangon numeric(15,2) DEFAULT 0,
  total_settlement numeric(15,2) DEFAULT 0,
  status text DEFAULT 'CALCULATED'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.forum_posts (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  nrp text NOT NULL,
  title text NOT NULL,
  content text NOT NULL,
  category text DEFAULT 'Umum'::text,
  replies_count integer DEFAULT 0,
  likes_count integer DEFAULT 0,
  pinned boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.forum_replies (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  post_id uuid,
  nrp text NOT NULL,
  content text NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.harvest_records (
  id text DEFAULT ('HVT-'::text || lpad((nextval('harvest_seq'::regclass))::text, 3, '0'::text)) NOT NULL,
  block text NOT NULL,
  harvest_date date DEFAULT CURRENT_DATE NOT NULL,
  weight_kg numeric(10,2) NOT NULL,
  ripe_pct numeric(5,1),
  worker_nrp text,
  quality text DEFAULT 'A'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.headcount_plans (
  id integer DEFAULT nextval('headcount_plans_id_seq'::regclass) NOT NULL,
  divisi text,
  year integer,
  quarter integer,
  planned_hc integer DEFAULT 0,
  actual_hc integer DEFAULT 0,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.heavy_equipment (
  id text NOT NULL,
  equipment_type text NOT NULL,
  brand text NOT NULL,
  status text DEFAULT 'OPERATIONAL'::text NOT NULL,
  operator_nrp text,
  zone text NOT NULL,
  hours_run numeric DEFAULT 0 NOT NULL,
  fuel_level numeric DEFAULT 100 NOT NULL,
  next_service text,
  business_unit_id text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_ai_tasks (
  id text NOT NULL,
  agent_name text,
  task_type text,
  title text,
  status text DEFAULT 'PENDING'::text,
  priority text DEFAULT 'NORMAL'::text,
  details_json text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_attendance (
  id integer DEFAULT nextval('hr_attendance_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  date date NOT NULL,
  status_hadir text,
  jam_masuk time without time zone,
  menit_terlambat integer DEFAULT 0,
  jam_keluar time without time zone,
  shift text,
  menit_lembur integer DEFAULT 0,
  created_at timestamp with time zone DEFAULT now(),
  overtime_approved boolean
);

CREATE TABLE IF NOT EXISTS public.hr_audit_chain (
  id integer DEFAULT nextval('hr_audit_chain_id_seq'::regclass) NOT NULL,
  action text NOT NULL,
  actor_nrp text,
  details jsonb,
  prev_hash text,
  chain_hash text NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_benefit_catalog (
  kode_benefit text NOT NULL,
  jenis_benefit text,
  kategori text,
  default_nilai numeric(12,2)
);

CREATE TABLE IF NOT EXISTS public.hr_benefits (
  id text NOT NULL,
  nrp text,
  jenis_benefit text,
  nilai numeric(12,2),
  berlaku_mulai date,
  berlaku_sampai date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_calendar (
  date date NOT NULL,
  is_holiday boolean DEFAULT false,
  description text
);

CREATE TABLE IF NOT EXISTS public.hr_capability (
  id integer DEFAULT nextval('hr_capability_id_seq'::regclass) NOT NULL,
  nrp text,
  kompetensi text,
  level_sekarang integer DEFAULT 1,
  level_target integer DEFAULT 3,
  gap numeric(3,1),
  is_mandatory boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_certifications (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  nrp text NOT NULL,
  cert_name text,
  issuer text,
  issue_date date,
  expiry_date date,
  status text,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.hr_coaching (
  id integer DEFAULT nextval('hr_coaching_id_seq'::regclass) NOT NULL,
  nrp text,
  coach_nrp text,
  topic text,
  status text DEFAULT 'SCHEDULED'::text,
  session_date date,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_coaching_catalog (
  type_code text NOT NULL,
  coaching_type text,
  default_topic text,
  duration_minutes integer DEFAULT 60
);

CREATE TABLE IF NOT EXISTS public.hr_competency_matrix (
  id integer DEFAULT nextval('hr_competency_matrix_id_seq'::regclass) NOT NULL,
  level integer NOT NULL,
  level_name text,
  description text
);

CREATE TABLE IF NOT EXISTS public.hr_compliance (
  id text NOT NULL,
  kategori text,
  status text DEFAULT 'PENDING'::text,
  due_date date,
  penanggung_nrp text,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_compliance_catalog (
  kode_kategori text NOT NULL,
  kategori text,
  sub_kategori text
);

CREATE TABLE IF NOT EXISTS public.hr_critical (
  id integer DEFAULT nextval('hr_critical_id_seq'::regclass) NOT NULL,
  nrp text,
  position text,
  backup_nrp text,
  risk_level text DEFAULT 'LOW'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_document_types (
  type text NOT NULL,
  sub_type text
);

CREATE TABLE IF NOT EXISTS public.hr_engagement (
  id integer DEFAULT nextval('hr_engagement_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  score numeric(5,2),
  period text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_equipment_util (
  id integer DEFAULT nextval('hr_equipment_util_id_seq'::regclass) NOT NULL,
  machine_id text NOT NULL,
  date date NOT NULL,
  shift text,
  fuel_liters numeric(8,2),
  cycle_time_avg numeric(6,2),
  availability_pct numeric(5,2)
);

CREATE TABLE IF NOT EXISTS public.hr_exit_clearance (
  id integer DEFAULT nextval('hr_exit_clearance_id_seq'::regclass) NOT NULL,
  nrp text,
  resign_date date,
  last_work_date date,
  clearance_status text DEFAULT 'PENDING'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_finance_kpi (
  id integer DEFAULT nextval('hr_finance_kpi_id_seq'::regclass) NOT NULL,
  periode text NOT NULL,
  divisi text NOT NULL,
  total_employee_avg numeric(10,2),
  revenue numeric(15,2),
  profit numeric(15,2),
  opex numeric(15,2),
  total_labor_cost numeric(15,2),
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_kpi_calc_log (
  id integer DEFAULT nextval('hr_kpi_calc_log_id_seq'::regclass) NOT NULL,
  nrp text,
  periode text,
  indicator text,
  realisasi numeric(10,2),
  target numeric(10,2),
  raw_score numeric(5,2),
  final_score numeric(5,2),
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_kpi_config (
  id integer DEFAULT nextval('hr_kpi_config_id_seq'::regclass) NOT NULL,
  position_code text,
  periode text DEFAULT 'ALL'::text,
  indicator text NOT NULL,
  target_value numeric(10,2),
  uom text,
  weight numeric(5,2),
  formula_type text DEFAULT 'HIGHER'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_learning (
  id integer DEFAULT nextval('hr_learning_id_seq'::regclass) NOT NULL,
  nrp text,
  type text,
  title text,
  status text DEFAULT 'PENDING'::text,
  training_code text,
  start_date date,
  end_date date,
  score numeric(5,2),
  certificate_url text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_leave (
  id integer DEFAULT nextval('hr_leave_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  tahun integer NOT NULL,
  kuota_cuti integer DEFAULT 12,
  cuti_terpakai integer DEFAULT 0,
  roster_cycle text,
  annual_quota integer DEFAULT 12,
  annual_used integer DEFAULT 0,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_medical_checkup (
  id integer DEFAULT nextval('hr_medical_checkup_id_seq'::regclass) NOT NULL,
  nrp text,
  checkup_date date,
  result text,
  expiry_date date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_monthly_snapshot (
  id integer DEFAULT nextval('hr_monthly_snapshot_id_seq'::regclass) NOT NULL,
  periode text NOT NULL,
  divisi text,
  total_headcount integer DEFAULT 0,
  avg_kpi numeric(5,2),
  total_turnover integer DEFAULT 0,
  total_hire integer DEFAULT 0,
  avg_engagement numeric(5,2),
  total_training_hours numeric(8,2),
  total_incidents integer DEFAULT 0,
  total_overtime_hours numeric(8,2),
  total_payroll numeric(15,2),
  total_revenue numeric(15,2),
  total_profit numeric(15,2),
  productivity_index numeric(5,2),
  compliance_rate numeric(5,2),
  retention_rate numeric(5,2),
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_notifications (
  id text NOT NULL,
  nrp text,
  category text,
  title text,
  message text,
  is_read boolean DEFAULT false,
  link_page text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_okr_results (
  id integer DEFAULT nextval('hr_okr_results_id_seq'::regclass) NOT NULL,
  okr_id integer,
  key_result text NOT NULL,
  target_val numeric DEFAULT 100,
  actual_val numeric DEFAULT 0,
  unit text DEFAULT '%'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_okrs (
  id integer DEFAULT nextval('hr_okrs_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  periode text NOT NULL,
  objective text NOT NULL,
  status text DEFAULT 'on_track'::text,
  created_at timestamp with time zone DEFAULT now(),
  key_result text,
  target_value numeric(10,2),
  current_value numeric(10,2) DEFAULT 0,
  updated_at timestamp with time zone DEFAULT now(),
  created_by text,
  updated_by text
);

CREATE TABLE IF NOT EXISTS public.hr_org (
  nrp text NOT NULL,
  atasan_nrp text,
  status text DEFAULT 'ACTIVE'::text,
  effective_from date DEFAULT CURRENT_DATE,
  effective_to date,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_overtime (
  id text NOT NULL,
  nrp text,
  date date NOT NULL,
  hours numeric(4,2),
  reason text,
  status text DEFAULT 'PENDING'::text,
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_payroll (
  id integer DEFAULT nextval('hr_payroll_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  periode text NOT NULL,
  base_salary numeric(15,2),
  allowance numeric(15,2) DEFAULT 0,
  deduction numeric(15,2) DEFAULT 0,
  overtime_pay numeric(15,2) DEFAULT 0,
  net_salary numeric(15,2),
  created_at timestamp with time zone DEFAULT now(),
  bpjs_jht numeric DEFAULT 0,
  bpjs_jp numeric DEFAULT 0,
  bpjs_jkk numeric DEFAULT 0,
  bpjs_jkm numeric DEFAULT 0,
  bpjs_jkp numeric DEFAULT 0,
  tapera_employee numeric DEFAULT 0,
  tapera_employer numeric DEFAULT 0,
  pph21_ter numeric DEFAULT 0,
  thr_amount numeric DEFAULT 0,
  gross_salary numeric DEFAULT 0,
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_penalty_matrix (
  id integer DEFAULT nextval('hr_penalty_matrix_id_seq'::regclass) NOT NULL,
  severity text NOT NULL,
  description text,
  penalty_points integer DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.hr_performance (
  id integer DEFAULT nextval('hr_performance_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  periode text NOT NULL,
  kpi_score numeric(5,2),
  feedback_json text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_plantation_harvest (
  id integer DEFAULT nextval('hr_plantation_harvest_id_seq'::regclass) NOT NULL,
  nrp text,
  date date NOT NULL,
  block_area text,
  tbs_kg numeric(10,2),
  quality text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_position_skills (
  id integer DEFAULT nextval('hr_position_skills_id_seq'::regclass) NOT NULL,
  position text NOT NULL,
  skill_name text NOT NULL,
  required_level integer DEFAULT 2
);

CREATE TABLE IF NOT EXISTS public.hr_production (
  id integer DEFAULT nextval('hr_production_id_seq'::regclass) NOT NULL,
  nrp text,
  period text,
  production_volume numeric DEFAULT 0,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_production_daily (
  id integer DEFAULT nextval('hr_production_daily_id_seq'::regclass) NOT NULL,
  nrp text,
  date date NOT NULL,
  shift text,
  machine_id text,
  volume numeric(10,2),
  uom text DEFAULT 'Ton'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_relations (
  id integer DEFAULT nextval('hr_relations_id_seq'::regclass) NOT NULL,
  nrp text,
  type text,
  related_nrp text,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_requests (
  id text NOT NULL,
  nrp text NOT NULL,
  type text NOT NULL,
  status text DEFAULT 'PENDING'::text,
  sub_type text,
  details_json text,
  approver_nrp text,
  note text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_safety (
  id integer DEFAULT nextval('hr_safety_id_seq'::regclass) NOT NULL,
  nrp text,
  incident_type text,
  date date,
  severity text DEFAULT 'LOW'::text,
  description text,
  near_miss boolean DEFAULT false,
  incident_date date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_safety_incidents (
  id integer DEFAULT nextval('hr_safety_incidents_id_seq'::regclass) NOT NULL,
  nrp text,
  incident_type text,
  severity text,
  status text DEFAULT 'OPEN'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_shift_master (
  shift_code text NOT NULL,
  shift_name text,
  start_time time without time zone,
  end_time time without time zone,
  grace_minutes integer DEFAULT 10
);

CREATE TABLE IF NOT EXISTS public.hr_shift_swaps (
  id integer DEFAULT nextval('hr_shift_swaps_id_seq'::regclass) NOT NULL,
  requester_nrp text NOT NULL,
  target_nrp text,
  request_date date NOT NULL,
  target_date date,
  status text DEFAULT 'pending'::text,
  approver_nrp text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_skills (
  id text NOT NULL,
  nrp text NOT NULL,
  skill_name text NOT NULL,
  level integer DEFAULT 1,
  target_level integer DEFAULT 3,
  certified boolean DEFAULT false,
  skill_code text,
  valid_until date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_succession (
  id text NOT NULL,
  position text,
  candidate_nrp text,
  readiness text DEFAULT 'NOT_READY'::text,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_succession_matrix (
  id integer DEFAULT nextval('hr_succession_matrix_id_seq'::regclass) NOT NULL,
  readiness_level text NOT NULL,
  description text,
  time_frame text
);

CREATE TABLE IF NOT EXISTS public.hr_survey_responses (
  id integer DEFAULT nextval('hr_survey_responses_id_seq'::regclass) NOT NULL,
  survey_id integer,
  nrp text NOT NULL,
  answers jsonb DEFAULT '{}'::jsonb,
  score integer,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_surveys (
  id integer DEFAULT nextval('hr_surveys_id_seq'::regclass) NOT NULL,
  title text NOT NULL,
  questions jsonb DEFAULT '[]'::jsonb,
  status text DEFAULT 'active'::text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  created_by text,
  updated_by text
);

CREATE TABLE IF NOT EXISTS public.hr_talent_catalog (
  id text NOT NULL,
  type text,
  judul text,
  target_nrp text,
  status text DEFAULT 'ACTIVE'::text,
  priority text DEFAULT 'NORMAL'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_task_board (
  id integer DEFAULT nextval('hr_task_board_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  assigner_nrp text,
  title text NOT NULL,
  description text,
  status text DEFAULT 'todo'::text,
  priority text DEFAULT 'medium'::text,
  due_date date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_tasks (
  id text NOT NULL,
  assignee_nrp text,
  title text NOT NULL,
  status text DEFAULT 'PENDING'::text,
  due_date date,
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_training_catalog (
  id text NOT NULL,
  title text NOT NULL,
  category text,
  provider text,
  duration_hours integer,
  priority text DEFAULT 'NORMAL'::text
);

CREATE TABLE IF NOT EXISTS public.hr_voice (
  id text NOT NULL,
  type text,
  nrp text,
  title text,
  description text,
  status text DEFAULT 'SUBMITTED'::text,
  votes integer DEFAULT 0,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_voice_votes (
  voice_id text NOT NULL,
  nrp text NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.hr_work_schedule (
  divisi_code text NOT NULL,
  work_days_per_week integer DEFAULT 5,
  roster_pattern text
);

CREATE TABLE IF NOT EXISTS public.incentives (
  id text NOT NULL,
  nrp text,
  period text,
  base_amount numeric(15,2),
  kpi_factor numeric(5,2),
  team_factor numeric(5,2),
  final_amount numeric(15,2),
  status text DEFAULT 'CALCULATED'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.integration_marketplace (
  id text NOT NULL,
  name text NOT NULL,
  category text,
  logo_url text,
  description text,
  config_schema jsonb,
  is_active boolean DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.integrations (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  name text NOT NULL,
  type text DEFAULT 'webhook'::text,
  config jsonb DEFAULT '{}'::jsonb,
  status text DEFAULT 'disconnected'::text,
  api_key text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.irrigation_blocks (
  id integer DEFAULT nextval('irrigation_blocks_id_seq'::regclass) NOT NULL,
  block text NOT NULL,
  status text DEFAULT 'ACTIVE'::text,
  last_irrigation date,
  next_scheduled date,
  water_level numeric(5,1),
  soil_moisture numeric(5,1),
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.jsa_data (
  id text NOT NULL,
  job text NOT NULL,
  area text NOT NULL,
  risk_level text DEFAULT 'MEDIUM'::text NOT NULL,
  hazards text[] DEFAULT '{}'::text[] NOT NULL,
  controls text[] DEFAULT '{}'::text[] NOT NULL,
  status text DEFAULT 'ACTIVE'::text NOT NULL,
  prepared_by text NOT NULL,
  valid_until date,
  business_unit_id text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.legal_documents (
  id text NOT NULL,
  doc_type text,
  title text,
  file_url text,
  status text DEFAULT 'DRAFT'::text,
  signed_by text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.letter_requests (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  nrp text NOT NULL,
  letter_type text NOT NULL,
  purpose text,
  notes text,
  status text DEFAULT 'PENDING'::text,
  file_url text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.login_attempts (
  id integer DEFAULT nextval('login_attempts_id_seq'::regclass) NOT NULL,
  identifier text NOT NULL,
  attempt_type text NOT NULL,
  success boolean DEFAULT false NOT NULL,
  ip_address text,
  user_agent text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.master_divisions (
  id integer DEFAULT nextval('master_divisions_id_seq'::regclass) NOT NULL,
  division_code text NOT NULL,
  division_name text NOT NULL,
  parent_division text,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.master_employment_status (
  id integer DEFAULT nextval('master_employment_status_id_seq'::regclass) NOT NULL,
  status_code text NOT NULL,
  status_name text NOT NULL,
  is_active boolean DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.master_job_levels (
  id integer DEFAULT nextval('master_job_levels_id_seq'::regclass) NOT NULL,
  level_code text NOT NULL,
  level_name text NOT NULL,
  level_order integer NOT NULL,
  is_active boolean DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.master_locations (
  id integer DEFAULT nextval('master_locations_id_seq'::regclass) NOT NULL,
  location_code text NOT NULL,
  location_name text NOT NULL,
  is_active boolean DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.master_positions (
  id integer DEFAULT nextval('master_positions_id_seq'::regclass) NOT NULL,
  position_code text NOT NULL,
  position_name text NOT NULL,
  level_jabatan text,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mfa_factors (
  id text DEFAULT encode(gen_random_bytes(8), 'hex'::text) NOT NULL,
  nrp text NOT NULL,
  secret text NOT NULL,
  issuer text DEFAULT 'insightWOS'::text,
  label text,
  enabled boolean DEFAULT false,
  verified_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  secret_encrypted bytea
);

CREATE TABLE IF NOT EXISTS public.mill_boiler (
  id integer DEFAULT nextval('mill_boiler_id_seq'::regclass) NOT NULL,
  boiler_code text NOT NULL,
  boiler_name text NOT NULL,
  capacity_kg_hr numeric DEFAULT 0,
  status text DEFAULT 'OFFLINE'::text,
  temperature_c numeric DEFAULT 0,
  pressure_bar numeric DEFAULT 0,
  steam_flow_kg_hr numeric DEFAULT 0,
  fuel_type text DEFAULT 'BIOMASS'::text,
  fuel_consumption_kg_hr numeric DEFAULT 0,
  efficiency_pct numeric DEFAULT 0,
  last_maintenance date,
  next_maintenance date,
  site_code text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mill_breakdown (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  equipment_id text,
  equipment_name text,
  breakdown_type text,
  severity text,
  start_time timestamp with time zone,
  end_time timestamp with time zone,
  status text DEFAULT 'OPEN'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mill_breakdowns (
  id integer DEFAULT nextval('mill_breakdowns_id_seq'::regclass) NOT NULL,
  equipment_code text NOT NULL,
  equipment_name text NOT NULL,
  breakdown_time timestamp with time zone DEFAULT now() NOT NULL,
  resolved_time timestamp with time zone,
  severity text DEFAULT 'MEDIUM'::text,
  category text DEFAULT 'MECHANICAL'::text,
  description text NOT NULL,
  root_cause text,
  action_taken text,
  reported_by text,
  assigned_to text,
  status text DEFAULT 'OPEN'::text,
  downtime_hours numeric DEFAULT 0,
  cost numeric DEFAULT 0,
  site_code text,
  created_at timestamp with time zone DEFAULT now(),
  business_unit_id text
);

CREATE TABLE IF NOT EXISTS public.mill_maintenance (
  id integer DEFAULT nextval('mill_maintenance_id_seq'::regclass) NOT NULL,
  equipment_code text NOT NULL,
  equipment_name text NOT NULL,
  maintenance_type text DEFAULT 'PREVENTIVE'::text,
  description text,
  scheduled_date date NOT NULL,
  completed_date date,
  status text DEFAULT 'SCHEDULED'::text,
  assigned_to text,
  priority text DEFAULT 'MEDIUM'::text,
  cost numeric DEFAULT 0,
  parts_used text,
  downtime_hours numeric DEFAULT 0,
  site_code text,
  created_at timestamp with time zone DEFAULT now(),
  business_unit_id text
);

CREATE TABLE IF NOT EXISTS public.mill_packing (
  id integer DEFAULT nextval('mill_packing_id_seq'::regclass) NOT NULL,
  pack_date date DEFAULT CURRENT_DATE NOT NULL,
  pack_time time without time zone DEFAULT now(),
  product_type text DEFAULT 'CPO'::text,
  quantity_kg numeric DEFAULT 0,
  batch_id text,
  destination text,
  truck_plate text,
  driver_name text,
  status text DEFAULT 'PACKED'::text,
  qc_status text DEFAULT 'PASS'::text,
  operator_nrp text,
  site_code text,
  created_at timestamp with time zone DEFAULT now(),
  business_unit_id text
);

CREATE TABLE IF NOT EXISTS public.mill_press (
  id integer DEFAULT nextval('mill_press_id_seq'::regclass) NOT NULL,
  press_code text NOT NULL,
  press_name text NOT NULL,
  capacity_tph numeric DEFAULT 0,
  status text DEFAULT 'OFFLINE'::text,
  rpm numeric DEFAULT 0,
  torque_nm numeric DEFAULT 0,
  temperature_c numeric DEFAULT 0,
  vibration_mm_s numeric DEFAULT 0,
  oil_quality text DEFAULT 'GOOD'::text,
  last_maintenance date,
  next_maintenance date,
  site_code text,
  created_at timestamp with time zone DEFAULT now(),
  business_unit_id text
);

CREATE TABLE IF NOT EXISTS public.mill_qc (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  batch_id text,
  ffa_pct numeric DEFAULT 0,
  moisture_pct numeric DEFAULT 0,
  dobii numeric DEFAULT 0,
  grade text,
  status text DEFAULT 'PASSED'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mill_qc_results (
  id integer DEFAULT nextval('mill_qc_results_id_seq'::regclass) NOT NULL,
  batch_id text NOT NULL,
  sample_date date DEFAULT CURRENT_DATE NOT NULL,
  sample_time time without time zone DEFAULT now(),
  ffa_pct numeric DEFAULT 0,
  moisture_pct numeric DEFAULT 0,
  dobi numeric DEFAULT 0,
  color numeric DEFAULT 0,
  dirt_pct numeric DEFAULT 0,
  result text DEFAULT 'PASS'::text,
  tested_by text,
  notes text,
  site_code text,
  created_at timestamp with time zone DEFAULT now(),
  business_unit_id text
);

CREATE TABLE IF NOT EXISTS public.mill_shift (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  shift_name text,
  start_time time without time zone,
  end_time time without time zone,
  headcount integer DEFAULT 0,
  supervisor_nama text,
  status text DEFAULT 'ACTIVE'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mining_equipment (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  equipment_code text,
  equipment_name text,
  type text,
  status text DEFAULT 'OPERATIONAL'::text,
  operator_nrp text,
  operator_nama text,
  last_maintenance date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mining_fatigue (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  nrp text,
  nama text,
  shift text,
  fatigue_level integer DEFAULT 0,
  hours_worked numeric DEFAULT 0,
  rest_hours numeric DEFAULT 0,
  status text DEFAULT 'NORMAL'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mining_fuel (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  equipment_code text,
  fuel_type text,
  liters numeric DEFAULT 0,
  driver_nrp text,
  driver_nama text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mining_jsa (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  job_name text,
  hazard text,
  risk_level text,
  control_measure text,
  prepared_by text,
  approved_by text,
  status text DEFAULT 'DRAFT'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mining_production (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  pit_name text,
  tonnage numeric DEFAULT 0,
  truck_count integer DEFAULT 0,
  fuel_used numeric DEFAULT 0,
  status text DEFAULT 'COMPLETED'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mining_safety (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  date date DEFAULT CURRENT_DATE,
  incident_type text,
  severity text,
  location text,
  description text,
  reported_by text,
  status text DEFAULT 'OPEN'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mining_simper (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_unit_id text,
  nrp text,
  nama text,
  simper_type text,
  status text DEFAULT 'ACTIVE'::text,
  issued_date date,
  expiry_date date,
  site text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.module_definitions (
  id text NOT NULL,
  module_code text NOT NULL,
  module_name text NOT NULL,
  module_group text NOT NULL,
  description text,
  minimum_tier_required integer DEFAULT 0,
  is_industry_module boolean DEFAULT false,
  menu_icon text,
  menu_order integer DEFAULT 0,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  route_path text,
  route_component text,
  route_group text DEFAULT 'worker'::text
);

CREATE TABLE IF NOT EXISTS public.notification_config (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  event_type text NOT NULL,
  label text NOT NULL,
  email_enabled boolean DEFAULT false,
  push_enabled boolean DEFAULT true,
  template text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.notifications (
  id text DEFAULT encode(gen_random_bytes(8), 'hex'::text) NOT NULL,
  nrp text,
  title text,
  message text,
  type text DEFAULT 'info'::text,
  is_read boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.nursery_blocks (
  id integer DEFAULT nextval('nursery_blocks_id_seq'::regclass) NOT NULL,
  block text NOT NULL,
  seedling_count integer DEFAULT 0,
  age_months integer DEFAULT 0,
  species text DEFAULT 'Tenera'::text,
  health text DEFAULT 'GOOD'::text,
  next_transfer date,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.offboarding_checklist (
  id integer DEFAULT nextval('offboarding_checklist_id_seq'::regclass) NOT NULL,
  nrp text,
  item_name text NOT NULL,
  status text DEFAULT 'PENDING'::text,
  checked_by text,
  checked_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.offline_sync (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  nrp text NOT NULL,
  table_name text NOT NULL,
  operation text NOT NULL,
  payload jsonb NOT NULL,
  client_request_id text,
  status text DEFAULT 'PENDING'::text NOT NULL,
  error text,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  synced_at timestamp with time zone
);

CREATE TABLE IF NOT EXISTS public.onboarding_tasks (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  nrp text,
  task_name text NOT NULL,
  category text DEFAULT 'General'::text,
  status text DEFAULT 'Pending'::text,
  due_date date,
  completed_at timestamp with time zone,
  assigned_to text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.otp_attempts (
  nrp text NOT NULL,
  attempts integer DEFAULT 0,
  blocked_until timestamp with time zone,
  request_count integer DEFAULT 0,
  request_window_start timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.otp_store (
  nrp text NOT NULL,
  code_hash text NOT NULL,
  expiry timestamp with time zone NOT NULL,
  used boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.peer_recognitions (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  from_nrp text NOT NULL,
  to_nrp text NOT NULL,
  message text NOT NULL,
  badge_code text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.performance_notes (
  id integer DEFAULT nextval('performance_notes_id_seq'::regclass) NOT NULL,
  nrp text,
  author_nrp text,
  note_type text DEFAULT 'FEEDBACK'::text,
  content text NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.permission_set_items (
  id integer DEFAULT nextval('permission_set_items_id_seq'::regclass) NOT NULL,
  permission_set text NOT NULL,
  permission_code text NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.production_daily (
  id integer DEFAULT nextval('production_daily_id_seq'::regclass) NOT NULL,
  record_date date DEFAULT CURRENT_DATE NOT NULL,
  zone text NOT NULL,
  product text NOT NULL,
  target_qty numeric DEFAULT 0 NOT NULL,
  actual_qty numeric DEFAULT 0 NOT NULL,
  unit text DEFAULT 'ton'::text NOT NULL,
  operator_count integer DEFAULT 0 NOT NULL,
  shift text DEFAULT 'Pagi'::text NOT NULL,
  business_unit_id text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.push_subscriptions (
  id bigint DEFAULT nextval('push_subscriptions_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  endpoint text NOT NULL,
  keys jsonb DEFAULT '{}'::jsonb NOT NULL,
  user_agent text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.rate_limits (
  id integer DEFAULT nextval('rate_limits_id_seq'::regclass) NOT NULL,
  identifier text NOT NULL,
  action text NOT NULL,
  count integer DEFAULT 1,
  window_start timestamp with time zone DEFAULT now(),
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.referrals (
  id text NOT NULL,
  referrer_nrp text,
  candidate_name text,
  candidate_email text,
  position text,
  status text DEFAULT 'SUBMITTED'::text,
  bonus_paid boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.reimbursements (
  id text NOT NULL,
  nrp text,
  travel_id text,
  category text,
  amount numeric(12,2),
  receipt_url text,
  status text DEFAULT 'PENDING'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.resignation_requests (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  nrp text NOT NULL,
  resign_date date NOT NULL,
  last_work_date date NOT NULL,
  reason text NOT NULL,
  notes text,
  status text DEFAULT 'PENDING'::text,
  approved_by text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.reviews_360 (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  reviewee_nrp text NOT NULL,
  reviewer_nrp text NOT NULL,
  relationship text DEFAULT 'Peer'::text,
  leadership_score integer DEFAULT 0,
  communication_score integer DEFAULT 0,
  teamwork_score integer DEFAULT 0,
  innovation_score integer DEFAULT 0,
  overall_score integer DEFAULT 0,
  comments text,
  period text,
  status text DEFAULT 'Pending'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.role_codes (
  code text NOT NULL,
  is_active boolean DEFAULT true NOT NULL,
  catatan text,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.role_permission_sets (
  id integer DEFAULT nextval('role_permission_sets_id_seq'::regclass) NOT NULL,
  role_code text NOT NULL,
  permission_set text NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.safety_incidents (
  id text NOT NULL,
  incident_date date DEFAULT CURRENT_DATE NOT NULL,
  zone text NOT NULL,
  incident_type text DEFAULT 'INCIDENT'::text NOT NULL,
  severity text DEFAULT 'MEDIUM'::text NOT NULL,
  description text NOT NULL,
  reporter_nrp text NOT NULL,
  status text DEFAULT 'OPEN'::text NOT NULL,
  action_taken text,
  business_unit_id text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.salary_adjustments (
  id text NOT NULL,
  nrp text,
  current_salary numeric(15,2),
  recommended_salary numeric(15,2),
  increase_pct numeric(5,2),
  reason text,
  status text DEFAULT 'PENDING'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.schema_migrations (
  id integer DEFAULT nextval('schema_migrations_id_seq'::regclass) NOT NULL,
  version text NOT NULL,
  filename text NOT NULL,
  checksum text NOT NULL,
  applied_at timestamp with time zone DEFAULT now(),
  applied_by text DEFAULT CURRENT_USER,
  execution_ms integer,
  description text
);

CREATE TABLE IF NOT EXISTS public.screening_results (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  candidate_name text NOT NULL,
  check_type text NOT NULL,
  status text DEFAULT 'Pending'::text,
  result jsonb,
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.session_tokens (
  session_token text NOT NULL,
  nrp text NOT NULL,
  type text NOT NULL,
  expires_at timestamp with time zone NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.settings (
  key text NOT NULL,
  value text
);

CREATE TABLE IF NOT EXISTS public.shift_assignments (
  id integer DEFAULT nextval('shift_assignments_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  shift_date date NOT NULL,
  shift_type text NOT NULL,
  start_time time without time zone NOT NULL,
  end_time time without time zone NOT NULL,
  section text,
  equipment text,
  status text DEFAULT 'ASSIGNED'::text,
  check_in_time timestamp with time zone,
  check_out_time timestamp with time zone,
  site_code text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.shift_swaps (
  id text NOT NULL,
  requester_nrp text,
  target_nrp text,
  swap_date date,
  requester_shift text,
  target_shift text,
  status text DEFAULT 'PENDING'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.simper_data (
  id text NOT NULL,
  nrp text NOT NULL,
  zone text NOT NULL,
  purpose text NOT NULL,
  status text DEFAULT 'ACTIVE'::text NOT NULL,
  valid_until date NOT NULL,
  issued_by text DEFAULT 'Safety Manager'::text NOT NULL,
  business_unit_id text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.simulation_logs (
  id integer DEFAULT nextval('simulation_logs_id_seq'::regclass) NOT NULL,
  action text,
  details text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.simulations (
  id text NOT NULL,
  scenario_name text,
  params_json text,
  result_json text,
  created_by text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.sites (
  id text NOT NULL,
  site_name text NOT NULL,
  location text,
  business_unit text,
  latitude numeric(10,7),
  longitude numeric(10,7),
  radius_meters integer DEFAULT 100,
  created_at timestamp with time zone DEFAULT now(),
  status text DEFAULT 'ACTIVE'::text,
  effective_from date DEFAULT CURRENT_DATE,
  effective_to date
);

CREATE TABLE IF NOT EXISTS public.sso_providers (
  id bigint DEFAULT nextval('sso_providers_id_seq'::regclass) NOT NULL,
  name text NOT NULL,
  provider_type text NOT NULL,
  client_id text,
  client_secret_encrypted text,
  auth_url text,
  token_url text,
  userinfo_url text,
  scopes text[] DEFAULT '{openid,email,profile}'::text[],
  enabled boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.support_tickets (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  creator_nrp text NOT NULL,
  subject text NOT NULL,
  description text,
  priority text DEFAULT 'NORMAL'::text,
  status text DEFAULT 'OPEN'::text,
  assigned_to text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.system_announcements (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  title text NOT NULL,
  message text,
  type text DEFAULT 'info'::text,
  dismissible boolean DEFAULT true,
  start_at timestamp with time zone DEFAULT now(),
  end_at timestamp with time zone,
  created_by text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.system_changelog (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  version text NOT NULL,
  title text NOT NULL,
  description text,
  changes jsonb DEFAULT '[]'::jsonb,
  created_by text DEFAULT 'OWNER001'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.system_owner_identity (
  id integer DEFAULT nextval('system_owner_identity_id_seq'::regclass) NOT NULL,
  auth_id uuid NOT NULL,
  owner_email text NOT NULL,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.tier_pricing (
  tier integer NOT NULL,
  nama text NOT NULL,
  harga_idr numeric DEFAULT 0 NOT NULL,
  target_karyawan text,
  industry_modules text,
  support text,
  update_policy text,
  fitur jsonb DEFAULT '[]'::jsonb NOT NULL,
  is_active boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.timesheets (
  id integer DEFAULT nextval('timesheets_id_seq'::regclass) NOT NULL,
  nrp text,
  work_date date NOT NULL,
  clock_in time without time zone,
  clock_out time without time zone,
  total_hours numeric(5,2),
  notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.transport_dispatch (
  id text DEFAULT ('DSP-'::text || lpad((nextval('dispatch_seq'::regclass))::text, 3, '0'::text)) NOT NULL,
  truck_id text NOT NULL,
  driver_nrp text,
  from_block text NOT NULL,
  weight_ton numeric(8,2),
  status text DEFAULT 'SCHEDULED'::text,
  depart_time time without time zone,
  arrive_time time without time zone,
  destination text DEFAULT 'MILL-01'::text,
  dispatch_date date DEFAULT CURRENT_DATE,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.travel_requests (
  id text NOT NULL,
  nrp text,
  destination text,
  purpose text,
  start_date date,
  end_date date,
  estimated_cost numeric(12,2),
  status text DEFAULT 'PENDING'::text,
  per_diem numeric(12,2) DEFAULT 0,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.user_consents (
  id integer DEFAULT nextval('user_consents_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  consent_type text NOT NULL,
  consent_given boolean DEFAULT false NOT NULL,
  consent_version text DEFAULT '1.0'::text,
  ip_address inet,
  user_agent text,
  revoked_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.user_role_assignments (
  id integer DEFAULT nextval('user_role_assignments_id_seq'::regclass) NOT NULL,
  nrp text NOT NULL,
  role_code text NOT NULL,
  scope_type text DEFAULT 'SELF'::text NOT NULL,
  scope_bu_id text,
  scope_org_unit text,
  scope_domain text,
  is_primary boolean DEFAULT true,
  assigned_at timestamp with time zone DEFAULT now(),
  assigned_by text
);

CREATE TABLE IF NOT EXISTS public.user_roles (
  nrp text NOT NULL,
  role_level integer DEFAULT 1,
  scope_divisi text,
  plan text DEFAULT 'FREE'::text,
  role text DEFAULT 'worker'::text
);

CREATE TABLE IF NOT EXISTS public.vacancies (
  id text NOT NULL,
  position text NOT NULL,
  department text,
  quota integer DEFAULT 1,
  qualifications text,
  status text DEFAULT 'OPEN'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.validation_rules (
  id integer DEFAULT nextval('validation_rules_id_seq'::regclass) NOT NULL,
  field_name text NOT NULL,
  rule_type text NOT NULL,
  rule_value text NOT NULL,
  error_message text,
  is_active boolean DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.vendor_contracts (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  vendor_id text NOT NULL,
  contract_name text NOT NULL,
  start_date date,
  end_date date,
  value numeric,
  status text DEFAULT 'ACTIVE'::text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.vendors (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  vendor_name text NOT NULL,
  vendor_type text,
  contact_person text,
  email text,
  phone text,
  address text,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.webhook_configs (
  id bigint DEFAULT nextval('webhook_configs_id_seq'::regclass) NOT NULL,
  name text NOT NULL,
  url text NOT NULL,
  events text[] DEFAULT '{}'::text[] NOT NULL,
  secret text,
  active boolean DEFAULT true,
  last_triggered_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.webhook_deliveries (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  subscription_id text,
  event_type text,
  payload jsonb,
  http_status integer,
  response_body text,
  attempt integer DEFAULT 1,
  delivered_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.webhook_logs (
  id integer DEFAULT nextval('webhook_logs_id_seq'::regclass) NOT NULL,
  event_type text,
  payload text,
  target_url text,
  status text DEFAULT 'PENDING'::text,
  response_code integer,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.webhook_subscriptions (
  id text DEFAULT (gen_random_uuid())::text NOT NULL,
  business_id text NOT NULL,
  event_type text NOT NULL,
  target_url text NOT NULL,
  secret_key text,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.whistleblowers (
  id text NOT NULL,
  category text,
  description text NOT NULL,
  status text DEFAULT 'SUBMITTED'::text,
  investigator_nrp text,
  resolution_notes text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.worker_passwords (
  nrp text NOT NULL,
  password_hash text NOT NULL,
  salt text,
  is_active boolean DEFAULT true,
  attempts integer DEFAULT 0,
  blocked_until timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  reset_required boolean DEFAULT false
);

CREATE TABLE IF NOT EXISTS public.workforce_simulations (
  id integer DEFAULT nextval('workforce_simulations_id_seq'::regclass) NOT NULL,
  nrp text,
  scenario text NOT NULL,
  params jsonb NOT NULL,
  result jsonb,
  created_at timestamp with time zone DEFAULT now()
);

-- ── CONSTRAINTS (PK/UNIQUE/CHECK) ───────────────────────────────
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'active_sessions_pkey' AND conrelid = 'public.active_sessions'::regclass) THEN ALTER TABLE public.active_sessions ADD CONSTRAINT active_sessions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'active_sessions_session_id_key' AND conrelid = 'public.active_sessions'::regclass) THEN ALTER TABLE public.active_sessions ADD CONSTRAINT active_sessions_session_id_key UNIQUE (session_id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'admin_division_access_pkey' AND conrelid = 'public.admin_division_access'::regclass) THEN ALTER TABLE public.admin_division_access ADD CONSTRAINT admin_division_access_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'admin_division_access_role_module_key_key' AND conrelid = 'public.admin_division_access'::regclass) THEN ALTER TABLE public.admin_division_access ADD CONSTRAINT admin_division_access_role_module_key_key UNIQUE (role, module_key); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'admin_roles_pkey' AND conrelid = 'public.admin_roles'::regclass) THEN ALTER TABLE public.admin_roles ADD CONSTRAINT admin_roles_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'admin_roles_role_code_key' AND conrelid = 'public.admin_roles'::regclass) THEN ALTER TABLE public.admin_roles ADD CONSTRAINT admin_roles_role_code_key UNIQUE (role_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'admin_roles_scope_type_check' AND conrelid = 'public.admin_roles'::regclass) THEN ALTER TABLE public.admin_roles ADD CONSTRAINT admin_roles_scope_type_check CHECK ((scope_type = ANY (ARRAY['global'::text, 'function'::text, 'industry'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ai_conversations_pkey' AND conrelid = 'public.ai_conversations'::regclass) THEN ALTER TABLE public.ai_conversations ADD CONSTRAINT ai_conversations_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ai_documents_pkey' AND conrelid = 'public.ai_documents'::regclass) THEN ALTER TABLE public.ai_documents ADD CONSTRAINT ai_documents_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ai_rate_limits_pkey' AND conrelid = 'public.ai_rate_limits'::regclass) THEN ALTER TABLE public.ai_rate_limits ADD CONSTRAINT ai_rate_limits_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ai_rate_limits_nrp_query_date_key' AND conrelid = 'public.ai_rate_limits'::regclass) THEN ALTER TABLE public.ai_rate_limits ADD CONSTRAINT ai_rate_limits_nrp_query_date_key UNIQUE (nrp, query_date); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'announcements_pkey' AND conrelid = 'public.announcements'::regclass) THEN ALTER TABLE public.announcements ADD CONSTRAINT announcements_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'api_keys_pkey' AND conrelid = 'public.api_keys'::regclass) THEN ALTER TABLE public.api_keys ADD CONSTRAINT api_keys_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'api_keys_key_name_key' AND conrelid = 'public.api_keys'::regclass) THEN ALTER TABLE public.api_keys ADD CONSTRAINT api_keys_key_name_key UNIQUE (key_name); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'api_rate_limits_pkey' AND conrelid = 'public.api_rate_limits'::regclass) THEN ALTER TABLE public.api_rate_limits ADD CONSTRAINT api_rate_limits_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'api_rate_limits_api_key_id_window_start_key' AND conrelid = 'public.api_rate_limits'::regclass) THEN ALTER TABLE public.api_rate_limits ADD CONSTRAINT api_rate_limits_api_key_id_window_start_key UNIQUE (api_key_id, window_start); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'approval_config_pkey' AND conrelid = 'public.approval_config'::regclass) THEN ALTER TABLE public.approval_config ADD CONSTRAINT approval_config_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'asset_assignments_pkey' AND conrelid = 'public.asset_assignments'::regclass) THEN ALTER TABLE public.asset_assignments ADD CONSTRAINT asset_assignments_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'assets_pkey' AND conrelid = 'public.assets'::regclass) THEN ALTER TABLE public.assets ADD CONSTRAINT assets_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'audit_chain_pkey' AND conrelid = 'public.audit_chain'::regclass) THEN ALTER TABLE public.audit_chain ADD CONSTRAINT audit_chain_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'audit_log_pkey' AND conrelid = 'public.audit_log'::regclass) THEN ALTER TABLE public.audit_log ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'audit_log_owner_pkey' AND conrelid = 'public.audit_log_owner'::regclass) THEN ALTER TABLE public.audit_log_owner ADD CONSTRAINT audit_log_owner_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'auth_testing_override_pkey' AND conrelid = 'public.auth_testing_override'::regclass) THEN ALTER TABLE public.auth_testing_override ADD CONSTRAINT auth_testing_override_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'auth_testing_override_nrp_key' AND conrelid = 'public.auth_testing_override'::regclass) THEN ALTER TABLE public.auth_testing_override ADD CONSTRAINT auth_testing_override_nrp_key UNIQUE (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'badges_pkey' AND conrelid = 'public.badges'::regclass) THEN ALTER TABLE public.badges ADD CONSTRAINT badges_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'branding_pkey' AND conrelid = 'public.branding'::regclass) THEN ALTER TABLE public.branding ADD CONSTRAINT branding_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'bu_divisions_pkey' AND conrelid = 'public.bu_divisions'::regclass) THEN ALTER TABLE public.bu_divisions ADD CONSTRAINT bu_divisions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'bu_divisions_business_unit_division_code_key' AND conrelid = 'public.bu_divisions'::regclass) THEN ALTER TABLE public.bu_divisions ADD CONSTRAINT bu_divisions_business_unit_division_code_key UNIQUE (business_unit, division_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'bu_subscription_pkey' AND conrelid = 'public.bu_subscription'::regclass) THEN ALTER TABLE public.bu_subscription ADD CONSTRAINT bu_subscription_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'bu_subscription_bu_id_key' AND conrelid = 'public.bu_subscription'::regclass) THEN ALTER TABLE public.bu_subscription ADD CONSTRAINT bu_subscription_bu_id_key UNIQUE (bu_id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'budget_allocation_pkey' AND conrelid = 'public.budget_allocation'::regclass) THEN ALTER TABLE public.budget_allocation ADD CONSTRAINT budget_allocation_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'business_unit_modules_pkey' AND conrelid = 'public.business_unit_modules'::regclass) THEN ALTER TABLE public.business_unit_modules ADD CONSTRAINT business_unit_modules_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'business_unit_modules_business_unit_id_module_code_key' AND conrelid = 'public.business_unit_modules'::regclass) THEN ALTER TABLE public.business_unit_modules ADD CONSTRAINT business_unit_modules_business_unit_id_module_code_key UNIQUE (business_unit_id, module_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'business_units_pkey' AND conrelid = 'public.business_units'::regclass) THEN ALTER TABLE public.business_units ADD CONSTRAINT business_units_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'business_units_unit_code_key' AND conrelid = 'public.business_units'::regclass) THEN ALTER TABLE public.business_units ADD CONSTRAINT business_units_unit_code_key UNIQUE (unit_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'candidate_pipeline_pkey' AND conrelid = 'public.candidate_pipeline'::regclass) THEN ALTER TABLE public.candidate_pipeline ADD CONSTRAINT candidate_pipeline_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'certifications_pkey' AND conrelid = 'public.certifications'::regclass) THEN ALTER TABLE public.certifications ADD CONSTRAINT certifications_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'circuit_breaker_pkey' AND conrelid = 'public.circuit_breaker'::regclass) THEN ALTER TABLE public.circuit_breaker ADD CONSTRAINT circuit_breaker_pkey PRIMARY KEY (identifier, endpoint); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'circuit_breaker_state_check' AND conrelid = 'public.circuit_breaker'::regclass) THEN ALTER TABLE public.circuit_breaker ADD CONSTRAINT circuit_breaker_state_check CHECK ((state = ANY (ARRAY['CLOSED'::text, 'OPEN'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_config_pkey' AND conrelid = 'public.company_config'::regclass) THEN ALTER TABLE public.company_config ADD CONSTRAINT company_config_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_config_category_id_config_key_key' AND conrelid = 'public.company_config'::regclass) THEN ALTER TABLE public.company_config ADD CONSTRAINT company_config_category_id_config_key_key UNIQUE (category_id, config_key); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_config_data_type_check' AND conrelid = 'public.company_config'::regclass) THEN ALTER TABLE public.company_config ADD CONSTRAINT company_config_data_type_check CHECK ((data_type = ANY (ARRAY['number'::text, 'string'::text, 'boolean'::text, 'json'::text, 'array'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_licenses_pkey' AND conrelid = 'public.company_licenses'::regclass) THEN ALTER TABLE public.company_licenses ADD CONSTRAINT company_licenses_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_licenses_license_key_hash_key' AND conrelid = 'public.company_licenses'::regclass) THEN ALTER TABLE public.company_licenses ADD CONSTRAINT company_licenses_license_key_hash_key UNIQUE (license_key_hash); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_licenses_status_check' AND conrelid = 'public.company_licenses'::regclass) THEN ALTER TABLE public.company_licenses ADD CONSTRAINT company_licenses_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'REVOKED'::text, 'EXPIRED'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_licenses_tier_check' AND conrelid = 'public.company_licenses'::regclass) THEN ALTER TABLE public.company_licenses ADD CONSTRAINT company_licenses_tier_check CHECK (((tier >= 0) AND (tier <= 4))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'config_categories_pkey' AND conrelid = 'public.config_categories'::regclass) THEN ALTER TABLE public.config_categories ADD CONSTRAINT config_categories_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'corporate_licenses_pkey' AND conrelid = 'public.corporate_licenses'::regclass) THEN ALTER TABLE public.corporate_licenses ADD CONSTRAINT corporate_licenses_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'daftar_baru_pkey' AND conrelid = 'public.daftar_baru'::regclass) THEN ALTER TABLE public.daftar_baru ADD CONSTRAINT daftar_baru_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'dashboard_cache_pkey' AND conrelid = 'public.dashboard_cache'::regclass) THEN ALTER TABLE public.dashboard_cache ADD CONSTRAINT dashboard_cache_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'dashboard_cache_cache_key_key' AND conrelid = 'public.dashboard_cache'::regclass) THEN ALTER TABLE public.dashboard_cache ADD CONSTRAINT dashboard_cache_cache_key_key UNIQUE (cache_key); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'data_cache_pkey' AND conrelid = 'public.data_cache'::regclass) THEN ALTER TABLE public.data_cache ADD CONSTRAINT data_cache_pkey PRIMARY KEY (key); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'data_retention_rules_pkey' AND conrelid = 'public.data_retention_rules'::regclass) THEN ALTER TABLE public.data_retention_rules ADD CONSTRAINT data_retention_rules_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'data_retention_rules_table_name_key' AND conrelid = 'public.data_retention_rules'::regclass) THEN ALTER TABLE public.data_retention_rules ADD CONSTRAINT data_retention_rules_table_name_key UNIQUE (table_name); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'disciplinary_records_pkey' AND conrelid = 'public.disciplinary_records'::regclass) THEN ALTER TABLE public.disciplinary_records ADD CONSTRAINT disciplinary_records_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'emergency_procedures_pkey' AND conrelid = 'public.emergency_procedures'::regclass) THEN ALTER TABLE public.emergency_procedures ADD CONSTRAINT emergency_procedures_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_custom_fields_pkey' AND conrelid = 'public.employee_custom_fields'::regclass) THEN ALTER TABLE public.employee_custom_fields ADD CONSTRAINT employee_custom_fields_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_custom_fields_business_id_field_key_key' AND conrelid = 'public.employee_custom_fields'::regclass) THEN ALTER TABLE public.employee_custom_fields ADD CONSTRAINT employee_custom_fields_business_id_field_key_key UNIQUE (business_id, field_key); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_custom_values_pkey' AND conrelid = 'public.employee_custom_values'::regclass) THEN ALTER TABLE public.employee_custom_values ADD CONSTRAINT employee_custom_values_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_custom_values_nrp_field_id_key' AND conrelid = 'public.employee_custom_values'::regclass) THEN ALTER TABLE public.employee_custom_values ADD CONSTRAINT employee_custom_values_nrp_field_id_key UNIQUE (nrp, field_id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_documents_pkey' AND conrelid = 'public.employee_documents'::regclass) THEN ALTER TABLE public.employee_documents ADD CONSTRAINT employee_documents_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_mutations_pkey' AND conrelid = 'public.employee_mutations'::regclass) THEN ALTER TABLE public.employee_mutations ADD CONSTRAINT employee_mutations_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employees_core_pkey' AND conrelid = 'public.employees_core'::regclass) THEN ALTER TABLE public.employees_core ADD CONSTRAINT employees_core_pkey PRIMARY KEY (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employees_core_email_unique' AND conrelid = 'public.employees_core'::regclass) THEN ALTER TABLE public.employees_core ADD CONSTRAINT employees_core_email_unique UNIQUE (email); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employees_core_nik_format' AND conrelid = 'public.employees_core'::regclass) THEN ALTER TABLE public.employees_core ADD CONSTRAINT employees_core_nik_format CHECK (((char_length(btrim(nik)) >= 6) AND (char_length(btrim(nik)) <= 20))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employees_core_nik_not_null' AND conrelid = 'public.employees_core'::regclass) THEN ALTER TABLE public.employees_core ADD CONSTRAINT employees_core_nik_not_null CHECK (((nik IS NOT NULL) AND (btrim(nik) <> ''::text))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employees_extended_pkey' AND conrelid = 'public.employees_extended'::regclass) THEN ALTER TABLE public.employees_extended ADD CONSTRAINT employees_extended_pkey PRIMARY KEY (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'estate_blocks_pkey' AND conrelid = 'public.estate_blocks'::regclass) THEN ALTER TABLE public.estate_blocks ADD CONSTRAINT estate_blocks_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'estate_field_pkey' AND conrelid = 'public.estate_field'::regclass) THEN ALTER TABLE public.estate_field ADD CONSTRAINT estate_field_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'estate_harvest_pkey' AND conrelid = 'public.estate_harvest'::regclass) THEN ALTER TABLE public.estate_harvest ADD CONSTRAINT estate_harvest_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'estate_irrigation_pkey' AND conrelid = 'public.estate_irrigation'::regclass) THEN ALTER TABLE public.estate_irrigation ADD CONSTRAINT estate_irrigation_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'estate_nursery_pkey' AND conrelid = 'public.estate_nursery'::regclass) THEN ALTER TABLE public.estate_nursery ADD CONSTRAINT estate_nursery_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'estate_transport_pkey' AND conrelid = 'public.estate_transport'::regclass) THEN ALTER TABLE public.estate_transport ADD CONSTRAINT estate_transport_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'estate_yield_pkey' AND conrelid = 'public.estate_yield'::regclass) THEN ALTER TABLE public.estate_yield ADD CONSTRAINT estate_yield_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'exit_interviews_pkey' AND conrelid = 'public.exit_interviews'::regclass) THEN ALTER TABLE public.exit_interviews ADD CONSTRAINT exit_interviews_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'external_notification_logs_pkey' AND conrelid = 'public.external_notification_logs'::regclass) THEN ALTER TABLE public.external_notification_logs ADD CONSTRAINT external_notification_logs_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'external_notifications_pkey' AND conrelid = 'public.external_notifications'::regclass) THEN ALTER TABLE public.external_notifications ADD CONSTRAINT external_notifications_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'facility_requests_pkey' AND conrelid = 'public.facility_requests'::regclass) THEN ALTER TABLE public.facility_requests ADD CONSTRAINT facility_requests_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fatigue_data_pkey' AND conrelid = 'public.fatigue_data'::regclass) THEN ALTER TABLE public.fatigue_data ADD CONSTRAINT fatigue_data_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fatigue_data_level_chk' AND conrelid = 'public.fatigue_data'::regclass) THEN ALTER TABLE public.fatigue_data ADD CONSTRAINT fatigue_data_level_chk CHECK ((fatigue_level = ANY (ARRAY['LOW'::text, 'MEDIUM'::text, 'HIGH'::text, 'CRITICAL'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fatigue_data_status_chk' AND conrelid = 'public.fatigue_data'::regclass) THEN ALTER TABLE public.fatigue_data ADD CONSTRAINT fatigue_data_status_chk CHECK ((status = ANY (ARRAY['FIT'::text, 'CAUTION'::text, 'REST REQUIRED'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'feature_flags_pkey' AND conrelid = 'public.feature_flags'::regclass) THEN ALTER TABLE public.feature_flags ADD CONSTRAINT feature_flags_pkey PRIMARY KEY (name); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'feature_flags_name_key' AND conrelid = 'public.feature_flags'::regclass) THEN ALTER TABLE public.feature_flags ADD CONSTRAINT feature_flags_name_key UNIQUE (name); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'final_settlements_pkey' AND conrelid = 'public.final_settlements'::regclass) THEN ALTER TABLE public.final_settlements ADD CONSTRAINT final_settlements_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'forum_posts_pkey' AND conrelid = 'public.forum_posts'::regclass) THEN ALTER TABLE public.forum_posts ADD CONSTRAINT forum_posts_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'forum_replies_pkey' AND conrelid = 'public.forum_replies'::regclass) THEN ALTER TABLE public.forum_replies ADD CONSTRAINT forum_replies_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'harvest_records_pkey' AND conrelid = 'public.harvest_records'::regclass) THEN ALTER TABLE public.harvest_records ADD CONSTRAINT harvest_records_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'headcount_plans_pkey' AND conrelid = 'public.headcount_plans'::regclass) THEN ALTER TABLE public.headcount_plans ADD CONSTRAINT headcount_plans_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'heavy_equipment_pkey' AND conrelid = 'public.heavy_equipment'::regclass) THEN ALTER TABLE public.heavy_equipment ADD CONSTRAINT heavy_equipment_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'heavy_equipment_status_chk' AND conrelid = 'public.heavy_equipment'::regclass) THEN ALTER TABLE public.heavy_equipment ADD CONSTRAINT heavy_equipment_status_chk CHECK ((status = ANY (ARRAY['OPERATIONAL'::text, 'MAINTENANCE'::text, 'IDLE'::text, 'BREAKDOWN'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_ai_tasks_pkey' AND conrelid = 'public.hr_ai_tasks'::regclass) THEN ALTER TABLE public.hr_ai_tasks ADD CONSTRAINT hr_ai_tasks_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_attendance_pkey' AND conrelid = 'public.hr_attendance'::regclass) THEN ALTER TABLE public.hr_attendance ADD CONSTRAINT hr_attendance_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_audit_chain_pkey' AND conrelid = 'public.hr_audit_chain'::regclass) THEN ALTER TABLE public.hr_audit_chain ADD CONSTRAINT hr_audit_chain_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_benefit_catalog_pkey' AND conrelid = 'public.hr_benefit_catalog'::regclass) THEN ALTER TABLE public.hr_benefit_catalog ADD CONSTRAINT hr_benefit_catalog_pkey PRIMARY KEY (kode_benefit); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_benefits_pkey' AND conrelid = 'public.hr_benefits'::regclass) THEN ALTER TABLE public.hr_benefits ADD CONSTRAINT hr_benefits_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_calendar_pkey' AND conrelid = 'public.hr_calendar'::regclass) THEN ALTER TABLE public.hr_calendar ADD CONSTRAINT hr_calendar_pkey PRIMARY KEY (date); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_capability_pkey' AND conrelid = 'public.hr_capability'::regclass) THEN ALTER TABLE public.hr_capability ADD CONSTRAINT hr_capability_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_certifications_pkey' AND conrelid = 'public.hr_certifications'::regclass) THEN ALTER TABLE public.hr_certifications ADD CONSTRAINT hr_certifications_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_coaching_pkey' AND conrelid = 'public.hr_coaching'::regclass) THEN ALTER TABLE public.hr_coaching ADD CONSTRAINT hr_coaching_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_coaching_catalog_pkey' AND conrelid = 'public.hr_coaching_catalog'::regclass) THEN ALTER TABLE public.hr_coaching_catalog ADD CONSTRAINT hr_coaching_catalog_pkey PRIMARY KEY (type_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_competency_matrix_pkey' AND conrelid = 'public.hr_competency_matrix'::regclass) THEN ALTER TABLE public.hr_competency_matrix ADD CONSTRAINT hr_competency_matrix_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_competency_matrix_level_key' AND conrelid = 'public.hr_competency_matrix'::regclass) THEN ALTER TABLE public.hr_competency_matrix ADD CONSTRAINT hr_competency_matrix_level_key UNIQUE (level); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_compliance_pkey' AND conrelid = 'public.hr_compliance'::regclass) THEN ALTER TABLE public.hr_compliance ADD CONSTRAINT hr_compliance_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_compliance_catalog_pkey' AND conrelid = 'public.hr_compliance_catalog'::regclass) THEN ALTER TABLE public.hr_compliance_catalog ADD CONSTRAINT hr_compliance_catalog_pkey PRIMARY KEY (kode_kategori); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_critical_pkey' AND conrelid = 'public.hr_critical'::regclass) THEN ALTER TABLE public.hr_critical ADD CONSTRAINT hr_critical_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_engagement_pkey' AND conrelid = 'public.hr_engagement'::regclass) THEN ALTER TABLE public.hr_engagement ADD CONSTRAINT hr_engagement_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_equipment_util_pkey' AND conrelid = 'public.hr_equipment_util'::regclass) THEN ALTER TABLE public.hr_equipment_util ADD CONSTRAINT hr_equipment_util_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_exit_clearance_pkey' AND conrelid = 'public.hr_exit_clearance'::regclass) THEN ALTER TABLE public.hr_exit_clearance ADD CONSTRAINT hr_exit_clearance_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_finance_kpi_pkey' AND conrelid = 'public.hr_finance_kpi'::regclass) THEN ALTER TABLE public.hr_finance_kpi ADD CONSTRAINT hr_finance_kpi_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_kpi_calc_log_pkey' AND conrelid = 'public.hr_kpi_calc_log'::regclass) THEN ALTER TABLE public.hr_kpi_calc_log ADD CONSTRAINT hr_kpi_calc_log_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_kpi_config_pkey' AND conrelid = 'public.hr_kpi_config'::regclass) THEN ALTER TABLE public.hr_kpi_config ADD CONSTRAINT hr_kpi_config_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_learning_pkey' AND conrelid = 'public.hr_learning'::regclass) THEN ALTER TABLE public.hr_learning ADD CONSTRAINT hr_learning_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_leave_pkey' AND conrelid = 'public.hr_leave'::regclass) THEN ALTER TABLE public.hr_leave ADD CONSTRAINT hr_leave_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_medical_checkup_pkey' AND conrelid = 'public.hr_medical_checkup'::regclass) THEN ALTER TABLE public.hr_medical_checkup ADD CONSTRAINT hr_medical_checkup_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_monthly_snapshot_pkey' AND conrelid = 'public.hr_monthly_snapshot'::regclass) THEN ALTER TABLE public.hr_monthly_snapshot ADD CONSTRAINT hr_monthly_snapshot_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_notifications_pkey' AND conrelid = 'public.hr_notifications'::regclass) THEN ALTER TABLE public.hr_notifications ADD CONSTRAINT hr_notifications_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_okr_results_pkey' AND conrelid = 'public.hr_okr_results'::regclass) THEN ALTER TABLE public.hr_okr_results ADD CONSTRAINT hr_okr_results_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_okrs_pkey' AND conrelid = 'public.hr_okrs'::regclass) THEN ALTER TABLE public.hr_okrs ADD CONSTRAINT hr_okrs_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_okrs_status_check' AND conrelid = 'public.hr_okrs'::regclass) THEN ALTER TABLE public.hr_okrs ADD CONSTRAINT hr_okrs_status_check CHECK ((status = ANY (ARRAY['on_track'::text, 'at_risk'::text, 'behind'::text, 'completed'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_org_pkey' AND conrelid = 'public.hr_org'::regclass) THEN ALTER TABLE public.hr_org ADD CONSTRAINT hr_org_pkey PRIMARY KEY (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_overtime_pkey' AND conrelid = 'public.hr_overtime'::regclass) THEN ALTER TABLE public.hr_overtime ADD CONSTRAINT hr_overtime_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_payroll_pkey' AND conrelid = 'public.hr_payroll'::regclass) THEN ALTER TABLE public.hr_payroll ADD CONSTRAINT hr_payroll_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_penalty_matrix_pkey' AND conrelid = 'public.hr_penalty_matrix'::regclass) THEN ALTER TABLE public.hr_penalty_matrix ADD CONSTRAINT hr_penalty_matrix_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_penalty_matrix_severity_key' AND conrelid = 'public.hr_penalty_matrix'::regclass) THEN ALTER TABLE public.hr_penalty_matrix ADD CONSTRAINT hr_penalty_matrix_severity_key UNIQUE (severity); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_performance_pkey' AND conrelid = 'public.hr_performance'::regclass) THEN ALTER TABLE public.hr_performance ADD CONSTRAINT hr_performance_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_plantation_harvest_pkey' AND conrelid = 'public.hr_plantation_harvest'::regclass) THEN ALTER TABLE public.hr_plantation_harvest ADD CONSTRAINT hr_plantation_harvest_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_position_skills_pkey' AND conrelid = 'public.hr_position_skills'::regclass) THEN ALTER TABLE public.hr_position_skills ADD CONSTRAINT hr_position_skills_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_production_pkey' AND conrelid = 'public.hr_production'::regclass) THEN ALTER TABLE public.hr_production ADD CONSTRAINT hr_production_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_production_daily_pkey' AND conrelid = 'public.hr_production_daily'::regclass) THEN ALTER TABLE public.hr_production_daily ADD CONSTRAINT hr_production_daily_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_relations_pkey' AND conrelid = 'public.hr_relations'::regclass) THEN ALTER TABLE public.hr_relations ADD CONSTRAINT hr_relations_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_requests_pkey' AND conrelid = 'public.hr_requests'::regclass) THEN ALTER TABLE public.hr_requests ADD CONSTRAINT hr_requests_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_safety_pkey' AND conrelid = 'public.hr_safety'::regclass) THEN ALTER TABLE public.hr_safety ADD CONSTRAINT hr_safety_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_safety_incidents_pkey' AND conrelid = 'public.hr_safety_incidents'::regclass) THEN ALTER TABLE public.hr_safety_incidents ADD CONSTRAINT hr_safety_incidents_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_shift_master_pkey' AND conrelid = 'public.hr_shift_master'::regclass) THEN ALTER TABLE public.hr_shift_master ADD CONSTRAINT hr_shift_master_pkey PRIMARY KEY (shift_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_shift_swaps_pkey' AND conrelid = 'public.hr_shift_swaps'::regclass) THEN ALTER TABLE public.hr_shift_swaps ADD CONSTRAINT hr_shift_swaps_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_shift_swaps_status_check' AND conrelid = 'public.hr_shift_swaps'::regclass) THEN ALTER TABLE public.hr_shift_swaps ADD CONSTRAINT hr_shift_swaps_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_skills_pkey' AND conrelid = 'public.hr_skills'::regclass) THEN ALTER TABLE public.hr_skills ADD CONSTRAINT hr_skills_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_succession_pkey' AND conrelid = 'public.hr_succession'::regclass) THEN ALTER TABLE public.hr_succession ADD CONSTRAINT hr_succession_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_succession_matrix_pkey' AND conrelid = 'public.hr_succession_matrix'::regclass) THEN ALTER TABLE public.hr_succession_matrix ADD CONSTRAINT hr_succession_matrix_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_succession_matrix_readiness_level_key' AND conrelid = 'public.hr_succession_matrix'::regclass) THEN ALTER TABLE public.hr_succession_matrix ADD CONSTRAINT hr_succession_matrix_readiness_level_key UNIQUE (readiness_level); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_survey_responses_pkey' AND conrelid = 'public.hr_survey_responses'::regclass) THEN ALTER TABLE public.hr_survey_responses ADD CONSTRAINT hr_survey_responses_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_surveys_pkey' AND conrelid = 'public.hr_surveys'::regclass) THEN ALTER TABLE public.hr_surveys ADD CONSTRAINT hr_surveys_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_surveys_status_check' AND conrelid = 'public.hr_surveys'::regclass) THEN ALTER TABLE public.hr_surveys ADD CONSTRAINT hr_surveys_status_check CHECK ((status = ANY (ARRAY['active'::text, 'closed'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_talent_catalog_pkey' AND conrelid = 'public.hr_talent_catalog'::regclass) THEN ALTER TABLE public.hr_talent_catalog ADD CONSTRAINT hr_talent_catalog_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_task_board_pkey' AND conrelid = 'public.hr_task_board'::regclass) THEN ALTER TABLE public.hr_task_board ADD CONSTRAINT hr_task_board_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_task_board_priority_check' AND conrelid = 'public.hr_task_board'::regclass) THEN ALTER TABLE public.hr_task_board ADD CONSTRAINT hr_task_board_priority_check CHECK ((priority = ANY (ARRAY['high'::text, 'medium'::text, 'low'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_task_board_status_check' AND conrelid = 'public.hr_task_board'::regclass) THEN ALTER TABLE public.hr_task_board ADD CONSTRAINT hr_task_board_status_check CHECK ((status = ANY (ARRAY['todo'::text, 'doing'::text, 'done'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_tasks_pkey' AND conrelid = 'public.hr_tasks'::regclass) THEN ALTER TABLE public.hr_tasks ADD CONSTRAINT hr_tasks_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_training_catalog_pkey' AND conrelid = 'public.hr_training_catalog'::regclass) THEN ALTER TABLE public.hr_training_catalog ADD CONSTRAINT hr_training_catalog_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_voice_pkey' AND conrelid = 'public.hr_voice'::regclass) THEN ALTER TABLE public.hr_voice ADD CONSTRAINT hr_voice_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_voice_votes_pkey' AND conrelid = 'public.hr_voice_votes'::regclass) THEN ALTER TABLE public.hr_voice_votes ADD CONSTRAINT hr_voice_votes_pkey PRIMARY KEY (voice_id, nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_work_schedule_pkey' AND conrelid = 'public.hr_work_schedule'::regclass) THEN ALTER TABLE public.hr_work_schedule ADD CONSTRAINT hr_work_schedule_pkey PRIMARY KEY (divisi_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'incentives_pkey' AND conrelid = 'public.incentives'::regclass) THEN ALTER TABLE public.incentives ADD CONSTRAINT incentives_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'integration_marketplace_pkey' AND conrelid = 'public.integration_marketplace'::regclass) THEN ALTER TABLE public.integration_marketplace ADD CONSTRAINT integration_marketplace_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'integrations_pkey' AND conrelid = 'public.integrations'::regclass) THEN ALTER TABLE public.integrations ADD CONSTRAINT integrations_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'integrations_status_check' AND conrelid = 'public.integrations'::regclass) THEN ALTER TABLE public.integrations ADD CONSTRAINT integrations_status_check CHECK ((status = ANY (ARRAY['connected'::text, 'disconnected'::text, 'error'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'integrations_type_check' AND conrelid = 'public.integrations'::regclass) THEN ALTER TABLE public.integrations ADD CONSTRAINT integrations_type_check CHECK ((type = ANY (ARRAY['webhook'::text, 'api_key'::text, 'email'::text, 'sms'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'irrigation_blocks_pkey' AND conrelid = 'public.irrigation_blocks'::regclass) THEN ALTER TABLE public.irrigation_blocks ADD CONSTRAINT irrigation_blocks_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'jsa_data_pkey' AND conrelid = 'public.jsa_data'::regclass) THEN ALTER TABLE public.jsa_data ADD CONSTRAINT jsa_data_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'jsa_data_risk_chk' AND conrelid = 'public.jsa_data'::regclass) THEN ALTER TABLE public.jsa_data ADD CONSTRAINT jsa_data_risk_chk CHECK ((risk_level = ANY (ARRAY['LOW'::text, 'MEDIUM'::text, 'HIGH'::text, 'CRITICAL'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'jsa_data_status_chk' AND conrelid = 'public.jsa_data'::regclass) THEN ALTER TABLE public.jsa_data ADD CONSTRAINT jsa_data_status_chk CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'EXPIRED'::text, 'DRAFT'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'legal_documents_pkey' AND conrelid = 'public.legal_documents'::regclass) THEN ALTER TABLE public.legal_documents ADD CONSTRAINT legal_documents_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'letter_requests_pkey' AND conrelid = 'public.letter_requests'::regclass) THEN ALTER TABLE public.letter_requests ADD CONSTRAINT letter_requests_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'login_attempts_pkey' AND conrelid = 'public.login_attempts'::regclass) THEN ALTER TABLE public.login_attempts ADD CONSTRAINT login_attempts_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'login_attempts_attempt_type_check' AND conrelid = 'public.login_attempts'::regclass) THEN ALTER TABLE public.login_attempts ADD CONSTRAINT login_attempts_attempt_type_check CHECK ((attempt_type = ANY (ARRAY['admin'::text, 'worker'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_divisions_pkey' AND conrelid = 'public.master_divisions'::regclass) THEN ALTER TABLE public.master_divisions ADD CONSTRAINT master_divisions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_divisions_division_code_key' AND conrelid = 'public.master_divisions'::regclass) THEN ALTER TABLE public.master_divisions ADD CONSTRAINT master_divisions_division_code_key UNIQUE (division_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_employment_status_pkey' AND conrelid = 'public.master_employment_status'::regclass) THEN ALTER TABLE public.master_employment_status ADD CONSTRAINT master_employment_status_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_employment_status_status_code_key' AND conrelid = 'public.master_employment_status'::regclass) THEN ALTER TABLE public.master_employment_status ADD CONSTRAINT master_employment_status_status_code_key UNIQUE (status_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_job_levels_pkey' AND conrelid = 'public.master_job_levels'::regclass) THEN ALTER TABLE public.master_job_levels ADD CONSTRAINT master_job_levels_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_job_levels_level_code_key' AND conrelid = 'public.master_job_levels'::regclass) THEN ALTER TABLE public.master_job_levels ADD CONSTRAINT master_job_levels_level_code_key UNIQUE (level_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_locations_pkey' AND conrelid = 'public.master_locations'::regclass) THEN ALTER TABLE public.master_locations ADD CONSTRAINT master_locations_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_locations_location_code_key' AND conrelid = 'public.master_locations'::regclass) THEN ALTER TABLE public.master_locations ADD CONSTRAINT master_locations_location_code_key UNIQUE (location_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_positions_pkey' AND conrelid = 'public.master_positions'::regclass) THEN ALTER TABLE public.master_positions ADD CONSTRAINT master_positions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'master_positions_position_code_key' AND conrelid = 'public.master_positions'::regclass) THEN ALTER TABLE public.master_positions ADD CONSTRAINT master_positions_position_code_key UNIQUE (position_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mfa_factors_pkey' AND conrelid = 'public.mfa_factors'::regclass) THEN ALTER TABLE public.mfa_factors ADD CONSTRAINT mfa_factors_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_boiler_pkey' AND conrelid = 'public.mill_boiler'::regclass) THEN ALTER TABLE public.mill_boiler ADD CONSTRAINT mill_boiler_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_boiler_boiler_code_key' AND conrelid = 'public.mill_boiler'::regclass) THEN ALTER TABLE public.mill_boiler ADD CONSTRAINT mill_boiler_boiler_code_key UNIQUE (boiler_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_boiler_status_check' AND conrelid = 'public.mill_boiler'::regclass) THEN ALTER TABLE public.mill_boiler ADD CONSTRAINT mill_boiler_status_check CHECK ((status = ANY (ARRAY['RUNNING'::text, 'STANDBY'::text, 'MAINTENANCE'::text, 'OFFLINE'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_breakdown_pkey' AND conrelid = 'public.mill_breakdown'::regclass) THEN ALTER TABLE public.mill_breakdown ADD CONSTRAINT mill_breakdown_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_breakdowns_pkey' AND conrelid = 'public.mill_breakdowns'::regclass) THEN ALTER TABLE public.mill_breakdowns ADD CONSTRAINT mill_breakdowns_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_breakdowns_category_check' AND conrelid = 'public.mill_breakdowns'::regclass) THEN ALTER TABLE public.mill_breakdowns ADD CONSTRAINT mill_breakdowns_category_check CHECK ((category = ANY (ARRAY['MECHANICAL'::text, 'ELECTRICAL'::text, 'INSTRUMENT'::text, 'PROCESS'::text, 'SAFETY'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_breakdowns_severity_check' AND conrelid = 'public.mill_breakdowns'::regclass) THEN ALTER TABLE public.mill_breakdowns ADD CONSTRAINT mill_breakdowns_severity_check CHECK ((severity = ANY (ARRAY['LOW'::text, 'MEDIUM'::text, 'HIGH'::text, 'CRITICAL'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_breakdowns_status_check' AND conrelid = 'public.mill_breakdowns'::regclass) THEN ALTER TABLE public.mill_breakdowns ADD CONSTRAINT mill_breakdowns_status_check CHECK ((status = ANY (ARRAY['OPEN'::text, 'IN_PROGRESS'::text, 'RESOLVED'::text, 'CLOSED'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_maintenance_pkey' AND conrelid = 'public.mill_maintenance'::regclass) THEN ALTER TABLE public.mill_maintenance ADD CONSTRAINT mill_maintenance_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_maintenance_maintenance_type_check' AND conrelid = 'public.mill_maintenance'::regclass) THEN ALTER TABLE public.mill_maintenance ADD CONSTRAINT mill_maintenance_maintenance_type_check CHECK ((maintenance_type = ANY (ARRAY['PREVENTIVE'::text, 'PREDICTIVE'::text, 'CORRECTIVE'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_maintenance_priority_check' AND conrelid = 'public.mill_maintenance'::regclass) THEN ALTER TABLE public.mill_maintenance ADD CONSTRAINT mill_maintenance_priority_check CHECK ((priority = ANY (ARRAY['LOW'::text, 'MEDIUM'::text, 'HIGH'::text, 'CRITICAL'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_maintenance_status_check' AND conrelid = 'public.mill_maintenance'::regclass) THEN ALTER TABLE public.mill_maintenance ADD CONSTRAINT mill_maintenance_status_check CHECK ((status = ANY (ARRAY['SCHEDULED'::text, 'IN_PROGRESS'::text, 'COMPLETED'::text, 'OVERDUE'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_packing_pkey' AND conrelid = 'public.mill_packing'::regclass) THEN ALTER TABLE public.mill_packing ADD CONSTRAINT mill_packing_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_packing_product_type_check' AND conrelid = 'public.mill_packing'::regclass) THEN ALTER TABLE public.mill_packing ADD CONSTRAINT mill_packing_product_type_check CHECK ((product_type = ANY (ARRAY['CPO'::text, 'PK'::text, 'PKS'::text, 'OIL'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_packing_status_check' AND conrelid = 'public.mill_packing'::regclass) THEN ALTER TABLE public.mill_packing ADD CONSTRAINT mill_packing_status_check CHECK ((status = ANY (ARRAY['PACKED'::text, 'LOADED'::text, 'DISPATCHED'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_press_pkey' AND conrelid = 'public.mill_press'::regclass) THEN ALTER TABLE public.mill_press ADD CONSTRAINT mill_press_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_press_press_code_key' AND conrelid = 'public.mill_press'::regclass) THEN ALTER TABLE public.mill_press ADD CONSTRAINT mill_press_press_code_key UNIQUE (press_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_press_status_check' AND conrelid = 'public.mill_press'::regclass) THEN ALTER TABLE public.mill_press ADD CONSTRAINT mill_press_status_check CHECK ((status = ANY (ARRAY['RUNNING'::text, 'STANDBY'::text, 'MAINTENANCE'::text, 'OFFLINE'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_qc_pkey' AND conrelid = 'public.mill_qc'::regclass) THEN ALTER TABLE public.mill_qc ADD CONSTRAINT mill_qc_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_qc_results_pkey' AND conrelid = 'public.mill_qc_results'::regclass) THEN ALTER TABLE public.mill_qc_results ADD CONSTRAINT mill_qc_results_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_qc_results_result_check' AND conrelid = 'public.mill_qc_results'::regclass) THEN ALTER TABLE public.mill_qc_results ADD CONSTRAINT mill_qc_results_result_check CHECK ((result = ANY (ARRAY['PASS'::text, 'REVIEW'::text, 'REJECT'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mill_shift_pkey' AND conrelid = 'public.mill_shift'::regclass) THEN ALTER TABLE public.mill_shift ADD CONSTRAINT mill_shift_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mining_equipment_pkey' AND conrelid = 'public.mining_equipment'::regclass) THEN ALTER TABLE public.mining_equipment ADD CONSTRAINT mining_equipment_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mining_fatigue_pkey' AND conrelid = 'public.mining_fatigue'::regclass) THEN ALTER TABLE public.mining_fatigue ADD CONSTRAINT mining_fatigue_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mining_fuel_pkey' AND conrelid = 'public.mining_fuel'::regclass) THEN ALTER TABLE public.mining_fuel ADD CONSTRAINT mining_fuel_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mining_jsa_pkey' AND conrelid = 'public.mining_jsa'::regclass) THEN ALTER TABLE public.mining_jsa ADD CONSTRAINT mining_jsa_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mining_production_pkey' AND conrelid = 'public.mining_production'::regclass) THEN ALTER TABLE public.mining_production ADD CONSTRAINT mining_production_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mining_safety_pkey' AND conrelid = 'public.mining_safety'::regclass) THEN ALTER TABLE public.mining_safety ADD CONSTRAINT mining_safety_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mining_simper_pkey' AND conrelid = 'public.mining_simper'::regclass) THEN ALTER TABLE public.mining_simper ADD CONSTRAINT mining_simper_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'module_definitions_pkey' AND conrelid = 'public.module_definitions'::regclass) THEN ALTER TABLE public.module_definitions ADD CONSTRAINT module_definitions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'module_definitions_module_code_key' AND conrelid = 'public.module_definitions'::regclass) THEN ALTER TABLE public.module_definitions ADD CONSTRAINT module_definitions_module_code_key UNIQUE (module_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'module_definitions_minimum_tier_required_check' AND conrelid = 'public.module_definitions'::regclass) THEN ALTER TABLE public.module_definitions ADD CONSTRAINT module_definitions_minimum_tier_required_check CHECK (((minimum_tier_required >= 0) AND (minimum_tier_required <= 4))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'module_definitions_module_group_check' AND conrelid = 'public.module_definitions'::regclass) THEN ALTER TABLE public.module_definitions ADD CONSTRAINT module_definitions_module_group_check CHECK ((module_group = ANY (ARRAY['CORE'::text, 'INDUSTRY'::text, 'GOVERNANCE'::text, 'PLATFORM'::text, 'INTELLIGENCE'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'notification_config_pkey' AND conrelid = 'public.notification_config'::regclass) THEN ALTER TABLE public.notification_config ADD CONSTRAINT notification_config_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'notification_config_event_type_key' AND conrelid = 'public.notification_config'::regclass) THEN ALTER TABLE public.notification_config ADD CONSTRAINT notification_config_event_type_key UNIQUE (event_type); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'notifications_pkey' AND conrelid = 'public.notifications'::regclass) THEN ALTER TABLE public.notifications ADD CONSTRAINT notifications_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'nursery_blocks_pkey' AND conrelid = 'public.nursery_blocks'::regclass) THEN ALTER TABLE public.nursery_blocks ADD CONSTRAINT nursery_blocks_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'offboarding_checklist_pkey' AND conrelid = 'public.offboarding_checklist'::regclass) THEN ALTER TABLE public.offboarding_checklist ADD CONSTRAINT offboarding_checklist_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'offline_sync_pkey' AND conrelid = 'public.offline_sync'::regclass) THEN ALTER TABLE public.offline_sync ADD CONSTRAINT offline_sync_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'offline_sync_operation_check' AND conrelid = 'public.offline_sync'::regclass) THEN ALTER TABLE public.offline_sync ADD CONSTRAINT offline_sync_operation_check CHECK ((operation = ANY (ARRAY['INSERT'::text, 'UPDATE'::text, 'DELETE'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'offline_sync_status_check' AND conrelid = 'public.offline_sync'::regclass) THEN ALTER TABLE public.offline_sync ADD CONSTRAINT offline_sync_status_check CHECK ((status = ANY (ARRAY['PENDING'::text, 'SYNCED'::text, 'ERROR'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'onboarding_tasks_pkey' AND conrelid = 'public.onboarding_tasks'::regclass) THEN ALTER TABLE public.onboarding_tasks ADD CONSTRAINT onboarding_tasks_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'otp_attempts_pkey' AND conrelid = 'public.otp_attempts'::regclass) THEN ALTER TABLE public.otp_attempts ADD CONSTRAINT otp_attempts_pkey PRIMARY KEY (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'otp_store_pkey' AND conrelid = 'public.otp_store'::regclass) THEN ALTER TABLE public.otp_store ADD CONSTRAINT otp_store_pkey PRIMARY KEY (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'peer_recognitions_pkey' AND conrelid = 'public.peer_recognitions'::regclass) THEN ALTER TABLE public.peer_recognitions ADD CONSTRAINT peer_recognitions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'performance_notes_pkey' AND conrelid = 'public.performance_notes'::regclass) THEN ALTER TABLE public.performance_notes ADD CONSTRAINT performance_notes_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'permission_set_items_pkey' AND conrelid = 'public.permission_set_items'::regclass) THEN ALTER TABLE public.permission_set_items ADD CONSTRAINT permission_set_items_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'permission_set_items_permission_set_permission_code_key' AND conrelid = 'public.permission_set_items'::regclass) THEN ALTER TABLE public.permission_set_items ADD CONSTRAINT permission_set_items_permission_set_permission_code_key UNIQUE (permission_set, permission_code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'production_daily_pkey' AND conrelid = 'public.production_daily'::regclass) THEN ALTER TABLE public.production_daily ADD CONSTRAINT production_daily_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'push_subscriptions_pkey' AND conrelid = 'public.push_subscriptions'::regclass) THEN ALTER TABLE public.push_subscriptions ADD CONSTRAINT push_subscriptions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'push_subscriptions_endpoint_key' AND conrelid = 'public.push_subscriptions'::regclass) THEN ALTER TABLE public.push_subscriptions ADD CONSTRAINT push_subscriptions_endpoint_key UNIQUE (endpoint); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'rate_limits_pkey' AND conrelid = 'public.rate_limits'::regclass) THEN ALTER TABLE public.rate_limits ADD CONSTRAINT rate_limits_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'referrals_pkey' AND conrelid = 'public.referrals'::regclass) THEN ALTER TABLE public.referrals ADD CONSTRAINT referrals_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'reimbursements_pkey' AND conrelid = 'public.reimbursements'::regclass) THEN ALTER TABLE public.reimbursements ADD CONSTRAINT reimbursements_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'resignation_requests_pkey' AND conrelid = 'public.resignation_requests'::regclass) THEN ALTER TABLE public.resignation_requests ADD CONSTRAINT resignation_requests_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'reviews_360_pkey' AND conrelid = 'public.reviews_360'::regclass) THEN ALTER TABLE public.reviews_360 ADD CONSTRAINT reviews_360_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'role_codes_pkey' AND conrelid = 'public.role_codes'::regclass) THEN ALTER TABLE public.role_codes ADD CONSTRAINT role_codes_pkey PRIMARY KEY (code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'role_permission_sets_pkey' AND conrelid = 'public.role_permission_sets'::regclass) THEN ALTER TABLE public.role_permission_sets ADD CONSTRAINT role_permission_sets_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'role_permission_sets_role_code_permission_set_key' AND conrelid = 'public.role_permission_sets'::regclass) THEN ALTER TABLE public.role_permission_sets ADD CONSTRAINT role_permission_sets_role_code_permission_set_key UNIQUE (role_code, permission_set); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'safety_incidents_pkey' AND conrelid = 'public.safety_incidents'::regclass) THEN ALTER TABLE public.safety_incidents ADD CONSTRAINT safety_incidents_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'safety_incidents_severity_chk' AND conrelid = 'public.safety_incidents'::regclass) THEN ALTER TABLE public.safety_incidents ADD CONSTRAINT safety_incidents_severity_chk CHECK ((severity = ANY (ARRAY['LOW'::text, 'MEDIUM'::text, 'HIGH'::text, 'CRITICAL'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'safety_incidents_status_chk' AND conrelid = 'public.safety_incidents'::regclass) THEN ALTER TABLE public.safety_incidents ADD CONSTRAINT safety_incidents_status_chk CHECK ((status = ANY (ARRAY['OPEN'::text, 'INVESTIGATING'::text, 'CLOSED'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'safety_incidents_type_chk' AND conrelid = 'public.safety_incidents'::regclass) THEN ALTER TABLE public.safety_incidents ADD CONSTRAINT safety_incidents_type_chk CHECK ((incident_type = ANY (ARRAY['NEAR_MISS'::text, 'INCIDENT'::text, 'OBSERVATION'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'salary_adjustments_pkey' AND conrelid = 'public.salary_adjustments'::regclass) THEN ALTER TABLE public.salary_adjustments ADD CONSTRAINT salary_adjustments_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'schema_migrations_pkey' AND conrelid = 'public.schema_migrations'::regclass) THEN ALTER TABLE public.schema_migrations ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'schema_migrations_filename_key' AND conrelid = 'public.schema_migrations'::regclass) THEN ALTER TABLE public.schema_migrations ADD CONSTRAINT schema_migrations_filename_key UNIQUE (filename); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'screening_results_pkey' AND conrelid = 'public.screening_results'::regclass) THEN ALTER TABLE public.screening_results ADD CONSTRAINT screening_results_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'session_tokens_pkey' AND conrelid = 'public.session_tokens'::regclass) THEN ALTER TABLE public.session_tokens ADD CONSTRAINT session_tokens_pkey PRIMARY KEY (session_token); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'settings_pkey' AND conrelid = 'public.settings'::regclass) THEN ALTER TABLE public.settings ADD CONSTRAINT settings_pkey PRIMARY KEY (key); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'shift_assignments_pkey' AND conrelid = 'public.shift_assignments'::regclass) THEN ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'shift_assignments_nrp_shift_date_key' AND conrelid = 'public.shift_assignments'::regclass) THEN ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_nrp_shift_date_key UNIQUE (nrp, shift_date); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'shift_assignments_shift_type_check' AND conrelid = 'public.shift_assignments'::regclass) THEN ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_shift_type_check CHECK ((shift_type = ANY (ARRAY['PAGI'::text, 'SORE'::text, 'MALAM'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'shift_assignments_status_check' AND conrelid = 'public.shift_assignments'::regclass) THEN ALTER TABLE public.shift_assignments ADD CONSTRAINT shift_assignments_status_check CHECK ((status = ANY (ARRAY['ASSIGNED'::text, 'CHECKED_IN'::text, 'CHECKED_OUT'::text, 'ABSENT'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'shift_swaps_pkey' AND conrelid = 'public.shift_swaps'::regclass) THEN ALTER TABLE public.shift_swaps ADD CONSTRAINT shift_swaps_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'simper_data_pkey' AND conrelid = 'public.simper_data'::regclass) THEN ALTER TABLE public.simper_data ADD CONSTRAINT simper_data_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'simper_data_status_chk' AND conrelid = 'public.simper_data'::regclass) THEN ALTER TABLE public.simper_data ADD CONSTRAINT simper_data_status_chk CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'EXPIRED'::text, 'REVOKED'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'simulation_logs_pkey' AND conrelid = 'public.simulation_logs'::regclass) THEN ALTER TABLE public.simulation_logs ADD CONSTRAINT simulation_logs_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'simulations_pkey' AND conrelid = 'public.simulations'::regclass) THEN ALTER TABLE public.simulations ADD CONSTRAINT simulations_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'sites_pkey' AND conrelid = 'public.sites'::regclass) THEN ALTER TABLE public.sites ADD CONSTRAINT sites_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'sso_providers_pkey' AND conrelid = 'public.sso_providers'::regclass) THEN ALTER TABLE public.sso_providers ADD CONSTRAINT sso_providers_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'support_tickets_pkey' AND conrelid = 'public.support_tickets'::regclass) THEN ALTER TABLE public.support_tickets ADD CONSTRAINT support_tickets_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'support_tickets_priority_check' AND conrelid = 'public.support_tickets'::regclass) THEN ALTER TABLE public.support_tickets ADD CONSTRAINT support_tickets_priority_check CHECK ((priority = ANY (ARRAY['LOW'::text, 'NORMAL'::text, 'HIGH'::text, 'CRITICAL'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'support_tickets_status_check' AND conrelid = 'public.support_tickets'::regclass) THEN ALTER TABLE public.support_tickets ADD CONSTRAINT support_tickets_status_check CHECK ((status = ANY (ARRAY['OPEN'::text, 'IN_PROGRESS'::text, 'RESOLVED'::text, 'CLOSED'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'system_announcements_pkey' AND conrelid = 'public.system_announcements'::regclass) THEN ALTER TABLE public.system_announcements ADD CONSTRAINT system_announcements_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'system_announcements_type_check' AND conrelid = 'public.system_announcements'::regclass) THEN ALTER TABLE public.system_announcements ADD CONSTRAINT system_announcements_type_check CHECK ((type = ANY (ARRAY['info'::text, 'warning'::text, 'critical'::text]))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'system_changelog_pkey' AND conrelid = 'public.system_changelog'::regclass) THEN ALTER TABLE public.system_changelog ADD CONSTRAINT system_changelog_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'system_owner_identity_pkey' AND conrelid = 'public.system_owner_identity'::regclass) THEN ALTER TABLE public.system_owner_identity ADD CONSTRAINT system_owner_identity_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'system_owner_identity_auth_id_key' AND conrelid = 'public.system_owner_identity'::regclass) THEN ALTER TABLE public.system_owner_identity ADD CONSTRAINT system_owner_identity_auth_id_key UNIQUE (auth_id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'system_owner_identity_owner_email_key' AND conrelid = 'public.system_owner_identity'::regclass) THEN ALTER TABLE public.system_owner_identity ADD CONSTRAINT system_owner_identity_owner_email_key UNIQUE (owner_email); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'tier_pricing_pkey' AND conrelid = 'public.tier_pricing'::regclass) THEN ALTER TABLE public.tier_pricing ADD CONSTRAINT tier_pricing_pkey PRIMARY KEY (tier); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'tier_pricing_tier_check' AND conrelid = 'public.tier_pricing'::regclass) THEN ALTER TABLE public.tier_pricing ADD CONSTRAINT tier_pricing_tier_check CHECK (((tier >= 0) AND (tier <= 4))); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'timesheets_pkey' AND conrelid = 'public.timesheets'::regclass) THEN ALTER TABLE public.timesheets ADD CONSTRAINT timesheets_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'timesheets_nrp_work_date_key' AND conrelid = 'public.timesheets'::regclass) THEN ALTER TABLE public.timesheets ADD CONSTRAINT timesheets_nrp_work_date_key UNIQUE (nrp, work_date); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'transport_dispatch_pkey' AND conrelid = 'public.transport_dispatch'::regclass) THEN ALTER TABLE public.transport_dispatch ADD CONSTRAINT transport_dispatch_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'travel_requests_pkey' AND conrelid = 'public.travel_requests'::regclass) THEN ALTER TABLE public.travel_requests ADD CONSTRAINT travel_requests_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'user_consents_pkey' AND conrelid = 'public.user_consents'::regclass) THEN ALTER TABLE public.user_consents ADD CONSTRAINT user_consents_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'user_consents_nrp_consent_type_key' AND conrelid = 'public.user_consents'::regclass) THEN ALTER TABLE public.user_consents ADD CONSTRAINT user_consents_nrp_consent_type_key UNIQUE (nrp, consent_type); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'user_role_assignments_pkey' AND conrelid = 'public.user_role_assignments'::regclass) THEN ALTER TABLE public.user_role_assignments ADD CONSTRAINT user_role_assignments_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'user_role_assignments_nrp_role_code_scope_type_scope_bu_id_key' AND conrelid = 'public.user_role_assignments'::regclass) THEN ALTER TABLE public.user_role_assignments ADD CONSTRAINT user_role_assignments_nrp_role_code_scope_type_scope_bu_id_key UNIQUE (nrp, role_code, scope_type, scope_bu_id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'user_roles_pkey' AND conrelid = 'public.user_roles'::regclass) THEN ALTER TABLE public.user_roles ADD CONSTRAINT user_roles_pkey PRIMARY KEY (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'vacancies_pkey' AND conrelid = 'public.vacancies'::regclass) THEN ALTER TABLE public.vacancies ADD CONSTRAINT vacancies_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'validation_rules_pkey' AND conrelid = 'public.validation_rules'::regclass) THEN ALTER TABLE public.validation_rules ADD CONSTRAINT validation_rules_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'vendor_contracts_pkey' AND conrelid = 'public.vendor_contracts'::regclass) THEN ALTER TABLE public.vendor_contracts ADD CONSTRAINT vendor_contracts_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'vendors_pkey' AND conrelid = 'public.vendors'::regclass) THEN ALTER TABLE public.vendors ADD CONSTRAINT vendors_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'webhook_configs_pkey' AND conrelid = 'public.webhook_configs'::regclass) THEN ALTER TABLE public.webhook_configs ADD CONSTRAINT webhook_configs_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'webhook_deliveries_pkey' AND conrelid = 'public.webhook_deliveries'::regclass) THEN ALTER TABLE public.webhook_deliveries ADD CONSTRAINT webhook_deliveries_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'webhook_logs_pkey' AND conrelid = 'public.webhook_logs'::regclass) THEN ALTER TABLE public.webhook_logs ADD CONSTRAINT webhook_logs_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'webhook_subscriptions_pkey' AND conrelid = 'public.webhook_subscriptions'::regclass) THEN ALTER TABLE public.webhook_subscriptions ADD CONSTRAINT webhook_subscriptions_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'whistleblowers_pkey' AND conrelid = 'public.whistleblowers'::regclass) THEN ALTER TABLE public.whistleblowers ADD CONSTRAINT whistleblowers_pkey PRIMARY KEY (id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'worker_passwords_pkey' AND conrelid = 'public.worker_passwords'::regclass) THEN ALTER TABLE public.worker_passwords ADD CONSTRAINT worker_passwords_pkey PRIMARY KEY (nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'workforce_simulations_pkey' AND conrelid = 'public.workforce_simulations'::regclass) THEN ALTER TABLE public.workforce_simulations ADD CONSTRAINT workforce_simulations_pkey PRIMARY KEY (id); END IF; END $$;

-- ── FOREIGN KEYS (setelah semua tabel ada) ──────────────────────
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ai_conversations_user_id_fkey' AND conrelid = 'public.ai_conversations'::regclass) THEN ALTER TABLE public.ai_conversations ADD CONSTRAINT ai_conversations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'api_rate_limits_api_key_id_fkey' AND conrelid = 'public.api_rate_limits'::regclass) THEN ALTER TABLE public.api_rate_limits ADD CONSTRAINT api_rate_limits_api_key_id_fkey FOREIGN KEY (api_key_id) REFERENCES api_keys(id) ON DELETE CASCADE; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'asset_assignments_asset_id_fkey' AND conrelid = 'public.asset_assignments'::regclass) THEN ALTER TABLE public.asset_assignments ADD CONSTRAINT asset_assignments_asset_id_fkey FOREIGN KEY (asset_id) REFERENCES assets(id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'bu_subscription_bu_id_fkey' AND conrelid = 'public.bu_subscription'::regclass) THEN ALTER TABLE public.bu_subscription ADD CONSTRAINT bu_subscription_bu_id_fkey FOREIGN KEY (bu_id) REFERENCES business_units(id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'business_unit_modules_business_unit_id_fkey' AND conrelid = 'public.business_unit_modules'::regclass) THEN ALTER TABLE public.business_unit_modules ADD CONSTRAINT business_unit_modules_business_unit_id_fkey FOREIGN KEY (business_unit_id) REFERENCES business_units(id) ON DELETE CASCADE; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'business_unit_modules_module_code_fkey' AND conrelid = 'public.business_unit_modules'::regclass) THEN ALTER TABLE public.business_unit_modules ADD CONSTRAINT business_unit_modules_module_code_fkey FOREIGN KEY (module_code) REFERENCES module_definitions(module_code) ON DELETE CASCADE; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'candidate_pipeline_vacancy_id_fkey' AND conrelid = 'public.candidate_pipeline'::regclass) THEN ALTER TABLE public.candidate_pipeline ADD CONSTRAINT candidate_pipeline_vacancy_id_fkey FOREIGN KEY (vacancy_id) REFERENCES vacancies(id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_config_category_id_fkey' AND conrelid = 'public.company_config'::regclass) THEN ALTER TABLE public.company_config ADD CONSTRAINT company_config_category_id_fkey FOREIGN KEY (category_id) REFERENCES config_categories(id) ON DELETE CASCADE; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'company_licenses_business_unit_id_fkey' AND conrelid = 'public.company_licenses'::regclass) THEN ALTER TABLE public.company_licenses ADD CONSTRAINT company_licenses_business_unit_id_fkey FOREIGN KEY (business_unit_id) REFERENCES business_units(id) ON DELETE CASCADE; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employees_extended_nrp_fkey' AND conrelid = 'public.employees_extended'::regclass) THEN ALTER TABLE public.employees_extended ADD CONSTRAINT employees_extended_nrp_fkey FOREIGN KEY (nrp) REFERENCES employees_core(nrp); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'forum_replies_post_id_fkey' AND conrelid = 'public.forum_replies'::regclass) THEN ALTER TABLE public.forum_replies ADD CONSTRAINT forum_replies_post_id_fkey FOREIGN KEY (post_id) REFERENCES forum_posts(id) ON DELETE CASCADE; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_okr_results_okr_id_fkey' AND conrelid = 'public.hr_okr_results'::regclass) THEN ALTER TABLE public.hr_okr_results ADD CONSTRAINT hr_okr_results_okr_id_fkey FOREIGN KEY (okr_id) REFERENCES hr_okrs(id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_survey_responses_survey_id_fkey' AND conrelid = 'public.hr_survey_responses'::regclass) THEN ALTER TABLE public.hr_survey_responses ADD CONSTRAINT hr_survey_responses_survey_id_fkey FOREIGN KEY (survey_id) REFERENCES hr_surveys(id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'hr_voice_votes_voice_id_fkey' AND conrelid = 'public.hr_voice_votes'::regclass) THEN ALTER TABLE public.hr_voice_votes ADD CONSTRAINT hr_voice_votes_voice_id_fkey FOREIGN KEY (voice_id) REFERENCES hr_voice(id) ON DELETE CASCADE; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'reimbursements_travel_id_fkey' AND conrelid = 'public.reimbursements'::regclass) THEN ALTER TABLE public.reimbursements ADD CONSTRAINT reimbursements_travel_id_fkey FOREIGN KEY (travel_id) REFERENCES travel_requests(id); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_ura_role_code' AND conrelid = 'public.user_role_assignments'::regclass) THEN ALTER TABLE public.user_role_assignments ADD CONSTRAINT fk_ura_role_code FOREIGN KEY (role_code) REFERENCES role_codes(code); END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_ur_role' AND conrelid = 'public.user_roles'::regclass) THEN ALTER TABLE public.user_roles ADD CONSTRAINT fk_ur_role FOREIGN KEY (role) REFERENCES role_codes(code); END IF; END $$;

-- ── INDEXES (non-constraint) ────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_admin_roles_code ON public.admin_roles USING btree (role_code);
CREATE INDEX IF NOT EXISTS idx_admin_roles_scope ON public.admin_roles USING btree (scope_type, scope_id);
CREATE INDEX IF NOT EXISTS ai_conversations_created_idx ON public.ai_conversations USING btree (created_at DESC);
CREATE INDEX IF NOT EXISTS ai_documents_context_idx ON public.ai_documents USING btree (context);
CREATE INDEX IF NOT EXISTS ai_documents_embedding_idx ON public.ai_documents USING ivfflat (embedding vector_cosine_ops) WITH (lists='20');
CREATE INDEX IF NOT EXISTS idx_api_keys_active ON public.api_keys USING btree (is_active) WHERE (is_active = true);
CREATE INDEX IF NOT EXISTS idx_api_keys_hash ON public.api_keys USING btree (key_hash);
CREATE INDEX IF NOT EXISTS idx_asset_assignments_asset ON public.asset_assignments USING btree (asset_id);
CREATE INDEX IF NOT EXISTS idx_assets_category ON public.assets USING btree (category);
CREATE INDEX IF NOT EXISTS idx_assets_status ON public.assets USING btree (status);
CREATE INDEX IF NOT EXISTS idx_audit_chain_hash ON public.audit_chain USING btree (log_hash);
CREATE INDEX IF NOT EXISTS idx_al_a ON public.audit_log USING btree (action);
CREATE INDEX IF NOT EXISTS idx_al_gin ON public.audit_log USING gin (to_tsvector('simple'::regconfig, COALESCE(message, ''::text)));
CREATE INDEX IF NOT EXISTS idx_audit_log_timestamp ON public.audit_log USING btree ("timestamp");
CREATE INDEX IF NOT EXISTS idx_audit_log_owner_action ON public.audit_log_owner USING btree (action);
CREATE INDEX IF NOT EXISTS idx_audit_log_owner_created ON public.audit_log_owner USING btree (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_auth_testing_override_nrp ON public.auth_testing_override USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_badges_nrp ON public.badges USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_bu_div_status ON public.bu_divisions USING btree (status);
CREATE INDEX IF NOT EXISTS idx_bs_bu ON public.bu_subscription USING btree (bu_id);
CREATE INDEX IF NOT EXISTS idx_budget_allocation_divisi ON public.budget_allocation USING btree (divisi);
CREATE INDEX IF NOT EXISTS idx_candidate_pipeline_vacancy ON public.candidate_pipeline USING btree (vacancy_id);
CREATE INDEX IF NOT EXISTS idx_certifications_expiry ON public.certifications USING btree (expiry_date);
CREATE INDEX IF NOT EXISTS idx_certifications_nrp ON public.certifications USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_company_config_category ON public.company_config USING btree (category_id);
CREATE INDEX IF NOT EXISTS idx_company_config_key ON public.company_config USING btree (config_key);
CREATE INDEX IF NOT EXISTS idx_company_licenses_bu ON public.company_licenses USING btree (business_unit_id, is_active);
CREATE INDEX IF NOT EXISTS idx_disciplinary_records_nrp ON public.disciplinary_records USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_employee_mutations_nrp ON public.employee_mutations USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_estate_blocks_division ON public.estate_blocks USING btree (division);
CREATE INDEX IF NOT EXISTS idx_exit_interviews_nrp ON public.exit_interviews USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_facility_requests_nrp ON public.facility_requests USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_final_settlements_nrp ON public.final_settlements USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_harvest_date ON public.harvest_records USING btree (harvest_date);
CREATE INDEX IF NOT EXISTS idx_harvest_worker ON public.harvest_records USING btree (worker_nrp);
CREATE INDEX IF NOT EXISTS idx_headcount_plans_divisi ON public.headcount_plans USING btree (divisi);
CREATE INDEX IF NOT EXISTS idx_att_date_range ON public.hr_attendance USING btree (date DESC);
CREATE INDEX IF NOT EXISTS idx_att_nrp_date_d ON public.hr_attendance USING btree (nrp, date DESC);
CREATE INDEX IF NOT EXISTS idx_att_sh ON public.hr_attendance USING btree (shift) WHERE (shift IS NOT NULL);
CREATE INDEX IF NOT EXISTS idx_attendance_date ON public.hr_attendance USING btree (date);
CREATE INDEX IF NOT EXISTS idx_attendance_nrp ON public.hr_attendance USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_attendance_nrp_date ON public.hr_attendance USING btree (nrp, date);
CREATE INDEX IF NOT EXISTS idx_hr_benefits_nrp ON public.hr_benefits USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_hr_capability_nrp ON public.hr_capability USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_hr_engagement_nrp ON public.hr_engagement USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_kpi_config_periode ON public.hr_kpi_config USING btree (periode);
CREATE INDEX IF NOT EXISTS idx_kpi_config_position ON public.hr_kpi_config USING btree (position_code);
CREATE INDEX IF NOT EXISTS idx_hr_learning_nrp ON public.hr_learning USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_leave_nrp ON public.hr_leave USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_leave_nrp_tahun ON public.hr_leave USING btree (nrp, tahun);
CREATE INDEX IF NOT EXISTS idx_leave_tahun ON public.hr_leave USING btree (tahun);
CREATE INDEX IF NOT EXISTS idx_ln_t ON public.hr_leave USING btree (tahun);
CREATE INDEX IF NOT EXISTS idx_ln_th ON public.hr_leave USING btree (nrp, tahun DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_nrp ON public.hr_notifications USING btree (nrp, is_read);
CREATE INDEX IF NOT EXISTS idx_hr_org_status ON public.hr_org USING btree (status);
CREATE INDEX IF NOT EXISTS idx_org_atasan ON public.hr_org USING btree (atasan_nrp, nrp);
CREATE INDEX IF NOT EXISTS idx_ot_dr ON public.hr_overtime USING btree (date DESC);
CREATE INDEX IF NOT EXISTS idx_ot_nd ON public.hr_overtime USING btree (nrp, date DESC);
CREATE INDEX IF NOT EXISTS idx_ot_st ON public.hr_overtime USING btree (status) WHERE (status IS NOT NULL);
CREATE INDEX IF NOT EXISTS idx_overtime_nrp ON public.hr_overtime USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_overtime_nrp_date ON public.hr_overtime USING btree (nrp, date);
CREATE INDEX IF NOT EXISTS idx_overtime_status ON public.hr_overtime USING btree (status);
CREATE INDEX IF NOT EXISTS idx_pay_np ON public.hr_payroll USING btree (nrp, periode DESC);
CREATE INDEX IF NOT EXISTS idx_pay_ns ON public.hr_payroll USING btree (net_salary) WHERE (net_salary > (0)::numeric);
CREATE INDEX IF NOT EXISTS idx_payroll_nrp ON public.hr_payroll USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_payroll_nrp_periode ON public.hr_payroll USING btree (nrp, periode);
CREATE INDEX IF NOT EXISTS idx_payroll_periode ON public.hr_payroll USING btree (periode);
CREATE INDEX IF NOT EXISTS idx_perf_nrp_periode ON public.hr_performance USING btree (nrp, periode DESC, kpi_score);
CREATE INDEX IF NOT EXISTS idx_performance_nrp_periode ON public.hr_performance USING btree (nrp, periode);
CREATE INDEX IF NOT EXISTS idx_pf_ks ON public.hr_performance USING btree (kpi_score) WHERE (kpi_score > (0)::numeric);
CREATE INDEX IF NOT EXISTS idx_pf_np ON public.hr_performance USING btree (nrp, periode DESC);
CREATE INDEX IF NOT EXISTS idx_pf_pr ON public.hr_performance USING btree (periode DESC);
CREATE INDEX IF NOT EXISTS idx_production_nrp_date ON public.hr_production_daily USING btree (nrp, date);
CREATE INDEX IF NOT EXISTS idx_requests_nrp ON public.hr_requests USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_requests_nrp_status ON public.hr_requests USING btree (nrp, status);
CREATE INDEX IF NOT EXISTS idx_requests_status ON public.hr_requests USING btree (status);
CREATE INDEX IF NOT EXISTS idx_requests_status_type ON public.hr_requests USING btree (status, type, nrp, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_requests_type ON public.hr_requests USING btree (type);
CREATE INDEX IF NOT EXISTS idx_safety_date ON public.hr_safety USING btree (date);
CREATE INDEX IF NOT EXISTS idx_skills_nrp ON public.hr_skills USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_tasks_assignee ON public.hr_tasks USING btree (assignee_nrp);
CREATE INDEX IF NOT EXISTS idx_tasks_status ON public.hr_tasks USING btree (status);
CREATE INDEX IF NOT EXISTS idx_voice_nrp ON public.hr_voice USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_voice_status ON public.hr_voice USING btree (type);
CREATE INDEX IF NOT EXISTS idx_incentives_nrp ON public.incentives USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_integrations_status ON public.integrations USING btree (status);
CREATE INDEX IF NOT EXISTS idx_login_attempts_lookup ON public.login_attempts USING btree (identifier, attempt_type, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_login_attempts_success ON public.login_attempts USING btree (success, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_mfa_factors_nrp ON public.mfa_factors USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_notification_config_event ON public.notification_config USING btree (event_type);
CREATE INDEX IF NOT EXISTS idx_offline_sync_nrp_status ON public.offline_sync USING btree (nrp, status);
CREATE INDEX IF NOT EXISTS idx_onboarding_nrp ON public.onboarding_tasks USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_onboarding_status ON public.onboarding_tasks USING btree (status);
CREATE INDEX IF NOT EXISTS idx_notes_author ON public.performance_notes USING btree (author_nrp);
CREATE INDEX IF NOT EXISTS idx_notes_nrp ON public.performance_notes USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_performance_notes_nrp ON public.performance_notes USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_psi_set ON public.permission_set_items USING btree (permission_set);
CREATE INDEX IF NOT EXISTS idx_push_subscriptions_nrp ON public.push_subscriptions USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_rate_limits_lookup ON public.rate_limits USING btree (identifier, action, window_start);
CREATE INDEX IF NOT EXISTS idx_rate_limits_window_start ON public.rate_limits USING btree (window_start);
CREATE UNIQUE INDEX IF NOT EXISTS uq_rate_limits_ident_action_window ON public.rate_limits USING btree (identifier, action, window_start);
CREATE INDEX IF NOT EXISTS idx_referrals_nrp ON public.referrals USING btree (referrer_nrp);
CREATE INDEX IF NOT EXISTS idx_reimbursements_nrp ON public.reimbursements USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_reviews_period ON public.reviews_360 USING btree (period);
CREATE INDEX IF NOT EXISTS idx_reviews_reviewee ON public.reviews_360 USING btree (reviewee_nrp);
CREATE INDEX IF NOT EXISTS idx_reviews_status ON public.reviews_360 USING btree (status);
CREATE INDEX IF NOT EXISTS idx_rps_role ON public.role_permission_sets USING btree (role_code);
CREATE INDEX IF NOT EXISTS idx_schema_migrations_filename ON public.schema_migrations USING btree (filename);
CREATE INDEX IF NOT EXISTS idx_session_tokens_expires ON public.session_tokens USING btree (expires_at);
CREATE INDEX IF NOT EXISTS idx_session_tokens_expires_active ON public.session_tokens USING btree (expires_at);
CREATE INDEX IF NOT EXISTS idx_st_n ON public.session_tokens USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_shift_swaps_date ON public.shift_swaps USING btree (swap_date);
CREATE INDEX IF NOT EXISTS idx_sites_status ON public.sites USING btree (status);
CREATE INDEX IF NOT EXISTS idx_support_tickets_status ON public.support_tickets USING btree (status);
CREATE INDEX IF NOT EXISTS idx_system_announcements_active ON public.system_announcements USING btree (start_at, end_at);
CREATE INDEX IF NOT EXISTS idx_system_changelog_version ON public.system_changelog USING btree (version);
CREATE INDEX IF NOT EXISTS idx_system_owner_auth ON public.system_owner_identity USING btree (auth_id);
CREATE INDEX IF NOT EXISTS idx_timesheets_nrp_date ON public.timesheets USING btree (nrp, work_date);
CREATE INDEX IF NOT EXISTS idx_dispatch_date ON public.transport_dispatch USING btree (dispatch_date);
CREATE INDEX IF NOT EXISTS idx_dispatch_status ON public.transport_dispatch USING btree (status);
CREATE INDEX IF NOT EXISTS idx_travel_requests_nrp ON public.travel_requests USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_uc_nrp ON public.user_consents USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_uc_type ON public.user_consents USING btree (consent_type);
CREATE INDEX IF NOT EXISTS idx_ura_nrp ON public.user_role_assignments USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_ura_role ON public.user_role_assignments USING btree (role_code);
CREATE INDEX IF NOT EXISTS idx_ur_n ON public.user_roles USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_ur_r ON public.user_roles USING btree (role);
CREATE INDEX IF NOT EXISTS idx_user_roles_nrp ON public.user_roles USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_user_roles_role ON public.user_roles USING btree (role_level);
CREATE INDEX IF NOT EXISTS idx_user_roles_scope ON public.user_roles USING btree (scope_divisi);
CREATE INDEX IF NOT EXISTS idx_vacancies_status ON public.vacancies USING btree (status);
CREATE INDEX IF NOT EXISTS idx_whistleblowers_status ON public.whistleblowers USING btree (status);
CREATE INDEX IF NOT EXISTS idx_worker_passwords_nrp ON public.worker_passwords USING btree (nrp);
CREATE INDEX IF NOT EXISTS idx_simulation_nrp ON public.workforce_simulations USING btree (nrp);

-- ── SEQUENCE OWNERSHIP ──────────────────────────────────────────
ALTER SEQUENCE public.active_sessions_id_seq OWNED BY public.active_sessions.id;
ALTER SEQUENCE public.admin_division_access_id_seq OWNED BY public.admin_division_access.id;
ALTER SEQUENCE public.admin_roles_id_seq OWNED BY public.admin_roles.id;
ALTER SEQUENCE public.ai_rate_limits_id_seq OWNED BY public.ai_rate_limits.id;
ALTER SEQUENCE public.api_keys_id_seq OWNED BY public.api_keys.id;
ALTER SEQUENCE public.api_rate_limits_id_seq OWNED BY public.api_rate_limits.id;
ALTER SEQUENCE public.approval_config_id_seq OWNED BY public.approval_config.id;
ALTER SEQUENCE public.asset_assignments_id_seq OWNED BY public.asset_assignments.id;
ALTER SEQUENCE public.audit_chain_id_seq OWNED BY public.audit_chain.id;
ALTER SEQUENCE public.audit_log_id_seq OWNED BY public.audit_log.id;
ALTER SEQUENCE public.bu_divisions_id_seq OWNED BY public.bu_divisions.id;
ALTER SEQUENCE public.bu_subscription_id_seq OWNED BY public.bu_subscription.id;
ALTER SEQUENCE public.budget_allocation_id_seq OWNED BY public.budget_allocation.id;
ALTER SEQUENCE public.daftar_baru_id_seq OWNED BY public.daftar_baru.id;
ALTER SEQUENCE public.dashboard_cache_id_seq OWNED BY public.dashboard_cache.id;
ALTER SEQUENCE public.emergency_procedures_id_seq OWNED BY public.emergency_procedures.id;
ALTER SEQUENCE public.employee_custom_fields_id_seq OWNED BY public.employee_custom_fields.id;
ALTER SEQUENCE public.employee_custom_values_id_seq OWNED BY public.employee_custom_values.id;
ALTER SEQUENCE public.employee_mutations_id_seq OWNED BY public.employee_mutations.id;
ALTER SEQUENCE public.external_notification_logs_id_seq OWNED BY public.external_notification_logs.id;
ALTER SEQUENCE public.external_notifications_id_seq OWNED BY public.external_notifications.id;
ALTER SEQUENCE public.fatigue_data_id_seq OWNED BY public.fatigue_data.id;
ALTER SEQUENCE public.headcount_plans_id_seq OWNED BY public.headcount_plans.id;
ALTER SEQUENCE public.hr_attendance_id_seq OWNED BY public.hr_attendance.id;
ALTER SEQUENCE public.hr_audit_chain_id_seq OWNED BY public.hr_audit_chain.id;
ALTER SEQUENCE public.hr_capability_id_seq OWNED BY public.hr_capability.id;
ALTER SEQUENCE public.hr_coaching_id_seq OWNED BY public.hr_coaching.id;
ALTER SEQUENCE public.hr_competency_matrix_id_seq OWNED BY public.hr_competency_matrix.id;
ALTER SEQUENCE public.hr_critical_id_seq OWNED BY public.hr_critical.id;
ALTER SEQUENCE public.hr_engagement_id_seq OWNED BY public.hr_engagement.id;
ALTER SEQUENCE public.hr_equipment_util_id_seq OWNED BY public.hr_equipment_util.id;
ALTER SEQUENCE public.hr_exit_clearance_id_seq OWNED BY public.hr_exit_clearance.id;
ALTER SEQUENCE public.hr_finance_kpi_id_seq OWNED BY public.hr_finance_kpi.id;
ALTER SEQUENCE public.hr_kpi_calc_log_id_seq OWNED BY public.hr_kpi_calc_log.id;
ALTER SEQUENCE public.hr_kpi_config_id_seq OWNED BY public.hr_kpi_config.id;
ALTER SEQUENCE public.hr_learning_id_seq OWNED BY public.hr_learning.id;
ALTER SEQUENCE public.hr_leave_id_seq OWNED BY public.hr_leave.id;
ALTER SEQUENCE public.hr_medical_checkup_id_seq OWNED BY public.hr_medical_checkup.id;
ALTER SEQUENCE public.hr_monthly_snapshot_id_seq OWNED BY public.hr_monthly_snapshot.id;
ALTER SEQUENCE public.hr_okr_results_id_seq OWNED BY public.hr_okr_results.id;
ALTER SEQUENCE public.hr_okrs_id_seq OWNED BY public.hr_okrs.id;
ALTER SEQUENCE public.hr_payroll_id_seq OWNED BY public.hr_payroll.id;
ALTER SEQUENCE public.hr_penalty_matrix_id_seq OWNED BY public.hr_penalty_matrix.id;
ALTER SEQUENCE public.hr_performance_id_seq OWNED BY public.hr_performance.id;
ALTER SEQUENCE public.hr_plantation_harvest_id_seq OWNED BY public.hr_plantation_harvest.id;
ALTER SEQUENCE public.hr_position_skills_id_seq OWNED BY public.hr_position_skills.id;
ALTER SEQUENCE public.hr_production_daily_id_seq OWNED BY public.hr_production_daily.id;
ALTER SEQUENCE public.hr_production_id_seq OWNED BY public.hr_production.id;
ALTER SEQUENCE public.hr_relations_id_seq OWNED BY public.hr_relations.id;
ALTER SEQUENCE public.hr_safety_id_seq OWNED BY public.hr_safety.id;
ALTER SEQUENCE public.hr_safety_incidents_id_seq OWNED BY public.hr_safety_incidents.id;
ALTER SEQUENCE public.hr_shift_swaps_id_seq OWNED BY public.hr_shift_swaps.id;
ALTER SEQUENCE public.hr_succession_matrix_id_seq OWNED BY public.hr_succession_matrix.id;
ALTER SEQUENCE public.hr_survey_responses_id_seq OWNED BY public.hr_survey_responses.id;
ALTER SEQUENCE public.hr_surveys_id_seq OWNED BY public.hr_surveys.id;
ALTER SEQUENCE public.hr_task_board_id_seq OWNED BY public.hr_task_board.id;
ALTER SEQUENCE public.irrigation_blocks_id_seq OWNED BY public.irrigation_blocks.id;
ALTER SEQUENCE public.login_attempts_id_seq OWNED BY public.login_attempts.id;
ALTER SEQUENCE public.master_divisions_id_seq OWNED BY public.master_divisions.id;
ALTER SEQUENCE public.master_employment_status_id_seq OWNED BY public.master_employment_status.id;
ALTER SEQUENCE public.master_job_levels_id_seq OWNED BY public.master_job_levels.id;
ALTER SEQUENCE public.master_locations_id_seq OWNED BY public.master_locations.id;
ALTER SEQUENCE public.master_positions_id_seq OWNED BY public.master_positions.id;
ALTER SEQUENCE public.mill_boiler_id_seq OWNED BY public.mill_boiler.id;
ALTER SEQUENCE public.mill_breakdowns_id_seq OWNED BY public.mill_breakdowns.id;
ALTER SEQUENCE public.mill_maintenance_id_seq OWNED BY public.mill_maintenance.id;
ALTER SEQUENCE public.mill_packing_id_seq OWNED BY public.mill_packing.id;
ALTER SEQUENCE public.mill_press_id_seq OWNED BY public.mill_press.id;
ALTER SEQUENCE public.mill_qc_results_id_seq OWNED BY public.mill_qc_results.id;
ALTER SEQUENCE public.nursery_blocks_id_seq OWNED BY public.nursery_blocks.id;
ALTER SEQUENCE public.offboarding_checklist_id_seq OWNED BY public.offboarding_checklist.id;
ALTER SEQUENCE public.performance_notes_id_seq OWNED BY public.performance_notes.id;
ALTER SEQUENCE public.permission_set_items_id_seq OWNED BY public.permission_set_items.id;
ALTER SEQUENCE public.production_daily_id_seq OWNED BY public.production_daily.id;
ALTER SEQUENCE public.push_subscriptions_id_seq OWNED BY public.push_subscriptions.id;
ALTER SEQUENCE public.rate_limits_id_seq OWNED BY public.rate_limits.id;
ALTER SEQUENCE public.role_permission_sets_id_seq OWNED BY public.role_permission_sets.id;
ALTER SEQUENCE public.schema_migrations_id_seq OWNED BY public.schema_migrations.id;
ALTER SEQUENCE public.shift_assignments_id_seq OWNED BY public.shift_assignments.id;
ALTER SEQUENCE public.simulation_logs_id_seq OWNED BY public.simulation_logs.id;
ALTER SEQUENCE public.sso_providers_id_seq OWNED BY public.sso_providers.id;
ALTER SEQUENCE public.system_owner_identity_id_seq OWNED BY public.system_owner_identity.id;
ALTER SEQUENCE public.timesheets_id_seq OWNED BY public.timesheets.id;
ALTER SEQUENCE public.user_consents_id_seq OWNED BY public.user_consents.id;
ALTER SEQUENCE public.user_role_assignments_id_seq OWNED BY public.user_role_assignments.id;
ALTER SEQUENCE public.validation_rules_id_seq OWNED BY public.validation_rules.id;
ALTER SEQUENCE public.webhook_configs_id_seq OWNED BY public.webhook_configs.id;
ALTER SEQUENCE public.webhook_logs_id_seq OWNED BY public.webhook_logs.id;
ALTER SEQUENCE public.workforce_simulations_id_seq OWNED BY public.workforce_simulations.id;

-- ── VIEWS ───────────────────────────────────────────────────────
-- DULU daripada FUNCTIONS: fungsi LANGUAGE sql divalidasi saat dibuat, jadi
-- view (mis. employees_master) harus sudah ada sebelum fungsi yang membacanya.
CREATE OR REPLACE VIEW public.employees_master AS
SELECT c.nrp,
    c.employee_id,
    c.nik,
    c.nama,
    c.email,
    c.divisi,
    c.posisi,
    c.status_kerja,
    c.status_kerja_internal,
    c.business_unit,
    c.business_unit_id,
    c.site_id,
    c.role_level,
    c.auth_id,
    c.is_active,
    c.jabatan,
    c.divisi_code,
    c.position_code,
    c.level_jabatan,
    c.tanggal_masuk,
    c.contract_end_date,
    c.resign_date,
    c.lokasi_penempatan,
    c.updated_by,
    c.created_at,
    c.updated_at,
    e.tanggal_lahir,
    e.jenis_kelamin,
    e.alamat,
    e.no_hp,
    e.nik_encrypted,
    e.npwp_encrypted,
    e.alamat_encrypted,
    e.no_hp_encrypted,
    e.kk,
    e.npwp,
    e.tempat_lahir,
    e.golongan_darah,
    e.alamat_domisili,
    e.darurat_nama,
    e.darurat_hubungan,
    e.darurat_no_hp,
    e.status_pernikahan,
    e.jumlah_tanggungan,
    e.status_ptkp,
    e.nama_pasangan,
    e.nik_pasangan,
    e.nama_anak1,
    e.tgl_lahir_anak1,
    e.nik_anak1,
    e.nama_anak2,
    e.tgl_lahir_anak2,
    e.nik_anak2,
    e.nama_anak3,
    e.tgl_lahir_anak3,
    e.nik_anak3,
    e.jurusan,
    e.institusi,
    e.tahun_lulus,
    e.jenjang_pendidikan,
    e.sertifikasi_pekerja,
    e.masa_berlaku_sertifikasi,
    e.ukuran_baju,
    e.ukuran_celana,
    e.ukuran_sepatu,
    e.agama,
    e.media_sosial,
    e.no_bpjs_kesehatan,
    e.no_bpjs_ketenagakerjaan,
    e.riwayat_penyakit,
    e.komorbid,
    e.alergi,
    e.nama_bank,
    e.no_rekening,
    e.nama_rekening
   FROM employees_core c
     LEFT JOIN employees_extended e ON c.nrp = e.nrp;;

-- ── FUNCTIONS ───────────────────────────────────────────────────
-- _audit_payroll_change()
CREATE OR REPLACE FUNCTION public._audit_payroll_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES (
    CASE WHEN TG_OP = 'INSERT' THEN 'PAYROLL_CREATE' ELSE 'PAYROLL_UPDATE' END,
    'INFO',
    jsonb_build_object('nrp', NEW.nrp, 'periode', NEW.periode, 'net_salary', NEW.net_salary,
      'operation', TG_OP, 'changed_by', authz_current_nrp())::text,
    NOW());
  RETURN NEW;
END;
$function$;
-- _audit_role_change()
CREATE OR REPLACE FUNCTION public._audit_role_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF OLD.role IS DISTINCT FROM NEW.role OR OLD.role_level IS DISTINCT FROM NEW.role_level THEN
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES ('ROLE_CHANGE',
      jsonb_build_object('nrp', NEW.nrp, 'old_role', OLD.role, 'new_role', NEW.role,
        'old_level', OLD.role_level, 'new_level', NEW.role_level, 'changed_by', authz_current_nrp())::text,
      NOW());
  END IF;
  RETURN NEW;
END;
$function$;
-- _generic_audit_trigger()
CREATE OR REPLACE FUNCTION public._generic_audit_trigger()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_action TEXT;
  v_nrp TEXT;
  v_old JSONB;
  v_new JSONB;
  v_sensitive TEXT[] := ARRAY['password_hash','salt','auth_id','token','token_hash','code_hash'];
  v_col TEXT;
BEGIN
  v_action := TG_OP || ' ' || TG_TABLE_NAME;
  v_nrp := COALESCE(NEW.nrp, OLD.nrp, 'SYSTEM');
  IF TG_OP = 'INSERT' THEN
    v_new := to_jsonb(NEW);
    FOREACH v_col IN ARRAY v_sensitive LOOP v_new := v_new - v_col; END LOOP;
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES (v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'data', v_new)::text, NOW());
  ELSIF TG_OP = 'UPDATE' THEN
    v_old := to_jsonb(OLD); v_new := to_jsonb(NEW);
    FOREACH v_col IN ARRAY v_sensitive LOOP v_old := v_old - v_col; v_new := v_new - v_col; END LOOP;
    IF v_old IS DISTINCT FROM v_new THEN
      INSERT INTO audit_log (action, detail, timestamp)
      VALUES (v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'old', v_old, 'new', v_new)::text, NOW());
    END IF;
  ELSIF TG_OP = 'DELETE' THEN
    v_old := to_jsonb(OLD);
    FOREACH v_col IN ARRAY v_sensitive LOOP v_old := v_old - v_col; END LOOP;
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES (v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'data', v_old)::text, NOW());
  END IF;
  IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END;
$function$;
-- _generic_audit_trigger_fixed()
CREATE OR REPLACE FUNCTION public._generic_audit_trigger_fixed()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_action TEXT;
  v_nrp TEXT;
  v_old JSONB;
  v_new JSONB;
  v_actor TEXT;
BEGIN
  v_action := TG_OP || ' ' || TG_TABLE_NAME;
  -- Safe nrp extraction: tables without an nrp column yield NULL, then 'SYSTEM'.
  v_nrp := COALESCE(to_jsonb(NEW)->>'nrp', to_jsonb(OLD)->>'nrp', 'SYSTEM');
  -- P1-13-01: actor yang sebenarnya melakukan perubahan.
  v_actor := COALESCE(public.authz_current_nrp(), 'SYSTEM');

  IF TG_OP = 'INSERT' THEN
    v_new := to_jsonb(NEW);
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_actor, v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'data', v_new)::text, NOW());
  ELSIF TG_OP = 'UPDATE' THEN
    v_old := to_jsonb(OLD);
    v_new := to_jsonb(NEW);
    IF v_old IS DISTINCT FROM v_new THEN
      INSERT INTO audit_log (actor, action, detail, timestamp)
      VALUES (v_actor, v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'old', v_old, 'new', v_new)::text, NOW());
    END IF;
  ELSIF TG_OP = 'DELETE' THEN
    v_old := to_jsonb(OLD);
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_actor, v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'data', v_old)::text, NOW());
  END IF;

  IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END;
$function$;
-- _get_admin_bu_filter()
CREATE OR REPLACE FUNCTION public._get_admin_bu_filter()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT business_unit_id FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;
$function$;
-- _get_caller_nrp()
CREATE OR REPLACE FUNCTION public._get_caller_nrp()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT nrp FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;
$function$;
-- _is_admin_or_owner()
CREATE OR REPLACE FUNCTION public._is_admin_or_owner()
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RAISE WARNING 'DEPRECATED: _is_admin_or_owner() called. Use authz_check_admin(''permission'') instead.';
  RETURN authz_check_admin('employee.view_all') OR EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true
  );
END;
$function$;
-- _is_admin_or_owner_caller()
CREATE OR REPLACE FUNCTION public._is_admin_or_owner_caller()
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RAISE WARNING 'DEPRECATED: _is_admin_or_owner_caller() called. Use authz_check_admin(''permission'') instead.';
  RETURN authz_check_admin('employee.view_all') OR EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true
  );
END;
$function$;
-- _legacy_get_estate_blocks_paged(p_page integer, p_limit integer)
CREATE OR REPLACE FUNCTION public._legacy_get_estate_blocks_paged(p_page integer DEFAULT 1, p_limit integer DEFAULT 20)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_bu_id TEXT;
  v_result JSONB;
BEGIN
  IF v_ctx IS NULL THEN RETURN '[]'::JSONB; END IF;
  IF NOT check_module_access('estate_blocks', 1) THEN RETURN '[]'::JSONB; END IF;
  v_bu_id := (v_ctx->>'business_unit_id')::TEXT;
  SELECT jsonb_agg(jsonb_build_object('id', t.id, 'block_code', t.block_code, 'block_name', t.block_name, 'area_ha', t.area_ha, 'plant_age', t.plant_age, 'yield_potential', t.yield_potential, 'status', t.status)) INTO v_result
  FROM (SELECT id, block_code, block_name, area_ha, plant_age, yield_potential, status FROM estate_blocks
  WHERE business_unit_id = v_bu_id
  ORDER BY created_at DESC NULLS LAST
  LIMIT p_limit OFFSET (p_page - 1) * p_limit) t;
  RETURN COALESCE(v_result, '[]'::JSONB);
END; $function$;
-- activate_license(p_license_key text)
CREATE OR REPLACE FUNCTION public.activate_license(p_license_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_lic RECORD;
  v_hash TEXT;
BEGIN
  IF p_license_key IS NULL OR LENGTH(p_license_key) < 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'License key tidak valid');
  END IF;

  v_hash := encode(digest(TRIM(p_license_key), 'sha256'), 'hex');
  SELECT * INTO v_lic FROM company_licenses
  WHERE license_key_hash = v_hash AND status = 'ACTIVE' AND is_active = true;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'License tidak ditemukan / tidak aktif');
  END IF;

  UPDATE company_licenses SET activated_at = COALESCE(activated_at, NOW()), last_verified_at = NOW()
  WHERE id = v_lic.id;

  UPDATE business_units SET tier = v_lic.tier WHERE id = v_lic.business_unit_id;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('LICENSE_ACTIVATED',
          jsonb_build_object('business_unit_id', v_lic.business_unit_id, 'tier', v_lic.tier)::text,
          NOW());

  RETURN jsonb_build_object('ok', true, 'business_unit_id', v_lic.business_unit_id, 'tier', v_lic.tier);
END;
$function$;
-- add_okr_result(p_okr_id integer, p_kr text, p_target numeric, p_unit text)
CREATE OR REPLACE FUNCTION public.add_okr_result(p_okr_id integer, p_kr text, p_target numeric, p_unit text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO hr_okr_results(okr_id,key_result,target_val,unit) VALUES(p_okr_id,p_kr,p_target,p_unit);
RETURN jsonb_build_object('ok',true,'msg','KR added'); END;
$function$;
-- add_perf_note(p_nrp text, p_type text, p_text text)
CREATE OR REPLACE FUNCTION public.add_perf_note(p_nrp text, p_type text, p_text text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_type TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR p_nrp IS NULL OR p_text IS NULL OR LENGTH(TRIM(p_text)) < 3 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;
  IF p_nrp <> v_caller AND NOT authz_in_scope(p_nrp) AND NOT authz_check_admin('performance.review') AND NOT authz_check_admin('employee.view_all') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  v_type := UPPER(COALESCE(p_type, 'FEEDBACK'));
  IF v_type NOT IN ('ACHIEVEMENT','FEEDBACK','DEVELOPMENT') THEN
    v_type := 'FEEDBACK';
  END IF;

  INSERT INTO performance_notes (nrp, author_nrp, note_type, content)
  VALUES (p_nrp, v_caller, v_type, p_text);

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ADD_PERF_NOTE', jsonb_build_object('nrp', p_nrp, 'type', v_type)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Catatan performance ditambahkan');
END;
$function$;
-- add_performance_note(p_nrp text, p_author text, p_type text, p_content text)
CREATE OR REPLACE FUNCTION public.add_performance_note(p_nrp text, p_author text, p_type text, p_content text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (authz_is_owner() OR authz_check_admin('performance.review')) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  INSERT INTO performance_notes(nrp, author_nrp, note_type, content)
  VALUES (p_nrp, p_author, p_type, p_content);
  RETURN jsonb_build_object('ok', true, 'msg', 'Catatan ditambahkan.');
END;
$function$;
-- admin_approve_facility_request(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_approve_facility_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('facility.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE facility_requests SET status = 'Approved'
  WHERE id = p_id AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows = 0 THEN
    UPDATE hr_requests
    SET status = 'Approved', note = COALESCE(p_note, 'Disetujui admin'),
        approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
    WHERE id = p_id AND status ILIKE 'pending%'
      AND (type ILIKE '%facility%' OR type ILIKE '%aset%');
    GET DIAGNOSTICS v_rows = ROW_COUNT;
  END IF;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'FACILITY_APPROVE', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Facility request disetujui.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan facility request.');
END;
$function$;
-- admin_approve_leave(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_approve_leave(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('leave.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE hr_requests
  SET status = 'Approved', note = COALESCE(p_note, 'Disetujui admin'),
      approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
  WHERE id = p_id AND status ILIKE 'pending%'
    AND (type ILIKE '%cuti%' OR type ILIKE '%leave%');
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'LEAVE_APPROVE', 'hr_requests ' || p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Cuti disetujui.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan pengajuan cuti.');
END;
$function$;
-- admin_approve_overtime(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_approve_overtime(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('overtime.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE hr_overtime SET status = 'Approved'
  WHERE id = p_id AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows = 0 THEN
    UPDATE hr_requests
    SET status = 'Approved', note = COALESCE(p_note, 'Disetujui admin'),
        approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
    WHERE id = p_id AND status ILIKE 'pending%'
      AND (type ILIKE '%overtime%' OR type ILIKE '%lembur%');
    GET DIAGNOSTICS v_rows = ROW_COUNT;
  END IF;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'OVERTIME_APPROVE', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Lembur disetujui.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan pengajuan lembur.');
END;
$function$;
-- admin_approve_pending(p_id integer)
CREATE OR REPLACE FUNCTION public.admin_approve_pending(p_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_entry RECORD;
  v_caller TEXT := authz_current_nrp();
  v_nik TEXT;
BEGIN
  IF v_caller IS NULL
     OR (NOT authz_check_admin('employee.create') AND NOT authz_check_admin('recruitment.approve')) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  SELECT * INTO v_entry FROM daftar_baru WHERE id = p_id AND status = 'PENDING';
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Entry tidak ditemukan atau sudah diproses.');
  END IF;

  v_nik := btrim(COALESCE(v_entry.nik, ''));
  IF v_nik = '' OR LENGTH(v_nik) < 5 OR LENGTH(v_nik) > 20
     OR v_nik !~ '^[A-Za-z0-9 .\-]+$' THEN
    UPDATE daftar_baru SET status = 'REJECTED' WHERE id = p_id AND status = 'PENDING';
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_caller, 'PENDING_APPROVE_REJECTED_NIK', 'daftar_baru ' || p_id || ' — NIK tidak valid', NOW());
    RETURN jsonb_build_object('ok', FALSE,
      'msg', 'NIK pendaftar tidak valid — pendaftaran ditolak, minta pendaftar ulang dengan NIK benar.');
  END IF;

  INSERT INTO employees_core (employee_id, nrp, nik, nama, email, status_kerja, is_active)
  VALUES ('EMP' || p_id, v_entry.nrp, v_nik, v_entry.nama, v_entry.email, 'Active', true)
  ON CONFLICT (nrp) DO NOTHING;

  INSERT INTO worker_passwords (nrp, password_hash, salt, is_active)
  VALUES (v_entry.nrp, COALESCE(v_entry.password_hash, 'pending'), COALESCE(v_entry.salt, ''), true)
  ON CONFLICT (nrp) DO NOTHING;

  INSERT INTO user_roles (nrp, role_level, plan)
  VALUES (v_entry.nrp, 1, 'FREE')
  ON CONFLICT (nrp) DO NOTHING;

  UPDATE daftar_baru SET status = 'APPROVED' WHERE id = p_id;
  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'PENDING_APPROVE', 'daftar_baru ' || p_id, NOW());
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Pendaftaran disetujui.');
END;
$function$;
-- admin_approve_request(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_approve_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('request.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  UPDATE hr_requests SET status='Approved', note=COALESCE(p_note,'Disetujui admin'),
    approver_nrp = v_caller
  WHERE id=p_id AND status ILIKE 'pending%';
  IF FOUND THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_caller, 'REQUEST_APPROVE', p_id, NOW());
    RETURN jsonb_build_object('ok',TRUE,'msg','Request disetujui.');
  END IF;
  RETURN jsonb_build_object('ok',FALSE,'msg','Tidak ditemukan atau sudah diproses.');
END;
$function$;
-- admin_approve_shift_swap(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_approve_shift_swap(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('shift.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  IF p_id IS NULL OR p_id !~ '^[0-9]+$' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE hr_shift_swaps
  SET status = 'Approved', approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
  WHERE id = p_id::INT AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'SHIFT_SWAP_APPROVE', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Shift swap disetujui.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses.');
END;
$function$;
-- admin_broadcast_announcement(p_ann_id text)
CREATE OR REPLACE FUNCTION public.admin_broadcast_announcement(p_ann_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_ann RECORD;
  v_count INT := 0;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('employee.view_all') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  SELECT * INTO v_ann FROM announcements WHERE id = p_ann_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Announcement tidak ditemukan');
  END IF;

  IF v_ann.target_audience IS NULL OR UPPER(v_ann.target_audience) = 'ALL' THEN
    INSERT INTO hr_notifications (nrp, category, title, message)
    SELECT nrp, 'announcement', v_ann.title, v_ann.message
    FROM employees_master WHERE is_active = true;
  ELSE
    INSERT INTO hr_notifications (nrp, category, title, message)
    SELECT nrp, 'announcement', v_ann.title, v_ann.message
    FROM employees_master
    WHERE is_active = true AND UPPER(COALESCE(divisi, '')) = UPPER(v_ann.target_audience);
  END IF;
  GET DIAGNOSTICS v_count = ROW_COUNT;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('BROADCAST_ANNOUNCEMENT',
          jsonb_build_object('caller', v_caller, 'ann_id', p_ann_id, 'sent', v_count)::text,
          NOW());
  RETURN jsonb_build_object('ok', true, 'sent', v_count);
END;
$function$;
-- admin_bulk_approve(p_ids integer[])
CREATE OR REPLACE FUNCTION public.admin_bulk_approve(p_ids integer[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ok INT := 0; v_fail INT := 0; v_id INT;
BEGIN
  FOREACH v_id IN ARRAY p_ids LOOP
    BEGIN
      PERFORM admin_approve_pending(v_id);
      v_ok := v_ok + 1;
    EXCEPTION WHEN OTHERS THEN v_fail := v_fail + 1;
    END;
  END LOOP;
  RETURN jsonb_build_object('ok',true,'approved',v_ok,'failed',v_fail);
END; $function$;
-- admin_bulk_approve_pending(p_ids integer[])
CREATE OR REPLACE FUNCTION public.admin_bulk_approve_pending(p_ids integer[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_id INT;
  v_entry RECORD;
  v_ok INT := 0;
  v_fail INT := 0;
  v_caller TEXT := authz_current_nrp();
  v_nik TEXT;
BEGIN
  IF v_caller IS NULL
     OR (NOT authz_check_admin('employee.create') AND NOT authz_check_admin('recruitment.approve')) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak');
  END IF;
  IF p_ids IS NULL OR array_length(p_ids, 1) IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ada ID yang dipilih');
  END IF;

  FOREACH v_id IN ARRAY p_ids LOOP
    BEGIN
      SELECT * INTO v_entry FROM daftar_baru WHERE id = v_id AND status = 'PENDING';
      IF FOUND THEN
        v_nik := btrim(COALESCE(v_entry.nik, ''));
        IF v_nik = '' OR LENGTH(v_nik) < 5 OR LENGTH(v_nik) > 20
           OR v_nik !~ '^[A-Za-z0-9 .\-]+$' THEN
          UPDATE daftar_baru SET status = 'REJECTED' WHERE id = v_id AND status = 'PENDING';
          v_fail := v_fail + 1;
          CONTINUE;
        END IF;

        INSERT INTO employees_core (employee_id, nrp, nik, nama, email, status_kerja, is_active)
        VALUES ('EMP' || v_id, v_entry.nrp, v_nik, v_entry.nama, v_entry.email, 'Active', true)
        ON CONFLICT (nrp) DO NOTHING;

        INSERT INTO worker_passwords (nrp, password_hash, salt, is_active)
        VALUES (v_entry.nrp, COALESCE(v_entry.password_hash, 'pending'), COALESCE(v_entry.salt, ''), true)
        ON CONFLICT (nrp) DO NOTHING;

        INSERT INTO user_roles (nrp, role_level, plan)
        VALUES (v_entry.nrp, 1, 'FREE')
        ON CONFLICT (nrp) DO NOTHING;

        UPDATE daftar_baru SET status = 'APPROVED' WHERE id = v_id;
        v_ok := v_ok + 1;
      ELSE
        v_fail := v_fail + 1;
      END IF;
    EXCEPTION WHEN OTHERS THEN
      v_fail := v_fail + 1;
    END;
  END LOOP;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'PENDING_BULK_APPROVE', 'ok=' || v_ok || ', fail=' || v_fail, NOW());
  RETURN jsonb_build_object('ok', TRUE, 'approved', v_ok, 'failed', v_fail);
END;
$function$;
-- admin_bulk_reject_pending(p_ids integer[], p_note text)
CREATE OR REPLACE FUNCTION public.admin_bulk_reject_pending(p_ids integer[], p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_id INT;
  v_ok INT := 0;
  v_fail INT := 0;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL
     OR (NOT authz_check_admin('employee.create') AND NOT authz_check_admin('recruitment.approve')) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  IF p_ids IS NULL OR array_length(p_ids, 1) IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Tidak ada ID yang dipilih');
  END IF;

  FOREACH v_id IN ARRAY p_ids LOOP
    BEGIN
      UPDATE daftar_baru SET status = 'REJECTED' WHERE id = v_id AND status = 'PENDING';
      IF FOUND THEN
        v_ok := v_ok + 1;
      ELSE
        v_fail := v_fail + 1;
      END IF;
    EXCEPTION WHEN OTHERS THEN
      v_fail := v_fail + 1;
    END;
  END LOOP;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('BULK_REJECT',
          jsonb_build_object('caller', v_caller, 'rejected', v_ok, 'failed', v_fail, 'note', p_note)::text,
          NOW());
  RETURN jsonb_build_object('ok', true, 'rejected', v_ok, 'failed', v_fail);
END;
$function$;
-- admin_candidate_pipeline(p_vacancy_id text)
CREATE OR REPLACE FUNCTION public.admin_candidate_pipeline(p_vacancy_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'nama',nama,'email',email,'stage',stage,'notes',notes,'created_at',created_at) ORDER BY created_at DESC),'[]'::jsonb))
FROM candidate_pipeline WHERE vacancy_id=p_vacancy_id); END; $function$;
-- admin_change_password(p_old_password text, p_new_password text)
CREATE OR REPLACE FUNCTION public.admin_change_password(p_old_password text, p_new_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_stored TEXT;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Check settings table first, fallback to hardcoded
  SELECT value INTO v_stored FROM settings WHERE key = 'admin_password';
  IF v_stored IS NULL THEN v_stored := 'Admin123'; END IF;

  -- Cek password lama
  IF p_old_password != v_stored THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password lama salah');
  END IF;

  -- Validasi password baru
  IF length(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password baru minimal 8 karakter');
  END IF;

  -- Update di settings (simpan sebagai plain untuk admin)
  INSERT INTO settings (key, value) VALUES ('admin_password', p_new_password)
  ON CONFLICT (key) DO UPDATE SET value = p_new_password;

  -- Log
  INSERT INTO audit_log (actor, action, detail) VALUES ('admin', 'CHANGE_PASSWORD', 'Admin changed password');

  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil diubah. Gunakan password baru untuk login selanjutnya.');
END;
$function$;
-- admin_create_webhook(p_name text, p_url text, p_events text[])
CREATE OR REPLACE FUNCTION public.admin_create_webhook(p_name text, p_url text, p_events text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_id BIGINT;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  INSERT INTO webhook_configs(name, url, events) VALUES(p_name, p_url, p_events) RETURNING id INTO v_id;
  RETURN jsonb_build_object('ok', true, 'id', v_id);
END;
$function$;
-- admin_deactivate_worker(p_nrp text)
CREATE OR REPLACE FUNCTION public.admin_deactivate_worker(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_emp RECORD;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Cek employee
  SELECT * INTO v_emp FROM employees_master WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Karyawan tidak ditemukan');
  END IF;

  -- Disable password
  UPDATE worker_passwords SET is_active = false WHERE nrp = p_nrp;

  -- Log
  INSERT INTO audit_log (actor, action, detail)
  VALUES ('admin', 'DEACTIVATE_WORKER', 'Deactivated ' || p_nrp || ' (' || v_emp.nama || ')');

  RETURN jsonb_build_object('ok', true, 'msg', 'Akses ' || p_nrp || ' (' || v_emp.nama || ') berhasil dinonaktifkan');
END; $function$;
-- admin_delete_webhook(p_id bigint)
CREATE OR REPLACE FUNCTION public.admin_delete_webhook(p_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  DELETE FROM webhook_configs WHERE id = p_id;
  RETURN jsonb_build_object('ok', true);
END;
$function$;
-- admin_export_sheet(p_sheet text)
CREATE OR REPLACE FUNCTION public.admin_export_sheet(p_sheet text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('export.payroll') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'RPC executed with role check.');
END;
$function$;
-- admin_get_asset_assignments()
CREATE OR REPLACE FUNCTION public.admin_get_asset_assignments()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', aa.id, 'asset_id', aa.asset_id, 'asset_name', aa.asset_name,
      'nrp', aa.nrp, 'nama', aa.nama, 'checkout_date', aa.checkout_date,
      'checkin_date', aa.checkin_date, 'condition_out', aa.condition_out, 'condition_in', aa.condition_in)
    ORDER BY aa.checkout_date DESC), '[]'::jsonb))
  FROM (
    SELECT aa.id, aa.asset_id, a.asset_name, aa.nrp, e.nama, aa.checkout_date,
           aa.checkin_date, aa.condition_out, aa.condition_in
    FROM asset_assignments aa
    LEFT JOIN assets a ON a.id = aa.asset_id
    LEFT JOIN employees_master e ON e.nrp = aa.nrp
    ORDER BY aa.checkout_date DESC
    LIMIT 50
  ) aa);
END;

$function$;
-- admin_get_assets()
CREATE OR REPLACE FUNCTION public.admin_get_assets()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', a.id, 'asset_name', a.asset_name, 'category', a.category,
      'serial_number', a.serial_number, 'location', a.location, 'status', a.status,
      'assigned_to', a.assigned_to, 'assigned_name', a.nama, 'purchase_date', a.purchase_date)
    ORDER BY a.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT a.id, a.asset_name, a.category, a.serial_number, a.location, a.status,
           a.assigned_to, e.nama, a.purchase_date, a.created_at
    FROM assets a
    LEFT JOIN employees_master e ON e.nrp = a.assigned_to
    ORDER BY a.created_at DESC
    LIMIT 50
  ) a);
END;

$function$;
-- admin_get_audit_chain()
CREATE OR REPLACE FUNCTION public.admin_get_audit_chain()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
 BEGIN IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501'; END IF; RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',sub.id,'timestamp',sub.timestamp,'actor',sub.actor,'action',sub.action,'detail',sub.detail)
    ORDER BY sub.timestamp DESC),'[]'::jsonb))
  FROM (
    SELECT id, timestamp, actor, action, detail
    FROM audit_log
    ORDER BY timestamp DESC
    LIMIT 50
  ) sub); END;

$function$;
-- admin_get_audit_log()
CREATE OR REPLACE FUNCTION public.admin_get_audit_log()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('audit.view') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object(
        'id', a.id, 'created_at', a.timestamp, 'actor', a.actor,
        'action', a.action, 'detail', COALESCE(a.detail, a.message)
      ) AS sub
      FROM audit_log a
      ORDER BY a.timestamp DESC
      LIMIT 100
    ) sub
  );
END;
$function$;
-- admin_get_badges()
CREATE OR REPLACE FUNCTION public.admin_get_badges()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', b.id, 'nrp', b.nrp, 'nama', b.nama,
      'badge_name', b.badge_name, 'badge_type', b.badge_type,
      'points', b.points, 'awarded_at', b.awarded_date)
    ORDER BY b.awarded_date DESC), '[]'::jsonb))
  FROM (
    SELECT b.id, b.nrp, e.nama, b.badge_name, b.badge_type, b.points, b.awarded_date
    FROM badges b
    LEFT JOIN employees_master e ON e.nrp = b.nrp
    ORDER BY b.awarded_date DESC
    LIMIT 50
  ) b);
END;
$function$;
-- admin_get_budget()
CREATE OR REPLACE FUNCTION public.admin_get_budget()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_finance')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', ba.id, 'divisi', ba.divisi, 'year', ba.year,
      'gaji_budget', ba.gaji_budget, 'training_budget', ba.training_budget,
      'operational_budget', ba.operational_budget, 'actual_gaji', ba.actual_gaji,
      'actual_training', ba.actual_training)
    ORDER BY ba.year DESC, ba.divisi), '[]'::jsonb))
  FROM (
    SELECT ba.id, ba.divisi, ba.year, ba.gaji_budget, ba.training_budget,
           ba.operational_budget, ba.actual_gaji, ba.actual_training
    FROM budget_allocation ba
    ORDER BY ba.year DESC, ba.divisi
    LIMIT 30
  ) ba);
END;

$function$;
-- admin_get_certifications()
CREATE OR REPLACE FUNCTION public.admin_get_certifications()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', c.id, 'nrp', c.nrp, 'nama', c.nama,
      'cert_name', c.cert_name, 'issuer', c.issuer,
      'issue_date', c.issue_date, 'expiry_date', c.expiry_date, 'status', c.status)
    ORDER BY c.expiry_date), '[]'::jsonb))
  FROM (
    SELECT c.id, c.nrp, e.nama, c.cert_name, c.issuer, c.issue_date, c.expiry_date, c.status
    FROM certifications c
    LEFT JOIN employees_master e ON e.nrp = c.nrp
    ORDER BY c.expiry_date
    LIMIT 50
  ) c);
END;

$function$;
-- admin_get_divisions()
CREATE OR REPLACE FUNCTION public.admin_get_divisions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501'; END IF; RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(jsonb_build_object('divisi',divisi,'headcount',hc)),'[]'::jsonb))
FROM (SELECT divisi,COUNT(*) as hc FROM employees_master WHERE divisi IS NOT NULL GROUP BY divisi) t); END;
$function$;
-- admin_get_employee_stats()
CREATE OR REPLACE FUNCTION public.admin_get_employee_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (
    SELECT jsonb_build_object(
      'total', (SELECT COUNT(*) FROM employees_master),
      'active', (SELECT COUNT(*) FROM employees_master WHERE status_kerja = 'Aktif'),
      'pkwt', (SELECT COUNT(*) FROM employees_master WHERE status_kerja ILIKE '%PKWT%'),
      'pkwtt', (SELECT COUNT(*) FROM employees_master WHERE status_kerja ILIKE '%PKWTT%'),
      'expiring_soon', (SELECT COUNT(*) FROM employees_master
        WHERE tanggal_masuk IS NOT NULL
        AND (tanggal_masuk + interval '2 year')::date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '90 days')
    )
  );
END; $function$;
-- admin_get_employees(p_search text)
CREATE OR REPLACE FUNCTION public.admin_get_employees(p_search text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_data JSONB;
BEGIN
  -- Gate fail-closed: pemegang employee.view_all = admin_pusat (+ owner bypass).
  -- Tolak = exception 42501 → konsumen dapat error transport → [] (lihat header).
  IF NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) INTO v_data
  FROM (
    SELECT
      em.nrp,
      em.nik,
      em.nama,
      em.email,
      em.no_hp,
      em.divisi,
      em.jabatan,
      em.status_kerja_internal AS jenis,
      CASE WHEN em.is_active THEN 'Aktif' ELSE 'Non-Aktif' END AS status,
      em.is_active,
      em.tanggal_masuk,
      em.contract_end_date AS tanggal_habis
    FROM employees_master em
    WHERE (p_search IS NULL
           OR em.nama ILIKE '%' || p_search || '%'
           OR em.nrp ILIKE '%' || p_search || '%'
           OR em.email ILIKE '%' || p_search || '%')
    ORDER BY em.nrp
  ) t;

  RETURN v_data;
END;
$function$;
-- admin_get_estate_blocks()
CREATE OR REPLACE FUNCTION public.admin_get_estate_blocks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', eb.id, 'block_name', eb.block_name, 'area_hectare', eb.area_hectare,
      'terrain', eb.terrain, 'division', eb.division, 'status', eb.status)
    ORDER BY eb.block_name), '[]'::jsonb))
  FROM (
    SELECT eb.id, eb.block_name, eb.area_hectare, eb.terrain, eb.division, eb.status
    FROM estate_blocks eb
    ORDER BY eb.block_name
    LIMIT 50
  ) eb);
END;
$function$;
-- admin_get_exit_interviews()
CREATE OR REPLACE FUNCTION public.admin_get_exit_interviews()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', ei.id, 'nrp', ei.nrp, 'nama', ei.nama,
      'satisfaction_score', ei.satisfaction_score, 'reason', ei.reason,
      'feedback', ei.feedback, 'created_at', ei.created_at)
    ORDER BY ei.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT ei.id, ei.nrp, e.nama, ei.satisfaction_score, ei.reason, ei.feedback, ei.created_at
    FROM exit_interviews ei
    LEFT JOIN employees_master e ON e.nrp = ei.nrp
    ORDER BY ei.created_at DESC
    LIMIT 30
  ) ei);
END;

$function$;
-- admin_get_external_notifications()
CREATE OR REPLACE FUNCTION public.admin_get_external_notifications()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('id', e.id, 'channel', e.channel, 'event_types', e.event_types, 'active', e.active, 'last_sent_at', e.last_sent_at)
    ), '[]'::jsonb))
    FROM (SELECT id, channel, event_types, active, last_sent_at FROM external_notifications ORDER BY id) e
  );
END;
$function$;
-- admin_get_facility_requests()
CREATE OR REPLACE FUNCTION public.admin_get_facility_requests()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',sub.id,'nrp',sub.nrp,'type',sub.type,'status',sub.status,'note',sub.note,'created_at',sub.created_at)
      ORDER BY sub.created_at DESC),'[]'::jsonb))
    FROM (
      SELECT id, nrp, type, status, note, created_at
      FROM hr_requests
      WHERE (type ILIKE '%facility%' OR type ILIKE '%aset%')
      ORDER BY created_at DESC
      LIMIT 30
    ) sub);
END;
$function$;
-- admin_get_feature_flags()
CREATE OR REPLACE FUNCTION public.admin_get_feature_flags()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('audit.view') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object(
        'id', f.name, 'flag', f.name, 'key', f.name, 'name', f.name,
        'enabled', f.enabled, 'description', f.description
      ) AS sub
      FROM feature_flags f
      ORDER BY f.name
    ) sub
  );
END;
$function$;
-- admin_get_kpi_by_division()
CREATE OR REPLACE FUNCTION public.admin_get_kpi_by_division()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (
    SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.avg_kpi DESC), '[]'::jsonb)
    FROM (
      SELECT
        COALESCE(e.divisi, 'Unknown') AS divisi,
        COALESCE(e.business_unit, 'HQ') AS business_unit,
        COUNT(DISTINCT e.nrp) AS headcount,
        ROUND(COALESCE(AVG(p.kpi_score), 0), 1) AS avg_kpi,
        COUNT(DISTINCT CASE WHEN p.kpi_score >= 80 THEN e.nrp END) AS high_performers,
        COUNT(DISTINCT CASE WHEN p.kpi_score < 60 THEN e.nrp END) AS low_performers
      FROM employees_master e
      LEFT JOIN hr_performance p ON p.nrp = e.nrp
      WHERE e.status_kerja = 'Aktif'
      GROUP BY e.divisi, e.business_unit
      ORDER BY AVG(p.kpi_score) DESC NULLS LAST
    ) sub
  );
END; $function$;
-- admin_get_kpi_overview()
CREATE OR REPLACE FUNCTION public.admin_get_kpi_overview()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'total_employees', (SELECT COUNT(*) FROM employees_master WHERE status_kerja = 'Aktif'),
    'avg_kpi', COALESCE((SELECT ROUND(AVG(kpi_score), 1) FROM hr_performance), 0),
    'avg_score', COALESCE((SELECT ROUND(AVG(kpi_score), 1) FROM hr_performance), 0),
    'high_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 80),
    'low_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score < 60),
    'medium_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 60 AND kpi_score < 80),
    'excellent_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 90),
    'good_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 75 AND kpi_score < 90),
    'improve_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 60 AND kpi_score < 75),
    'risk_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score < 60),
    'total_records', (SELECT COUNT(*) FROM hr_performance),
    'total_evaluated', (SELECT COUNT(DISTINCT nrp) FROM hr_performance),
    'latest_period', COALESCE((SELECT periode FROM hr_performance ORDER BY created_at DESC LIMIT 1), '-')
  );
END; $function$;
-- admin_get_kpi_trend()
CREATE OR REPLACE FUNCTION public.admin_get_kpi_trend()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.periode ASC), '[]'::jsonb)
    FROM (
      SELECT
        p.periode,
        ROUND(AVG(p.kpi_score), 1) AS avg_kpi,
        COUNT(*) AS total_employees,
        COUNT(CASE WHEN p.kpi_score >= 80 THEN 1 END) AS high_count,
        COUNT(CASE WHEN p.kpi_score < 60 THEN 1 END) AS low_count
      FROM hr_performance p
      WHERE p.periode IS NOT NULL
      GROUP BY p.periode
      ORDER BY p.periode DESC
      LIMIT 12
    ) sub
  );
END;
$function$;
-- admin_get_learning()
CREATE OR REPLACE FUNCTION public.admin_get_learning()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object(
      'nrp', hl.nrp,
      'nama', COALESCE(hl.nama, hl.nrp),
      'program', hl.title,
      'category', hl.type,
      'progress', hl.score,
      'status', hl.status
    ) ORDER BY hl.created_at DESC
  ), '[]'::jsonb))
  FROM (SELECT hl.nrp, hl.title, hl.type, hl.score, hl.status, hl.created_at, em.nama
      FROM hr_learning hl LEFT JOIN employees_master em ON em.nrp = hl.nrp
      ORDER BY hl.created_at DESC LIMIT 200) hl);
END;
$function$;
-- admin_get_leave()
CREATE OR REPLACE FUNCTION public.admin_get_leave()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.nama), '[]'::jsonb)
    FROM (
      SELECT
        l.nrp, e.nama, l.tahun,
        l.annual_quota AS kuota,
        l.annual_used AS terpakai,
        (l.annual_quota - l.annual_used) AS sisa
      FROM hr_leave l
      JOIN employees_master e ON e.nrp = l.nrp
      WHERE l.tahun = EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER
    ) sub
  );
END;
$function$;
-- admin_get_low_performers()
CREATE OR REPLACE FUNCTION public.admin_get_low_performers()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(sub.*), '[]'::jsonb)
    FROM (
      SELECT
        p.nrp,
        e.nama,
        e.divisi,
        e.business_unit,
        e.posisi,
        p.kpi_score,
        p.periode
      FROM hr_performance p
      JOIN employees_master e ON e.nrp = p.nrp
      WHERE e.status_kerja = 'Aktif'
      ORDER BY p.kpi_score ASC NULLS LAST
      LIMIT 10
    ) sub
  );
END;
$function$;
-- admin_get_master_data()
CREATE OR REPLACE FUNCTION public.admin_get_master_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true,
      'roles', (SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'nrp', ur.nrp, 'role', ur.role, 'tier', ur.role_level
      ) ORDER BY ur.role_level DESC, ur.nrp ASC), '[]'::jsonb)
      FROM (
        SELECT nrp, role, role_level
        FROM user_roles
        ORDER BY role_level DESC, nrp ASC
        LIMIT 100
      ) ur),
      'divisions', (SELECT COALESCE(jsonb_agg(DISTINCT jsonb_build_object(
        'divisi', md.division_name
      )), '[]'::jsonb) FROM master_divisions md WHERE md.division_name IS NOT NULL)
    )
  );
END;

$function$;
-- admin_get_okr()
CREATE OR REPLACE FUNCTION public.admin_get_okr()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', o.id, 'nrp', o.nrp, 'nama', o.nama,
      'objective', o.objective, 'key_result', o.key_result,
      'target_value', o.target_value, 'current_value', o.current_value,
      'status', o.status, 'periode', o.periode)
    ORDER BY o.periode DESC, o.nrp), '[]'::jsonb))
  FROM (
    SELECT o.id, o.nrp, e.nama, o.objective, o.key_result, o.target_value,
           o.current_value, o.status, o.periode
    FROM hr_okrs o   -- ✅ FIXED: was 'okrs'
    LEFT JOIN employees_master e ON e.nrp = o.nrp
    ORDER BY o.periode DESC, o.nrp
    LIMIT 50
  ) o);
END;

$function$;
-- admin_get_org_structure()
CREATE OR REPLACE FUNCTION public.admin_get_org_structure()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501'; END IF; RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,'posisi',e.posisi,'atasan',o.atasan_nrp,'level',COALESCE(ur.role_level,1)) ORDER BY e.nama),'[]'::jsonb))
FROM employees_master e LEFT JOIN hr_org o ON o.nrp=e.nrp LEFT JOIN user_roles ur ON ur.nrp=e.nrp); END;
$function$;
-- admin_get_overtime()
CREATE OR REPLACE FUNCTION public.admin_get_overtime()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
 BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
 RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',sub.id,'nrp',sub.nrp,'date',sub.date,'hours',sub.hours,'reason',sub.reason,'status',sub.status)
    ORDER BY sub.date DESC),'[]'::jsonb))
  FROM (
    SELECT id, nrp, date, hours, reason, status
    FROM hr_overtime
    ORDER BY date DESC
    LIMIT 50
  ) sub); END;

$function$;
-- admin_get_payroll(p_period text)
CREATE OR REPLACE FUNCTION public.admin_get_payroll(p_period text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_role TEXT;
BEGIN
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) THEN
    v_role := 'admin_pusat';
  ELSE
    SELECT ura.role_code INTO v_role
    FROM user_role_assignments ura
    WHERE ura.nrp = authz_current_nrp()
      AND ura.role_code IN ('admin_pusat', 'admin_hrd', 'admin_finance')
    LIMIT 1;
  END IF;
  IF v_role IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN COALESCE(
    (SELECT jsonb_build_object('ok', true, 'data', jsonb_agg(
       jsonb_build_object(
         'nrp', t.nrp, 'periode', t.periode,
         'nama', c.nama, 'divisi', c.divisi,
         'status_kerja', c.status_kerja, 'jenis', c.status_kerja,
         'base_salary', t.base_salary, 'allowance', t.allowance,
         'deduction', t.deduction, 'deductions', t.deduction, 'total_potongan', t.deduction,
         'overtime_pay', t.overtime_pay,
         'net_salary', t.net_salary, 'nett_salary', t.net_salary, 'gaji_bersih', t.net_salary,
         'gross_salary', t.gross_salary,
         'pph21_ter', t.pph21_ter, 'thr_amount', t.thr_amount,
         'nama_bank', e.nama_bank, 'no_rekening', e.no_rekening,
         'nama_rekening', e.nama_rekening,
         'lokasi_penempatan', c.lokasi_penempatan,
         'created_at', t.created_at
       ) ORDER BY t.periode DESC, t.nrp))
    FROM hr_payroll t
    LEFT JOIN employees_core c ON c.nrp = t.nrp
    LEFT JOIN employees_extended e ON e.nrp = t.nrp
    WHERE p_period IS NULL OR t.periode = p_period),
    jsonb_build_object('ok', true, 'data', '[]'::jsonb)
  );
END;
$function$;
-- admin_get_payroll_secure(p_period text)
CREATE OR REPLACE FUNCTION public.admin_get_payroll_secure(p_period text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_role TEXT;
BEGIN
  v_role := COALESCE(
    current_setting('request.jwt.claims', true)::json->>'role',
    ''
  );
  
  -- Only admin_pusat, admin_hrd, admin_finance can see full payroll
  IF v_role NOT IN ('admin_pusat', 'admin_hrd', 'admin_finance') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  
  RETURN COALESCE((
    SELECT jsonb_build_object('ok', true, 'data', jsonb_agg(
      jsonb_build_object(
        'nrp', nrp,
        'periode', periode,
        'base_salary', base_salary,
        'allowance', allowance,
        'deduction', deduction,
        'overtime_pay', overtime_pay,
        'bonus', bonus,
        'net_salary', net_salary,
        'created_at', created_at
      )
    ))
    FROM hr_payroll
    WHERE p_period IS NULL OR periode = p_period
    ORDER BY created_at DESC
  ), jsonb_build_object('ok', true, 'data', '[]'::jsonb));
END;
$function$;
-- admin_get_payroll_summary(p_period text)
CREATE OR REPLACE FUNCTION public.admin_get_payroll_summary(p_period text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_finance')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
    SELECT jsonb_build_object(
      'total_employees', COUNT(*),
      'total_net', COALESCE(SUM(p.net_salary), 0),
      'avg_salary', COALESCE(AVG(p.net_salary), 0),
      'total_gross', COALESCE(SUM(p.base_salary + p.allowance + p.overtime_pay), 0),
      'total_deduction', COALESCE(SUM(p.deduction), 0),
      'total_deduction_items', COUNT(CASE WHEN p.deduction > 0 THEN 1 END)
    )
    FROM hr_payroll p
    WHERE (p_period IS NULL OR p.periode = p_period)
  );
END;
$function$;
-- admin_get_pending()
CREATE OR REPLACE FUNCTION public.admin_get_pending()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('leave.approve') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object('id', r.id, 'nrp', r.nrp, 'nama', e.nama, 'type', r.type, 'status', r.status, 'note', r.note, 'created_at', r.created_at) AS sub
      FROM hr_requests r LEFT JOIN employees_master e ON e.nrp = r.nrp
      WHERE r.status = 'Pending'
      ORDER BY r.created_at DESC
      LIMIT 50
    ) sub
  );
END;
$function$;
-- admin_get_pending_requests()
CREATE OR REPLACE FUNCTION public.admin_get_pending_requests()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
 BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
 RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',r.id,'nrp',r.nrp,'nama',r.nama,'type',r.type,'status',r.status,'note',r.note,'created_at',r.created_at)
    ORDER BY r.created_at DESC),'[]'::jsonb))
  FROM (
    SELECT r.id, r.nrp, e.nama, r.type, r.status, r.note, r.created_at
    FROM hr_requests r LEFT JOIN employees_master e ON e.nrp=r.nrp WHERE r.status='Pending'
    ORDER BY r.created_at DESC
    LIMIT 50
  ) r); END;

$function$;
-- admin_get_referrals()
CREATE OR REPLACE FUNCTION public.admin_get_referrals()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', r.id, 'referrant_nrp', r.referrer_nrp, 'referrer_name', r.nama,
      'candidate_name', r.candidate_name, 'candidate_email', r.candidate_email,
      'position', r.position, 'status', r.status, 'bonus_paid', r.bonus_paid)
    ORDER BY r.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT r.id, r.referrer_nrp, e.nama, r.candidate_name, r.candidate_email,
           r.position, r.status, r.bonus_paid, r.created_at
    FROM referrals r
    LEFT JOIN employees_master e ON e.nrp = r.referrer_nrp
    ORDER BY r.created_at DESC
    LIMIT 30
  ) r);
END;
$function$;
-- admin_get_role_matrix()
CREATE OR REPLACE FUNCTION public.admin_get_role_matrix()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak. Hanya admin_pusat.'); END IF; RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',ur.nrp,'nama',e.nama,'level',ur.role_level,'scope',ur.scope_divisi,'plan',COALESCE(ur.plan,'FREE'),'role_code',COALESCE((SELECT a.role_code FROM user_role_assignments a WHERE a.nrp = ur.nrp ORDER BY a.is_primary DESC NULLS LAST, a.role_code ASC LIMIT 1), ur.role)) ORDER BY ur.role_level DESC, ur.nrp ASC),'[]'::jsonb))
FROM user_roles ur LEFT JOIN employees_master e ON e.nrp=ur.nrp); END; $function$;
-- admin_get_settlements()
CREATE OR REPLACE FUNCTION public.admin_get_settlements()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', fs.id, 'nrp', fs.nrp, 'nama', fs.nama,
      'sisa_cuti_paid', fs.sisa_cuti_paid, 'thr_prorata', fs.thr_prorata,
      'pesangon', fs.pesangon, 'total_settlement', fs.total_settlement, 'status', fs.status)
    ORDER BY fs.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT fs.id, fs.nrp, e.nama, fs.sisa_cuti_paid, fs.thr_prorata, fs.pesangon,
           fs.total_settlement, fs.status, fs.created_at
    FROM final_settlements fs
    LEFT JOIN employees_master e ON e.nrp = fs.nrp
    ORDER BY fs.created_at DESC
    LIMIT 30
  ) fs);
END;

$function$;
-- admin_get_sso_providers()
CREATE OR REPLACE FUNCTION public.admin_get_sso_providers()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('id', s.id, 'name', s.name, 'provider_type', s.provider_type, 'enabled', s.enabled)
    ), '[]'::jsonb))
    FROM (SELECT id, name, provider_type, enabled FROM sso_providers ORDER BY id) s
  );
END;
$function$;
-- admin_get_summary()
CREATE OR REPLACE FUNCTION public.admin_get_summary()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_total int; v_mining int; v_estate int; v_mill int; v_hq int;
  v_high int; v_low int; v_pending int;
BEGIN
  IF auth.uid() IS NOT NULL AND NOT authz_check_admin('employee.view_all') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  SELECT count(*) INTO v_total FROM employees_master;
  SELECT count(*) INTO v_mining FROM employees_master WHERE business_unit = 'MINING';
  SELECT count(*) INTO v_estate FROM employees_master WHERE business_unit = 'ESTATE';
  SELECT count(*) INTO v_mill FROM employees_master WHERE business_unit = 'MILL';
  SELECT count(*) INTO v_hq FROM employees_master WHERE business_unit = 'HQ';
  SELECT count(*) INTO v_high FROM hr_performance WHERE kpi_score >= 80;
  SELECT count(*) INTO v_low FROM hr_performance WHERE kpi_score < 60;
  SELECT count(*) INTO v_pending FROM hr_requests WHERE status = 'Pending';
  RETURN jsonb_build_object('ok', true, 'total_employees', v_total, 'mining_count', v_mining, 'estate_count', v_estate, 'mill_count', v_mill, 'hq_count', v_hq, 'high_performers', v_high, 'low_performers', v_low, 'pending_requests', v_pending);
END;
$function$;
-- admin_get_surveys()
CREATE OR REPLACE FUNCTION public.admin_get_surveys()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', s.id, 'title', s.title, 'questions', s.questions,
      'status', s.status,
      'response_count', (SELECT COUNT(*) FROM hr_survey_responses sr WHERE sr.survey_id = s.id),
      'avg_score', (SELECT ROUND(AVG(sr.score), 1) FROM hr_survey_responses sr WHERE sr.survey_id = s.id),
      'created_at', s.created_at)
    ORDER BY s.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT s.id, s.title, s.questions, s.status, s.created_at
    FROM hr_surveys s
    ORDER BY s.created_at DESC
    LIMIT 30
  ) s);
END;
$function$;
-- admin_get_timesheet()
CREATE OR REPLACE FUNCTION public.admin_get_timesheet()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat', 'admin_finance', 'admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat, admin_finance, admin_operasional.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'nrp', sub.nrp, 'nama', sub.nama, 'date', sub.date, 'check_in', sub.check_in,
        'check_out', sub.check_out, 'status', sub.status, 'hours', sub.hours,
        'shift', sub.shift, 'overtime_hours', sub.overtime_hours
      )
    ), '[]'::jsonb))
    FROM (
      SELECT a.nrp, em.nama, a.date, a.jam_masuk AS check_in, a.jam_keluar AS check_out, a.status_hadir AS status,
        ROUND(EXTRACT(EPOCH FROM (a.jam_keluar - a.jam_masuk)) / 3600, 1) as hours,
        a.shift, ROUND(a.menit_lembur / 60.0, 2) as overtime_hours
      FROM hr_attendance a
      LEFT JOIN employees_master em ON em.nrp = a.nrp
      ORDER BY a.date DESC
      LIMIT 100
    ) sub
  );
END;
$function$;
-- admin_get_top_performers()
CREATE OR REPLACE FUNCTION public.admin_get_top_performers()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(sub.*), '[]'::jsonb)
    FROM (
      SELECT
        p.nrp,
        e.nama,
        e.divisi,
        e.business_unit,
        e.posisi,
        p.kpi_score,
        p.periode
      FROM hr_performance p
      JOIN employees_master e ON e.nrp = p.nrp
      WHERE e.status_kerja = 'Aktif'
      ORDER BY p.kpi_score DESC
      LIMIT 10
    ) sub
  );
END;
$function$;
-- admin_get_vacancies()
CREATE OR REPLACE FUNCTION public.admin_get_vacancies()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
  RETURN (
    SELECT jsonb_build_object(
      'ok', true,
      'data', COALESCE(
        jsonb_agg(
          jsonb_build_object(
            'id', id,
            'position', position,
            'department', department,
            'quota', quota,
            'qualifications', qualifications,
            'status', status
          ) ORDER BY created_at DESC
        ),
        '[]'::jsonb
      )
    )
    FROM vacancies
  );
END;
$function$;
-- admin_get_webhook_logs()
CREATE OR REPLACE FUNCTION public.admin_get_webhook_logs()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('id', l.id, 'target_url', l.target_url, 'event', l.event_type, 'success', COALESCE(l.response_code BETWEEN 200 AND 299, FALSE), 'response_status', l.response_code, 'created_at', l.created_at)
      ORDER BY l.created_at DESC
    ), '[]'::jsonb))
    FROM (
      SELECT l.id, l.target_url, l.event_type, l.response_code, l.created_at
      FROM webhook_logs l
      ORDER BY l.created_at DESC
      LIMIT 50
    ) l
  );
END;

$function$;
-- admin_get_webhooks()
CREATE OR REPLACE FUNCTION public.admin_get_webhooks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('id', w.id, 'name', w.name, 'url', w.url, 'events', w.events, 'active', w.active, 'last_triggered_at', w.last_triggered_at)
    ), '[]'::jsonb))
    FROM (SELECT id, name, url, events, active, last_triggered_at FROM webhook_configs ORDER BY id) w
  );
END;
$function$;
-- admin_get_whistleblower()
CREATE OR REPLACE FUNCTION public.admin_get_whistleblower()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', w.id, 'category', w.category, 'description', w.description,
      'status', w.status, 'investigator_nrp', w.investigator_nrp,
      'resolution_notes', w.resolution_notes, 'created_at', w.created_at)
    ORDER BY w.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT w.id, w.category, w.description, w.status, w.investigator_nrp,
           w.resolution_notes, w.created_at
    FROM whistleblowers w
    ORDER BY w.created_at DESC
    LIMIT 30
  ) w);
END;

$function$;
-- admin_manage_vacancies(p_action text, p_id text, p_pos text, p_dept text, p_quota integer, p_qual text)
CREATE OR REPLACE FUNCTION public.admin_manage_vacancies(p_action text, p_id text, p_pos text, p_dept text, p_quota integer, p_qual text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF p_action = 'CREATE' THEN
    INSERT INTO vacancies(id,position,department,quota,qualifications) VALUES(p_id,p_pos,p_dept,p_quota,p_qual);
    RETURN jsonb_build_object('ok',true,'msg','Lowongan dibuat.');
  ELSIF p_action = 'CLOSE' THEN
    UPDATE vacancies SET status='CLOSED' WHERE id=p_id;
    RETURN jsonb_build_object('ok',true,'msg','Lowongan ditutup.');
  ELSIF p_action = 'DELETE' THEN
    DELETE FROM vacancies WHERE id=p_id;
    RETURN jsonb_build_object('ok',true,'msg','Lowongan dihapus.');
  END IF;
  RETURN jsonb_build_object('ok',false,'msg','Aksi tidak dikenal.');
END; $function$;
-- admin_pusat_manage_admin(p_action text, p_nrp text, p_role_code text)
CREATE OR REPLACE FUNCTION public.admin_pusat_manage_admin(p_action text, p_nrp text, p_role_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_role TEXT; v_can_manage BOOLEAN;
BEGIN
  IF v_ctx IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Not authenticated.');
  END IF;
  -- Owner always allowed
  IF (v_ctx->>'is_owner')::BOOLEAN THEN
    -- proceed below
  ELSE
    v_role := v_ctx->>'role';
    IF v_role != 'admin_pusat' THEN
      RETURN jsonb_build_object('ok', FALSE, 'msg', 'Admin Pusat only.');
    END IF;
    -- Check can_manage_users in admin_roles
    SELECT can_manage_users INTO v_can_manage FROM admin_roles WHERE role_code = v_role;
    IF NOT COALESCE(v_can_manage, FALSE) THEN
      RETURN jsonb_build_object('ok', FALSE, 'msg', 'No permission to manage users.');
    END IF;
  END IF;

  -- Block: cannot create/modify Owner
  IF p_role_code = 'owner' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Cannot modify Owner.');
  END IF;

  -- Execute action
  IF p_action = 'assign' THEN
    PERFORM owner_assign_admin_user(p_nrp, p_role_code);
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin user assigned.');
  ELSIF p_action = 'deactivate' THEN
    UPDATE user_roles SET role = 'worker', role_level = 1 WHERE nrp = p_nrp;
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin deactivated.');
  END IF;

  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unknown action.');
END;
$function$;
-- admin_reject_facility_request(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_reject_facility_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('facility.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE facility_requests SET status = 'Rejected'
  WHERE id = p_id AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows = 0 THEN
    UPDATE hr_requests
    SET status = 'Rejected', note = COALESCE(p_note, 'Ditolak admin'),
        approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
    WHERE id = p_id AND status ILIKE 'pending%'
      AND (type ILIKE '%facility%' OR type ILIKE '%aset%');
    GET DIAGNOSTICS v_rows = ROW_COUNT;
  END IF;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'FACILITY_REJECT', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Facility request ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan facility request.');
END;
$function$;
-- admin_reject_leave(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_reject_leave(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('leave.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE hr_requests
  SET status = 'Rejected', note = COALESCE(p_note, 'Ditolak admin'),
      approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
  WHERE id = p_id AND status ILIKE 'pending%'
    AND (type ILIKE '%cuti%' OR type ILIKE '%leave%');
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'LEAVE_REJECT', 'hr_requests ' || p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Cuti ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan pengajuan cuti.');
END;
$function$;
-- admin_reject_overtime(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_reject_overtime(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('overtime.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE hr_overtime SET status = 'Rejected'
  WHERE id = p_id AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows = 0 THEN
    UPDATE hr_requests
    SET status = 'Rejected', note = COALESCE(p_note, 'Ditolak admin'),
        approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
    WHERE id = p_id AND status ILIKE 'pending%'
      AND (type ILIKE '%overtime%' OR type ILIKE '%lembur%');
    GET DIAGNOSTICS v_rows = ROW_COUNT;
  END IF;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'OVERTIME_REJECT', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Lembur ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan pengajuan lembur.');
END;
$function$;
-- admin_reject_pending(p_id integer, p_reason text)
CREATE OR REPLACE FUNCTION public.admin_reject_pending(p_id integer, p_reason text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_rows INT := 0;
  v_caller TEXT := authz_current_nrp();
BEGIN
  IF v_caller IS NULL
     OR (NOT authz_check_admin('employee.create') AND NOT authz_check_admin('recruitment.approve')) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  UPDATE daftar_baru SET status = 'REJECTED' WHERE id = p_id AND status = 'PENDING';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_caller, 'PENDING_REJECT', 'daftar_baru ' || p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Pendaftaran ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Entry tidak ditemukan atau sudah diproses.');
END;
$function$;
-- admin_reject_request(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_reject_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('request.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  UPDATE hr_requests SET status='Rejected', note=COALESCE(p_note,'Ditolak admin'),
    approver_nrp = v_caller
  WHERE id=p_id AND status ILIKE 'pending%';
  IF FOUND THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_caller, 'REQUEST_REJECT', p_id, NOW());
    RETURN jsonb_build_object('ok',TRUE,'msg','Request ditolak.');
  END IF;
  RETURN jsonb_build_object('ok',FALSE,'msg','Tidak ditemukan atau sudah diproses.');
END;
$function$;
-- admin_reject_shift_swap(p_id text, p_note text)
CREATE OR REPLACE FUNCTION public.admin_reject_shift_swap(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('shift.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  IF p_id IS NULL OR p_id !~ '^[0-9]+$' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE hr_shift_swaps
  SET status = 'Rejected', approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
  WHERE id = p_id::INT AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'SHIFT_SWAP_REJECT', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Shift swap ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses.');
END;
$function$;
-- admin_reset_mfa(p_nrp text)
CREATE OR REPLACE FUNCTION public.admin_reset_mfa(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF NOT authz_check_admin('employee.manage') AND NOT EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true
  ) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  DELETE FROM mfa_factors WHERE nrp = p_nrp;
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ADMIN_RESET_MFA', jsonb_build_object('admin_nrp', v_caller, 'target_nrp', p_nrp)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'MFA untuk ' || p_nrp || ' berhasil direset');
END;
$function$;
-- admin_reset_worker_password(p_nrp text, p_new_password text)
CREATE OR REPLACE FUNCTION public.admin_reset_worker_password(p_nrp text, p_new_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_emp RECORD; v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  -- OPS-14b: owner bypass diperiksa SEBELUM gate v_caller (owner tidak punya NRP).
  IF (v_caller IS NULL AND NOT authz_is_owner())
     OR (v_caller IS NOT NULL AND NOT authz_check_admin('employee.update')) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  IF p_nrp IS NULL OR p_nrp = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'NRP tidak valid.');
  END IF;
  IF p_new_password IS NULL OR LENGTH(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Password minimal 8 karakter');
  END IF;

  SELECT * INTO v_emp FROM employees_master WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Karyawan dengan NRP ' || p_nrp || ' tidak ditemukan');
  END IF;

  UPDATE worker_passwords
  SET password_hash = crypt(p_new_password, gen_salt('bf')),
      salt = NULL,
      is_active = true,
      attempts = 0,
      blocked_until = NULL,
      reset_required = TRUE,
      updated_at = NOW()
  WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    INSERT INTO worker_passwords (nrp, password_hash, salt, is_active, reset_required, updated_at)
    VALUES (p_nrp, crypt(p_new_password, gen_salt('bf')), NULL, true, TRUE, NOW());
  END IF;

  -- Invalidate sesi lama (schema live: expires_at)
  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = p_nrp AND expires_at > NOW();
  DELETE FROM active_sessions WHERE nrp = p_nrp;

  -- OPS-14b: actor fallback ke email owner bila v_caller NULL (audit tetap bisa ditelusuri).
  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (COALESCE(v_caller, 'owner:' || lower(COALESCE(auth.jwt() ->> 'email', 'unknown'))),
          'RESET_PASSWORD', 'Reset password for ' || p_nrp, NOW());

  -- JANGAN pernah mengembalikan password di response
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Password ' || p_nrp || ' berhasil direset. Wajib ganti password saat login berikutnya.');
END;
$function$;
-- admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text)
CREATE OR REPLACE FUNCTION public.admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_caller text;
  v_level int;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  IF NOT authz_check_admin('employee.update') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Hanya Admin Pusat yang bisa mengatur role.');
  END IF;
  IF p_target_nrp IS NULL OR p_target_nrp = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP target tidak valid.');
  END IF;
  IF p_role NOT IN ('owner','director','admin_pusat','admin_hrd','admin_finance','admin_produksi','admin_operasional','admin_mining','admin_mill','admin_estate','manager','supervisor','worker') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Role tidak valid.');
  END IF;

  v_level := CASE
    WHEN p_role IN ('owner','director') THEN 5
    WHEN p_role LIKE 'admin\_%' THEN 4
    WHEN p_role = 'manager' THEN 3
    WHEN p_role = 'supervisor' THEN 2
    ELSE 1
  END;

  UPDATE user_roles
  SET role = p_role,
      role_level = v_level,
      scope_divisi = COALESCE(p_scope_divisi, scope_divisi)
  WHERE nrp = p_target_nrp;

  IF NOT FOUND THEN
    INSERT INTO user_roles (nrp, role, role_level, scope_divisi)
    VALUES (p_target_nrp, p_role, v_level, p_scope_divisi);
  END IF;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'SET_EMPLOYEE_ROLE', 'Set ' || p_target_nrp || ' -> ' || p_role, NOW());

  RETURN jsonb_build_object('ok', true, 'msg', 'Role berhasil diupdate.');
END;
$function$;
-- admin_set_feature_flag(p_name text, p_enabled boolean)
CREATE OR REPLACE FUNCTION public.admin_set_feature_flag(p_name text, p_enabled boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('audit.view') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  INSERT INTO feature_flags (name, enabled, updated_at)
  VALUES (p_name, p_enabled, now())
  ON CONFLICT (name) DO UPDATE SET enabled = EXCLUDED.enabled, updated_at = now();
  RETURN jsonb_build_object('ok', true, 'msg', 'OK');
END;
$function$;
-- admin_set_role(p_nrp text, p_level integer, p_scope text, p_plan text)
CREATE OR REPLACE FUNCTION public.admin_set_role(p_nrp text, p_level integer, p_scope text, p_plan text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_caller text;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  IF NOT authz_check_admin('employee.update') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Hanya Admin Pusat yang bisa mengatur role.');
  END IF;
  IF p_nrp IS NULL OR p_nrp = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP target tidak valid.');
  END IF;

  UPDATE user_roles
  SET role_level = COALESCE(p_level, role_level),
      scope_divisi = COALESCE(p_scope, scope_divisi),
      plan = COALESCE(p_plan, plan)
  WHERE nrp = p_nrp;

  IF NOT FOUND THEN
    INSERT INTO user_roles (nrp, role_level, role, scope_divisi, plan)
    VALUES (p_nrp, COALESCE(p_level, 1), 'worker', p_scope, COALESCE(p_plan, 'FREE'));
  END IF;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'SET_ROLE', 'Set ' || p_nrp || ' level=' || COALESCE(p_level::text,'?') || ' scope=' || COALESCE(p_scope,'?') || ' plan=' || COALESCE(p_plan,'?'), NOW());

  RETURN jsonb_build_object('ok', true, 'msg', 'Role berhasil diupdate.');
END;
$function$;
-- admin_toggle_webhook(p_id bigint, p_active boolean)
CREATE OR REPLACE FUNCTION public.admin_toggle_webhook(p_id bigint, p_active boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  UPDATE webhook_configs SET active = p_active WHERE id = p_id;
  RETURN jsonb_build_object('ok', true);
END;
$function$;
-- admin_update_idea_status(p_idea_id text, p_status text)
CREATE OR REPLACE FUNCTION public.admin_update_idea_status(p_idea_id text, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_status IS NULL OR UPPER(p_status) NOT IN ('SUBMITTED','REVIEW','APPROVED','IMPLEMENTED','REWARDED','REJECTED') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Status tidak valid');
  END IF;

  UPDATE hr_voice SET status = UPPER(p_status) WHERE id = p_idea_id;
  IF FOUND THEN
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES ('UPDATE_IDEA_STATUS', jsonb_build_object('id', p_idea_id, 'status', p_status, 'by', v_caller)::text, NOW());
    RETURN jsonb_build_object('ok', true, 'msg', 'Status ide diperbarui');
  END IF;
  RETURN jsonb_build_object('ok', false, 'msg', 'Ide tidak ditemukan');
END;
$function$;
-- ai_check_rate_limit(p_nrp text, p_max_queries integer, p_max_tokens bigint)
CREATE OR REPLACE FUNCTION public.ai_check_rate_limit(p_nrp text, p_max_queries integer DEFAULT NULL::integer, p_max_tokens bigint DEFAULT NULL::bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_count INT;
  v_tokens BIGINT;
  v_role_level INT;
  v_max_q INT;
  v_max_t BIGINT;
  v_remaining_pct NUMERIC;
BEGIN
  SELECT role_level INTO v_role_level
  FROM employees_master WHERE nrp = p_nrp LIMIT 1;

  -- Owner/admin_pusat: unlimited
  IF v_role_level >= 4 THEN
    RETURN jsonb_build_object(
      'ok', true, 'remaining', 999999, 'remaining_tokens', 999999999,
      'limit', 0, 'unlimited', true
    );
  END IF;

  -- Role-based limits (override with params if provided)
  v_max_q := COALESCE(p_max_queries, CASE
    WHEN v_role_level >= 3 THEN 50    -- manager/admin BU
    WHEN v_role_level >= 2 THEN 30    -- admin
    ELSE 15                            -- karyawan/worker
  END);

  v_max_t := COALESCE(p_max_tokens, CASE
    WHEN v_role_level >= 3 THEN 100000
    WHEN v_role_level >= 2 THEN 75000
    ELSE 50000
  END);

  SELECT COALESCE(query_count, 0), COALESCE(tokens_used, 0) INTO v_count, v_tokens
  FROM ai_rate_limits WHERE nrp = p_nrp AND query_date = CURRENT_DATE;

  IF v_count >= v_max_q THEN
    RETURN jsonb_build_object(
      'ok', false, 'msg', 'Batas query AI harian tercapai (' || v_max_q || ' queries)',
      'remaining', 0, 'limit', v_max_q, 'used', v_count
    );
  END IF;

  IF v_tokens >= v_max_t THEN
    RETURN jsonb_build_object(
      'ok', false, 'msg', 'Batas token AI harian tercapai',
      'remaining_tokens', 0, 'limit_tokens', v_max_t, 'used_tokens', v_tokens
    );
  END IF;

  v_remaining_pct := (v_count::numeric / v_max_q) * 100;

  RETURN jsonb_build_object(
    'ok', true,
    'remaining', v_max_q - v_count,
    'remaining_tokens', v_max_t - v_tokens,
    'limit', v_max_q,
    'used', v_count,
    'warning', v_remaining_pct >= 80,
    'warning_msg', CASE WHEN v_remaining_pct >= 80 THEN
      'Penggunaan AI sudah ' || round(v_remaining_pct) || '% dari batas harian'
    ELSE NULL END
  );
END;
$function$;
-- ai_detect_anomalies()
CREATE OR REPLACE FUNCTION public.ai_detect_anomalies()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN IF NOT authz_check_admin('employee.view_all') THEN RETURN jsonb_build_object('ok', false, 'msg', 'Admin only'); END IF; RETURN (SELECT jsonb_build_object('ok', true, 'anomalies', COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb)) FROM (SELECT nrp, date, status_hadir, menit_terlambat FROM hr_attendance WHERE menit_terlambat > 60 AND date >= NOW()-INTERVAL '30 days' ORDER BY menit_terlambat DESC LIMIT 20) t); END; $function$;
-- ai_flight_risk(p_nrp text)
CREATE OR REPLACE FUNCTION public.ai_flight_risk(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_tenure_months INT; v_avg_kpi NUMERIC; v_leave_ratio NUMERIC; v_risk TEXT; v_score NUMERIC; BEGIN SELECT EXTRACT(EPOCH FROM (NOW()-tanggal_masuk))/2592000 INTO v_tenure_months FROM employees_master WHERE nrp=p_nrp; SELECT AVG(kpi_score) INTO v_avg_kpi FROM hr_performance WHERE nrp=p_nrp; SELECT cuti_terpakai::NUMERIC/NULLIF(kuota_cuti,0) INTO v_leave_ratio FROM hr_leave WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 1; v_score := 0; IF COALESCE(v_tenure_months,12) < 6 THEN v_score := v_score + 30; END IF; IF COALESCE(v_avg_kpi,70) < 60 THEN v_score := v_score + 30; END IF; IF COALESCE(v_leave_ratio,0) > 0.8 THEN v_score := v_score + 20; END IF; IF v_score >= 70 THEN v_risk := 'HIGH'; ELSIF v_score >= 40 THEN v_risk := 'MEDIUM'; ELSE v_risk := 'LOW'; END IF; RETURN jsonb_build_object('ok', true, 'nrp', p_nrp, 'risk_score', v_score, 'risk_level', v_risk, 'factors', jsonb_build_object('tenure_months', v_tenure_months, 'avg_kpi', v_avg_kpi, 'leave_ratio', v_leave_ratio)); END; $function$;
-- ai_record_query(p_nrp text, p_tokens integer)
CREATE OR REPLACE FUNCTION public.ai_record_query(p_nrp text, p_tokens integer DEFAULT 0)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  INSERT INTO ai_rate_limits (nrp, query_date, query_count, tokens_used)
  VALUES (p_nrp, CURRENT_DATE, 1, p_tokens)
  ON CONFLICT (nrp, query_date) DO UPDATE SET
    query_count = ai_rate_limits.query_count + 1,
    tokens_used = ai_rate_limits.tokens_used + p_tokens;
END;
$function$;
-- ai_summarize_employee(p_nrp text)
CREATE OR REPLACE FUNCTION public.ai_summarize_employee(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_emp RECORD; v_perf JSONB; v_att JSONB; v_result JSONB; BEGIN IF NOT authz_check_admin('employee.view_all') THEN RETURN jsonb_build_object('ok', false, 'msg', 'Admin only'); END IF; SELECT nama, divisi, posisi, business_unit INTO v_emp FROM employees_master WHERE nrp=p_nrp; IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'msg', 'Employee not found'); END IF; SELECT jsonb_build_object('avg_kpi', ROUND(AVG(kpi_score),1), 'periods', COUNT(*)) INTO v_perf FROM hr_performance WHERE nrp=p_nrp; SELECT jsonb_build_object('attendance_rate', ROUND(COUNT(*) FILTER(WHERE status_hadir='Hadir')::NUMERIC/NULLIF(COUNT(*),0)*100,1)) INTO v_att FROM hr_attendance WHERE nrp=p_nrp AND date >= NOW() - INTERVAL '6 months'; v_result := jsonb_build_object('employee', jsonb_build_object('nrp',p_nrp,'nama',v_emp.nama,'divisi',v_emp.divisi,'posisi',v_emp.posisi), 'performance', COALESCE(v_perf, '{}'::jsonb), 'attendance', COALESCE(v_att, '{}'::jsonb), 'summary', 'Performance summary for ' || v_emp.nama); INSERT INTO audit_log (action, detail, timestamp) VALUES ('AI_SUMMARIZE', jsonb_build_object('nrp',p_nrp)::text, NOW()); RETURN jsonb_build_object('ok', true, 'data', v_result); END; $function$;
-- apply_data_retention()
CREATE OR REPLACE FUNCTION public.apply_data_retention()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE
  v_rule RECORD; v_deleted INT; v_total INT := 0; v_results JSONB := '[]'::jsonb;
BEGIN
  FOR v_rule IN SELECT * FROM data_retention_rules WHERE is_active = true LOOP
    IF v_rule.table_name = 'session_tokens' THEN
      EXECUTE format('DELETE FROM %I WHERE expires_at < NOW() - INTERVAL %L', v_rule.table_name, v_rule.retention_days || ' days');
    ELSIF v_rule.table_name = 'login_attempts' THEN
      -- FIX: login_attempts uses created_at, NOT attempt_time
      EXECUTE format('DELETE FROM %I WHERE created_at < NOW() - INTERVAL %L', v_rule.table_name, v_rule.retention_days || ' days');
    ELSE
      BEGIN
        EXECUTE format('DELETE FROM %I WHERE created_at < NOW() - INTERVAL %L', v_rule.table_name, v_rule.retention_days || ' days');
      EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Retention skip %: %', v_rule.table_name, SQLERRM;
      END;
    END IF;
    GET DIAGNOSTICS v_deleted = ROW_COUNT;
    v_total := v_total + v_deleted;
    v_results := v_results || jsonb_build_object('table', v_rule.table_name, 'deleted', v_deleted);
  END LOOP;
  INSERT INTO audit_log (action, result, message, created_at)
  VALUES ('DATA_RETENTION_CLEANUP', 'INFO', jsonb_build_object('total_deleted', v_total, 'details', v_results)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'total_deleted', v_total, 'details', v_results);
END; $function$;
-- apply_migration(p_version text, p_filename text, p_checksum text, p_description text, p_execution_ms integer)
CREATE OR REPLACE FUNCTION public.apply_migration(p_version text, p_filename text, p_checksum text, p_description text DEFAULT NULL::text, p_execution_ms integer DEFAULT NULL::integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  IF EXISTS (SELECT 1 FROM schema_migrations WHERE version = p_version) THEN
    RAISE WARNING 'Migration version % already applied', p_version;
    RETURN FALSE;
  END IF;

  IF EXISTS (SELECT 1 FROM schema_migrations WHERE filename = p_filename) THEN
    RAISE WARNING 'Migration file % already applied', p_filename;
    RETURN FALSE;
  END IF;

  INSERT INTO schema_migrations (version, filename, checksum, description, execution_ms)
  VALUES (p_version, p_filename, p_checksum, p_description, p_execution_ms);

  RETURN TRUE;
END;
$function$;
-- approve_team_request(p_id text, p_status text, p_note text)
CREATE OR REPLACE FUNCTION public.approve_team_request(p_id text, p_status text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT; v_new_status TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('request.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  -- Status dikontrol server, bukan client
  IF LOWER(COALESCE(p_status,'')) LIKE 'approv%' THEN
    v_new_status := 'Approved';
  ELSIF LOWER(COALESCE(p_status,'')) LIKE 'reject%' THEN
    v_new_status := 'Rejected';
  ELSE
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Status harus approve/reject');
  END IF;
  UPDATE hr_requests SET status = v_new_status, note = COALESCE(p_note, note),
    approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
  WHERE id = p_id AND status ILIKE 'pending%';
  IF FOUND THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_caller, 'REQUEST_' || UPPER(v_new_status), p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Request ' || v_new_status);
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Request tidak ditemukan / sudah diproses.');
END;
$function$;
-- ask_copilot(p_nrp text, p_question text)
CREATE OR REPLACE FUNCTION public.ask_copilot(p_nrp text, p_question text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_answer TEXT;
BEGIN
  v_answer := 'Ini adalah jawaban demo untuk: "'||p_question||'". ';
  v_answer := v_answer || 'Untuk jawaban AI nyata, integrasikan OpenAI/Gemini API dengan RAG.';
  INSERT INTO audit_log(actor,action,detail) VALUES(p_nrp,'COPILOT_ASK',p_question);
  RETURN jsonb_build_object('ok',true,'answer',v_answer);
END; $function$;
-- audit_log_hash_chain()
CREATE OR REPLACE FUNCTION public.audit_log_hash_chain()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_prev_hash TEXT;
BEGIN
  -- Tanpa lock, dua INSERT bersamaan bisa membaca row_hash yang sama dan
  -- membuat rantai bercabang (chain tidak lagi lurus). Lock ini diserialisasi
  -- per-transaksi sehingga hanya boleh satu penulisan audit pada satu waktu.
  PERFORM pg_advisory_xact_lock(hashtext('audit_log_hash_chain'));

  SELECT row_hash INTO v_prev_hash FROM audit_log ORDER BY id DESC LIMIT 1;

  IF v_prev_hash IS NULL THEN
    v_prev_hash := '0';
  END IF;

  NEW.prev_hash := v_prev_hash;
  NEW.row_hash := encode(
    sha256(
      (COALESCE(NEW.id::TEXT, '') ||
       COALESCE(NEW.timestamp::TEXT, '') ||
       COALESCE(NEW.actor, '') ||
       COALESCE(NEW.action, '') ||
       COALESCE(NEW.detail, '') ||
       v_prev_hash)::BYTEA
    ),
    'hex'
  );
  RETURN NEW;
END;
$function$;
-- auth_testing_override_bypass(p_nrp text, p_type text)
CREATE OR REPLACE FUNCTION public.auth_testing_override_bypass(p_nrp text, p_type text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_override public.auth_testing_override;
BEGIN
  IF p_type = 'mfa' THEN
    SELECT * INTO v_override FROM public.auth_testing_override
     WHERE nrp = p_nrp AND mfa_bypass = true;
  ELSIF p_type = 'otp' THEN
    SELECT * INTO v_override FROM public.auth_testing_override
     WHERE nrp = p_nrp AND otp_bypass = true;
  END IF;
  RETURN FOUND;
END;
$function$;
-- authz_check_admin(p_permission text)
CREATE OR REPLACE FUNCTION public.authz_check_admin(p_permission text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true) THEN
    RETURN TRUE;
  END IF;
  RETURN authz_has_permission(p_permission);
END;
$function$;
-- authz_current_nrp()
CREATE OR REPLACE FUNCTION public.authz_current_nrp()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT nrp FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;
$function$;
-- authz_get_bu()
CREATE OR REPLACE FUNCTION public.authz_get_bu()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT business_unit_id FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;
$function$;
-- authz_get_scope()
CREATE OR REPLACE FUNCTION public.authz_get_scope()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT scope_type FROM user_role_assignments
  WHERE nrp = authz_current_nrp() AND is_primary = TRUE LIMIT 1;
$function$;
-- authz_has_permission(p_permission_code text)
CREATE OR REPLACE FUNCTION public.authz_has_permission(p_permission_code text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  -- Owner bypasses everything
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) THEN
    RETURN TRUE;
  END IF;

  RETURN EXISTS (
    SELECT 1
    FROM user_role_assignments ura
    JOIN role_permission_sets rps ON rps.role_code = ura.role_code
    JOIN permission_set_items psi ON psi.permission_set = rps.permission_set
    WHERE ura.nrp = authz_current_nrp()
      AND psi.permission_code = p_permission_code
  );
END;
$function$;
-- authz_has_role(p_role_code text)
CREATE OR REPLACE FUNCTION public.authz_has_role(p_role_code text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) THEN
    RETURN TRUE;
  END IF;
  RETURN EXISTS (
    SELECT 1 FROM user_role_assignments
    WHERE nrp = authz_current_nrp() AND role_code = p_role_code
  );
END;
$function$;
-- authz_in_scope(p_target_nrp text)
CREATE OR REPLACE FUNCTION public.authz_in_scope(p_target_nrp text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_scope TEXT;
  v_bu TEXT;
BEGIN
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true) THEN
    RETURN TRUE;
  END IF;

  IF p_target_nrp = v_caller THEN RETURN TRUE; END IF;

  SELECT scope_type, scope_bu_id INTO v_scope, v_bu
  FROM user_role_assignments WHERE nrp = v_caller AND is_primary = TRUE LIMIT 1;

  IF v_scope IS NULL THEN RETURN FALSE; END IF;

  CASE v_scope
    WHEN 'SELF' THEN RETURN FALSE;
    WHEN 'TEAM' THEN
      RETURN EXISTS (
        SELECT 1 FROM hr_org ho1
        JOIN hr_org ho2 ON ho1.atasan_nrp = ho2.atasan_nrp
        WHERE ho1.nrp = v_caller AND ho2.nrp = p_target_nrp
      );
    WHEN 'DEPARTMENT' THEN
      RETURN EXISTS (
        SELECT 1 FROM employees_master em1
        JOIN employees_master em2 ON em1.divisi = em2.divisi
        WHERE em1.nrp = v_caller AND em2.nrp = p_target_nrp
      );
    WHEN 'BU' THEN
      RETURN EXISTS (
        SELECT 1 FROM employees_master em1
        JOIN employees_master em2 ON em1.business_unit_id = em2.business_unit_id
        WHERE em1.nrp = v_caller AND em2.nrp = p_target_nrp
      );
    WHEN 'DOMAIN' THEN
      RETURN EXISTS (
        SELECT 1 FROM employees_master em
        WHERE em.nrp = p_target_nrp AND em.business_unit_id = v_bu
      );
    WHEN 'ENTERPRISE' THEN
      RETURN TRUE;
    ELSE
      RETURN FALSE;
  END CASE;
END;
$function$;
-- authz_is_owner()
CREATE OR REPLACE FUNCTION public.authz_is_owner()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(
    EXISTS (
      SELECT 1
        FROM public.system_owner_identity
       WHERE is_active = TRUE
         AND (
              auth_id = auth.uid()
           OR lower(owner_email) = lower(COALESCE(auth.jwt() ->> 'email', ''))
         )
    ),
    FALSE
  );
$function$;
-- auto_reject_ot()
CREATE OR REPLACE FUNCTION public.auto_reject_ot()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rejected INT:=0; v_rec RECORD;
BEGIN
  FOR v_rec IN SELECT nrp,SUM(overtime_pay) AS total_ot FROM hr_payroll
    WHERE periode=to_char(NOW(),'YYYY-MM') GROUP BY nrp
    HAVING SUM(overtime_pay)>COALESCE((SELECT (config_value->>'value')::NUMERIC*0.9 FROM company_config WHERE config_key='budget_ot_monthly'),999999999)
  LOOP
    UPDATE hr_attendance SET overtime_approved=false WHERE nrp=v_rec.nrp AND overtime_approved IS NULL;
    v_rejected:=v_rejected+1;
  END LOOP;
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('AUTO_REJECT_OT','Rejected: '||v_rejected,NOW());
  RETURN jsonb_build_object('ok',true,'rejected',v_rejected);
END;
$function$;
-- billing_module_enabled(p_module_code text, p_bu_id text)
CREATE OR REPLACE FUNCTION public.billing_module_enabled(p_module_code text, p_bu_id text DEFAULT NULL::text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_bu TEXT := COALESCE(p_bu_id, authz_get_bu());
BEGIN
  -- Owner bypasses
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) THEN
    RETURN TRUE;
  END IF;

  -- Check bu_subscription
  RETURN EXISTS (
    SELECT 1 FROM bu_subscription
    WHERE bu_id = v_bu AND p_module_code = ANY(enabled_modules)
  );
END;
$function$;
-- cache_get(p_key text)
CREATE OR REPLACE FUNCTION public.cache_get(p_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_row data_cache%ROWTYPE;
BEGIN
  IF p_key IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'hit', false);
  END IF;

  DELETE FROM data_cache WHERE key = p_key AND expires_at IS NOT NULL AND expires_at < NOW();

  SELECT * INTO v_row FROM data_cache WHERE key = p_key;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', true, 'hit', false);
  END IF;

  UPDATE data_cache SET hit_count = hit_count + 1 WHERE key = p_key;
  RETURN jsonb_build_object('ok', true, 'hit', true, 'value', v_row.value);
END;
$function$;
-- cache_set(p_key text, p_value text, p_ttl integer)
CREATE OR REPLACE FUNCTION public.cache_set(p_key text, p_value text, p_ttl integer DEFAULT 300)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_json JSONB;
BEGIN
  IF p_key IS NULL OR p_value IS NULL OR p_ttl < 0 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  BEGIN
    v_json := p_value::jsonb;
  EXCEPTION WHEN others THEN
    v_json := to_jsonb(p_value);
  END;

  INSERT INTO data_cache (key, value, expires_at, updated_at)
  VALUES (p_key, v_json, NOW() + (p_ttl || ' seconds')::interval, NOW())
  ON CONFLICT (key) DO UPDATE
    SET value = EXCLUDED.value,
        expires_at = EXCLUDED.expires_at,
        updated_at = NOW();

  RETURN jsonb_build_object('ok', true, 'key', p_key);
END;
$function$;
-- calculate_all_payroll(p_period text)
CREATE OR REPLACE FUNCTION public.calculate_all_payroll(p_period text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_emp RECORD;
  v_count INT := 0;
  v_errors INT := 0;
  v_result JSONB;
BEGIN
  FOR v_emp IN SELECT DISTINCT nrp FROM hr_payroll WHERE periode = p_period
  LOOP
    v_result := calculate_payroll_components(v_emp.nrp, p_period);
    IF (v_result->>'ok')::BOOLEAN THEN
      v_count := v_count + 1;
    ELSE
      v_errors := v_errors + 1;
    END IF;
  END LOOP;
  RETURN jsonb_build_object('ok', true, 'calculated', v_count, 'errors', v_errors, 'period', p_period);
END;
$function$;
-- calculate_incentive(p_nrp text)
CREATE OR REPLACE FUNCTION public.calculate_incentive(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_sal NUMERIC; v_kpi NUMERIC; v_final NUMERIC;
BEGIN
  SELECT net_salary INTO v_sal FROM hr_payroll WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 1;
  SELECT kpi_score INTO v_kpi FROM hr_performance WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 1;
  v_final := COALESCE(v_sal,0) * 0.10 * COALESCE(v_kpi,70) / 100;
  RETURN jsonb_build_object('ok',true,'base',COALESCE(v_sal,0),'kpi_factor',COALESCE(v_kpi,70),'incentive',v_final);
END; $function$;
-- calculate_monthly_kpi(p_period text)
CREATE OR REPLACE FUNCTION public.calculate_monthly_kpi(p_period text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN run_monthly_kpi(p_period);
END;
$function$;
-- calculate_payroll_components(p_nrp text, p_period text)
CREATE OR REPLACE FUNCTION public.calculate_payroll_components(p_nrp text, p_period text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_emp           RECORD;
  v_gross         NUMERIC := 0;
  v_base          NUMERIC := 0;
  v_allowance     NUMERIC := 0;
  v_overtime      NUMERIC := 0;
  v_bpjs_jht      NUMERIC := 0;
  v_bpjs_jp       NUMERIC := 0;
  v_bpjs_jkk      NUMERIC := 0;
  v_bpjs_jkm      NUMERIC := 0;
  v_bpjs_jkp      NUMERIC := 0;
  v_tapera_emp    NUMERIC := 0;
  v_tapera_er     NUMERIC := 0;
  v_pph21         NUMERIC := 0;
  v_thr           NUMERIC := 0;
  v_net           NUMERIC := 0;
  -- Config values
  v_jht_enabled   BOOLEAN;
  v_jht_emp       NUMERIC;
  v_jht_er        NUMERIC;
  v_jp_emp        NUMERIC;
  v_jp_er         NUMERIC;
  v_jkk_er        NUMERIC;
  v_jkm_er        NUMERIC;
  v_jkp_er        NUMERIC;
  v_tap_enabled   BOOLEAN;
  v_tap_emp       NUMERIC;
  v_tap_er        NUMERIC;
  v_pph_enabled   BOOLEAN;
  v_thr_enabled   BOOLEAN;
  v_thr_rate      NUMERIC;
  v_thr_months    JSONB;
  v_period_month  TEXT;
  v_brackets      JSONB;
  v_married_factor NUMERIC;
  v_ter_tax       NUMERIC := 0;
  v_gross_monthly NUMERIC;
BEGIN
  -- Get employee payroll data
  SELECT p.nrp, p.base_salary, p.allowance, p.overtime_pay,
         COALESCE(p.base_salary,0) + COALESCE(p.allowance,0) + COALESCE(p.overtime_pay,0) AS gross
  INTO v_emp
  FROM hr_payroll p
  WHERE p.nrp = p_nrp AND p.periode = p_period;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Payroll tidak ditemukan untuk ' || p_nrp || ' periode ' || p_period);
  END IF;

  v_base      := COALESCE(v_emp.base_salary, 0);
  v_allowance := COALESCE(v_emp.allowance, 0);
  v_overtime  := COALESCE(v_emp.overtime_pay, 0);
  v_gross     := v_base + v_allowance + v_overtime;
  v_gross_monthly := v_gross; -- For PPh calculation

  -- Read config values with safe defaults
  SELECT COALESCE((config_value->>'value')::BOOLEAN, true) INTO v_jht_enabled FROM company_config WHERE config_key = 'bpjs_jht_enabled';
  SELECT COALESCE((config_value->>'employee')::NUMERIC, 2) INTO v_jht_emp FROM company_config WHERE config_key = 'bpjs_jht_rate';
  SELECT COALESCE((config_value->>'employer')::NUMERIC, 3.7) INTO v_jht_er FROM company_config WHERE config_key = 'bpjs_jht_rate';
  SELECT COALESCE((config_value->>'employee')::NUMERIC, 1) INTO v_jp_emp FROM company_config WHERE config_key = 'bpjs_jp_rate';
  SELECT COALESCE((config_value->>'employer')::NUMERIC, 2) INTO v_jp_er FROM company_config WHERE config_key = 'bpjs_jp_rate';
  SELECT COALESCE((config_value->>'employer')::NUMERIC, 1.74) INTO v_jkk_er FROM company_config WHERE config_key = 'bpjs_jkk_rate';
  SELECT COALESCE((config_value->>'employer')::NUMERIC, 0.3) INTO v_jkm_er FROM company_config WHERE config_key = 'bpjs_jkm_rate';
  SELECT COALESCE((config_value->>'employer')::NUMERIC, 0.2) INTO v_jkp_er FROM company_config WHERE config_key = 'bpjs_jkp_rate';
  SELECT COALESCE((config_value->>'value')::BOOLEAN, false) INTO v_tap_enabled FROM company_config WHERE config_key = 'tapera_enabled';
  SELECT COALESCE((config_value->>'value')::NUMERIC, 0.5) INTO v_tap_emp FROM company_config WHERE config_key = 'tapera_employee_rate';
  SELECT COALESCE((config_value->>'value')::NUMERIC, 2.5) INTO v_tap_er FROM company_config WHERE config_key = 'tapera_employer_rate';
  SELECT COALESCE((config_value->>'value')::BOOLEAN, true) INTO v_pph_enabled FROM company_config WHERE config_key = 'pph21_ter_enabled';
  SELECT COALESCE((config_value->>'value')::BOOLEAN, true) INTO v_thr_enabled FROM company_config WHERE config_key = 'thr_enabled';
  SELECT COALESCE((config_value->>'value')::NUMERIC, 1) INTO v_thr_rate FROM company_config WHERE config_key = 'thr_rate';
  SELECT config_value->'value' INTO v_thr_months FROM company_config WHERE config_key = 'thr_trigger_months';
  SELECT config_value INTO v_brackets FROM company_config WHERE config_key = 'pph21_ter_brackets';

  -- Apply defaults if config missing
  v_jht_enabled := COALESCE(v_jht_enabled, true);
  v_jht_emp := COALESCE(v_jht_emp, 2);
  v_jht_er := COALESCE(v_jht_er, 3.7);
  v_jp_emp := COALESCE(v_jp_emp, 1);
  v_jp_er := COALESCE(v_jp_er, 2);
  v_jkk_er := COALESCE(v_jkk_er, 1.74);
  v_jkm_er := COALESCE(v_jkm_er, 0.3);
  v_jkp_er := COALESCE(v_jkp_er, 0.2);
  v_tap_enabled := COALESCE(v_tap_enabled, false);
  v_tap_emp := COALESCE(v_tap_emp, 0.5);
  v_tap_er := COALESCE(v_tap_er, 2.5);
  v_pph_enabled := COALESCE(v_pph_enabled, true);
  v_thr_enabled := COALESCE(v_thr_enabled, true);
  v_thr_rate := COALESCE(v_thr_rate, 1);
  IF v_thr_months IS NULL THEN v_thr_months := '["12"]'::jsonb; END IF;

  -- Calculate BPJS JHT (employee portion)
  IF v_jht_enabled THEN
    v_bpjs_jht := ROUND(v_base * (v_jht_emp / 100), 2);
  END IF;

  -- Calculate BPJS JP (employee portion)
  v_bpjs_jp := ROUND(v_base * (v_jp_emp / 100), 2);

  -- Calculate BPJS JKK/JKM/JKP (employer portions, stored for reporting)
  v_bpjs_jkk := ROUND(v_base * (v_jkk_er / 100), 2);
  v_bpjs_jkm := ROUND(v_base * (v_jkm_er / 100), 2);
  v_bpjs_jkp := ROUND(v_base * (v_jkp_er / 100), 2);

  -- Calculate Tapera (employee + employer)
  IF v_tap_enabled THEN
    v_tapera_emp := ROUND(v_base * (v_tap_emp / 100), 2);
    v_tapera_er := ROUND(v_base * (v_tap_er / 100), 2);
  ELSE
    v_tapera_emp := 0;
    v_tapera_er := 0;
  END IF;

  -- Calculate PPh 21 TER (simplified bracket lookup)
  IF v_pph_enabled AND v_brackets IS NOT NULL THEN
    DECLARE
      v_rate NUMERIC := 0;
      v_bracket JSONB;
      v_key TEXT;
      v_threshold NUMERIC;
    BEGIN
      -- Iterate over brackets (assume single taxpayer)
      FOR v_key, v_bracket IN SELECT * FROM jsonb_each(v_brackets->'single')
      LOOP
        v_threshold := v_key::NUMERIC;
        IF v_gross_monthly >= v_threshold THEN
          v_rate := v_bracket::NUMERIC;
        END IF;
      END LOOP;
      v_pph21 := ROUND((v_gross_monthly * (v_rate / 100)), 2);
    END;
  ELSE
    v_pph21 := 0;
  END IF;

  -- Calculate THR if current month matches trigger months
  v_period_month := SUBSTRING(p_period FROM 6 FOR 2); -- Extract MM from YYYY-MM
  IF v_thr_enabled AND v_thr_months @> to_jsonb(v_period_month) THEN
    v_thr := ROUND(v_base * v_thr_rate, 2);
  ELSE
    v_thr := 0;
  END IF;

  -- Calculate net salary: gross - all employee deductions + THR
  v_net := v_gross - v_bpjs_jht - v_bpjs_jp - v_tapera_emp - v_pph21 + v_thr;

  -- Update hr_payroll with calculated components
  UPDATE hr_payroll SET
    bpjs_jht = v_bpjs_jht,
    bpjs_jp = v_bpjs_jp,
    bpjs_jkk = v_bpjs_jkk,
    bpjs_jkm = v_bpjs_jkm,
    bpjs_jkp = v_bpjs_jkp,
    tapera_employee = v_tapera_emp,
    tapera_employer = v_tapera_er,
    pph21_ter = v_pph21,
    thr_amount = v_thr,
    gross_salary = v_gross,
    net_salary = v_net,
    updated_at = NOW()
  WHERE nrp = p_nrp AND periode = p_period;

  RETURN jsonb_build_object(
    'ok', true,
    'nrp', p_nrp,
    'periode', p_period,
    'gross_salary', v_gross,
    'bpjs_jht', v_bpjs_jht,
    'bpjs_jp', v_bpjs_jp,
    'bpjs_jkk', v_bpjs_jkk,
    'bpjs_jkm', v_bpjs_jkm,
    'bpjs_jkp', v_bpjs_jkp,
    'tapera_employee', v_tapera_emp,
    'tapera_employer', v_tapera_er,
    'pph21_ter', v_pph21,
    'thr_amount', v_thr,
    'net_salary', v_net
  );
END;
$function$;
-- calculate_workforce_health()
CREATE OR REPLACE FUNCTION public.calculate_workforce_health()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_att NUMERIC := 0; v_active INT := 0; v_total INT := 0; v_health NUMERIC := 0;
BEGIN
  SELECT COALESCE(ROUND(AVG(rate)*100,1),0) INTO v_att FROM (
    SELECT nrp, AVG(CASE WHEN status_hadir='Hadir' THEN 1 ELSE 0 END) AS rate
    FROM hr_attendance WHERE date >= (NOW()-INTERVAL '90 days')::date GROUP BY nrp
  ) t;
  SELECT COUNT(*) FILTER (WHERE is_active) INTO v_active FROM employees_master;
  SELECT COUNT(*) INTO v_total FROM employees_master;
  IF v_total > 0 THEN
    v_health := ROUND(v_att*0.7 + (v_active::NUMERIC/v_total*100)*0.3, 1);
  END IF;
  RETURN jsonb_build_object('ok',true,'attendance_rate',v_att,'active_ratio',v_total, 'health_score',v_health);
END;
$function$;
-- change_password(p_nrp text, p_old_password text, p_new_password text)
CREATE OR REPLACE FUNCTION public.change_password(p_nrp text, p_old_password text, p_new_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_pwd RECORD; v_valid BOOLEAN := FALSE;
  v_caller text;
BEGIN
  v_caller := COALESCE(authz_current_nrp(), p_nrp);
  IF p_new_password IS NULL OR LENGTH(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password baru minimal 8 karakter');
  END IF;
  SELECT * INTO v_pwd FROM worker_passwords WHERE nrp = p_nrp AND is_active = true;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun tidak ditemukan');
  END IF;
  IF v_pwd.password_hash LIKE '$2%' THEN
    v_valid := (crypt(p_old_password, v_pwd.password_hash) = v_pwd.password_hash);
  ELSE
    v_valid := (encode(digest(p_old_password || COALESCE(v_pwd.salt, ''), 'sha256'), 'hex') = v_pwd.password_hash);
  END IF;
  IF NOT v_valid THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password lama salah');
  END IF;
  UPDATE worker_passwords
  SET password_hash = crypt(p_new_password, gen_salt('bf')),
      salt = NULL, reset_required = FALSE, attempts = 0, blocked_until = NULL
  WHERE nrp = p_nrp;
  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = p_nrp AND expires_at > NOW();
  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'PASSWORD_CHANGED', jsonb_build_object('nrp', p_nrp)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil diubah');
END;
$function$;
-- check_access_(p_nrp text, p_min_level integer, p_min_tier text)
CREATE OR REPLACE FUNCTION public.check_access_(p_nrp text, p_min_level integer, p_min_tier text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
  v_has_perm BOOLEAN;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF v_is_owner THEN RETURN TRUE; END IF;
  CASE p_min_tier
    WHEN 'MINIMALIS' THEN v_has_perm := authz_has_permission('profile.view');
    WHEN 'STANDAR' THEN v_has_perm := authz_has_permission('payroll.view_own');
    WHEN 'PREMIUM' THEN v_has_perm := authz_has_permission('kpi.view_team');
    WHEN 'ENTERPRISE' THEN v_has_perm := authz_has_permission('employee.view_all');
    ELSE v_has_perm := TRUE;
  END CASE;
  RETURN v_has_perm;
END;
$function$;
-- check_action_permission(p_module text, p_action text)
CREATE OR REPLACE FUNCTION public.check_action_permission(p_module text, p_action text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB;
  v_role TEXT;
  v_permissions JSONB;
  v_perm TEXT;
BEGIN
  v_ctx := get_current_user_context();
  IF v_ctx IS NULL THEN RETURN FALSE; END IF;

  -- Owner bypasses all action checks
  IF (v_ctx->>'is_owner')::BOOLEAN THEN RETURN TRUE; END IF;

  v_role := v_ctx->>'role';

  -- Get permissions from admin_roles
  SELECT permissions INTO v_permissions
  FROM admin_roles
  WHERE role_code = v_role AND is_active = TRUE;

  IF v_permissions IS NULL THEN
    -- Fallback: check role_page_access for basic access
    IF v_role = 'admin_pusat' THEN RETURN TRUE; END IF;
    RETURN FALSE;
  END IF;

  -- Check wildcard permission
  IF v_permissions ? '*' THEN RETURN TRUE; END IF;

  -- Check module.action permission (e.g. leave.approve)
  v_perm := p_module || '.' || p_action;
  IF v_permissions ? v_perm THEN RETURN TRUE; END IF;

  -- Check module.* permission
  IF v_permissions ? (p_module || '.*') THEN RETURN TRUE; END IF;

  RETURN FALSE;
END;
$function$;
-- check_contract_expiry()
CREATE OR REPLACE FUNCTION public.check_contract_expiry()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',nrp,'nama',nama,'contract_end',contract_end_date,
    'days_left',contract_end_date::DATE - CURRENT_DATE)),'[]'::jsonb))
FROM employees_master WHERE status_kerja='PKWT' AND contract_end_date IS NOT NULL
AND contract_end_date <= CURRENT_DATE + INTERVAL '90 days' ORDER BY contract_end_date ASC); END; $function$;
-- check_login_lockout(p_identifier text, p_attempt_type text)
CREATE OR REPLACE FUNCTION public.check_login_lockout(p_identifier text, p_attempt_type text DEFAULT 'worker'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_failed_count INT;
  v_last_attempt TIMESTAMPTZ;
  v_is_locked BOOLEAN := FALSE;
  v_lockout_reason TEXT := '';
  v_remaining_seconds INT := 0;
  v_write_allowed BOOLEAN := TRUE;
BEGIN
  SELECT COUNT(*), MAX(created_at)
  INTO v_failed_count, v_last_attempt
  FROM login_attempts
  WHERE identifier = p_identifier
    AND attempt_type = p_attempt_type
    AND success = FALSE
    AND created_at > NOW() - INTERVAL '15 minutes';

  IF v_failed_count >= 5 THEN
    v_remaining_seconds := EXTRACT(EPOCH FROM (
      (v_last_attempt + INTERVAL '15 minutes') - NOW()
    ))::INT;

    IF v_remaining_seconds > 0 THEN
      v_is_locked := TRUE;
      v_lockout_reason := 'Terlalu banyak percobaan gagal. Coba lagi dalam ' ||
                          (v_remaining_seconds / 60)::INT || ' menit.';

      -- OPS-07: rate-limit HANYA penulisan audit-lockout. Pembacaan status lockout
      -- di atas tidak pernah dibatasi → user sah selalu bisa mengecek.
      --  - global : batas TOTAL baris per jendela (tahan rotasi identifier)
      --  - per-ID : batas per akun (tahan spam pada satu identifier)
      v_write_allowed :=
        hit_rate_limit('global', 'login_lockout_record', 300, 900)
        AND hit_rate_limit('ident:' || p_identifier, 'login_lockout_record', 30, 900);

      IF v_write_allowed THEN
        INSERT INTO login_attempts (identifier, attempt_type, success, ip_address)
        VALUES (p_identifier, p_attempt_type, FALSE, 'LOCKOUT_TRIGGERED');
      END IF;
    END IF;
  END IF;


  SELECT COUNT(*), MAX(created_at)
  INTO v_failed_count, v_last_attempt
  FROM login_attempts
  WHERE identifier = p_identifier
    AND attempt_type = p_attempt_type
    AND success = FALSE
    AND created_at > NOW() - INTERVAL '24 hours';

  IF v_failed_count >= 10 THEN
    v_remaining_seconds := EXTRACT(EPOCH FROM (
      (v_last_attempt + INTERVAL '1 hour') - NOW()
    ))::INT;

    IF v_remaining_seconds > 0 THEN
      v_is_locked := TRUE;
      v_lockout_reason := 'Akun dikunci karena terlalu banyak percobaan gagal. Coba lagi dalam ' ||
                          (v_remaining_seconds / 60)::INT || ' menit.';
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'locked', v_is_locked,
    'reason', v_lockout_reason,
    'remaining_seconds', GREATEST(v_remaining_seconds, 0),
    'failed_attempts', v_failed_count,
    'audit_logged', v_write_allowed
  );
END;
$function$;
-- check_mfa_status(p_nrp text)
CREATE OR REPLACE FUNCTION public.check_mfa_status(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_mfa RECORD;
BEGIN
  SELECT * INTO v_mfa FROM mfa_store WHERE nrp = p_nrp AND enabled = true;
  
  IF v_mfa IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'enabled', false);
  END IF;
  
  RETURN jsonb_build_object('ok', true, 'enabled', true);
END;
$function$;
-- check_migrations(p_expected_files text[])
CREATE OR REPLACE FUNCTION public.check_migrations(p_expected_files text[] DEFAULT NULL::text[])
 RETURNS TABLE(issue_type text, detail text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_file    TEXT;
  v_version TEXT;
  v_detail  TEXT;
BEGIN
  -- 1) UNAPPLIED — berkas yang seharusnya ada tapi belum tercatat.
  IF p_expected_files IS NOT NULL THEN
    FOREACH v_file IN ARRAY p_expected_files LOOP
      IF NOT EXISTS (SELECT 1 FROM schema_migrations WHERE filename = v_file) THEN
        issue_type := 'UNAPPLIED';
        detail := v_file;
        RETURN NEXT;
      END IF;
    END LOOP;
  END IF;

  -- 2) DUPLICATE — duplikasi sungguhan: versi sama DAN slug sama.
  --    Nomor versi yang dipakai bersama berkas berbeda adalah sah (lihat header).
  FOR v_version, v_detail IN
    SELECT version, string_agg(filename, ' + ' ORDER BY filename)
    FROM schema_migrations
    GROUP BY version, regexp_replace(filename, '^[0-9]+_', '')
    HAVING count(*) > 1
  LOOP
    issue_type := 'DUPLICATE';
    detail := v_version || ' -> ' || v_detail;
    RETURN NEXT;
  END LOOP;

  -- 3) VERSION_MISMATCH — `version` harus sama dengan prefiks nomor `filename`.
  FOR v_detail IN
    SELECT filename
           || ' (tercatat versi ' || version
           || ', seharusnya ' || COALESCE(substring(filename from '^[0-9]+'), 'tanpa nomor versi')
           || ')'
    FROM schema_migrations
    WHERE version <> substring(filename from '^[0-9]+')
       OR substring(filename from '^[0-9]+') IS NULL
  LOOP
    issue_type := 'VERSION_MISMATCH';
    detail := v_detail;
    RETURN NEXT;
  END LOOP;
END;
$function$;
-- check_module_access(p_module_code text, p_required_role_level integer)
CREATE OR REPLACE FUNCTION public.check_module_access(p_module_code text, p_required_role_level integer DEFAULT 1)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_module RECORD;
  v_bu_tier INT;
  v_lock_enabled BOOLEAN;
BEGIN
  IF v_ctx IS NULL THEN RETURN FALSE; END IF;
  IF (v_ctx->>'is_owner')::BOOLEAN THEN RETURN TRUE; END IF;
  SELECT * INTO v_module FROM module_definitions WHERE module_code = p_module_code AND is_active = TRUE;
  IF NOT FOUND THEN RETURN FALSE; END IF;
  IF (v_ctx->>'role_level')::INT < p_required_role_level THEN RETURN FALSE; END IF;
  IF v_module.is_industry_module THEN
    SELECT is_enabled INTO v_lock_enabled FROM business_unit_modules
    WHERE business_unit_id = (v_ctx->>'business_unit_id')::TEXT AND module_code = p_module_code;
    IF NOT FOUND OR v_lock_enabled = FALSE THEN RETURN FALSE; END IF;
    RETURN TRUE;
  END IF;
  SELECT tier INTO v_bu_tier FROM business_units WHERE id = (v_ctx->>'business_unit_id')::TEXT;
  IF NOT FOUND THEN v_bu_tier := 0; END IF;
  IF v_bu_tier < v_module.minimum_tier_required THEN RETURN FALSE; END IF;
  RETURN TRUE;
END; $function$;
-- check_module_entitlement(p_module_code text, p_business_unit_id text)
CREATE OR REPLACE FUNCTION public.check_module_entitlement(p_module_code text, p_business_unit_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_bu TEXT;
  v_tier INT := 0;
  v_md RECORD;
  v_enabled BOOLEAN := true;
BEGIN
  IF p_module_code IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  v_bu := COALESCE(p_business_unit_id, authz_get_bu());
  IF v_bu IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Business unit tidak dapat ditentukan');
  END IF;

  SELECT tier INTO v_tier FROM business_units WHERE id = v_bu;
  v_tier := COALESCE(v_tier, 0);

  SELECT * INTO v_md FROM module_definitions WHERE module_code = p_module_code;
  IF NOT FOUND THEN
    -- Modul legacy/tidak terdaftar: tidak dibatasi (biar tidak memutus modul lama)
    RETURN jsonb_build_object('ok', true, 'module_code', p_module_code,
                              'business_unit_id', v_bu, 'tier', v_tier,
                              'allowed', true, 'registered', false);
  END IF;

  SELECT is_enabled INTO v_enabled FROM business_unit_modules
  WHERE business_unit_id = v_bu AND module_code = p_module_code;

  IF v_enabled IS NULL THEN
    -- Tanpa baris business_unit_modules: modul non-industri dianggap aktif
    v_enabled := NOT COALESCE(v_md.is_industry_module, false);
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'module_code', p_module_code,
    'business_unit_id', v_bu,
    'tier', v_tier,
    'minimum_tier_required', v_md.minimum_tier_required,
    'is_enabled', v_enabled,
    'allowed', (v_tier >= COALESCE(v_md.minimum_tier_required, 0) AND v_enabled),
    'registered', true
  );
END;
$function$;
-- check_owner_identity()
CREATE OR REPLACE FUNCTION public.check_owner_identity()
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_is_owner BOOLEAN;
BEGIN
  SELECT EXISTS (
    SELECT 1 FROM system_owner_identity
    WHERE auth_id = auth.uid() AND is_active = TRUE
  ) INTO v_is_owner;
  RETURN COALESCE(v_is_owner, FALSE);
END;
$function$;
-- check_pkwt_expiry(p_days_before integer)
CREATE OR REPLACE FUNCTION public.check_pkwt_expiry(p_days_before integer DEFAULT 90)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_count INT := 0; v_emp RECORD;
BEGIN
  FOR v_emp IN SELECT nrp, nama, contract_end_date FROM employees_master
    WHERE is_active = true AND contract_end_date IS NOT NULL
      AND contract_end_date <= (NOW() + make_interval(days => p_days_before))::date
  LOOP
    INSERT INTO notifications (nrp,title,message,type,created_at)
    VALUES (v_emp.nrp, 'PKWT Expiring', 'Kontrak berakhir: ' || v_emp.contract_end_date, 'warning', NOW());
    v_count := v_count + 1;
  END LOOP;
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('PKWT_CHECK','Expiring: '||v_count,NOW());
  RETURN jsonb_build_object('ok',true,'count',v_count);
END;
$function$;
-- check_rate_limit(p_identifier text, p_action text, p_max_count integer, p_window_minutes integer)
CREATE OR REPLACE FUNCTION public.check_rate_limit(p_identifier text, p_action text, p_max_count integer DEFAULT 10, p_window_minutes integer DEFAULT 15)
 RETURNS boolean
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_count INTEGER;
BEGIN
  -- Count requests in window
  SELECT count(*) INTO v_count
  FROM rate_limits
  WHERE identifier = p_identifier
    AND action = p_action
    AND window_start > NOW() - (p_window_minutes || ' minutes')::interval;
  
  -- Allow if under limit
  IF v_count < p_max_count THEN
    INSERT INTO rate_limits (identifier, action) VALUES (p_identifier, p_action);
    RETURN true;
  END IF;
  
  RETURN false;
END;
$function$;
-- check_rate_limit(p_identifier text, p_endpoint text, p_max_requests integer)
CREATE OR REPLACE FUNCTION public.check_rate_limit(p_identifier text, p_endpoint text, p_max_requests integer DEFAULT 60)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_row circuit_breaker%ROWTYPE;
  v_retry INT := 0;
BEGIN
  IF p_identifier IS NULL OR p_endpoint IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'allowed', false, 'msg', 'Parameter tidak valid');
  END IF;

  INSERT INTO circuit_breaker (identifier, endpoint)
  VALUES (p_identifier, p_endpoint)
  ON CONFLICT (identifier, endpoint) DO NOTHING;

  SELECT * INTO v_row FROM circuit_breaker
  WHERE identifier = p_identifier AND endpoint = p_endpoint;

  -- Circuit OPEN: tolak selama cooldown 300 detik sejak dibuka
  IF v_row.state = 'OPEN' AND v_row.opened_at IS NOT NULL THEN
    v_retry := GREATEST(0, 300 - EXTRACT(EPOCH FROM (NOW() - v_row.opened_at))::INT);
    IF v_retry > 0 THEN
      RETURN jsonb_build_object('ok', true, 'allowed', false, 'state', 'OPEN', 'retry_after_seconds', v_retry);
    END IF;
    -- Cooldown habis: tutup kembali
    UPDATE circuit_breaker SET state = 'CLOSED', opened_at = NULL, failure_count = 0
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
    SELECT * INTO v_row FROM circuit_breaker
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
  END IF;

  -- Window baru jika sudah lewat 60 detik
  IF v_row.window_start < NOW() - INTERVAL '60 seconds' THEN
    UPDATE circuit_breaker
    SET window_start = NOW(), request_count = 0, updated_at = NOW()
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
    SELECT * INTO v_row FROM circuit_breaker
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
  END IF;

  IF v_row.request_count >= p_max_requests THEN
    RETURN jsonb_build_object('ok', true, 'allowed', false, 'state', v_row.state,
                              'request_count', v_row.request_count, 'max', p_max_requests);
  END IF;

  UPDATE circuit_breaker
  SET request_count = request_count + 1, updated_at = NOW()
  WHERE identifier = p_identifier AND endpoint = p_endpoint;

  RETURN jsonb_build_object('ok', true, 'allowed', true, 'state', 'CLOSED',
                            'request_count', v_row.request_count + 1, 'max', p_max_requests);
END;
$function$;
-- check_registration_status(p_query text)
CREATE OR REPLACE FUNCTION public.check_registration_status(p_query text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_status TEXT;
BEGIN
  IF p_query IS NULL OR LENGTH(TRIM(p_query)) < 4 THEN
    RETURN jsonb_build_object('ok', true, 'found', false, 'status', 'NOT_FOUND');
  END IF;
  SELECT status INTO v_status FROM daftar_baru
  WHERE nik = TRIM(p_query) OR LOWER(email) = LOWER(TRIM(p_query))
  ORDER BY id DESC LIMIT 1;
  IF v_status IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'found', false, 'status', 'NOT_FOUND');
  END IF;
  RETURN jsonb_build_object('ok', true, 'found', true, 'status', v_status);
END;
$function$;
-- checkin_asset(p_asset_id text, p_condition text)
CREATE OR REPLACE FUNCTION public.checkin_asset(p_asset_id text, p_condition text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  UPDATE assets SET status='AVAILABLE', assigned_to=NULL WHERE id=p_asset_id;
  UPDATE asset_assignments SET checkin_date=CURRENT_DATE, condition_in=p_condition
    WHERE ctid IN (SELECT ctid FROM asset_assignments WHERE asset_id=p_asset_id AND checkin_date IS NULL ORDER BY checkout_date DESC LIMIT 1);
  RETURN jsonb_build_object('ok',true,'msg','Aset di-checkin.');
END; $function$;
-- checkout_asset(p_asset_id text, p_nrp text)
CREATE OR REPLACE FUNCTION public.checkout_asset(p_asset_id text, p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  UPDATE assets SET status='ASSIGNED', assigned_to=p_nrp WHERE id=p_asset_id AND status='AVAILABLE';
  IF NOT FOUND THEN RETURN jsonb_build_object('ok',false,'msg','Aset tidak tersedia.'); END IF;
  INSERT INTO asset_assignments(asset_id,nrp,checkout_date,condition_out) VALUES(p_asset_id,p_nrp,CURRENT_DATE,'GOOD');
  RETURN jsonb_build_object('ok',true,'msg','Aset di-checkout.');
END; $function$;
-- cleanup_audit_log(p_days integer)
CREATE OR REPLACE FUNCTION public.cleanup_audit_log(p_days integer DEFAULT 365)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_deleted INT;
BEGIN
  -- BUG LAMA: kolom 'created_at' tidak pernah ada di audit_log (kolomnya
  -- 'timestamp'), jadi fungsi ini PASTI error setiap kali dipanggil.
  DELETE FROM audit_log
   WHERE timestamp < NOW() - (p_days || ' days')::INTERVAL;
  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  RETURN jsonb_build_object('ok', true, 'deleted', v_deleted, 'retention_days', p_days);
END;
$function$;
-- cleanup_expired_otps()
CREATE OR REPLACE FUNCTION public.cleanup_expired_otps()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_deleted INT;
BEGIN
  DELETE FROM otp_store WHERE expiry < NOW();
  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('OTP_CLEANUP','Deleted: '||v_deleted,NOW());
  RETURN jsonb_build_object('ok',true,'deleted',v_deleted);
END;
$function$;
-- cleanup_login_attempts()
CREATE OR REPLACE FUNCTION public.cleanup_login_attempts()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  DELETE FROM login_attempts
  WHERE created_at < NOW() - INTERVAL '7 days';
END;
$function$;
-- cleanup_rate_limits()
CREATE OR REPLACE FUNCTION public.cleanup_rate_limits()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  DELETE FROM rate_limits WHERE window_start < NOW() - INTERVAL '1 day';
END;
$function$;
-- clock_in(p_nrp text)
CREATE OR REPLACE FUNCTION public.clock_in(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unauthorized');
  END IF;
  IF p_nrp IS NULL OR p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  INSERT INTO timesheets(nrp,work_date,clock_in) VALUES(p_nrp,CURRENT_DATE,CURRENT_TIME)
    ON CONFLICT (nrp,work_date) DO UPDATE SET clock_in=CURRENT_TIME;
  RETURN jsonb_build_object('ok',TRUE,'msg','Clock in tercatat.','time',CURRENT_TIME::TEXT);
END;
$function$;
-- clock_out(p_nrp text)
CREATE OR REPLACE FUNCTION public.clock_out(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unauthorized');
  END IF;
  IF p_nrp IS NULL OR p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  UPDATE timesheets SET clock_out=CURRENT_TIME,
    total_hours=EXTRACT(EPOCH FROM (CURRENT_TIME-clock_in))/3600 WHERE nrp=p_nrp AND work_date=CURRENT_DATE;
  RETURN jsonb_build_object('ok',TRUE,'msg','Clock out tercatat.','time',CURRENT_TIME::TEXT);
END;
$function$;
-- complete_onboarding_task(p_task_id integer)
CREATE OR REPLACE FUNCTION public.complete_onboarding_task(p_task_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Unauthorized'); END IF; UPDATE onboarding_tasks SET status='COMPLETED', completed_at=NOW() WHERE id=p_task_id AND nrp=v_caller; RETURN jsonb_build_object('ok', true, 'msg', 'Task completed'); END; $function$;
-- create_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text)
CREATE OR REPLACE FUNCTION public.create_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO exit_interviews(id,nrp,satisfaction_score,reason,feedback) VALUES('EI'||encode(gen_random_bytes(4),'hex'),p_nrp,p_score,p_reason,p_feedback);
RETURN jsonb_build_object('ok',true,'msg','Exit interview tercatat.'); END; $function$;
-- create_facility_request(p_nrp text, p_type text, p_desc text, p_priority text)
CREATE OR REPLACE FUNCTION public.create_facility_request(p_nrp text, p_type text, p_desc text, p_priority text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := COALESCE(
    CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END,
    authz_current_nrp());
BEGIN
  IF v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  INSERT INTO facility_requests(id,nrp,facility_type,description,priority)
  VALUES(encode(gen_random_bytes(8),'hex'),v_eff,p_type,p_desc,COALESCE(p_priority,'NORMAL'));
  RETURN jsonb_build_object('ok',true,'msg','Pengajuan fasilitas dikirim.'); END;
$function$;
-- create_forum_post(p_nrp text, p_title text, p_content text, p_category text)
CREATE OR REPLACE FUNCTION public.create_forum_post(p_nrp text, p_title text, p_content text, p_category text DEFAULT 'Umum'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  new_id uuid;
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN v_is_admin THEN p_nrp ELSE v_nrp END;
BEGIN
  INSERT INTO forum_posts (nrp, title, content, category) VALUES (v_eff, p_title, p_content, p_category) RETURNING id INTO new_id;
  RETURN jsonb_build_object('ok', true, 'id', new_id);
END;
$function$;
-- create_harvest_record(p_nrp text, p_block text, p_weight_kg numeric, p_ripe_pct numeric, p_quality text)
CREATE OR REPLACE FUNCTION public.create_harvest_record(p_nrp text, p_block text, p_weight_kg numeric, p_ripe_pct numeric DEFAULT 0, p_quality text DEFAULT 'B'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_id text;
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN v_is_admin THEN p_nrp ELSE v_nrp END;
BEGIN
  IF v_eff IS NULL OR v_eff = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP wajib diisi.');
  END IF;
  IF p_block IS NULL OR p_block = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Blok wajib dipilih.');
  END IF;
  IF p_weight_kg IS NULL OR p_weight_kg <= 0 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Berat harus lebih dari 0.');
  END IF;
  v_id := 'HVT-' || encode(gen_random_bytes(4), 'hex');
  INSERT INTO harvest_records (id, block, harvest_date, weight_kg, ripe_pct, worker_nrp, quality)
  VALUES (v_id, p_block, CURRENT_DATE, p_weight_kg,
          COALESCE(p_ripe_pct, 0), v_eff, COALESCE(p_quality, 'B'));
  RETURN jsonb_build_object('ok', true, 'msg', 'Panen tercatat.', 'id', v_id);
END;
$function$;
-- create_okr(p_nrp text, p_periode text, p_objective text)
CREATE OR REPLACE FUNCTION public.create_okr(p_nrp text, p_periode text, p_objective text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_id INT;
BEGIN INSERT INTO hr_okrs(nrp,periode,objective) VALUES(p_nrp,p_periode,p_objective) RETURNING id INTO v_id;
RETURN jsonb_build_object('ok',true,'id',v_id); END;
$function$;
-- create_overtime_request(p_nrp text, p_date date, p_hours numeric, p_reason text)
CREATE OR REPLACE FUNCTION public.create_overtime_request(p_nrp text, p_date date, p_hours numeric, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  INSERT INTO hr_overtime(id,nrp,date,hours,reason,status) VALUES(encode(gen_random_bytes(8),'hex'),p_nrp,p_date,p_hours,p_reason,'PENDING');
  RETURN jsonb_build_object('ok',true,'msg','Lembur diajukan.');
END; $function$;
-- create_reimbursement(p_nrp text, p_travel_id text, p_category text, p_amount numeric)
CREATE OR REPLACE FUNCTION public.create_reimbursement(p_nrp text, p_travel_id text, p_category text, p_amount numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  INSERT INTO reimbursements(id,nrp,travel_id,category,amount,status) VALUES(encode(gen_random_bytes(8),'hex'),p_nrp,p_travel_id,p_category,p_amount,'PENDING');
  RETURN jsonb_build_object('ok',true,'msg','Reimbursement diajukan.');
END; $function$;
-- create_shift_swap(p_req text, p_tgt text, p_date date, p_req_shift text, p_tgt_shift text)
CREATE OR REPLACE FUNCTION public.create_shift_swap(p_req text, p_tgt text, p_date date, p_req_shift text, p_tgt_shift text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO shift_swaps(id,requester_nrp,target_nrp,swap_date,requester_shift,target_shift)
  VALUES(encode(gen_random_bytes(8),'hex'),p_req,p_tgt,p_date,p_req_shift,p_tgt_shift);
RETURN jsonb_build_object('ok',true,'msg','Swap shift diajukan.'); END; $function$;
-- create_task(p_assignee text, p_title text, p_due date)
CREATE OR REPLACE FUNCTION public.create_task(p_assignee text, p_title text, p_due date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_id TEXT;
BEGIN
  v_id := encode(gen_random_bytes(8), 'hex');
  INSERT INTO hr_tasks (id, assignee_nrp, title, status, due_date)
  VALUES (v_id, p_assignee, p_title, 'TODO', p_due);
  RETURN jsonb_build_object('ok', true, 'task_id', v_id, 'msg', 'Task created');
END;
$function$;
-- create_task(p_nrp text, p_assigner text, p_title text, p_desc text, p_priority text, p_due date)
CREATE OR REPLACE FUNCTION public.create_task(p_nrp text, p_assigner text, p_title text, p_desc text, p_priority text, p_due date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO hr_task_board(nrp,assigner_nrp,title,description,priority,due_date) VALUES(p_nrp,p_assigner,p_title,p_desc,p_priority,p_due);
RETURN jsonb_build_object('ok',true,'msg','Task created'); END;
$function$;
-- create_travel_request(p_nrp text, p_dest text, p_purpose text, p_start date, p_end date, p_cost numeric)
CREATE OR REPLACE FUNCTION public.create_travel_request(p_nrp text, p_dest text, p_purpose text, p_start date, p_end date, p_cost numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_days INT; v_perdiem NUMERIC;
BEGIN
  v_days := GREATEST(p_end - p_start + 1, 1);
  v_perdiem := v_days * 350000;
  INSERT INTO travel_requests(id,nrp,destination,purpose,start_date,end_date,estimated_cost,per_diem,status)
    VALUES(encode(gen_random_bytes(8),'hex'),p_nrp,p_dest,p_purpose,p_start,p_end,p_cost,v_perdiem,'PENDING');
  RETURN jsonb_build_object('ok',true,'msg','Perjalanan diajukan.','per_diem',v_perdiem);
END; $function$;
-- create_worker_request(p_nrp text, p_type text, p_detail text, p_note text)
CREATE OR REPLACE FUNCTION public.create_worker_request(p_nrp text, p_type text, p_detail text, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak');
  END IF;
  IF p_nrp IS DISTINCT FROM v_caller
     AND NOT COALESCE(authz_check_admin('employee.update'), FALSE) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Hanya boleh membuat request untuk diri sendiri');
  END IF;
  IF UPPER(COALESCE(p_type,'')) NOT IN (
    'CUTI','LEMBUR','OVERTIME','IZIN','TRAINING','BATAL TRAINING','CHECK-IN',
    'FASILITAS','RESIGN','REIMBURSEMENT','TRAVEL','KLAIM','LAINNYA','REQUEST') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tipe request tidak dikenal: ' || p_type);
  END IF;

  INSERT INTO hr_requests (id, nrp, type, status, details_json, note)
  VALUES (encode(gen_random_bytes(8),'hex'), p_nrp, p_type, 'PENDING', p_detail, p_note);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Request berhasil dikirim.');
END; $function$;
-- decrypt_pii(p_encrypted bytea)
CREATE OR REPLACE FUNCTION public.decrypt_pii(p_encrypted bytea)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_key TEXT;
BEGIN
  IF p_encrypted IS NULL THEN RETURN NULL; END IF;
  SELECT config_value->>'value' INTO v_key FROM company_config WHERE config_key = 'encryption_key';
  IF v_key IS NULL THEN RAISE EXCEPTION 'Encryption key not set in company_config'; END IF;
  RETURN pgp_sym_decrypt(p_encrypted, v_key);
END;
$function$;
-- delete_my_data(p_nrp text)
CREATE OR REPLACE FUNCTION public.delete_my_data(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
  v_caller TEXT;
  v_is_self BOOLEAN;
BEGIN
  v_caller := authz_current_nrp();
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  v_is_self := (p_nrp = v_caller);

  -- Path 1: Self-delete (GDPR Art.17) - no extra permission needed
  IF v_is_self THEN
    UPDATE hr_payroll SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_performance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_attendance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_leave SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_overtime SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_skills SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_benefits SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_learning SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_requests SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_safety SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_engagement SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES ('GDPR_SELF_DELETE', 'Self-delete: NRP ' || p_nrp || ' anonymized per GDPR Art.17', NOW());
    RETURN jsonb_build_object('ok', true, 'msg', 'Data Anda telah dianonimkan sesuai GDPR');
  END IF;

  -- Path 2: Admin/Owner delete - requires permission
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  IF NOT v_is_owner AND NOT authz_has_permission('employee.deactivate') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Tidak ada hak menghapus data');
  END IF;

  UPDATE hr_payroll SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_performance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_attendance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_leave SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_overtime SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_skills SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_benefits SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_learning SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_requests SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_safety SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_engagement SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('GDPR_ADMIN_DELETE', 'Admin delete: NRP ' || p_nrp || ' by ' || v_caller, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Data telah dianonimkan');
END;
$function$;
-- download_payslip(p_nrp text, p_periode text)
CREATE OR REPLACE FUNCTION public.download_payslip(p_nrp text, p_periode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_pay RECORD; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; SELECT * INTO v_pay FROM hr_payroll WHERE nrp=p_nrp AND periode=p_periode; IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'msg', 'Payroll tidak ditemukan'); END IF; RETURN jsonb_build_object('ok', true, 'nrp', v_pay.nrp, 'periode', v_pay.periode, 'base_salary', v_pay.base_salary, 'allowance', v_pay.allowance, 'overtime_pay', v_pay.overtime_pay, 'deduction', v_pay.deduction, 'net_salary', v_pay.net_salary); END; $function$;
-- download_tax_form(p_nrp text, p_year integer)
CREATE OR REPLACE FUNCTION public.download_tax_form(p_nrp text, p_year integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_total NUMERIC; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; SELECT COALESCE(SUM(net_salary),0) INTO v_total FROM hr_payroll WHERE nrp=p_nrp AND periode LIKE p_year || '-%'; RETURN jsonb_build_object('ok', true, 'nrp', p_nrp, 'year', p_year, 'total_income', v_total, 'form_type', '1721-A1'); END; $function$;
-- employees_master_delete_trigger()
CREATE OR REPLACE FUNCTION public.employees_master_delete_trigger()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  DELETE FROM employees_extended WHERE nrp = OLD.nrp;
  DELETE FROM employees_core WHERE nrp = OLD.nrp;
  RETURN OLD;
END;
$function$;
-- employees_master_insert_trigger()
CREATE OR REPLACE FUNCTION public.employees_master_insert_trigger()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  INSERT INTO employees_core (
    nrp, employee_id, nik, nama, email, divisi, posisi, status_kerja,
    status_kerja_internal, business_unit, business_unit_id, site_id,
    role_level, auth_id, is_active, jabatan, divisi_code, position_code,
    level_jabatan, tanggal_masuk, contract_end_date, resign_date,
    lokasi_penempatan, updated_by
  ) VALUES (
    NEW.nrp, NEW.employee_id, NEW.nik, NEW.nama, NEW.email, NEW.divisi,
    NEW.posisi, NEW.status_kerja, NEW.status_kerja_internal,
    NEW.business_unit, NEW.business_unit_id, NEW.site_id, NEW.role_level,
    NEW.auth_id, NEW.is_active, NEW.jabatan, NEW.divisi_code,
    NEW.position_code, NEW.level_jabatan, NEW.tanggal_masuk,
    NEW.contract_end_date, NEW.resign_date, NEW.lokasi_penempatan,
    NEW.updated_by
  )
  ON CONFLICT (nrp) DO UPDATE SET
    employee_id = EXCLUDED.employee_id, nik = EXCLUDED.nik,
    nama = EXCLUDED.nama,
    email = EXCLUDED.email, divisi = EXCLUDED.divisi,
    posisi = EXCLUDED.posisi, status_kerja = EXCLUDED.status_kerja,
    status_kerja_internal = EXCLUDED.status_kerja_internal,
    business_unit = EXCLUDED.business_unit,
    business_unit_id = EXCLUDED.business_unit_id, site_id = EXCLUDED.site_id,
    role_level = EXCLUDED.role_level, auth_id = EXCLUDED.auth_id,
    is_active = EXCLUDED.is_active, jabatan = EXCLUDED.jabatan,
    divisi_code = EXCLUDED.divisi_code, position_code = EXCLUDED.position_code,
    level_jabatan = EXCLUDED.level_jabatan,
    tanggal_masuk = EXCLUDED.tanggal_masuk,
    contract_end_date = EXCLUDED.contract_end_date,
    resign_date = EXCLUDED.resign_date,
    lokasi_penempatan = EXCLUDED.lokasi_penempatan,
    updated_by = EXCLUDED.updated_by,
    updated_at = NOW();

  IF NEW.tanggal_lahir IS NOT NULL OR NEW.jenis_kelamin IS NOT NULL
     OR NEW.alamat IS NOT NULL OR NEW.no_hp IS NOT NULL
     OR NEW.agama IS NOT NULL OR NEW.media_sosial IS NOT NULL
     OR NEW.jenjang_pendidikan IS NOT NULL
     OR NEW.no_bpjs_kesehatan IS NOT NULL
     OR NEW.no_bpjs_ketenagakerjaan IS NOT NULL
     OR NEW.riwayat_penyakit IS NOT NULL OR NEW.komorbid IS NOT NULL
     OR NEW.alergi IS NOT NULL OR NEW.nama_bank IS NOT NULL
     OR NEW.no_rekening IS NOT NULL OR NEW.nama_rekening IS NOT NULL THEN
    INSERT INTO employees_extended (
      nrp, tanggal_lahir, jenis_kelamin, alamat, no_hp,
      kk, npwp, tempat_lahir, golongan_darah, alamat_domisili,
      darurat_nama, darurat_hubungan, darurat_no_hp,
      status_pernikahan, jumlah_tanggungan, status_ptkp,
      nama_pasangan, nik_pasangan,
      jurusan, institusi, tahun_lulus, jenjang_pendidikan,
      sertifikasi_pekerja, masa_berlaku_sertifikasi,
      ukuran_baju, ukuran_celana, ukuran_sepatu,
      agama, media_sosial, no_bpjs_kesehatan, no_bpjs_ketenagakerjaan,
      riwayat_penyakit, komorbid, alergi,
      nama_bank, no_rekening, nama_rekening
    ) VALUES (
      NEW.nrp, NEW.tanggal_lahir, NEW.jenis_kelamin, NEW.alamat, NEW.no_hp,
      NEW.kk, NEW.npwp, NEW.tempat_lahir, NEW.golongan_darah,
      NEW.alamat_domisili, NEW.darurat_nama, NEW.darurat_hubungan,
      NEW.darurat_no_hp, NEW.status_pernikahan, NEW.jumlah_tanggungan,
      NEW.status_ptkp, NEW.nama_pasangan, NEW.nik_pasangan,
      NEW.jurusan, NEW.institusi, NEW.tahun_lulus, NEW.jenjang_pendidikan,
      NEW.sertifikasi_pekerja, NEW.masa_berlaku_sertifikasi,
      NEW.ukuran_baju, NEW.ukuran_celana, NEW.ukuran_sepatu,
      NEW.agama, NEW.media_sosial, NEW.no_bpjs_kesehatan,
      NEW.no_bpjs_ketenagakerjaan, NEW.riwayat_penyakit, NEW.komorbid,
      NEW.alergi, NEW.nama_bank, NEW.no_rekening, NEW.nama_rekening
    )
    ON CONFLICT (nrp) DO UPDATE SET
      tanggal_lahir = EXCLUDED.tanggal_lahir,
      jenis_kelamin = EXCLUDED.jenis_kelamin,
      alamat = EXCLUDED.alamat, no_hp = EXCLUDED.no_hp,
      kk = EXCLUDED.kk, npwp = EXCLUDED.npwp,
      tempat_lahir = EXCLUDED.tempat_lahir,
      golongan_darah = EXCLUDED.golongan_darah,
      alamat_domisili = EXCLUDED.alamat_domisili,
      darurat_nama = EXCLUDED.darurat_nama,
      darurat_hubungan = EXCLUDED.darurat_hubungan,
      darurat_no_hp = EXCLUDED.darurat_no_hp,
      status_pernikahan = EXCLUDED.status_pernikahan,
      jumlah_tanggungan = EXCLUDED.jumlah_tanggungan,
      status_ptkp = EXCLUDED.status_ptkp,
      nama_pasangan = EXCLUDED.nama_pasangan,
      nik_pasangan = EXCLUDED.nik_pasangan,
      jurusan = EXCLUDED.jurusan, institusi = EXCLUDED.institusi,
      tahun_lulus = EXCLUDED.tahun_lulus,
      jenjang_pendidikan = EXCLUDED.jenjang_pendidikan,
      sertifikasi_pekerja = EXCLUDED.sertifikasi_pekerja,
      masa_berlaku_sertifikasi = EXCLUDED.masa_berlaku_sertifikasi,
      ukuran_baju = EXCLUDED.ukuran_baju,
      ukuran_celana = EXCLUDED.ukuran_celana,
      ukuran_sepatu = EXCLUDED.ukuran_sepatu,
      agama = EXCLUDED.agama, media_sosial = EXCLUDED.media_sosial,
      no_bpjs_kesehatan = EXCLUDED.no_bpjs_kesehatan,
      no_bpjs_ketenagakerjaan = EXCLUDED.no_bpjs_ketenagakerjaan,
      riwayat_penyakit = EXCLUDED.riwayat_penyakit,
      komorbid = EXCLUDED.komorbid, alergi = EXCLUDED.alergi,
      nama_bank = EXCLUDED.nama_bank, no_rekening = EXCLUDED.no_rekening,
      nama_rekening = EXCLUDED.nama_rekening;
  END IF;

  RETURN NEW;
END;
$function$;
-- employees_master_update_trigger()
CREATE OR REPLACE FUNCTION public.employees_master_update_trigger()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  UPDATE employees_core SET
    employee_id = NEW.employee_id, nik = NEW.nik, nama = NEW.nama,
    email = NEW.email, divisi = NEW.divisi, posisi = NEW.posisi,
    status_kerja = NEW.status_kerja,
    status_kerja_internal = NEW.status_kerja_internal,
    business_unit = NEW.business_unit, business_unit_id = NEW.business_unit_id,
    site_id = NEW.site_id, role_level = NEW.role_level, auth_id = NEW.auth_id,
    is_active = NEW.is_active, jabatan = NEW.jabatan,
    divisi_code = NEW.divisi_code, position_code = NEW.position_code,
    level_jabatan = NEW.level_jabatan, tanggal_masuk = NEW.tanggal_masuk,
    contract_end_date = NEW.contract_end_date, resign_date = NEW.resign_date,
    lokasi_penempatan = NEW.lokasi_penempatan, updated_by = NEW.updated_by,
    updated_at = NOW()
  WHERE nrp = NEW.nrp;

  UPDATE employees_extended SET
    tanggal_lahir = NEW.tanggal_lahir, jenis_kelamin = NEW.jenis_kelamin,
    alamat = NEW.alamat, no_hp = NEW.no_hp, kk = NEW.kk, npwp = NEW.npwp,
    tempat_lahir = NEW.tempat_lahir, golongan_darah = NEW.golongan_darah,
    alamat_domisili = NEW.alamat_domisili,
    darurat_nama = NEW.darurat_nama, darurat_hubungan = NEW.darurat_hubungan,
    darurat_no_hp = NEW.darurat_no_hp,
    status_pernikahan = NEW.status_pernikahan,
    jumlah_tanggungan = NEW.jumlah_tanggungan, status_ptkp = NEW.status_ptkp,
    nama_pasangan = NEW.nama_pasangan, nik_pasangan = NEW.nik_pasangan,
    jurusan = NEW.jurusan, institusi = NEW.institusi,
    tahun_lulus = NEW.tahun_lulus, jenjang_pendidikan = NEW.jenjang_pendidikan,
    sertifikasi_pekerja = NEW.sertifikasi_pekerja,
    masa_berlaku_sertifikasi = NEW.masa_berlaku_sertifikasi,
    ukuran_baju = NEW.ukuran_baju, ukuran_celana = NEW.ukuran_celana,
    ukuran_sepatu = NEW.ukuran_sepatu, agama = NEW.agama,
    media_sosial = NEW.media_sosial,
    no_bpjs_kesehatan = NEW.no_bpjs_kesehatan,
    no_bpjs_ketenagakerjaan = NEW.no_bpjs_ketenagakerjaan,
    riwayat_penyakit = NEW.riwayat_penyakit, komorbid = NEW.komorbid,
    alergi = NEW.alergi, nama_bank = NEW.nama_bank,
    no_rekening = NEW.no_rekening, nama_rekening = NEW.nama_rekening
  WHERE nrp = NEW.nrp;

  RETURN NEW;
END;
$function$;
-- encrypt_existing_pii()
CREATE OR REPLACE FUNCTION public.encrypt_existing_pii()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_count INT := 0;
BEGIN
  UPDATE employees_master SET
    nik_encrypted = encrypt_pii(nik),
    alamat_encrypted = encrypt_pii(alamat),
    no_hp_encrypted = encrypt_pii(no_hp)
  WHERE nik_encrypted IS NULL
    AND (nik IS NOT NULL OR alamat IS NOT NULL OR no_hp IS NOT NULL);
  GET DIAGNOSTICS v_count = ROW_COUNT;
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ENCRYPT_PII', 'Encrypted ' || v_count || ' employee records', NOW());
  RETURN jsonb_build_object('ok', true, 'encrypted', v_count);
END;
$function$;
-- encrypt_pii(p_text text)
CREATE OR REPLACE FUNCTION public.encrypt_pii(p_text text)
 RETURNS bytea
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_key TEXT;
BEGIN
  IF p_text IS NULL OR p_text = '' THEN RETURN NULL; END IF;
  SELECT config_value->>'value' INTO v_key FROM company_config WHERE config_key = 'encryption_key';
  IF v_key IS NULL THEN RAISE EXCEPTION 'Encryption key not set in company_config'; END IF;
  RETURN pgp_sym_encrypt(p_text, v_key);
END;
$function$;
-- export_attendance(p_periode text)
CREATE OR REPLACE FUNCTION public.export_attendance(p_periode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,
  'headers','NRP;Nama;Tanggal;Status;Shift;Telat(mnt)',
  'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',a.nrp,'nama',a.nama,'date',a.date,
      'status_hadir',a.status_hadir,'shift',a.shift,'menit_terlambat',a.menit_terlambat) 
    ORDER BY a.nrp,a.date),'[]'::jsonb))
FROM (SELECT a.nrp, a.date, a.status_hadir, a.shift, a.menit_terlambat, e.nama
      FROM hr_attendance a LEFT JOIN employees_master e ON e.nrp=a.nrp
      WHERE (p_periode IS NULL OR TO_CHAR(a.date,'YYYY-MM')=p_periode)
      ORDER BY a.nrp, a.date LIMIT 1000) a); END;
$function$;
-- export_employees()
CREATE OR REPLACE FUNCTION public.export_employees()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,
  'headers','NRP;Nama;NIK;Email;Divisi;Posisi;Status Kerja;No HP;Status Aktif',
  'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',nrp,'nama',nama,'nik',nik,'email',email,'divisi',divisi,
      'posisi',posisi,'status_kerja',status_kerja,'no_hp',no_hp,'status_kerja',status_kerja) 
    ORDER BY nama),'[]'::jsonb))
FROM employees_master); END;
$function$;
-- export_leave()
CREATE OR REPLACE FUNCTION public.export_leave()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,
  'headers','NRP;Nama;Tahun;Kuota;Terpakai;Sisa',
  'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',l.nrp,'nama',e.nama,'tahun',l.tahun,
      'kuota',l.kuota_cuti,'terpakai',l.cuti_terpakai,'sisa',l.kuota_cuti-l.cuti_terpakai) 
    ORDER BY l.nrp),'[]'::jsonb))
FROM hr_leave l LEFT JOIN employees_master e ON e.nrp=l.nrp); END;
$function$;
-- export_org()
CREATE OR REPLACE FUNCTION public.export_org()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,
  'headers','NRP;Nama;Divisi;Posisi;Atasan;Level',
  'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,
      'posisi',e.posisi,'atasan',o.atasan_nrp,'level',COALESCE(ur.role_level,1)) 
    ORDER BY e.nama),'[]'::jsonb))
FROM employees_master e 
LEFT JOIN hr_org o ON o.nrp=e.nrp 
LEFT JOIN user_roles ur ON ur.nrp=e.nrp); END;
$function$;
-- export_payroll(p_periode text)
CREATE OR REPLACE FUNCTION public.export_payroll(p_periode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,
  'headers','NRP;Nama;Periode;Gaji Pokok;Tunjangan;Potongan;Lembur;Bersih',
  'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',e.nrp,'nama',e.nama,'periode',p.periode,
      'base_salary',p.base_salary,'allowance',p.allowance,'deduction',p.deduction,
      'overtime_pay',p.overtime_pay,'net_salary',p.net_salary) 
    ORDER BY e.nrp),'[]'::jsonb))
FROM hr_payroll p LEFT JOIN employees_master e ON e.nrp=p.nrp 
WHERE p.periode=COALESCE(p_periode,(SELECT MAX(periode) FROM hr_payroll))); END;
$function$;
-- fn_prevent_duplicate_owner()
CREATE OR REPLACE FUNCTION public.fn_prevent_duplicate_owner()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  IF NEW.role = 'owner' THEN
    IF EXISTS (SELECT 1 FROM user_roles WHERE role = 'owner' AND nrp != NEW.nrp) THEN
      RAISE EXCEPTION 'Hanya boleh ada 1 Owner.';
    END IF;
  END IF;
  RETURN NEW;
END; $function$;
-- generate_admin_otp()
CREATE OR REPLACE FUNCTION public.generate_admin_otp()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_uid UUID := auth.uid();
  v_nrp TEXT;
  v_code TEXT;
  v_is_admin BOOLEAN := FALSE;
  v_att RECORD;
BEGIN
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Autentikasi diperlukan.');
  END IF;

  -- Identitas: owner (system_owner_identity) atau employee dengan role admin
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = v_uid AND is_active = TRUE) THEN
    v_nrp := 'OWNER001';
    v_is_admin := TRUE;
  ELSE
    SELECT nrp INTO v_nrp FROM employees_master WHERE auth_id = v_uid LIMIT 1;
    IF v_nrp IS NOT NULL THEN
      SELECT CASE
               WHEN EXISTS (SELECT 1 FROM user_role_assignments a WHERE a.nrp = v_nrp) THEN
                 EXISTS (SELECT 1 FROM user_role_assignments a
                          WHERE a.nrp = v_nrp AND a.role_code LIKE 'admin\_%')
               ELSE
                 EXISTS (SELECT 1 FROM user_roles ur
                          WHERE ur.nrp = v_nrp AND (ur.role = 'owner' OR ur.role LIKE 'admin\_%'))
             END
        INTO v_is_admin;
    END IF;
  END IF;

  IF NOT v_is_admin THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Rate limit: maks 3 request / 10 menit per identitas
  SELECT * INTO v_att FROM otp_attempts WHERE nrp = v_nrp;
  IF v_att.request_count IS NOT NULL AND v_att.request_window_start > NOW() - INTERVAL '10 minutes'
     AND v_att.request_count >= 3 THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Terlalu banyak request OTP. Coba lagi nanti.');
  END IF;
  IF v_att.request_window_start IS NULL OR v_att.request_window_start <= NOW() - INTERVAL '10 minutes' THEN
    INSERT INTO otp_attempts (nrp, request_count, request_window_start)
    VALUES (v_nrp, 1, NOW())
    ON CONFLICT (nrp) DO UPDATE SET request_count = 1, request_window_start = NOW();
  ELSE
    UPDATE otp_attempts SET request_count = request_count + 1 WHERE nrp = v_nrp;
  END IF;

  v_code := LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');
  INSERT INTO otp_store (nrp, code_hash, expiry, used)
  VALUES (v_nrp, encode(digest(v_code, 'sha256'), 'hex'), NOW() + INTERVAL '5 minutes', FALSE)
  ON CONFLICT (nrp) DO UPDATE SET
    code_hash = EXCLUDED.code_hash, expiry = EXCLUDED.expiry, used = FALSE;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ADMIN_OTP_GEN', 'Admin OTP generated for ' || v_nrp, NOW());
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'OTP dibuat dan dikirim ke email admin. Berlaku 5 menit.');
END;
$function$;
-- generate_attendance_summary(p_date text)
CREATE OR REPLACE FUNCTION public.generate_attendance_summary(p_date text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_total INT := 0; v_hadir INT := 0;
BEGIN
  SELECT COUNT(*) INTO v_total FROM hr_attendance WHERE date = p_date::date;
  SELECT COUNT(*) INTO v_hadir FROM hr_attendance WHERE date = p_date::date AND status_hadir = 'Hadir';
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('ATT_SUMMARY',p_date||': '||v_hadir||'/'||v_total,NOW());
  RETURN jsonb_build_object('ok',true,'date',p_date,'hadir',v_hadir,'total',v_total);
END;
$function$;
-- generate_license(p_business_unit_id text, p_tier integer, p_licensee_name text)
CREATE OR REPLACE FUNCTION public.generate_license(p_business_unit_id text, p_tier integer, p_licensee_name text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB;
  v_bu RECORD;
  v_hex TEXT;
  v_key TEXT;
  v_tail TEXT;
BEGIN
  v_ctx := get_current_user_context();
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Owner access required');
  END IF;
  IF p_business_unit_id IS NULL OR p_tier IS NULL OR p_tier < 0 OR p_tier > 4 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  SELECT * INTO v_bu FROM business_units WHERE id = p_business_unit_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Business unit tidak ditemukan');
  END IF;

  -- Format: IWOS-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX (32 hex)
  v_hex := UPPER(encode(gen_random_bytes(16), 'hex'));
  v_key := 'IWOS-'
    || SUBSTR(v_hex, 1, 4) || '-' || SUBSTR(v_hex, 5, 4) || '-' || SUBSTR(v_hex, 9, 4) || '-' || SUBSTR(v_hex, 13, 4) || '-'
    || SUBSTR(v_hex, 17, 4) || '-' || SUBSTR(v_hex, 21, 4) || '-' || SUBSTR(v_hex, 25, 4) || '-' || SUBSTR(v_hex, 29, 4);
  v_tail := RIGHT(v_key, 4);

  INSERT INTO company_licenses (business_unit_id, tier, licensee_name, license_key_hash, license_key_tail, meta, created_by)
  VALUES (p_business_unit_id, p_tier, p_licensee_name,
          encode(digest(v_key, 'sha256'), 'hex'),
          v_tail,
          jsonb_build_object('unit_code', v_bu.unit_code, 'unit_name', v_bu.unit_name),
          v_ctx->>'nrp');

  -- Lisensi baru = tier subscription business unit
  UPDATE business_units SET tier = p_tier WHERE id = p_business_unit_id;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('LICENSE_GENERATED',
          jsonb_build_object('business_unit_id', p_business_unit_id, 'tier', p_tier, 'tail', v_tail)::text,
          NOW());

  RETURN jsonb_build_object('ok', true, 'business_unit_id', p_business_unit_id, 'tier', p_tier,
                            'license_key', v_key);
END;
$function$;
-- generate_narrative(p_tab text, p_nrp text)
CREATE OR REPLACE FUNCTION public.generate_narrative(p_tab text, p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp TEXT; v_nama TEXT; v_kpi NUMERIC; v_absence NUMERIC; v_result JSONB;
BEGIN
  IF p_nrp IS NULL THEN
    SELECT nrp INTO v_nrp FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;
  ELSE v_nrp := p_nrp; END IF;
  SELECT nama INTO v_nama FROM employees_master WHERE nrp = v_nrp;
  SELECT kpi_score INTO v_kpi FROM hr_performance WHERE nrp = v_nrp ORDER BY period DESC LIMIT 1;
  SELECT COALESCE(ROUND(SUM(CASE WHEN status != 'Hadir' THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0)*100,1),0)
  INTO v_absence FROM hr_attendance WHERE nrp = v_nrp AND date >= (NOW()-INTERVAL '30 days')::date;
  v_result := jsonb_build_object(
    'nrp', v_nrp,
    'nama', COALESCE(v_nama, 'Unknown'),
    'tab', p_tab,
    'sapaan', 'Halo ' || COALESCE(v_nama, 'Karyawan') || ',',
    'analisis', CASE
      WHEN p_tab = 'kpi' THEN 'Skor KPI Anda ' || COALESCE(v_kpi::TEXT, '-')
      WHEN p_tab = 'attendance' THEN 'Ketidakhadiran 30 hari: ' || v_absence || '%'
      ELSE 'Data sedang dianalisis.' END,
    'action_plan', CASE
      WHEN p_tab = 'kpi' AND v_kpi < 60 THEN ('["Fokus kehadiran","Selesaikan training"]')::jsonb
      ELSE '[]'::jsonb END,
    'outcome', 'Perbaikan bertahap meningkatkan skor 5-10 poin dalam 1 bulan.'
  );
  RETURN v_result;
END;
$function$;
-- generate_worker_otp(p_nrp text, p_nik text, p_password text)
CREATE OR REPLACE FUNCTION public.generate_worker_otp(p_nrp text, p_nik text, p_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_code TEXT; v_hash TEXT; v_expiry TIMESTAMPTZ;
  v_attempts INTEGER; v_emp RECORD; v_wp RECORD;
BEGIN
  IF p_nrp IS NULL OR btrim(p_nrp) = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP wajib diisi.');
  END IF;
  IF p_nik IS NULL OR LENGTH(btrim(p_nik)) < 5 OR LENGTH(btrim(p_nik)) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NIK tidak valid.');
  END IF;
  IF p_nik !~ '^[A-Za-z0-9 .\-]+$' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NIK tidak valid.');
  END IF;

  SELECT * INTO v_emp FROM employees_master WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP tidak terdaftar.');
  END IF;

  IF REPLACE(REPLACE(REPLACE(v_emp.nik,'.',''),'-',''),' ','') !=
     REPLACE(REPLACE(REPLACE(p_nik,'.',''),'-',''),' ','') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP dan NIK tidak cocok.');
  END IF;

  SELECT attempts INTO v_attempts FROM otp_attempts WHERE nrp = p_nrp;
  IF v_attempts IS NOT NULL AND v_attempts >= 5 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Terlalu banyak percobaan. Tunggu 15 menit.');
  END IF;

  SELECT * INTO v_wp FROM worker_passwords WHERE nrp = p_nrp AND is_active = true;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun belum aktif.');
  END IF;

  IF v_wp.password_hash LIKE '$2%' THEN
    IF crypt(p_password, v_wp.password_hash) <> v_wp.password_hash THEN
      UPDATE otp_attempts SET attempts = COALESCE(attempts,0) + 1 WHERE nrp = p_nrp;
      RETURN jsonb_build_object('ok', false, 'msg', 'Password salah.');
    END IF;
  ELSIF v_wp.salt IS NOT NULL AND v_wp.salt <> '' THEN
    IF encode(digest(p_password || v_wp.salt, 'sha256'), 'hex') <> v_wp.password_hash THEN
      UPDATE otp_attempts SET attempts = COALESCE(attempts,0) + 1 WHERE nrp = p_nrp;
      RETURN jsonb_build_object('ok', false, 'msg', 'Password salah.');
    END IF;
  ELSE
    IF v_wp.password_hash <> p_password THEN
      UPDATE otp_attempts SET attempts = COALESCE(attempts,0) + 1 WHERE nrp = p_nrp;
      RETURN jsonb_build_object('ok', false, 'msg', 'Password salah.');
    END IF;
  END IF;

  UPDATE otp_attempts SET attempts = 0 WHERE nrp = p_nrp;

  v_code := LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');
  v_hash := encode(digest(v_code, 'sha256'), 'hex');
  v_expiry := NOW() + INTERVAL '5 minutes';

  DELETE FROM otp_store WHERE nrp = p_nrp;
  INSERT INTO otp_store (nrp, code_hash, expiry, used)
    VALUES (p_nrp, v_hash, v_expiry, false);

  RETURN jsonb_build_object('ok', true, 'msg', 'Masukkan kode OTP di bawah.', 'otp', v_code);
END;
$function$;
-- get_active_sessions()
CREATE OR REPLACE FUNCTION public.get_active_sessions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT
        st.nrp,
        st.type,
        st.created_at,
        st.expires_at,
        em.nama,
        em.divisi,
        em.posisi,
        COALESCE(em.business_unit_id, 'HQ') as business_unit_id
      FROM session_tokens st
      LEFT JOIN employees_master em ON em.nrp = st.nrp
      WHERE st.expires_at > NOW()
      ORDER BY st.created_at DESC
    ) t
  );
END;
$function$;
-- get_active_surveys()
CREATE OR REPLACE FUNCTION public.get_active_surveys()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN jsonb_build_object('ok',true,'data',COALESCE((SELECT jsonb_agg(jsonb_build_object('id',id,'title',title,'questions',questions)) FROM hr_surveys WHERE status='active'),'[]'::jsonb)); END;
$function$;
-- get_active_system_announcements()
CREATE OR REPLACE FUNCTION public.get_active_system_announcements()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT id, title, message, type, dismissible, created_at
      FROM system_announcements
      WHERE start_at <= NOW() AND (end_at IS NULL OR end_at >= NOW())
      ORDER BY
        CASE type WHEN 'critical' THEN 1 WHEN 'warning' THEN 2 ELSE 3 END,
        created_at DESC
    ) t
  );
END;
$function$;
-- get_ai_tasks()
CREATE OR REPLACE FUNCTION public.get_ai_tasks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'agent',agent_name,'type',task_type,'title',title,'status',status,'priority',priority)),'[]'::jsonb))
FROM (SELECT * FROM hr_ai_tasks ORDER BY created_at DESC LIMIT 20) hr_ai_tasks); END; $function$;
-- get_announcements()
CREATE OR REPLACE FUNCTION public.get_announcements()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'title',title,'message',message,'priority',priority,'target_audience',target_audience) ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM announcements ORDER BY created_at DESC LIMIT 10) announcements); END; $function$;
-- get_anomaly_details()
CREATE OR REPLACE FUNCTION public.get_anomaly_details()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'type',task_type,'title',title,'priority',priority,'status',status,'details',details_json,'created_at',created_at)
  ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM hr_ai_tasks ORDER BY created_at DESC LIMIT 20) hr_ai_tasks); END;
$function$;
-- get_anomaly_sentinel()
CREATE OR REPLACE FUNCTION public.get_anomaly_sentinel()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_build_object('ok', true, 'data', jsonb_agg(sub.*)), jsonb_build_object('ok', true, 'data', '[]'::jsonb))
    FROM (
      SELECT
        a.id,
        COALESCE(a.agent_name, 'System') AS agent_name,
        a.task_type AS type,
        COALESCE(a.title, a.details_json, 'No detail') AS detail,
        a.priority AS severity,
        a.status,
        a.created_at
      FROM hr_ai_tasks a
      WHERE a.status = 'PENDING'
      ORDER BY a.created_at DESC
      LIMIT 10
    ) sub
  );
END;
$function$;
-- get_assets(p_category text)
CREATE OR REPLACE FUNCTION public.get_assets(p_category text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'name',asset_name,'category',category,'status',status,'location',location,'assigned_to',assigned_to)),'[]'::jsonb))
FROM assets WHERE p_category IS NULL OR category=p_category ORDER BY asset_name); END; $function$;
-- get_audit_chain()
CREATE OR REPLACE FUNCTION public.get_audit_chain()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'actor',actor,'action',action,'log_hash',log_hash,'created_at',created_at) ORDER BY id DESC),'[]'::jsonb))
FROM (SELECT * FROM audit_chain ORDER BY id DESC LIMIT 50) audit_chain); END; $function$;
-- get_audit_log_actions()
CREATE OR REPLACE FUNCTION public.get_audit_log_actions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT action, COUNT(*) as count
      FROM audit_log_owner
      GROUP BY action
      ORDER BY count DESC
    ) t
  );
END;
$function$;
-- get_audit_log_owner(p_limit integer)
CREATE OR REPLACE FUNCTION public.get_audit_log_owner(p_limit integer DEFAULT 50)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT id, owner_nrp, action, target_type, target_id, old_value, new_value, created_at
      FROM audit_log_owner
      ORDER BY created_at DESC
      LIMIT p_limit
    ) t
  );
END;
$function$;
-- get_audit_log_v2(p_action_type text, p_from timestamp with time zone, p_to timestamp with time zone, p_limit integer, p_offset integer)
CREATE OR REPLACE FUNCTION public.get_audit_log_v2(p_action_type text DEFAULT NULL::text, p_from timestamp with time zone DEFAULT NULL::timestamp with time zone, p_to timestamp with time zone DEFAULT NULL::timestamp with time zone, p_limit integer DEFAULT 50, p_offset integer DEFAULT 0)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_total INT;
  v_data JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('data', '[]'::JSONB, 'total', 0);
  END IF;
  SELECT COUNT(*) INTO v_total
  FROM audit_log_owner
  WHERE (p_action_type IS NULL OR action = p_action_type)
    AND (p_from IS NULL OR created_at >= p_from)
    AND (p_to IS NULL OR created_at <= p_to);
  SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) INTO v_data
  FROM (
    SELECT id, owner_nrp, action, target_type, target_id, old_value, new_value, created_at
    FROM audit_log_owner
    WHERE (p_action_type IS NULL OR action = p_action_type)
      AND (p_from IS NULL OR created_at >= p_from)
      AND (p_to IS NULL OR created_at <= p_to)
    ORDER BY created_at DESC
    LIMIT p_limit OFFSET p_offset
  ) t;
  RETURN jsonb_build_object('data', v_data, 'total', v_total);
END;
$function$;
-- get_auto_healing_actions()
CREATE OR REPLACE FUNCTION public.get_auto_healing_actions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',id,'agent',agent_name,'type',task_type,'title',title,'status',status,'details',details_json)
      ORDER BY created_at DESC),'[]'::jsonb))
    FROM (SELECT * FROM hr_ai_tasks WHERE task_type IN ('AUTO_COACHING','AUTO_ENROLL','AUTO_REJECT') ORDER BY created_at DESC LIMIT 20) hr_ai_tasks);
END;
$function$;
-- get_boiler_status(p_site_code text)
CREATE OR REPLACE FUNCTION public.get_boiler_status(p_site_code text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', b.id, 'boiler_code', b.boiler_code, 'boiler_name', b.boiler_name,
      'capacity_kg_hr', b.capacity_kg_hr, 'status', b.status,
      'temperature_c', b.temperature_c, 'pressure_bar', b.pressure_bar,
      'steam_flow_kg_hr', b.steam_flow_kg_hr, 'fuel_type', b.fuel_type,
      'fuel_consumption_kg_hr', b.fuel_consumption_kg_hr, 'efficiency_pct', b.efficiency_pct,
      'last_maintenance', b.last_maintenance, 'next_maintenance', b.next_maintenance,
      'site_code', b.site_code
    ) AS sub
    FROM mill_boiler b
    WHERE p_site_code IS NULL OR b.site_code = p_site_code
    ORDER BY b.id
  ) sub);
END;
$function$;
-- get_branding()
CREATE OR REPLACE FUNCTION public.get_branding()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_result JSONB;
BEGIN
  SELECT row_to_json(b)::jsonb INTO v_result FROM branding b WHERE b.id = 'main';
  RETURN COALESCE(v_result, jsonb_build_object('company_name', 'insightWOS', 'tagline', 'Workforce Intelligence Platform'));
END;
$function$;
-- get_branding_public()
CREATE OR REPLACE FUNCTION public.get_branding_public()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_branding RECORD;
BEGIN
  SELECT * INTO v_branding FROM branding WHERE id = 'main';
  IF NOT FOUND THEN
    RETURN jsonb_build_object(
      'company_name', 'insightWOS',
      'tagline', 'Workforce Intelligence Platform',
      'logo_url', NULL,
      'favicon_url', NULL,
      'primary_color', '#3b82f6'
    );
  END IF;
  RETURN jsonb_build_object(
    'company_name', v_branding.company_name,
    'tagline', v_branding.tagline,
    'logo_url', v_branding.logo_url,
    'favicon_url', v_branding.favicon_url,
    'primary_color', v_branding.primary_color
  );
END;
$function$;
-- get_breakdown_log(p_limit integer)
CREATE OR REPLACE FUNCTION public.get_breakdown_log(p_limit integer DEFAULT 50)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object(
        'id', bd.id, 'equipment', bd.equipment_code, 'equipment_name', bd.equipment_name,
        'time', bd.breakdown_time, 'resolved', bd.resolved_time,
        'severity', bd.severity, 'category', bd.category,
        'description', bd.description, 'root_cause', bd.root_cause,
        'action', bd.action_taken, 'status', bd.status,
        'downtime', bd.downtime_hours, 'cost', bd.cost,
        'reported_by', bd.reported_by, 'assigned_to', bd.assigned_to
      ) AS sub
      FROM mill_breakdowns bd
      ORDER BY bd.breakdown_time DESC
      LIMIT p_limit
    ) x
  );
END;
$function$;
-- get_bu_tier(p_business_unit_id text)
CREATE OR REPLACE FUNCTION public.get_bu_tier(p_business_unit_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_bu TEXT;
  v_tier INT;
BEGIN
  v_bu := COALESCE(p_business_unit_id, authz_get_bu());
  IF v_bu IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'business_unit_id', NULL, 'tier', NULL);
  END IF;
  SELECT tier INTO v_tier FROM business_units WHERE id = v_bu;
  RETURN jsonb_build_object('ok', true, 'business_unit_id', v_bu, 'tier', v_tier);
END;
$function$;
-- get_business_units_for_owner()
CREATE OR REPLACE FUNCTION public.get_business_units_for_owner()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT id, unit_code, unit_name, description, tier
      FROM business_units
      ORDER BY id
    ) t
  );
END;
$function$;
-- get_cached(p_key text, p_ttl integer)
CREATE OR REPLACE FUNCTION public.get_cached(p_key text, p_ttl integer DEFAULT 300)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_cached JSONB;
BEGIN
  SELECT cache_data INTO v_cached FROM dashboard_cache
  WHERE cache_key = p_key AND cached_at > NOW() - (p_ttl || ' seconds')::INTERVAL;
  IF v_cached IS NOT NULL THEN
    UPDATE dashboard_cache SET hit_count = hit_count + 1 WHERE cache_key = p_key;
    RETURN v_cached;
  END IF;
  RETURN NULL;
END; $function$;
-- get_calendar_holidays(p_year integer)
CREATE OR REPLACE FUNCTION public.get_calendar_holidays(p_year integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('date',date,'is_holiday',is_holiday,'description',description)),'[]'::jsonb))
  FROM hr_calendar WHERE EXTRACT(YEAR FROM date)=COALESCE(p_year,EXTRACT(YEAR FROM NOW())::INT)); END;
$function$;
-- get_candidate_pipeline(p_vacancy_id text)
CREATE OR REPLACE FUNCTION public.get_candidate_pipeline(p_vacancy_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(jsonb_agg(t.* ORDER BY t.created_at DESC), '[]'::jsonb)
  FROM candidate_pipeline t
  WHERE (p_vacancy_id IS NULL OR t.vacancy_id = p_vacancy_id);
$function$;
-- get_career_path(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_career_path(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_emp RECORD;
  v_skills JSONB;
  v_next_level INT;
  v_recommendations TEXT[];
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN v_is_admin THEN p_nrp ELSE v_nrp END;
BEGIN
  -- Get employee data (scoped: non-admin hanya boleh baca dirinya sendiri)
  SELECT e.nrp, e.nama, e.posisi, e.divisi, e.business_unit,
         COALESCE(ur.role_level, 1) AS current_level
  INTO v_emp
  FROM employees_master e
  LEFT JOIN user_roles ur ON ur.nrp = e.nrp
  WHERE e.nrp = v_eff;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Employee not found');
  END IF;

  -- Get current skills
  SELECT COALESCE(jsonb_agg(
    jsonb_build_object('skill', skill_name, 'level', level, 'target_level', target_level)
  ), '[]'::jsonb)
  INTO v_skills
  FROM hr_skills
  WHERE nrp = v_eff;

  -- Determine next level (max 5)
  v_next_level := LEAST(v_emp.current_level + 1, 5);

  -- Generate recommendations based on skill gaps (LIMIT dipindah ke subquery)
  SELECT ARRAY_AGG('Pelatihan ' || skill_name || ' (level ' || target_level || ')')
  INTO v_recommendations
  FROM (
    SELECT skill_name, target_level
    FROM hr_skills
    WHERE nrp = v_eff AND level < target_level
    LIMIT 3
  ) sub;

  RETURN jsonb_build_object(
    'ok', true,
    'current_position', v_emp.posisi,
    'current_level', v_emp.current_level,
    'next_level', v_next_level,
    'division', v_emp.divisi,
    'business_unit', v_emp.business_unit,
    'skills', v_skills,
    'recommendations', COALESCE(v_recommendations, ARRAY[]::TEXT[]),
    'career_path', jsonb_build_array(
      jsonb_build_object('level', 1, 'title', 'Staff'),
      jsonb_build_object('level', 2, 'title', 'Senior Staff'),
      jsonb_build_object('level', 3, 'title', 'Supervisor'),
      jsonb_build_object('level', 4, 'title', 'Manager'),
      jsonb_build_object('level', 5, 'title', 'Director')
    )
  );
END;
$function$;
-- get_company_config()
CREATE OR REPLACE FUNCTION public.get_company_config()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT
        cc.id,
        cc.category_id,
        cc.config_key,
        cc.config_value,
        cc.data_type,
        cc.label,
        cc.description,
        cc.min_value,
        cc.max_value,
        cc.options,
        cc.is_system,
        cc.updated_at,
        cat.name as category_name,
        cat.icon as category_icon
      FROM company_config cc
      JOIN config_categories cat ON cat.id = cc.category_id
      ORDER BY cat.sort_order, cc.config_key
    ) t
  );
END;
$function$;
-- get_compensation_intelligence(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_compensation_intelligence(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v RECORD; v_avg NUMERIC;
BEGIN
  SELECT net_salary INTO v FROM hr_payroll WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 1;
  SELECT AVG(net_salary) INTO v_avg FROM hr_payroll WHERE periode=(SELECT MAX(periode) FROM hr_payroll);
  RETURN jsonb_build_object('ok',true,'my_salary',COALESCE(v,0),'avg_salary',COALESCE(v_avg,0),
    'percentile',CASE WHEN v_avg>0 THEN ROUND(v/v_avg*100,1) ELSE 0 END);
END; $function$;
-- get_config_value(p_category text, p_key text)
CREATE OR REPLACE FUNCTION public.get_config_value(p_category text, p_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_result JSONB;
BEGIN
  SELECT config_value INTO v_result FROM company_config
  WHERE category_id = p_category AND config_key = p_key;
  RETURN COALESCE(v_result, 'null'::JSONB);
END;
$function$;
-- get_continuous_perf_team(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_continuous_perf_team(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN p_nrp ELSE authz_current_nrp() END;
BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',p.nrp,'nama',p.nama,'periode',p.periode,'kpi_score',p.kpi_score)
    ORDER BY p.periode DESC),'[]'::jsonb))
  FROM (SELECT p.nrp, p.periode, p.kpi_score, e.nama
      FROM hr_performance p JOIN hr_org o ON o.nrp=p.nrp AND o.atasan_nrp=v_eff
      LEFT JOIN employees_master e ON e.nrp=p.nrp
      WHERE p.periode IS NOT NULL
      ORDER BY p.periode DESC LIMIT 20) p); END;
$function$;
-- get_conversation_stats()
CREATE OR REPLACE FUNCTION public.get_conversation_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
  result JSONB;
BEGIN
  SELECT jsonb_build_object(
    'total_conversations', COUNT(*),
    'total_tokens', COALESCE(SUM(tokens_used), 0),
    'avg_tokens_per_query', COALESCE(ROUND(AVG(tokens_used)), 0),
    'context_breakdown', (
      SELECT jsonb_object_agg(context, cnt)
      FROM (
        SELECT context, COUNT(*) as cnt
        FROM ai_conversations
        GROUP BY context
      ) sub
    ),
    'feedback_summary', jsonb_build_object(
      'good', COUNT(*) FILTER (WHERE feedback = 1),
      'neutral', COUNT(*) FILTER (WHERE feedback = 0),
      'bad', COUNT(*) FILTER (WHERE feedback = -1)
    )
  ) INTO result
  FROM ai_conversations;
  
  RETURN result;
END;
$function$;
-- get_corporate_licenses()
CREATE OR REPLACE FUNCTION public.get_corporate_licenses()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('name',license_name,'number',license_number,'issuer',issuer,'expiry',expiry_date,'status',status)),'[]'::jsonb))
FROM corporate_licenses ORDER BY expiry_date ASC); END; $function$;
-- get_current_user_context()
CREATE OR REPLACE FUNCTION public.get_current_user_context()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_uid UUID := auth.uid();
  v_emp RECORD;
  v_role RECORD;
  v_is_owner BOOLEAN;
  v_assign_role TEXT;
BEGIN
  IF v_uid IS NULL THEN RETURN NULL; END IF;

  -- Check Owner identity (NOT role-based)
  SELECT check_owner_identity() INTO v_is_owner;

  IF v_is_owner THEN
    RETURN jsonb_build_object(
      'nrp', 'OWNER001',
      'nama', 'System Owner',
      'role', 'owner',
      'role_level', 5,
      'is_owner', TRUE,
      'business_unit_id', NULL,
      'email', (SELECT email FROM auth.users WHERE id = v_uid LIMIT 1)
    );
  END IF;

  -- Regular employee lookup
  SELECT * INTO v_emp FROM employees_master WHERE auth_id = v_uid LIMIT 1;
  IF v_emp IS NULL THEN RETURN NULL; END IF;

  SELECT * INTO v_role FROM user_roles WHERE nrp = v_emp.nrp LIMIT 1;

  -- Fix #14 §9 batch 265: role diambil dari user_role_assignments
  -- (sumber kebenaran baru), fallback ke user_roles.role.
  -- role_level TETAP dari user_roles — assignment tidak punya kolom level.
  SELECT a.role_code INTO v_assign_role
    FROM user_role_assignments a
   WHERE a.nrp = v_emp.nrp
   ORDER BY a.is_primary DESC NULLS LAST, a.role_code ASC
   LIMIT 1;

  RETURN jsonb_build_object(
    'nrp', v_emp.nrp,
    'nama', v_emp.nama,
    'role', COALESCE(v_assign_role, v_role.role, 'worker'),
    'role_level', COALESCE(v_role.role_level, 1),
    'is_owner', FALSE,
    'business_unit_id', v_emp.business_unit_id,
    'email', v_emp.email
  );
END;
$function$;
-- get_dashboard_stats()
CREATE OR REPLACE FUNCTION public.get_dashboard_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan');
  END IF;
  RETURN jsonb_build_object('ok', true,
    'total_workers', (SELECT COUNT(*) FROM employees_master),
    'avg_kpi', (SELECT COALESCE(ROUND(AVG(kpi_score), 1), 0) FROM hr_performance WHERE periode = (SELECT MAX(periode) FROM hr_performance)),
    'attendance_rate', (SELECT COALESCE(ROUND(COUNT(*) FILTER(WHERE status_hadir = 'Hadir')::NUMERIC / NULLIF(COUNT(*), 0) * 100, 1), 0) FROM hr_attendance WHERE date >= date_trunc('month', NOW())),
    'pending_requests', (SELECT COUNT(*) FROM hr_requests WHERE status = 'Pending'),
    'high_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 80 AND periode = (SELECT MAX(periode) FROM hr_performance)),
    'low_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score < 60 AND periode = (SELECT MAX(periode) FROM hr_performance))
  );
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$;
-- get_disciplinary_records()
CREATE OR REPLACE FUNCTION public.get_disciplinary_records()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',d.nrp,'nama',e.nama,'sp_level',d.sp_level,'reason',d.reason,'issued_date',d.issued_date)),'[]'::jsonb))
FROM disciplinary_records d LEFT JOIN employees_master e ON e.nrp=d.nrp ORDER BY d.issued_date DESC); END; $function$;
-- get_early_warning()
CREATE OR REPLACE FUNCTION public.get_early_warning()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'nrp',nrp,'category',category,'title',title,'message',message,'is_read',is_read,'created_at',created_at)
  ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM hr_notifications WHERE is_read=false ORDER BY created_at DESC LIMIT 10) hr_notifications); END;
$function$;
-- get_employee_pii(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_employee_pii(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_emp RECORD;
  v_is_admin BOOLEAN;
BEGIN
  v_caller := authz_current_nrp();
  v_is_admin := authz_check_admin('employee.view_all');

  -- Workers can only see own PII (masked)
  IF p_nrp != v_caller AND NOT v_is_admin THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  SELECT * INTO v_emp FROM employees_master WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Employee tidak ditemukan');
  END IF;

  IF v_is_admin THEN
    -- Admin sees decrypted
    RETURN jsonb_build_object('ok', true,
      'nrp', v_emp.nrp,
      'nik', decrypt_pii(v_emp.nik_encrypted),
      'alamat', decrypt_pii(v_emp.alamat_encrypted),
      'no_hp', decrypt_pii(v_emp.no_hp_encrypted));
  ELSE
    -- Worker sees masked
    RETURN jsonb_build_object('ok', true,
      'nrp', v_emp.nrp,
      'nik', mask_pii(decrypt_pii(v_emp.nik_encrypted)),
      'alamat', mask_pii(decrypt_pii(v_emp.alamat_encrypted)),
      'no_hp', mask_pii(decrypt_pii(v_emp.no_hp_encrypted)));
  END IF;
END;
$function$;
-- get_employee_reset_target(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_employee_reset_target(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_data JSONB;
  v_caller text;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF NOT (
    EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = v_caller AND role_code IN ('admin_pusat','admin_hrd'))
    OR authz_is_owner()
  ) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  SELECT row_to_json(t)::jsonb INTO v_data
  FROM (
    SELECT
      em.nrp,
      em.nik,
      em.nama,
      em.email,
      em.no_hp,
      em.divisi,
      em.jabatan,
      CASE WHEN em.is_active THEN 'Aktif' ELSE 'Non-Aktif' END AS status,
      em.is_active
    FROM employees_master em
    WHERE em.nrp = p_nrp
    LIMIT 1
  ) t;

  RETURN COALESCE(v_data, 'null'::jsonb);
END;
$function$;
-- get_employee_reset_targets()
CREATE OR REPLACE FUNCTION public.get_employee_reset_targets()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_caller text;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF NOT (
    EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = v_caller AND role_code IN ('admin_pusat','admin_hrd'))
    OR authz_is_owner()
  ) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(jsonb_build_object(
      'nrp', em.nrp,
      'nama', em.nama,
      'divisi', em.divisi,
      'status', CASE WHEN em.is_active THEN 'Aktif' ELSE 'Non-Aktif' END
    ) ORDER BY em.nama), '[]'::jsonb))
    FROM employees_master em
    WHERE em.is_active = true
  );
END;
$function$;
-- get_enabled_modules(p_area text)
CREATE OR REPLACE FUNCTION public.get_enabled_modules(p_area text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_bu_tier INT := 0;
  v_result JSONB;
BEGIN
  IF v_ctx IS NULL THEN RETURN '[]'::JSONB; END IF;

  IF (v_ctx->>'is_owner')::BOOLEAN THEN
    SELECT jsonb_agg(jsonb_build_object(
      'module_code', module_code, 'module_name', module_name,
      'module_group', module_group, 'menu_icon', menu_icon,
      'menu_order', menu_order, 'is_industry_module', is_industry_module,
      'route_path', route_path, 'route_component', route_component,
      'route_group', route_group))
    INTO v_result
    FROM module_definitions
    WHERE is_active = TRUE
      AND (p_area IS NULL OR route_group = p_area);
    RETURN COALESCE(v_result, '[]'::JSONB);
  END IF;

  SELECT tier INTO v_bu_tier FROM business_units
  WHERE id = (v_ctx->>'business_unit_id')::TEXT;
  IF NOT FOUND THEN v_bu_tier := 0; END IF;

  SELECT jsonb_agg(jsonb_build_object(
    'module_code', md.module_code, 'module_name', md.module_name,
    'module_group', md.module_group, 'menu_icon', md.menu_icon,
    'menu_order', md.menu_order, 'is_industry_module', md.is_industry_module,
    'route_path', md.route_path, 'route_component', md.route_component,
    'route_group', md.route_group))
  INTO v_result
  FROM module_definitions md
  LEFT JOIN business_unit_modules bum
    ON bum.module_code = md.module_code
   AND bum.business_unit_id = (v_ctx->>'business_unit_id')::TEXT
  WHERE md.is_active = TRUE
    AND (p_area IS NULL OR md.route_group = p_area)
    AND (v_ctx->>'role_level')::INT >= 1
    AND ((md.is_industry_module = TRUE AND bum.is_enabled = TRUE)
      OR (md.is_industry_module = FALSE AND v_bu_tier >= md.minimum_tier_required));
  RETURN COALESCE(v_result, '[]'::JSONB);
END;
$function$;
-- get_enabled_modules_legacy_noarg()
CREATE OR REPLACE FUNCTION public.get_enabled_modules_legacy_noarg()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_bu_tier INT := 0;
  v_result JSONB;
BEGIN
  IF v_ctx IS NULL THEN RETURN '[]'::JSONB; END IF;
  IF (v_ctx->>'is_owner')::BOOLEAN THEN
    SELECT jsonb_agg(jsonb_build_object(
      'module_code', module_code, 'module_name', module_name,
      'module_group', module_group, 'menu_icon', menu_icon,
      'menu_order', menu_order, 'is_industry_module', is_industry_module,
      'route_path', route_path, 'route_component', route_component,
      'route_group', route_group))
    INTO v_result
    FROM module_definitions WHERE is_active = TRUE;
    RETURN COALESCE(v_result, '[]'::JSONB);
  END IF;
  SELECT tier INTO v_bu_tier FROM business_units
  WHERE id = (v_ctx->>'business_unit_id')::TEXT;
  IF NOT FOUND THEN v_bu_tier := 0; END IF;
  SELECT jsonb_agg(jsonb_build_object(
    'module_code', md.module_code, 'module_name', md.module_name,
    'module_group', md.module_group, 'menu_icon', md.menu_icon,
    'menu_order', md.menu_order, 'is_industry_module', md.is_industry_module,
    'route_path', md.route_path, 'route_component', md.route_component,
    'route_group', md.route_group))
  INTO v_result
  FROM module_definitions md
  LEFT JOIN business_unit_modules bum
    ON bum.module_code = md.module_code
   AND bum.business_unit_id = (v_ctx->>'business_unit_id')::TEXT
  WHERE md.is_active = TRUE
    AND (v_ctx->>'role_level')::INT >= 1
    AND ((md.is_industry_module = TRUE AND bum.is_enabled = TRUE)
      OR (md.is_industry_module = FALSE AND v_bu_tier >= md.minimum_tier_required));
  RETURN COALESCE(v_result, '[]'::JSONB);
END; $function$;
-- get_estate_blocks()
CREATE OR REPLACE FUNCTION public.get_estate_blocks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'name',block_name,'area',area_hectare,'terrain',terrain,'division',division,'status',status)),'[]'::jsonb))
FROM estate_blocks WHERE status='ACTIVE'); END; $function$;
-- get_executive_summary()
CREATE OR REPLACE FUNCTION public.get_executive_summary()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN jsonb_build_object('ok',true,
  'headcount',(SELECT COUNT(*) FROM employees_master),
  'avg_kpi',(SELECT COALESCE(ROUND(AVG(kpi_score),1),0) FROM hr_performance
    WHERE periode=(SELECT MAX(periode) FROM hr_performance)),
  'high_performers',(SELECT COUNT(*) FROM hr_performance WHERE kpi_score>=80
    AND periode=(SELECT MAX(periode) FROM hr_performance)),
  'low_performers',(SELECT COUNT(*) FROM hr_performance WHERE kpi_score<60
    AND periode=(SELECT MAX(periode) FROM hr_performance)),
  'turnover_rate',0,
  'total_payroll',(SELECT COALESCE(SUM(net_salary),0) FROM hr_payroll
    WHERE periode=(SELECT MAX(periode) FROM hr_payroll))); END;
$function$;
-- get_exit_clearance(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_exit_clearance(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', ec.id, 'nrp', ec.nrp,
        'resign_date', ec.resign_date, 'last_work_date', ec.last_work_date,
        'status', ec.clearance_status, 'created_at', ec.created_at
      ) ORDER BY ec.id
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_exit_clearance ec
    WHERE (v_is_admin AND v_eff IS NULL) OR ec.nrp = v_eff ORDER BY ec.id LIMIT 20) ec
  );
END;
$function$;
-- get_exit_interviews(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_exit_interviews(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',nrp,'score',satisfaction_score,'reason',reason,'feedback',feedback)),'[]'::jsonb))
FROM exit_interviews WHERE p_nrp IS NULL OR nrp=p_nrp); END; $function$;
-- get_fatigue_data(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_fatigue_data(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
BEGIN
  RETURN jsonb_build_object('ok', true, 'data', COALESCE((
    SELECT jsonb_agg(sub)
    FROM (
      SELECT jsonb_build_object(
        'nrp', fd.nrp, 'name', fd.nama, 'shift', fd.shift,
        'hours_worked', fd.hours_worked, 'hours_rest', fd.hours_rest,
        'fatigue_level', fd.fatigue_level, 'status', fd.status,
        'last_check', fd.last_check
      ) as sub
      FROM fatigue_data fd
      WHERE (CASE WHEN v_is_admin THEN (p_nrp IS NULL OR fd.nrp = p_nrp)
                  ELSE fd.nrp = v_nrp END)
      ORDER BY fd.fatigue_level DESC, fd.nama
    ) t
  ), '[]'::jsonb));
END;
$function$;
-- get_field_status(p_bu_id text)
CREATE OR REPLACE FUNCTION public.get_field_status(p_bu_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', f.id, 'date', f.date, 'block_name', f.block_name,
      'activity_type', f.activity_type, 'worker_count', f.worker_count,
      'description', f.description, 'supervisor_nama', f.supervisor_nama
    ) AS sub
    FROM estate_field f
    WHERE p_bu_id IS NULL OR f.business_unit_id = p_bu_id
    ORDER BY f.date DESC
  ) sub);
END;
$function$;
-- get_final_settlement(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_final_settlement(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_sal NUMERIC; v_leave INT; v_tenure NUMERIC;
BEGIN
  SELECT net_salary INTO v_sal FROM hr_payroll WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 1;
  SELECT kuota_cuti-cuti_terpakai INTO v_leave FROM hr_leave WHERE nrp=p_nrp ORDER BY tahun DESC LIMIT 1;
  SELECT EXTRACT(YEAR FROM AGE(CURRENT_DATE,COALESCE(tanggal_masuk,CURRENT_DATE))) INTO v_tenure FROM employees_master WHERE nrp=p_nrp;
  v_sal := COALESCE(v_sal,7000000); v_leave := COALESCE(v_leave,0);
  RETURN jsonb_build_object('ok',true,'sisa_cuti_paid',v_leave*(v_sal/30),
    'thr_prorata',v_sal/12,'pesangon',v_sal*GREATEST(v_tenure,1)*1.5,
    'total',v_leave*(v_sal/30)+v_sal/12+v_sal*GREATEST(v_tenure,1)*1.5);
END; $function$;
-- get_flight_risk_details()
CREATE OR REPLACE FUNCTION public.get_flight_risk_details()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,'posisi',e.posisi,
    'kpi_score',COALESCE(p.kpi_score,0),'telat_count',COALESCE(t.telat_count,0),
    'sp_count',COALESCE(s.sp_count,0),'risk_score',ROUND(COALESCE(p.kpi_score,100)*0.3 + COALESCE(t.telat_count,0)*10*0.4 + COALESCE(s.sp_count,0)*15*0.3,0))
    ORDER BY COALESCE(p.kpi_score,100) ASC),'[]'::jsonb))
  FROM employees_master e
  LEFT JOIN hr_performance p ON p.nrp=e.nrp AND p.period=(SELECT MAX(period) FROM hr_performance)
  LEFT JOIN (SELECT nrp,COUNT(*) as telat_count FROM hr_attendance WHERE status_hadir='Telat' AND date>=date_trunc('month',NOW()) GROUP BY nrp) t ON t.nrp=e.nrp
  LEFT JOIN (SELECT nrp,COUNT(*) as sp_count FROM hr_relations WHERE type='SP' GROUP BY nrp) s ON s.nrp=e.nrp
  WHERE COALESCE(p.kpi_score,100)<70 OR COALESCE(t.telat_count,0)>5); END;
$function$;
-- get_flight_risk_list()
CREATE OR REPLACE FUNCTION public.get_flight_risk_list()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
 BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,
      'kpi_score',e.kpi_score,'telat_count',e.telat_count)
    ORDER BY e.kpi_score ASC),'[]'::jsonb))
  FROM (SELECT em.nrp, em.nama, em.divisi,
      COALESCE(p.kpi_score,0) AS kpi_score,
      COALESCE(t.telat_count,0) AS telat_count
    FROM employees_master em
    LEFT JOIN hr_performance p ON p.nrp=em.nrp AND p.periode=(SELECT MAX(periode) FROM hr_performance)
    LEFT JOIN (SELECT nrp,COUNT(*) as telat_count FROM hr_attendance
      WHERE status_hadir='Telat' AND date>=date_trunc('month',NOW()) GROUP BY nrp) t ON t.nrp=em.nrp
    WHERE COALESCE(p.kpi_score,100)<70 OR COALESCE(t.telat_count,0)>5
    ORDER BY COALESCE(p.kpi_score,0) ASC LIMIT 10) e); END;$function$;
-- get_forum_posts()
CREATE OR REPLACE FUNCTION public.get_forum_posts()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(jsonb_agg(t.* ORDER BY t.pinned DESC, t.created_at DESC), '[]'::jsonb)
  FROM forum_posts t;
$function$;
-- get_harvest_records()
CREATE OR REPLACE FUNCTION public.get_harvest_records()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
  v_records JSONB;
  v_summary JSONB;
  v_total_weight NUMERIC;
  v_avg_ripe NUMERIC;
BEGIN
  SELECT COALESCE(jsonb_agg(row_to_json(hr)), '[]'::jsonb)
  INTO v_records
  FROM (
    SELECT id, block, harvest_date AS date,
           weight_kg, ripe_pct, worker_nrp AS worker, quality
    FROM harvest_records
    WHERE harvest_date = CURRENT_DATE
    ORDER BY created_at DESC
  ) hr;

  SELECT COALESCE(SUM(weight_kg)/1000, 0), COALESCE(AVG(ripe_pct), 0)
  INTO v_total_weight, v_avg_ripe
  FROM harvest_records
  WHERE harvest_date = CURRENT_DATE;

  v_summary := jsonb_build_object(
    'total_ton', ROUND(v_total_weight::numeric, 1),
    'avg_ripe', ROUND(v_avg_ripe, 1),
    'target_ton', 180,
    'achievement', CASE WHEN 180 > 0 THEN ROUND((v_total_weight / 180) * 100, 0) ELSE 0 END
  );

  RETURN jsonb_build_object('ok', true, 'data', v_records, 'summary', v_summary);
END;
$function$;
-- get_heavy_equipment(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_heavy_equipment(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN jsonb_build_object('ok', true, 'data', COALESCE((
    SELECT jsonb_agg(sub)
    FROM (
      SELECT jsonb_build_object(
        'id', he.id, 'type', he.equipment_type, 'brand', he.brand,
        'status', he.status, 'operator', he.operator_nrp,
        'zone', he.zone, 'hours', he.hours_run,
        'fuel_level', he.fuel_level, 'next_service', he.next_service
      ) as sub
      FROM heavy_equipment he
      WHERE (p_nrp IS NULL OR he.operator_nrp = p_nrp)
      ORDER BY he.zone
    ) t
  ), '[]'::jsonb));
END;
$function$;
-- get_incentives(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_incentives(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', i.id,
        'nrp', i.nrp,
        'period', i.period,
        'type', i.status,
        'amount', i.final_amount,
        'detail', 'Base: ' || COALESCE(i.base_amount,0) || ' | KPI factor: ' || COALESCE(i.kpi_factor,0) || ' | Team factor: ' || COALESCE(i.team_factor,0),
        'created_at', i.created_at
      ) ORDER BY i.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT * FROM incentives i
    WHERE i.nrp = p_nrp ORDER BY i.created_at DESC LIMIT 50) i
  );
END;
$function$;
-- get_industry_admin_stats(p_industry text)
CREATE OR REPLACE FUNCTION public.get_industry_admin_stats(p_industry text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_role TEXT; v_scope TEXT; v_result JSONB;
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF v_ctx IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  v_role := v_ctx->>'role';

  -- Verify user has industry admin role
  SELECT scope_id INTO v_scope FROM admin_roles WHERE role_code = v_role AND scope_type = 'industry' AND is_active = TRUE;
  IF v_scope IS NULL AND v_role != 'admin_pusat' AND NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Return industry-specific stats based on type
  IF p_industry = 'mining' THEN
    RETURN jsonb_build_object(
      'industry', 'mining',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%')),
      'equipment', (SELECT COUNT(*) FROM mining_equipment WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%')),
      'safety_incidents', (SELECT COUNT(*) FROM mining_safety WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%'))
    );
  ELSIF p_industry = 'mill' THEN
    RETURN jsonb_build_object(
      'industry', 'mill',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%')),
      'boilers', (SELECT COUNT(*) FROM mill_boiler WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%')),
      'maintenance', (SELECT COUNT(*) FROM mill_maintenance WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%'))
    );
  ELSIF p_industry = 'estate' THEN
    RETURN jsonb_build_object(
      'industry', 'estate',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%')),
      'blocks', (SELECT COUNT(*) FROM estate_blocks WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%')),
      'harvest', (SELECT COUNT(*) FROM estate_harvest WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%'))
    );
  END IF;

  RETURN '{}'::JSONB;
END;
$function$;
-- get_irrigation_status(p_bu_id text)
CREATE OR REPLACE FUNCTION public.get_irrigation_status(p_bu_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', i.id, 'date', i.date, 'block_name', i.block_name,
      'water_level', i.water_level, 'ph_level', i.ph_level,
      'status', i.status, 'operator_nama', i.operator_nama
    ) AS sub
    FROM estate_irrigation i
    WHERE p_bu_id IS NULL OR i.business_unit_id = p_bu_id
    ORDER BY i.date DESC
  ) sub);
END;
$function$;
-- get_jsa_list(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_jsa_list(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN jsonb_build_object('ok', true, 'data', COALESCE((
    SELECT jsonb_agg(sub)
    FROM (
      SELECT jsonb_build_object(
        'id', j.id, 'job', j.job, 'area', j.area,
        'risk_level', j.risk_level, 'hazards', j.hazards,
        'controls', j.controls, 'status', j.status,
        'prepared_by', j.prepared_by, 'valid_date', j.valid_until
      ) as sub
      FROM jsa_data j
      WHERE (p_nrp IS NULL OR j.prepared_by = p_nrp)
      ORDER BY j.created_at DESC
    ) t
  ), '[]'::jsonb));
END;
$function$;
-- get_kpi_by_division()
CREATE OR REPLACE FUNCTION public.get_kpi_by_division()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('divisi',divisi,'avg_kpi',avg_kpi,'headcount',headcount)
    ORDER BY avg_kpi DESC),'[]'::jsonb))
  FROM (SELECT e.divisi,ROUND(AVG(p.kpi_score),1) as avg_kpi,COUNT(*) as headcount
    FROM employees_master e LEFT JOIN hr_performance p ON p.nrp=e.nrp
    AND p.periode=(SELECT MAX(periode) FROM hr_performance)
    WHERE e.divisi IS NOT NULL GROUP BY e.divisi) t); END;
$function$;
-- get_login_attempt_stats()
CREATE OR REPLACE FUNCTION public.get_login_attempt_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_total_success INT;
  v_total_failed INT;
  v_locked_accounts INT;
  v_unique_users INT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '{}'::JSONB;
  END IF;
  SELECT COUNT(*) INTO v_total_success
  FROM login_attempts WHERE success = TRUE AND created_at > NOW() - INTERVAL '24 hours';
  SELECT COUNT(*) INTO v_total_failed
  FROM login_attempts WHERE success = FALSE AND created_at > NOW() - INTERVAL '24 hours';
  SELECT COALESCE(COUNT(*), 0) INTO v_locked_accounts FROM (
    SELECT identifier FROM login_attempts
    WHERE success = FALSE AND created_at > NOW() - INTERVAL '15 minutes'
    GROUP BY identifier HAVING COUNT(*) >= 5
  ) sub;
  SELECT COUNT(DISTINCT identifier) INTO v_unique_users
  FROM login_attempts WHERE created_at > NOW() - INTERVAL '24 hours';
  RETURN jsonb_build_object(
    'success_24h', COALESCE(v_total_success, 0),
    'failed_24h', COALESCE(v_total_failed, 0),
    'locked_accounts', COALESCE(v_locked_accounts, 0),
    'unique_users_24h', COALESCE(v_unique_users, 0)
  );
END;
$function$;
-- get_maintenance_schedule(p_site_code text)
CREATE OR REPLACE FUNCTION public.get_maintenance_schedule(p_site_code text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', m.id, 'equipment_code', m.equipment_code, 'equipment_name', m.equipment_name,
      'maintenance_type', m.maintenance_type, 'description', m.description,
      'scheduled_date', m.scheduled_date, 'completed_date', m.completed_date,
      'status', m.status, 'assigned_to', m.assigned_to, 'priority', m.priority,
      'cost', CASE WHEN v_is_admin THEN m.cost ELSE NULL END,
      'parts_used', CASE WHEN v_is_admin THEN m.parts_used ELSE NULL END,
      'downtime_hours', m.downtime_hours,
      'site_code', m.site_code
    ) AS sub
    FROM mill_maintenance m
    WHERE p_site_code IS NULL OR m.site_code = p_site_code
    ORDER BY m.scheduled_date DESC
  ) sub);
END;
$function$;
-- get_master_data()
CREATE OR REPLACE FUNCTION public.get_master_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN jsonb_build_object('ok', true,
    'divisions', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_divisions WHERE is_active ORDER BY division_name) t),
    'positions', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_positions WHERE is_active ORDER BY position_name) t),
    'job_levels', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_job_levels WHERE is_active ORDER BY level_order) t),
    'employment_status', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_employment_status WHERE is_active) t),
    'locations', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_locations WHERE is_active) t),
    'validation_rules', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM validation_rules WHERE is_active) t)
  );
END; $function$;
-- get_medical_checkup(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_medical_checkup(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT; v_can_view_all BOOLEAN;
BEGIN
  v_can_view_all := COALESCE(
    EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE)
    OR authz_check_admin('employee.view_all'), FALSE);
  v_caller := authz_current_nrp();

  IF v_caller IS NULL AND NOT v_can_view_all THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak');
  END IF;
  IF NOT v_can_view_all THEN
    p_nrp := v_caller;
  END IF;

  RETURN (
    SELECT jsonb_build_object('ok', TRUE, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('nrp', nrp, 'checkup_date', checkup_date, 'result', result,
                         'expiry_date', expiry_date) ORDER BY checkup_date DESC), '[]'::jsonb))
    FROM (SELECT * FROM hr_medical_checkup WHERE p_nrp IS NULL OR nrp = p_nrp ORDER BY checkup_date DESC LIMIT 10) hr_medical_checkup);
END; $function$;
-- get_mill_production(p_site_code text)
CREATE OR REPLACE FUNCTION public.get_mill_production(p_site_code text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', ms.id, 'date', ms.date, 'shift_name', ms.shift_name,
      'start_time', ms.start_time, 'end_time', ms.end_time,
      'headcount', ms.headcount, 'supervisor_nama', ms.supervisor_nama,
      'status', ms.status
    ) AS sub
    FROM mill_shift ms
    ORDER BY ms.date DESC
  ) sub);
END;
$function$;
-- get_modules_for_owner()
CREATE OR REPLACE FUNCTION public.get_modules_for_owner()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT
        bum.module_code,
        md.module_name,
        md.module_group,
        md.is_industry_module,
        bum.is_enabled,
        md.menu_order,
        bu.id as business_unit_id,
        bu.unit_code,
        bu.unit_name
      FROM business_unit_modules bum
      JOIN module_definitions md ON md.module_code = bum.module_code
      LEFT JOIN business_units bu ON bu.id = bum.business_unit_id
      ORDER BY bu.id, md.menu_order
    ) t
  );
END;
$function$;
-- get_my_facility_requests()
CREATE OR REPLACE FUNCTION public.get_my_facility_requests()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp TEXT := authz_current_nrp();
BEGIN
  IF v_nrp IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',sub.id,'nrp',sub.nrp,'type',sub.type,'status',sub.status,'note',sub.note,'created_at',sub.created_at)
      ORDER BY sub.created_at DESC),'[]'::jsonb))
    FROM (
      SELECT id, nrp, type, status, note, created_at
      FROM hr_requests
      WHERE nrp = v_nrp
        AND (type ILIKE '%facility%' OR type ILIKE '%aset%')
      ORDER BY created_at DESC
      LIMIT 30
    ) sub);
END;
$function$;
-- get_my_okrs(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_my_okrs(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',o.id,'objective',o.objective,'status',o.status,'periode',o.periode,
    'key_results',(SELECT COALESCE(jsonb_agg(jsonb_build_object('id',r.id,'kr',r.key_result,'target',r.target_val,'actual',r.actual_val,'unit',r.unit,'pct',CASE WHEN r.target_val>0 THEN ROUND(r.actual_val/r.target_val*100,0) ELSE 0 END)),'[]'::jsonb) FROM hr_okr_results r WHERE r.okr_id=o.id)
  ) ORDER BY o.created_at DESC),'[]'::jsonb))
FROM hr_okrs o WHERE o.nrp=p_nrp); END;
$function$;
-- get_my_permissions()
CREATE OR REPLACE FUNCTION public.get_my_permissions()
 RETURNS text[]
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  -- Owner bypass: SEMUA permission aktif (pola authz_is_owner dari 263/269).
  SELECT CASE
    WHEN public.authz_is_owner() THEN
      (SELECT array_agg(DISTINCT permission_code ORDER BY permission_code)
       FROM permission_set_items)
    ELSE
      COALESCE(
        (SELECT array_agg(DISTINCT psi.permission_code
                              ORDER BY psi.permission_code)
         FROM user_role_assignments ura
         JOIN role_permission_sets rps
           ON rps.role_code = ura.role_code
         JOIN permission_set_items psi
           ON psi.permission_set = rps.permission_set
         WHERE ura.nrp = public.authz_current_nrp()),
        ARRAY[]::text[]
      )
  END;
$function$;
-- get_narrative(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_narrative(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unauthorized');
  END IF;
  IF p_nrp <> v_caller AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  -- Body asli: narrative dari hr_performance + employees_master
  RETURN (
    SELECT jsonb_build_object(
      'ok', true,
      'nrp', p_nrp,
      'nama', e.nama,
      'posisi', e.posisi,
      'divisi', e.divisi,
      'kpi_score', p.kpi_score,
      'periode', p.periode
    )
    FROM employees_master e
    LEFT JOIN LATERAL (
      SELECT kpi_score, periode FROM hr_performance WHERE nrp = p_nrp ORDER BY created_at DESC LIMIT 1
    ) p ON true
    WHERE e.nrp = p_nrp
  );
END;
$function$;
-- get_near_miss_data(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_near_miss_data(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'nrp',nrp,'incident_date',incident_date,'description',description,'severity',severity)),'[]'::jsonb))
  FROM (SELECT * FROM hr_safety WHERE near_miss=true AND (p_nrp IS NULL OR nrp=p_nrp) ORDER BY incident_date DESC LIMIT 20) hr_safety); END;
$function$;
-- get_notification_config()
CREATE OR REPLACE FUNCTION public.get_notification_config()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT id, event_type, label, email_enabled, push_enabled, template, updated_at
      FROM notification_config ORDER BY event_type
    ) t
  );
END;
$function$;
-- get_nursery_data()
CREATE OR REPLACE FUNCTION public.get_nursery_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(row_to_json(nb)), '[]'::jsonb))
  FROM nursery_blocks nb
); END;
$function$;
-- get_offboarding_checklist(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_offboarding_checklist(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'item',item_name,'status',status,'checked_by',checked_by)),'[]'::jsonb))
FROM offboarding_checklist WHERE nrp=p_nrp); END; $function$;
-- get_onboarding_tasks(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_onboarding_tasks(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(jsonb_agg(t.* ORDER BY t.due_date), '[]'::jsonb)
  FROM onboarding_tasks t
  WHERE (p_nrp IS NULL OR t.nrp = p_nrp);
$function$;
-- get_organization_health()
CREATE OR REPLACE FUNCTION public.get_organization_health()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_total int;
  v_active int;
  v_pending_requests int;
  v_recent_logins int;
BEGIN
  SELECT count(*) INTO v_total FROM employees_core;
  SELECT count(*) INTO v_active FROM employees_core WHERE is_active = true;
  SELECT count(*) INTO v_pending_requests FROM hr_requests WHERE status ILIKE 'pending%';
  SELECT count(*) INTO v_recent_logins FROM login_attempts WHERE created_at > NOW() - INTERVAL '24 hours';

  RETURN jsonb_build_object(
    'ok', true,
    'total_employees', v_total,
    'active_employees', v_active,
    'pending_requests', v_pending_requests,
    'recent_logins_24h', v_recent_logins,
    'pg_cron_active', (SELECT count(*) > 0 FROM cron.job WHERE active = true),
    'checked_at', now()
  );
END;
$function$;
-- get_overtime_data(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_overtime_data(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', r.id, 'nrp', r.nrp, 'type', r.type, 'status', r.status,
        'note', r.note, 'created_at', r.created_at
      ) ORDER BY r.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_requests r
    WHERE (r.type ILIKE '%overtime%' OR r.type ILIKE '%lembur%')
      AND ((v_is_admin AND v_eff IS NULL) OR r.nrp = v_eff) ORDER BY r.created_at DESC LIMIT 50) r
  );
END;
$function$;
-- get_overtime_data(p_nrp text, p_from date, p_to date)
CREATE OR REPLACE FUNCTION public.get_overtime_data(p_nrp text, p_from date, p_to date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',nrp,'date',date,'hours',hours,'reason',reason,'status',status) ORDER BY date DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_overtime
  WHERE ((v_is_admin AND v_eff IS NULL) OR nrp = v_eff)
    AND (p_from IS NULL OR date >= p_from)
    AND (p_to IS NULL OR date <= p_to) ORDER BY date DESC LIMIT 30) hr_overtime); END;
$function$;
-- get_owner_email()
CREATE OR REPLACE FUNCTION public.get_owner_email()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_email TEXT;
BEGIN
  SELECT owner_email INTO v_email
  FROM system_owner_identity
  WHERE is_active = TRUE
  ORDER BY created_at DESC
  LIMIT 1;

  IF v_email IS NULL OR btrim(v_email) = '' THEN
    RETURN NULL;
  END IF;

  RETURN btrim(v_email);
END;
$function$;
-- get_owner_employees_by_bu()
CREATE OR REPLACE FUNCTION public.get_owner_employees_by_bu()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT
        COALESCE(em.business_unit_id, 'HQ') as business_unit_id,
        COALESCE(bu.unit_name, 'Headquarters') as unit_name,
        COUNT(*) as total_employees,
        COUNT(*) FILTER (WHERE UPPER(em.status_kerja) IN ('PKWTT','AKTIF','ACTIVE')) as active_employees
      FROM employees_master em
      LEFT JOIN business_units bu ON bu.id = em.business_unit_id
      GROUP BY COALESCE(em.business_unit_id, 'HQ'), bu.unit_name
      ORDER BY total_employees DESC
    ) t
  );
END;
$function$;
-- get_owner_overview_stats()
CREATE OR REPLACE FUNCTION public.get_owner_overview_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_total_employees INT;
  v_active_employees INT;
  v_modules_total INT;
  v_modules_enabled INT;
  v_pending_requests INT;
  v_total_business_units INT;
  v_db_size TEXT;
  v_recent_logins INT;
  v_total_departments INT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '{}'::JSONB;
  END IF;
  SELECT COUNT(*) INTO v_total_employees FROM employees_master;
  SELECT COUNT(*) INTO v_active_employees FROM employees_master
  WHERE UPPER(status_kerja) IN ('PKWTT','AKTIF','ACTIVE');
  SELECT COUNT(*) INTO v_modules_total FROM module_definitions;
  SELECT COUNT(*) INTO v_modules_enabled FROM business_unit_modules WHERE is_enabled = TRUE;
  SELECT COUNT(*) INTO v_pending_requests FROM hr_requests WHERE status = 'PENDING';
  SELECT COUNT(*) INTO v_total_business_units FROM business_units WHERE is_active = TRUE;
  SELECT pg_size_pretty(pg_database_size(current_database())) INTO v_db_size;
  SELECT COUNT(DISTINCT identifier) INTO v_recent_logins
  FROM login_attempts
  WHERE success = TRUE AND created_at > NOW() - INTERVAL '24 hours';
  SELECT COUNT(DISTINCT divisi) INTO v_total_departments
  FROM employees_master WHERE divisi IS NOT NULL;
  RETURN jsonb_build_object(
    'total_employees', COALESCE(v_total_employees, 0),
    'active_employees', COALESCE(v_active_employees, 0),
    'total_modules', COALESCE(v_modules_total, 0),
    'enabled_modules', COALESCE(v_modules_enabled, 0),
    'pending_requests', COALESCE(v_pending_requests, 0),
    'total_business_units', COALESCE(v_total_business_units, 0),
    'db_size', COALESCE(v_db_size, '0 bytes'),
    'recent_logins_24h', COALESCE(v_recent_logins, 0),
    'total_departments', COALESCE(v_total_departments, 0)
  );
END;
$function$;
-- get_packing_log(p_limit integer)
CREATE OR REPLACE FUNCTION public.get_packing_log(p_limit integer DEFAULT 50)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object(
        'id', pk.id, 'date', pk.pack_date, 'time', pk.pack_time,
        'product', pk.product_type, 'quantity', pk.quantity_kg,
        'batch_id', pk.batch_id, 'destination', pk.destination,
        'truck_plate', pk.truck_plate, 'driver', pk.driver_name,
        'status', pk.status, 'qc_status', pk.qc_status
      ) AS sub
      FROM mill_packing pk
      ORDER BY pk.pack_date DESC, pk.pack_time DESC
      LIMIT p_limit
    ) x
  );
END;
$function$;
-- get_pending_approvals(p_approver_nrp text)
CREATE OR REPLACE FUNCTION public.get_pending_approvals(p_approver_nrp text)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.created_at DESC), '[]'::jsonb)
  FROM (
    SELECT r.id, r.nrp, e.nama, r.type, r.status, r.details_json, r.created_at,
           r.approver_nrp
    FROM hr_requests r
    JOIN employees_master e ON e.nrp = r.nrp
    WHERE r.approver_nrp = p_approver_nrp AND r.status = 'Pending'
    ORDER BY r.created_at DESC
  ) sub;
$function$;
-- get_performance_notes(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_performance_notes(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN p_nrp ELSE authz_current_nrp() END;
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', n.id,
        'nrp', n.nrp,
        'author', n.author_nrp,
        'type', n.note_type,
        'content', n.content,
        'created_at', n.created_at
      ) ORDER BY n.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT * FROM performance_notes n
    WHERE n.nrp = v_eff OR n.author_nrp = v_eff ORDER BY n.created_at DESC LIMIT 50) n
  );
END;
$function$;
-- get_pkwt_expiry_alert()
CREATE OR REPLACE FUNCTION public.get_pkwt_expiry_alert()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub.*), '[]'::jsonb))
  FROM (
    SELECT
      e.nrp,
      e.nama,
      e.posisi,
      e.divisi,
      e.tanggal_masuk,
      e.status_kerja,
      (e.tanggal_masuk + interval '2 year')::date AS expiry_date,
      EXTRACT(DAY FROM (e.tanggal_masuk + interval '2 year')::timestamp - NOW())::int AS days_remaining,
      CASE
        WHEN (e.tanggal_masuk + interval '2 year')::date < NOW() THEN 'EXPIRED'
        WHEN (e.tanggal_masuk + interval '2 year')::date < NOW() + interval '30 days' THEN 'CRITICAL'
        WHEN (e.tanggal_masuk + interval '2 year')::date < NOW() + interval '90 days' THEN 'WARNING'
        ELSE 'OK'
      END AS risk_level
    FROM employees_master e
    WHERE e.status_kerja ILIKE '%PKWT%'
    AND e.tanggal_masuk IS NOT NULL
    ORDER BY (e.tanggal_masuk + interval '2 year')::date ASC
  ) sub;
$function$;
-- get_press_status(p_site_code text)
CREATE OR REPLACE FUNCTION public.get_press_status(p_site_code text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', p.id, 'press_code', p.press_code, 'press_name', p.press_name,
      'capacity_tph', p.capacity_tph, 'status', p.status,
      'rpm', p.rpm, 'torque_nm', p.torque_nm, 'temperature_c', p.temperature_c,
      'vibration_mm_s', p.vibration_mm_s, 'oil_quality', p.oil_quality,
      'last_maintenance', p.last_maintenance, 'next_maintenance', p.next_maintenance,
      'site_code', p.site_code
    ) AS sub
    FROM mill_press p
    WHERE p_site_code IS NULL OR p.site_code = p_site_code
    ORDER BY p.id
  ) sub);
END;
$function$;
-- get_production_daily(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_production_daily(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN jsonb_build_object('ok', true, 'data', COALESCE((
    SELECT jsonb_agg(sub)
    FROM (
      SELECT jsonb_build_object(
        'zone', pd.zone, 'product', pd.product,
        'target', pd.target_qty, 'actual', pd.actual_qty,
        'unit', pd.unit, 'operator_count', pd.operator_count
      ) as sub
      FROM production_daily pd
      WHERE pd.record_date = CURRENT_DATE
      ORDER BY pd.zone
    ) t
  ), '[]'::jsonb));
END;
$function$;
-- get_qc_results(p_limit integer)
CREATE OR REPLACE FUNCTION public.get_qc_results(p_limit integer DEFAULT 50)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object(
        'id', q.id, 'batch_id', q.batch_id, 'date', q.sample_date,
        'time', q.sample_time, 'ffa', q.ffa_pct, 'moisture', q.moisture_pct,
        'dobi', q.dobi, 'color', q.color, 'dirt', q.dirt_pct,
        'result', q.result, 'tested_by', q.tested_by, 'notes', q.notes
      ) AS sub
      FROM mill_qc_results q
      ORDER BY q.sample_date DESC, q.sample_time DESC
      LIMIT p_limit
    ) x
  );
END;
$function$;
-- get_reviews_360(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_reviews_360(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT; v_is_owner BOOLEAN; v_is_admin BOOLEAN; v_can_view_all BOOLEAN;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  v_is_admin := COALESCE(authz_check_admin('employee.view_all'), FALSE);
  v_caller := authz_current_nrp();
  v_can_view_all := COALESCE(v_is_owner OR v_is_admin, FALSE);

  IF v_caller IS NULL AND NOT v_can_view_all THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak');
  END IF;
  IF NOT v_can_view_all THEN
    p_nrp := v_caller;
  END IF;

  RETURN jsonb_build_object(
    'ok', TRUE,
    'summary', (
      SELECT jsonb_build_object(
        'avg_leadership', COALESCE(AVG(leadership_score)::int,0),
        'avg_communication', COALESCE(AVG(communication_score)::int,0),
        'avg_teamwork', COALESCE(AVG(teamwork_score)::int,0),
        'avg_innovation', COALESCE(AVG(innovation_score)::int,0),
        'avg_overall', COALESCE(AVG(overall_score)::int,0),
        'total_reviews', COUNT(*)::int)
      FROM reviews_360 WHERE (p_nrp IS NULL OR reviewee_nrp = p_nrp)),
    'reviews', (
      SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
          'id', t.id, 'reviewee_nrp', t.reviewee_nrp,
          'reviewer_nrp', CASE WHEN v_can_view_all THEN t.reviewer_nrp ELSE 'ANONIM' END,
          'relationship', t.relationship,
          'leadership_score', t.leadership_score, 'communication_score', t.communication_score,
          'teamwork_score', t.teamwork_score, 'innovation_score', t.innovation_score,
          'overall_score', t.overall_score,
          'comments', CASE WHEN v_can_view_all THEN t.comments ELSE '***' END,
          'period', t.period, 'status', t.status
        ) ORDER BY t.created_at DESC),
        '[]'::jsonb)
      FROM reviews_360 t WHERE (p_nrp IS NULL OR t.reviewee_nrp = p_nrp)));
END; $function$;
-- get_role_overview()
CREATE OR REPLACE FUNCTION public.get_role_overview()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT
        em.nrp,
        em.nama,
        COALESCE(ur.role, 'worker') as role,
        COALESCE(ur.role_level, em.role_level, 1) as role_level,
        COALESCE(em.business_unit_id, 'HQ') as business_unit
      FROM employees_master em
      LEFT JOIN user_roles ur ON ur.nrp = em.nrp
      ORDER BY COALESCE(em.business_unit_id, 'HQ'), COALESCE(ur.role_level, em.role_level, 1) DESC
    ) t
  );
END;
$function$;
-- get_safety_incidents(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_safety_incidents(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
BEGIN
  RETURN jsonb_build_object('ok', true, 'data', COALESCE((
    SELECT jsonb_agg(sub)
    FROM (
      SELECT jsonb_build_object(
        'id', si.id, 'date', si.incident_date, 'zone', si.zone,
        'type', si.incident_type, 'severity', si.severity,
        'description', si.description, 'reporter', si.reporter_nrp,
        'status', si.status, 'action_taken', si.action_taken
      ) as sub
      FROM safety_incidents si
      WHERE (CASE WHEN v_is_admin THEN (p_nrp IS NULL OR si.reporter_nrp = p_nrp)
                  ELSE si.reporter_nrp = v_nrp END)
      ORDER BY si.incident_date DESC
    ) t
  ), '[]'::jsonb));
END;
$function$;
-- get_salary_adjustments()
CREATE OR REPLACE FUNCTION public.get_salary_adjustments()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',s.nrp,'nama',e.nama,'current',s.current_salary,'recommended',s.recommended_salary,'pct',s.increase_pct,'status',s.status)),'[]'::jsonb))
FROM salary_adjustments s LEFT JOIN employees_master e ON e.nrp=s.nrp); END; $function$;
-- get_screening_results()
CREATE OR REPLACE FUNCTION public.get_screening_results()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(jsonb_agg(t.* ORDER BY t.created_at DESC), '[]'::jsonb)
  FROM screening_results t;
$function$;
-- get_shift_assignments(p_date date, p_shift text)
CREATE OR REPLACE FUNCTION public.get_shift_assignments(p_date date DEFAULT CURRENT_DATE, p_shift text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_nrp text := authz_current_nrp();
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', sa.id, 'nrp', sa.nrp, 'date', sa.shift_date,
        'shift', sa.shift_type, 'start', sa.start_time, 'end', sa.end_time,
        'section', sa.section, 'equipment', sa.equipment,
        'status', sa.status, 'check_in', sa.check_in_time, 'check_out', sa.check_out_time
      ) ORDER BY sa.shift_type, sa.nrp
    ), '[]'::jsonb))
    FROM shift_assignments sa
    WHERE sa.shift_date = p_date
      AND (p_shift IS NULL OR sa.shift_type = p_shift)
      AND (v_is_admin OR sa.nrp = v_nrp)
  );
END;
$function$;
-- get_shift_schedule()
CREATE OR REPLACE FUNCTION public.get_shift_schedule()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(jsonb_agg(sub.*), '[]'::jsonb)
  FROM (
    SELECT shift_code, shift_name, start_time, end_time, grace_minutes
    FROM hr_shift_master
    ORDER BY start_time
  ) sub;
$function$;
-- get_shift_swaps(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_shift_swaps(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'requester',requester_nrp,'target',target_nrp,'req_date',request_date,'target_date',target_date,'status',status)
  ORDER BY created_at DESC),'[]'::jsonb))
FROM hr_shift_swaps WHERE requester_nrp=p_nrp OR target_nrp=p_nrp); END;
$function$;
-- get_simper_list(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_simper_list(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
BEGIN
  RETURN jsonb_build_object('ok', true, 'data', COALESCE((
    SELECT jsonb_agg(sub)
    FROM (
      SELECT jsonb_build_object(
        'id', sd.id, 'nrp', sd.nrp, 'zone', sd.zone,
        'purpose', sd.purpose, 'status', sd.status,
        'valid_until', sd.valid_until, 'issued_by', sd.issued_by
      ) as sub
      FROM simper_data sd
      WHERE (CASE WHEN v_is_admin THEN (p_nrp IS NULL OR sd.nrp = p_nrp)
                  ELSE sd.nrp = v_nrp END)
      ORDER BY sd.valid_until DESC
    ) t
  ), '[]'::jsonb));
END;
$function$;
-- get_simulations()
CREATE OR REPLACE FUNCTION public.get_simulations()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
  v_sims JSONB;
BEGIN
  SELECT COALESCE(jsonb_agg(row_to_json(ws)), '[]'::jsonb)
  INTO v_sims
  FROM (
    SELECT id, scenario, params, result, created_at
    FROM workforce_simulations
    ORDER BY created_at DESC
    LIMIT 20
  ) ws;

  RETURN v_sims;
END;
$function$;
-- get_skills_intelligence(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_skills_intelligence(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', s.id, 'nrp', s.nrp, 'skill', s.skill_name, 'level', s.level,
        'target_level', s.target_level, 'gap', CASE WHEN s.target_level > s.level THEN s.target_level - s.level ELSE 0 END
      ) ORDER BY s.id
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_skills s
    WHERE (p_nrp IS NULL OR s.nrp = p_nrp) ORDER BY s.id LIMIT 50) s
  );
END;
$function$;
-- get_succession(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_succession(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501'; END IF;
 RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('position',position,'candidate_nrp',candidate_nrp,'readiness',readiness)),'[]'::jsonb))
  FROM hr_succession WHERE candidate_nrp=p_nrp); END; $function$;
-- get_survey_results(p_survey_id integer)
CREATE OR REPLACE FUNCTION public.get_survey_results(p_survey_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_total INT; v_promoter INT; v_detractor INT; v_enps NUMERIC;
BEGIN
  SELECT COUNT(*),COUNT(*) FILTER(WHERE score>=9),COUNT(*) FILTER(WHERE score<=6) INTO v_total,v_promoter,v_detractor FROM hr_survey_responses WHERE survey_id=p_survey_id;
  v_enps := CASE WHEN v_total>0 THEN ROUND((v_promoter::NUMERIC/v_total - v_detractor::NUMERIC/v_total)*100,0) ELSE 0 END;
  RETURN jsonb_build_object('ok',true,'total',v_total,'promoter',v_promoter,'detractor',v_detractor,'enps',v_enps); END;
$function$;
-- get_talent_marketplace()
CREATE OR REPLACE FUNCTION public.get_talent_marketplace()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan'); END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('type', type, 'judul', judul, 'status', status, 'priority', priority)
    ORDER BY created_at DESC), '[]'::jsonb))
  FROM (SELECT * FROM hr_talent_catalog WHERE status = 'ACTIVE' ORDER BY created_at DESC LIMIT 20) hr_talent_catalog);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$;
-- get_task_board(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_task_board(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT jsonb_build_object(
    'todo', (SELECT COALESCE(jsonb_agg(sub.*), '[]'::jsonb) FROM (SELECT id, title, assignee_nrp, due_date FROM hr_tasks WHERE (p_nrp IS NULL OR assignee_nrp = p_nrp) AND status = 'TODO' ORDER BY due_date) sub),
    'doing', (SELECT COALESCE(jsonb_agg(sub.*), '[]'::jsonb) FROM (SELECT id, title, assignee_nrp, due_date FROM hr_tasks WHERE (p_nrp IS NULL OR assignee_nrp = p_nrp) AND status = 'DOING' ORDER BY due_date) sub),
    'done', (SELECT COALESCE(jsonb_agg(sub.*), '[]'::jsonb) FROM (SELECT id, title, assignee_nrp, due_date FROM hr_tasks WHERE (p_nrp IS NULL OR assignee_nrp = p_nrp) AND status = 'DONE' ORDER BY due_date) sub)
  );
$function$;
-- get_team_data(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_team_data(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN p_nrp ELSE authz_current_nrp() END;
BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',e.nrp,'nama',e.nama,'posisi',e.posisi,'divisi',e.divisi,
      'kpi_score',COALESCE(p.kpi_score,0),'status_kerja',e.status_kerja)
    ORDER BY e.nama),'[]'::jsonb))
  FROM hr_org o JOIN employees_master e ON e.nrp=o.nrp
  LEFT JOIN hr_performance p ON p.nrp=o.nrp AND p.periode=(
    SELECT MAX(periode) FROM hr_performance)
  WHERE o.atasan_nrp=v_eff); END;
$function$;
-- get_team_narrative(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_team_narrative(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_kpi NUMERIC; v_att NUMERIC; v_nama TEXT; v_narasi TEXT;
BEGIN
  SELECT ROUND(AVG(p.kpi_score),1) INTO v_kpi FROM hr_performance p
    JOIN hr_org o ON o.nrp=p.nrp WHERE o.atasan_nrp=p_nrp AND p.periode=(SELECT MAX(periode) FROM hr_performance);
  SELECT ROUND(COUNT(*) FILTER(WHERE a.status_hadir='Hadir')::NUMERIC/NULLIF(COUNT(*),0)*100,1) INTO v_att
    FROM hr_attendance a JOIN hr_org o ON o.nrp=a.nrp WHERE o.atasan_nrp=p_nrp AND a.date>=date_trunc('month',NOW());
  SELECT nama INTO v_nama FROM employees_master WHERE nrp=p_nrp;
  v_narasi := 'Ringkasan tim '||COALESCE(v_nama,'Manager')||'. ';
  v_narasi := v_narasi || 'Avg KPI tim: '||COALESCE(v_kpi,0)||'. ';
  v_narasi := v_narasi || 'Kehadiran tim: '||COALESCE(v_att,100)||'%.';
  RETURN jsonb_build_object('ok',true,'narrative',v_narasi,'avg_kpi',COALESCE(v_kpi,0),'attendance_pct',COALESCE(v_att,100)); END;
$function$;
-- get_team_requests(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_team_requests(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',r.id,'nrp',r.nrp,'type',r.type,'note',r.note,'status',r.status,'created_at',r.created_at)
  ORDER BY r.created_at DESC),'[]'::jsonb))
FROM hr_requests r
JOIN hr_org o ON o.nrp=r.nrp AND o.atasan_nrp=p_nrp
WHERE r.status IN ('Pending','PENDING')); END;
$function$;
-- get_tier_pricing()
CREATE OR REPLACE FUNCTION public.get_tier_pricing()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB;
  v_rows JSONB;
BEGIN
  -- Owner / admin bisa lihat semua (termasuk non-active); selainnya hanya active.
  v_ctx := get_current_user_context();
  IF v_ctx IS NOT NULL AND (v_ctx->>'is_owner')::BOOLEAN THEN
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'tier', tier, 'nama', nama, 'harga_idr', harga_idr, 'target_karyawan', target_karyawan,
      'industry_modules', industry_modules, 'support', support, 'update_policy', update_policy,
      'fitur', fitur, 'is_active', is_active) ORDER BY tier), '[]'::jsonb)
    INTO v_rows FROM tier_pricing;
  ELSE
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'tier', tier, 'nama', nama, 'harga_idr', harga_idr, 'target_karyawan', target_karyawan,
      'industry_modules', industry_modules, 'support', support, 'update_policy', update_policy,
      'fitur', fitur) ORDER BY tier), '[]'::jsonb)
    INTO v_rows FROM tier_pricing WHERE is_active = true;
  END IF;

  RETURN jsonb_build_object('ok', true, 'data', v_rows);
END;
$function$;
-- get_timesheets(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_timesheets(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'work_date', t.work_date,
      'clock_in', t.clock_in,
      'clock_out', t.clock_out,
      'total_hours', t.total_hours
    ) AS sub
    FROM timesheets t
    WHERE t.nrp = p_nrp
    ORDER BY t.work_date DESC
    LIMIT 14
  ) sub);
END;
$function$;
-- get_transport_dispatch()
CREATE OR REPLACE FUNCTION public.get_transport_dispatch()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
  v_dispatches JSONB;
BEGIN
  SELECT COALESCE(jsonb_agg(row_to_json(td)), '[]'::jsonb)
  INTO v_dispatches
  FROM (
    SELECT id, truck_id AS truck, driver_nrp AS driver,
           from_block AS "from", weight_ton, status,
           depart_time::TEXT AS depart, arrive_time::TEXT AS arrive,
           destination
    FROM transport_dispatch
    WHERE dispatch_date = CURRENT_DATE
    ORDER BY depart_time NULLS LAST
  ) td;

  RETURN jsonb_build_object('ok', true, 'data', v_dispatches);
END;
$function$;
-- get_travel_requests(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_travel_requests(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'destination',destination,'purpose',purpose,'start_date',start_date,'end_date',end_date,'status',status,'per_diem',per_diem)),'[]'::jsonb))
FROM (SELECT * FROM travel_requests WHERE p_nrp IS NULL OR nrp=p_nrp ORDER BY created_at DESC LIMIT 20) travel_requests); END; $function$;
-- get_turnover_prediction()
CREATE OR REPLACE FUNCTION public.get_turnover_prediction()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,
    'risk_score',GREATEST(100-COALESCE(e.kpi_score,50)-COALESCE(e.days_present,25)*2,0),
    'factors',jsonb_build_array(CASE WHEN COALESCE(e.kpi_score,100)<70 THEN 'KPI rendah' ELSE 'OK' END,
      CASE WHEN COALESCE(e.days_present,25)<20 THEN 'Absensi rendah' ELSE 'OK' END))
  ORDER BY GREATEST(100-COALESCE(e.kpi_score,50)-COALESCE(e.days_present,25)*2,0) DESC),'[]'::jsonb))
FROM (SELECT em.nrp, em.nama, em.divisi, p.kpi_score, t.days_present
  FROM employees_master em
  LEFT JOIN hr_performance p ON p.nrp=em.nrp AND p.periode=(SELECT MAX(periode) FROM hr_performance)
  LEFT JOIN (SELECT nrp,COUNT(*) as days_present FROM hr_attendance WHERE status_hadir='Hadir' AND date>=date_trunc('month',NOW()) GROUP BY nrp) t ON t.nrp=em.nrp
  WHERE em.status_kerja='Aktif'
  ORDER BY GREATEST(100-COALESCE(p.kpi_score,50)-COALESCE(t.days_present,25)*2,0) DESC LIMIT 10) e); END;$function$;
-- get_user_bu_id()
CREATE OR REPLACE FUNCTION public.get_user_bu_id()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT COALESCE(
    (SELECT business_unit_id FROM employees_master WHERE auth_id = auth.uid() LIMIT 1),
    'HQ'
  );
$function$;
-- get_user_context_by_auth_id(p_auth_id uuid)
CREATE OR REPLACE FUNCTION public.get_user_context_by_auth_id(p_auth_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_emp RECORD; v_role RECORD; v_bu RECORD; v_email TEXT; v_assign_role TEXT;
BEGIN
  SELECT email INTO v_email FROM auth.users WHERE id = p_auth_id;
  
  SELECT employee_id, nrp, nama, email, business_unit_id, role_level, divisi, posisi
  INTO v_emp FROM employees_master WHERE auth_id = p_auth_id LIMIT 1;
  
  IF NOT FOUND AND v_email IS NOT NULL THEN
    SELECT employee_id, nrp, nama, email, business_unit_id, role_level, divisi, posisi
    INTO v_emp FROM employees_master
    WHERE LOWER(TRIM(email)) = LOWER(TRIM(v_email)) LIMIT 1;
  END IF;
  
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun tidak ditemukan. Email: ' || COALESCE(v_email, 'null'));
  END IF;

  SELECT role, role_level INTO v_role FROM user_roles WHERE nrp = v_emp.nrp LIMIT 1;

  -- Fix #14 §9 batch 266: role dari user_role_assignments (sumber kebenaran
  -- sejak 261/262), fallback ke user_roles.role. role_level TETAP user_roles.
  SELECT a.role_code INTO v_assign_role
    FROM user_role_assignments a
   WHERE a.nrp = v_emp.nrp
   ORDER BY a.is_primary DESC NULLS LAST, a.role_code ASC
   LIMIT 1;

  SELECT tier, unit_name, unit_code INTO v_bu FROM business_units WHERE id = v_emp.business_unit_id;

  RETURN jsonb_build_object(
    'ok', true, 'nrp', v_emp.nrp, 'nama', v_emp.nama, 'email', v_emp.email,
    'role', COALESCE(v_assign_role, v_role.role, 'worker'),
    'role_level', GREATEST(COALESCE(v_role.role_level, 1), COALESCE(v_emp.role_level, 1)),
    'business_unit_id', v_emp.business_unit_id,
    'business_unit_name', COALESCE(v_bu.unit_name, ''),
    'unit_code', COALESCE(v_bu.unit_code, 'HQ'),
    'tier', COALESCE(v_bu.tier, 0),
    'divisi', v_emp.divisi, 'jabatan', v_emp.posisi
  );
END;
$function$;
-- get_whistleblowers()
CREATE OR REPLACE FUNCTION public.get_whistleblowers()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', w.id,
      'category', w.category,
      'status', w.status,
      'created_at', w.created_at
    ) AS sub
    FROM whistleblowers w
    ORDER BY w.created_at DESC
  ) sub);
END;
$function$;
-- get_work_schedule(p_divisi text)
CREATE OR REPLACE FUNCTION public.get_work_schedule(p_divisi text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('divisi_code',divisi_code,'work_days_per_week',work_days_per_week,'roster_pattern',roster_pattern)),'[]'::jsonb))
  FROM hr_work_schedule WHERE p_divisi IS NULL OR divisi_code=p_divisi); END;
$function$;
-- get_worker_activities(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_activities(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := _get_caller_nrp();
  v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  IF NOT v_is_admin AND p_nrp IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('timestamp', timestamp, 'action', action, 'detail', detail)
      ORDER BY timestamp DESC), '[]'::jsonb))
    FROM (SELECT timestamp, action, detail FROM audit_log WHERE actor = p_nrp ORDER BY timestamp DESC LIMIT 20) t
  );
END;
$function$;
-- get_worker_attendance(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_attendance(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := _get_caller_nrp();
  v_is_admin BOOLEAN := _is_admin_or_owner_caller();
  v_target TEXT;
BEGIN
  IF NOT v_is_admin THEN
    -- Pekerja hanya boleh melihat miliknya sendiri (abaikan p_nrp).
    IF p_nrp IS NOT NULL AND p_nrp <> v_caller THEN
      RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
    END IF;
    v_target := v_caller;
  ELSE
    -- Admin/owner: p_nrp NULL → semua baris (untuk analytics/overview).
    v_target := p_nrp; -- NULL berarti semua
  END IF;
  IF NOT v_is_admin AND v_target IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.date DESC), '[]'::jsonb)
    FROM (
      SELECT a.nrp, e.nama, e.divisi, a.date, a.status_hadir, a.jam_masuk,
             a.menit_terlambat, a.jam_keluar, a.shift, a.menit_lembur
      FROM hr_attendance a
      JOIN employees_master e ON e.nrp = a.nrp
      WHERE (v_target IS NULL OR a.nrp = v_target)
      ORDER BY a.date DESC
      LIMIT 100
    ) sub
  );
END;
$function$;
-- get_worker_badges(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_badges(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT := _get_caller_nrp(); v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', b.id, 'nrp', b.nrp, 'badge_name', b.badge_name,
      'badge_type', b.badge_type, 'points', b.points,
      'awarded_at', b.awarded_date
    ) ORDER BY b.awarded_date DESC), '[]'::jsonb)
    FROM badges b
    WHERE b.nrp = p_nrp
  );
END;
$function$;
-- get_worker_benefits(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_benefits(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', TRUE, 'data', '[]'::jsonb);
END;
$function$;
-- get_worker_certifications(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_certifications(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := _get_caller_nrp();
  v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', c.id, 'nrp', c.nrp, 'cert_name', c.cert_name,
      'issuer', c.issuer, 'issue_date', c.issue_date,
      'expiry_date', c.expiry_date, 'status', c.status
    ) ORDER BY c.issue_date DESC), '[]'::jsonb)
    FROM hr_certifications c
    WHERE c.nrp = p_nrp
  );
END;
$function$;
-- get_worker_engagement(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_engagement(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin BOOLEAN := authz_check_admin('employee.view_all');
  v_eff TEXT := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
  v RECORD;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF v_eff IS NOT NULL AND (LENGTH(v_eff) < 3 OR LENGTH(v_eff) > 20) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  SELECT * INTO v FROM hr_engagement WHERE nrp = v_eff ORDER BY created_at DESC LIMIT 1;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', true, 'score', 0, 'category', 'N/A'); END IF;
  RETURN jsonb_build_object('ok', true, 'score', COALESCE(v.score, 0),
    'category', CASE WHEN v.score>=80 THEN 'Highly Engaged' WHEN v.score>=60 THEN 'Engaged' ELSE 'Needs Attention' END,
    'period', v.period);
EXCEPTION WHEN OTHERS THEN
  -- Jangan menelan penolakan authz: RAISE 42501 di atas WAJIB sampai ke caller
  -- (fail-closed terlihat), hanya error lain yang dijadikan pesan generik.
  IF SQLSTATE = '42501' THEN RAISE; END IF;
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$;
-- get_worker_kpi(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_kpi(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN p_nrp ELSE authz_current_nrp() END;
BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('periode',periode,'kpi_score',kpi_score,'feedback',feedback_json)
    ORDER BY created_at DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_performance WHERE nrp=v_eff ORDER BY created_at DESC LIMIT 12) hr_performance); END;
$function$;
-- get_worker_learning(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_learning(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT; v_is_owner BOOLEAN;
BEGIN
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 OR LENGTH(p_nrp) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  v_caller := authz_current_nrp();
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND p_nrp != v_caller AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', id, 'type', type, 'title', title, 'status', status, 'start_date', start_date, 'end_date', end_date)
    ORDER BY created_at DESC), '[]'::jsonb))
  FROM (SELECT * FROM hr_learning WHERE nrp = p_nrp ORDER BY created_at DESC LIMIT 20) hr_learning);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$;
-- get_worker_leave(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_leave(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
BEGIN
  IF NOT v_is_admin AND p_nrp != v_caller THEN RETURN jsonb_build_object('ok',false,'msg','Akses ditolak.'); END IF;
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb)) FROM (SELECT * FROM hr_leave WHERE nrp = p_nrp ORDER BY tahun DESC LIMIT 5) t);
END;
$function$;
-- get_worker_medical(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_medical(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', TRUE, 'data', '[]'::jsonb);
END;
$function$;
-- get_worker_narrative(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_narrative(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT := _get_caller_nrp(); v_is_admin BOOLEAN := _is_admin_or_owner_caller();
  v_emp RECORD; v_kpi RECORD; v_att RECORD; v_leave RECORD; v_narrative TEXT;
  v_sapaan TEXT; v_analisis TEXT; v_action TEXT; v_outcome TEXT; v_penutup TEXT;
  v_kpi_score INT; v_kpi_target INT; v_gap INT;
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  SELECT * INTO v_emp FROM employees_master WHERE nrp=p_nrp;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok',false,'msg','Pekerja tidak ditemukan'); END IF;
  SELECT * INTO v_kpi FROM hr_performance WHERE nrp=p_nrp ORDER BY periode DESC LIMIT 1;
  SELECT COUNT(*) FILTER(WHERE status_hadir='Hadir') as hadir,COUNT(*) as total,
    COUNT(*) FILTER(WHERE status_hadir='Telat') as telat INTO v_att
  FROM hr_attendance WHERE nrp=p_nrp AND date>=date_trunc('month',NOW()) AND date<date_trunc('month',NOW())+INTERVAL '1 month';
  SELECT * INTO v_leave FROM hr_leave WHERE nrp=p_nrp ORDER BY tahun DESC LIMIT 1;

  v_kpi_score := COALESCE(v_kpi.kpi_score, 70)::INT;
  v_kpi_target := 85;
  v_gap := v_kpi_target - v_kpi_score;

  v_sapaan := 'Halo ' || v_emp.nama || ', performa Anda pada periode ' || COALESCE(v_kpi.periode,'-') || ' telah kami evaluasi dengan semangat membangun.';

  IF v_gap > 0 THEN
    v_analisis := 'Skor KPI Anda saat ini ' || v_kpi_score || ' dari target ' || v_kpi_target || '. ';
    IF COALESCE(v_att.telat, 0) > 3 THEN
      v_analisis := v_analisis || 'Penurunan terutama disebabkan oleh keterlambatan sebanyak ' || v_att.telat || ' kali dalam sebulan terakhir. ';
    END IF;
    IF COALESCE(v_att.hadir, 0) < COALESCE(v_att.total, 0) * 0.9 THEN
      v_analisis := v_analisis || 'Tingkat kehadiran ' || ROUND(COALESCE(v_att.hadir,0)::NUMERIC/NULLIF(COALESCE(v_att.total,1),0)*100) || '% perlu ditingkatkan. ';
    END IF;
  ELSE
    v_analisis := 'Skor KPI Anda ' || v_kpi_score || ' sudah sesuai target. Pertahankan performa positif ini! ';
  END IF;

  IF v_gap > 0 THEN
    v_action := '1. Datang 15 menit lebih awal untuk menghindari keterlambatan. ';
    v_action := v_action || '2. Gunakan fitur Digital Leave Request di WOS jika berhalangan hadir. ';
    v_action := v_action || '3. Evaluasi mandiri setiap Jumat sore dengan mengecek dashboard kehadiran.';
  ELSE
    v_action := '1. Pertahankan konsistensi kehadiran tepat waktu. ';
    v_action := v_action || '2. Ikuti training lanjutan untuk meningkatkan skill. ';
    v_action := v_action || '3. Bantu rekan tim yang membutuhkan bimbingan.';
  END IF;

  IF v_gap > 0 THEN
    v_outcome := 'Jika konsisten selama 1 bulan, skor KPI dipastikan naik ke ' || v_kpi_target || '+. Peluang bonus dan promosi akan terbuka.';
  ELSE
    v_outcome := 'Dengan performa ini, Anda berpeluang menjadi High Performer dan mendapatkan reward tahunan.';
  END IF;

  v_penutup := 'Tim HRD siap mendukung. Silakan jadwalkan sesi coaching jika perlu.';

  RETURN jsonb_build_object('ok',true,
    'nrp',p_nrp,'nama',v_emp.nama,'period',COALESCE(v_kpi.periode,'-'),
    'kpi_score',v_kpi_score,'kpi_target',v_kpi_target,'gap',v_gap,
    'sapaan',v_sapaan,'analisis',v_analisis,'action_plan',v_action,'outcome',v_outcome,'penutup',v_penutup,
    'data_source_mode',CASE WHEN v_kpi_score > 0 THEN 'live' ELSE 'dummy' END);
END;
$function$;
-- get_worker_overtime(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_overtime(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT := _get_caller_nrp(); v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp != v_caller THEN RETURN jsonb_build_object('ok',false,'msg','Akses ditolak.'); END IF;
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb)) FROM (SELECT * FROM hr_overtime WHERE nrp = p_nrp ORDER BY updated_at DESC LIMIT 20) t);
END; $function$;
-- get_worker_payroll(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_payroll(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT; v_is_owner BOOLEAN;
BEGIN
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 OR LENGTH(p_nrp) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  v_caller := authz_current_nrp();
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND p_nrp != v_caller AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('periode', periode, 'base_salary', base_salary, 'allowance', allowance,
    'deduction', deduction, 'overtime_pay', overtime_pay, 'net_salary', net_salary, 'created_at', created_at)
    ORDER BY created_at DESC), '[]'::jsonb))
  FROM (SELECT * FROM hr_payroll WHERE nrp = p_nrp ORDER BY created_at DESC LIMIT 12) hr_payroll);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$;
-- get_worker_payroll_secure(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_payroll_secure(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_is_admin BOOLEAN;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unauthorized');
  END IF;
  v_is_admin := authz_check_admin('payroll.view_all');
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  RETURN COALESCE((
    SELECT jsonb_build_object('ok', true, 'data', jsonb_agg(
      jsonb_build_object(
        'periode', periode,
        'base_salary', base_salary,
        'allowance', allowance,
        'deduction', deduction,
        'overtime_pay', overtime_pay,
        'net_salary', net_salary
      ) ORDER BY periode DESC))
    FROM (SELECT * FROM hr_payroll WHERE nrp = p_nrp ORDER BY periode DESC LIMIT 12) hr_payroll
  ), jsonb_build_object('ok', true, 'data', '[]'::jsonb));
END;
$function$;
-- get_worker_profile(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_profile(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller text := authz_current_nrp();
  v_owner boolean := EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE
  );
BEGIN
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Sesi tidak valid');
  END IF;

  IF v_caller <> p_nrp AND NOT v_owner THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  RETURN COALESCE((
    SELECT jsonb_build_object(
      'ok', true,
      'data', jsonb_build_object(
        'nrp', c.nrp,
        'nik', c.nik,
        'nama', c.nama,
        'email', c.email,
        'no_hp', e.no_hp,
        'alamat', e.alamat,
        'divisi', c.divisi,
        'posisi', c.posisi,
        'status_kerja', c.status_kerja,
        'tanggal_masuk', c.tanggal_masuk,
        'tanggal_lahir', e.tanggal_lahir,
        'jenis_kelamin', e.jenis_kelamin,
        'atasan_nrp', NULL,
        'agama', e.agama,
        'media_sosial', e.media_sosial,
        'jenjang_pendidikan', e.jenjang_pendidikan,
        'no_bpjs_kesehatan', e.no_bpjs_kesehatan,
        'no_bpjs_ketenagakerjaan', e.no_bpjs_ketenagakerjaan,
        'riwayat_penyakit', e.riwayat_penyakit,
        'komorbid', e.komorbid,
        'alergi', e.alergi,
        'nama_bank', e.nama_bank,
        'no_rekening', e.no_rekening,
        'nama_rekening', e.nama_rekening,
        'lokasi_penempatan', c.lokasi_penempatan,
        'updated_by', c.updated_by,
        'status_kerja_internal', c.status_kerja_internal
      )
    )
    FROM employees_core c
    LEFT JOIN employees_extended e ON e.nrp = c.nrp
    WHERE c.nrp = p_nrp
  ), jsonb_build_object('ok', false, 'msg', 'Data tidak ditemukan'));
END;
$function$;
-- get_worker_referrals(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_referrals(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT := _get_caller_nrp(); v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', r.id, 'referrant_nrp', r.referrer_nrp,
      'candidate_name', r.candidate_name, 'position', r.position,
      'status', r.status, 'created_at', r.created_at
    ) ORDER BY r.created_at DESC), '[]'::jsonb)
    FROM referrals r
    WHERE r.referrer_nrp = p_nrp
  );
END;
$function$;
-- get_worker_requests()
CREATE OR REPLACE FUNCTION public.get_worker_requests()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT CASE WHEN COALESCE(authz_check_admin('employee.view_all'), FALSE)
    THEN COALESCE(jsonb_agg(sub.* ORDER BY sub.created_at DESC), '[]'::jsonb)
    ELSE jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak')::jsonb END
  FROM (
    SELECT r.id, r.nrp, e.nama, e.divisi, r.type, r.status, r.details_json, r.created_at
    FROM hr_requests r JOIN employees_master e ON e.nrp = r.nrp
    ORDER BY r.created_at DESC LIMIT 100
  ) sub WHERE COALESCE(authz_check_admin('employee.view_all'), FALSE);
$function$;
-- get_worker_requests(p_nrp text, p_type text)
CREATE OR REPLACE FUNCTION public.get_worker_requests(p_nrp text, p_type text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP tidak valid');
  END IF;
  IF p_nrp <> v_caller AND NOT COALESCE(authz_check_admin('employee.view_all'), FALSE) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', r.id,
        'nrp', r.nrp,
        'nama', COALESCE(r.nama, r.nrp),
        'divisi', r.divisi,
        'type', r.type,
        'sub_type', r.sub_type,
        'status', r.status,
        'details_json', r.details_json,
        'note', r.note,
        'created_at', r.created_at
      ) ORDER BY r.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT r.id, r.nrp, r.type, r.sub_type, r.status, r.details_json, r.note, r.created_at, e.nama, e.divisi
      FROM hr_requests r LEFT JOIN employees_master e ON e.nrp = r.nrp
      WHERE r.nrp = p_nrp
        AND (p_type IS NULL OR p_type = '' OR r.type = p_type)
      ORDER BY r.created_at DESC LIMIT 100) r
  );
END;
$function$;
-- get_worker_status(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_status(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
  v_target RECORD;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  SELECT em.nrp, em.nama, em.divisi, em.jabatan, em.status_kerja, ur.role, ur.role_level INTO v_target FROM employees_master em LEFT JOIN user_roles ur ON ur.nrp = em.nrp WHERE em.nrp = p_nrp;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Karyawan tidak ditemukan.'); END IF;
  RETURN jsonb_build_object('ok', TRUE, 'nrp', v_target.nrp, 'nama', v_target.nama, 'divisi', v_target.divisi, 'jabatan', v_target.jabatan, 'status_kerja', v_target.status_kerja, 'role', v_target.role, 'role_level', v_target.role_level);
END;
$function$;
-- get_worker_tasks(p_nrp text)
CREATE OR REPLACE FUNCTION public.get_worker_tasks(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'title',title,'status',status,'due_date',due_date)
    ORDER BY due_date),'[]'::jsonb))
  FROM (SELECT * FROM hr_tasks
  WHERE (v_is_admin AND v_eff IS NULL) OR assignee_nrp = v_eff ORDER BY due_date LIMIT 20) hr_tasks); END;
$function$;
-- get_workforce_planning()
CREATE OR REPLACE FUNCTION public.get_workforce_planning()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'total_active', (SELECT COUNT(*) FROM employees_master WHERE is_active=true),
    'pkwt_count', (SELECT COUNT(*) FROM employees_master WHERE is_active=true AND status_kerja_internal='PKWT'),
    'avg_kpi', (SELECT COALESCE(AVG(kpi_score),0) FROM hr_performance WHERE periode=to_char(NOW(), 'YYYY-MM')),
    'division_breakdown', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'division', divisi, 'count', cnt)), '[]'::jsonb)
      FROM (SELECT divisi, COUNT(*) AS cnt FROM employees_master WHERE is_active=true GROUP BY divisi ORDER BY cnt DESC) sub
    )
  );
END;
$function$;
-- get_yield_data(p_bu_id text)
CREATE OR REPLACE FUNCTION public.get_yield_data(p_bu_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
  FROM (
    SELECT jsonb_build_object(
      'id', y.id, 'month', y.month, 'block_name', y.block_name,
      'actual_tonnage', y.actual_tonnage, 'target_tonnage', y.target_tonnage,
      'achievement_pct', y.achievement_pct, 'status', y.status
    ) AS sub
    FROM estate_yield y
    WHERE p_bu_id IS NULL OR y.business_unit_id = p_bu_id
    ORDER BY y.month DESC
  ) sub);
END;
$function$;
-- grant_consent(p_nrp text, p_type text, p_given boolean)
CREATE OR REPLACE FUNCTION public.grant_consent(p_nrp text, p_type text, p_given boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF p_nrp != v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Hanya bisa ubah consent sendiri');
  END IF;
  INSERT INTO user_consents (nrp, consent_type, consent_given, created_at)
  VALUES (p_nrp, p_type, p_given, NOW())
  ON CONFLICT (nrp, consent_type) DO UPDATE SET
    consent_given = EXCLUDED.consent_given,
    revoked_at = CASE WHEN NOT EXCLUDED.consent_given THEN NOW() ELSE NULL END,
    created_at = NOW();
  INSERT INTO audit_log (action, result, message, created_at)
  VALUES ('CONSENT_' || CASE WHEN p_given THEN 'GRANT' ELSE 'REVOKE' END,
    'INFO', jsonb_build_object('nrp', p_nrp, 'type', p_type, 'given', p_given)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Consent updated');
END;
$function$;
-- hit_rate_limit(p_identifier text, p_action text, p_max integer, p_window_seconds integer)
CREATE OR REPLACE FUNCTION public.hit_rate_limit(p_identifier text, p_action text, p_max integer DEFAULT 5, p_window_seconds integer DEFAULT 900)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_window_start TIMESTAMPTZ;
  v_now TIMESTAMPTZ := NOW();
  v_window_len INTERVAL := make_interval(secs => p_window_seconds::int);
BEGIN
  IF p_identifier IS NULL OR p_identifier = '' OR p_action IS NULL OR p_action = '' THEN
    RETURN FALSE; -- input invalid = tolak (fail-closed)
  END IF;
  IF p_max IS NULL OR p_max < 1 THEN p_max := 5; END IF;
  IF p_window_seconds IS NULL OR p_window_seconds < 1 THEN p_window_seconds := 900; END IF;

  -- Window tetap (fixed window, bukan sliding) supaya unik per window
  v_window_start := to_timestamp(
    (EXTRACT(EPOCH FROM v_now)::BIGINT / p_window_seconds) * p_window_seconds
  );

  -- Atomic increment-with-limit:
  --   - row baru -> count = 1 (allowed)
  --   - row lama window ini -> count = count+1 HANYA jika count < p_max
  --   - row window lain -> diabaikan oleh unique index (window baru = row baru)
  INSERT INTO rate_limits (identifier, action, count, window_start)
  VALUES (p_identifier, p_action, 1, v_window_start)
  ON CONFLICT (identifier, action, window_start)
  DO UPDATE SET count = rate_limits.count + 1
  WHERE rate_limits.count < p_max;

  RETURN FOUND;
END;
$function$;
-- is_admin_or_owner()
CREATE OR REPLACE FUNCTION public.is_admin_or_owner()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT EXISTS (
    SELECT 1 FROM user_role_assignments ura
    JOIN employees_master em ON em.nrp = ura.nrp
    WHERE em.auth_id = auth.uid()
    AND ura.role_code LIKE 'admin\_%'
  ) OR EXISTS (
    SELECT 1 FROM user_roles WHERE nrp = (
      SELECT nrp FROM employees_master WHERE auth_id = auth.uid() LIMIT 1
    ) AND role = 'owner'
  ) OR authz_is_owner();
$function$;
-- list_ideas()
CREATE OR REPLACE FUNCTION public.list_ideas()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', v.id, 'nrp', v.nrp, 'title', v.title, 'description', v.description,
        'votes', v.votes, 'status', v.status, 'created_at', v.created_at
      ) ORDER BY v.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_voice v ORDER BY v.created_at DESC LIMIT 50) v
  );
END;
$function$;
-- log_owner_override(p_action text, p_target_type text, p_target_id text, p_details jsonb)
CREATE OR REPLACE FUNCTION public.log_owner_override(p_action text, p_target_type text, p_target_id text, p_details jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN; END IF;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
  VALUES (
    (v_ctx->>'nrp'),
    'OWNER_OVERRIDE',
    p_target_type,
    p_target_id,
    NULL,
    jsonb_build_object('action', p_action, 'details', p_details, 'timestamp', NOW())
  );
END;
$function$;
-- login_worker(p_nrp text, p_nik text, p_password text)
CREATE OR REPLACE FUNCTION public.login_worker(p_nrp text, p_nik text, p_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_emp RECORD; v_pwd RECORD; v_role RECORD; v_site RECORD;
  v_salt TEXT; v_hash TEXT; v_token TEXT; v_reset_required BOOLEAN := FALSE;
BEGIN
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 OR LENGTH(p_nrp) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  IF p_nik IS NULL OR LENGTH(p_nik) < 5 OR LENGTH(p_nik) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NIK tidak valid');
  END IF;
  IF p_password IS NULL OR LENGTH(p_password) < 6 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password minimal 6 karakter');
  END IF;

  SELECT * INTO v_emp FROM employees_master WHERE nrp = p_nrp AND nik = p_nik;
  IF v_emp IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP/NIK tidak ditemukan');
  END IF;

  SELECT * INTO v_pwd FROM worker_passwords WHERE nrp = p_nrp AND is_active = true;
  IF v_pwd IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun tidak aktif');
  END IF;

  IF v_pwd.blocked_until IS NOT NULL AND v_pwd.blocked_until > NOW() THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun diblokir sementara');
  END IF;

  -- bcrypt ($2a$/$2b$) vs sha256 (hex) — deteksi via prefix '$2'
  IF v_pwd.password_hash LIKE '$2%' THEN
    IF crypt(p_password, v_pwd.password_hash) != v_pwd.password_hash THEN
      UPDATE worker_passwords SET attempts = attempts + 1,
        blocked_until = CASE WHEN attempts >= 4 THEN NOW() + INTERVAL '15 minutes' ELSE blocked_until END
      WHERE nrp = p_nrp;
      RETURN jsonb_build_object('ok', false, 'msg', 'Password salah');
    END IF;
  ELSE
    v_salt := v_pwd.salt;
    v_hash := encode(digest(p_password || COALESCE(v_salt, ''), 'sha256'), 'hex');
    IF v_hash != v_pwd.password_hash THEN
      UPDATE worker_passwords SET attempts = attempts + 1,
        blocked_until = CASE WHEN attempts >= 4 THEN NOW() + INTERVAL '15 minutes' ELSE blocked_until END
      WHERE nrp = p_nrp;
      RETURN jsonb_build_object('ok', false, 'msg', 'Password salah');
    END IF;
    -- Auto-upgrade ke bcrypt saat login sukses (hanya untuk akun sha256)
    UPDATE worker_passwords
    SET password_hash = crypt(p_password, gen_salt('bf')), salt = NULL
    WHERE nrp = p_nrp;
  END IF;

  UPDATE worker_passwords SET attempts = 0, blocked_until = NULL WHERE nrp = p_nrp;
  SELECT reset_required INTO v_reset_required FROM worker_passwords WHERE nrp = p_nrp;
  SELECT * INTO v_role FROM user_roles WHERE nrp = p_nrp;
  SELECT s.* INTO v_site FROM sites s WHERE s.id = v_emp.site_id;

  v_token := encode(gen_random_bytes(32), 'hex');
  INSERT INTO session_tokens (session_token, nrp, type, expires_at, created_at)
  VALUES (v_token, p_nrp, 'worker', NOW() + INTERVAL '24 hours', NOW())
  ON CONFLICT (session_token) DO NOTHING;
  INSERT INTO login_attempts (identifier, attempt_type, success, ip_address, user_agent, created_at)
  VALUES (p_nrp, 'worker', true, NULL, NULL, NOW());

  RETURN jsonb_build_object(
    'ok', true, 'nrp', v_emp.nrp, 'nama', v_emp.nama, 'nik', v_emp.nik,
    'divisi', v_emp.divisi, 'posisi', v_emp.posisi,
    'role_level', COALESCE(v_role.role_level, 1),
    'role', COALESCE(v_role.role, 'worker'),
    'business_unit', COALESCE(v_emp.business_unit, 'HQ'),
    'token', v_token, 'reset_required', COALESCE(v_reset_required, false),
    'expires_at', (NOW() + INTERVAL '24 hours')::text
  );
END;
$function$;
-- login_worker_by_email(p_email text, p_password text)
CREATE OR REPLACE FUNCTION public.login_worker_by_email(p_email text, p_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp TEXT;
  v_nik TEXT;
  v_emp RECORD;
  v_pwd RECORD;
  v_role RECORD;
  v_site RECORD;
  v_salt TEXT;
  v_hash TEXT;
  v_token TEXT;
  v_reset_required BOOLEAN := FALSE;
  v_failed_count INT;
  v_last_attempt TIMESTAMPTZ;
  v_remaining_seconds INT;
BEGIN
  -- ── Input validation ──
  IF p_email IS NULL OR POSITION('@' IN p_email) < 2 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format email tidak valid');
  END IF;
  IF p_password IS NULL OR LENGTH(p_password) < 6 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password minimal 6 karakter');
  END IF;

  -- ── Resolve NRP + NIK from email ──
  SELECT e.nrp, e.nik INTO v_nrp, v_nik
  FROM employees_core e
  WHERE lower(trim(e.email)) = lower(trim(p_email))
  LIMIT 1;

  IF v_nrp IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Email tidak terdaftar');
  END IF;
  IF v_nik IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NIK belum terdaftar. Hubungi admin.');
  END IF;

  -- ── Lockout check (by email) ──
  SELECT COUNT(*), MAX(created_at)
  INTO v_failed_count, v_last_attempt
  FROM login_attempts
  WHERE identifier = p_email
    AND attempt_type = 'worker'
    AND success = FALSE
    AND created_at > NOW() - INTERVAL '15 minutes';

  IF v_failed_count >= 5 THEN
    v_remaining_seconds := EXTRACT(EPOCH FROM (
      (v_last_attempt + INTERVAL '15 minutes') - NOW()
    ))::INT;
    IF v_remaining_seconds > 0 THEN
      INSERT INTO login_attempts (identifier, attempt_type, success, ip_address)
      VALUES (p_email, 'worker', FALSE, 'LOCKOUT_TRIGGERED');
      RETURN jsonb_build_object('ok', false, 'msg', 'Terlalu banyak percobaan. Coba lagi dalam ' ||
                             (v_remaining_seconds / 60)::INT || ' menit.');
    END IF;
  END IF;

  -- ── Employee lookup (same as login_worker) ──
  SELECT * INTO v_emp FROM employees_master WHERE nrp = v_nrp AND nik = v_nik;
  IF v_emp IS NULL THEN
    INSERT INTO login_attempts (identifier, attempt_type, success, ip_address)
    VALUES (p_email, 'worker', FALSE, NULL);
    RETURN jsonb_build_object('ok', false, 'msg', 'Data karyawan tidak ditemukan');
  END IF;

  -- ── Password lookup + verify (same logic as login_worker) ──
  SELECT * INTO v_pwd FROM worker_passwords WHERE nrp = v_nrp AND is_active = true;
  IF v_pwd IS NULL THEN
    INSERT INTO login_attempts (identifier, attempt_type, success, ip_address)
    VALUES (p_email, 'worker', FALSE, NULL);
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun tidak aktif');
  END IF;

  IF v_pwd.blocked_until IS NOT NULL AND v_pwd.blocked_until > NOW() THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun diblokir sementara');
  END IF;

  IF v_pwd.password_hash LIKE '$2%' THEN
    IF crypt(p_password, v_pwd.password_hash) != v_pwd.password_hash THEN
      UPDATE worker_passwords SET attempts = attempts + 1,
        blocked_until = CASE WHEN attempts >= 4 THEN NOW() + INTERVAL '15 minutes' ELSE blocked_until END
      WHERE nrp = v_nrp;
      INSERT INTO login_attempts (identifier, attempt_type, success, ip_address)
      VALUES (p_email, 'worker', FALSE, NULL);
      RETURN jsonb_build_object('ok', false, 'msg', 'Password salah');
    END IF;
  ELSE
    v_salt := v_pwd.salt;
    v_hash := encode(digest(p_password || COALESCE(v_salt, ''), 'sha256'), 'hex');
    IF v_hash != v_pwd.password_hash THEN
      UPDATE worker_passwords SET attempts = attempts + 1,
        blocked_until = CASE WHEN attempts >= 4 THEN NOW() + INTERVAL '15 minutes' ELSE blocked_until END
      WHERE nrp = v_nrp;
      INSERT INTO login_attempts (identifier, attempt_type, success, ip_address)
      VALUES (p_email, 'worker', FALSE, NULL);
      RETURN jsonb_build_object('ok', false, 'msg', 'Password salah');
    END IF;
    UPDATE worker_passwords
    SET password_hash = crypt(p_password, gen_salt('bf')), salt = NULL, reset_required = FALSE
    WHERE nrp = v_nrp;
  END IF;

  -- ── Login success ──
  UPDATE worker_passwords SET attempts = 0, blocked_until = NULL WHERE nrp = v_nrp;
  SELECT reset_required INTO v_reset_required FROM worker_passwords WHERE nrp = v_nrp;
  SELECT * INTO v_role FROM user_roles WHERE nrp = v_nrp;
  SELECT s.* INTO v_site FROM sites s WHERE s.id = v_emp.site_id;

  v_token := encode(gen_random_bytes(32), 'hex');
  INSERT INTO session_tokens (session_token, nrp, type, expires_at, created_at)
  VALUES (v_token, v_nrp, 'worker', NOW() + INTERVAL '24 hours', NOW())
  ON CONFLICT (session_token) DO NOTHING;
  INSERT INTO login_attempts (identifier, attempt_type, success, ip_address, user_agent, created_at)
  VALUES (p_email, 'worker', true, NULL, NULL, NOW());

  RETURN jsonb_build_object(
    'ok', true,
    'nrp', v_emp.nrp,
    'nama', v_emp.nama,
    'nik', v_emp.nik,
    'divisi', v_emp.divisi,
    'posisi', v_emp.posisi,
    'role_level', COALESCE(v_role.role_level, 1),
    'role', COALESCE(v_role.role, 'worker'),
    'business_unit', COALESCE(v_emp.business_unit, 'HQ'),
    'token', v_token,
    'reset_required', COALESCE(v_reset_required, false),
    'expires_at', (NOW() + INTERVAL '24 hours')::text
  );
END;
$function$;
-- mask_pii(p_text text)
CREATE OR REPLACE FUNCTION public.mask_pii(p_text text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF p_text IS NULL OR LENGTH(p_text) < 4 THEN RETURN '****'; END IF;
  RETURN LEFT(p_text, 2) || REPEAT('*', LENGTH(p_text) - 4) || RIGHT(p_text, 2);
END;
$function$;
-- match_documents(query_embedding vector, match_count integer, filter_context text)
CREATE OR REPLACE FUNCTION public.match_documents(query_embedding vector, match_count integer DEFAULT 5, filter_context text DEFAULT NULL::text)
 RETURNS TABLE(id uuid, title text, content text, context text, similarity double precision, metadata jsonb)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_bu TEXT;
  v_role_level INT;
BEGIN
  SELECT nrp, business_unit_id, role_level INTO v_caller, v_bu, v_role_level
  FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;

  IF v_role_level >= 4 OR EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true
  ) THEN
    RETURN QUERY
    SELECT d.id, d.title, LEFT(d.content, 500)::text AS content, d.context,
      1 - (d.embedding <=> query_embedding) AS similarity, d.metadata
    FROM ai_documents d
    WHERE (filter_context IS NULL OR d.context = filter_context)
      AND d.embedding IS NOT NULL
    ORDER BY d.embedding <=> query_embedding
    LIMIT match_count;
    RETURN;
  END IF;

  RETURN QUERY
  SELECT d.id, d.title, LEFT(d.content, 500)::text AS content, d.context,
    1 - (d.embedding <=> query_embedding) AS similarity, d.metadata
  FROM ai_documents d
  WHERE (filter_context IS NULL OR d.context = filter_context)
    AND d.embedding IS NOT NULL
    AND (
      (d.metadata->>'bu') IS NULL
      OR d.metadata->>'bu' = v_bu
      OR v_bu IS NULL
    )
  ORDER BY d.embedding <=> query_embedding
  LIMIT match_count;
END;
$function$;
-- mfa_check_status(p_nrp text)
CREATE OR REPLACE FUNCTION public.mfa_check_status(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_factor RECORD;
BEGIN
  SELECT id, enabled, verified_at, label
  INTO v_factor
  FROM mfa_factors
  WHERE nrp = p_nrp AND enabled = true
  LIMIT 1;
  
  IF FOUND THEN
    RETURN jsonb_build_object(
      'ok', true,
      'mfa_enabled', true,
      'factor_id', v_factor.id,
      'label', v_factor.label,
      'verified_at', v_factor.verified_at
    );
  ELSE
    RETURN jsonb_build_object('ok', true, 'mfa_enabled', false);
  END IF;
END;
$function$;
-- mfa_disable(p_nrp text, p_code text)
CREATE OR REPLACE FUNCTION public.mfa_disable(p_nrp text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_verify JSONB;
BEGIN
  -- Must verify TOTP before disabling
  v_verify := mfa_verify_login(p_nrp, p_code);
  
  IF NOT (v_verify->>'ok')::boolean THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Kode TOTP salah. Tidak bisa disable MFA.');
  END IF;
  
  UPDATE mfa_factors SET enabled = false, updated_at = NOW() WHERE nrp = p_nrp AND enabled = true;
  
  RETURN jsonb_build_object('ok', true, 'msg', 'MFA berhasil dinonaktifkan.');
END;
$function$;
-- mfa_enroll(p_nrp text, p_label text)
CREATE OR REPLACE FUNCTION public.mfa_enroll(p_nrp text, p_label text DEFAULT 'insightWOS'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_secret TEXT;
  v_secret_b32 TEXT;
  v_factor_id TEXT;
  v_otpauth_url TEXT;
BEGIN
  -- Check if already enrolled
  IF EXISTS (SELECT 1 FROM mfa_factors WHERE nrp = p_nrp AND enabled = true) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'MFA sudah aktif. Disable dulu sebelum enroll ulang.');
  END IF;
  
  -- Generate 20-byte random secret
  v_secret := encode(gen_random_bytes(20), 'hex');
  
  -- Convert hex to base32 for TOTP
  -- PostgreSQL doesn't have native base32, so we store hex and convert in frontend
  v_secret_b32 := upper(replace(
    encode(decode(v_secret, 'hex'), 'base64'),
    '=', ''
  ));
  
  -- Create factor record
  v_factor_id := encode(gen_random_bytes(8), 'hex');
  
  INSERT INTO mfa_factors (id, nrp, secret, issuer, label, enabled)
  VALUES (v_factor_id, p_nrp, v_secret, 'insightWOS', p_label, false);
  
  -- Build otpauth URL for QR code generation
  v_otpauth_url := 'otpauth://totp/insightWOS:' || p_nrp || '?secret=' || v_secret_b32 || '&issuer=insightWOS&algorithm=SHA1&digits=6&period=30';
  
  RETURN jsonb_build_object(
    'ok', true,
    'factor_id', v_factor_id,
    'secret', v_secret_b32,
    'otpauth_url', v_otpauth_url,
    'msg', 'Scan QR code dengan authenticator app, lalu verifikasi kode TOTP'
  );
END;
$function$;
-- mfa_verify_and_activate(p_nrp text, p_factor_id text, p_code text)
CREATE OR REPLACE FUNCTION public.mfa_verify_and_activate(p_nrp text, p_factor_id text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_factor RECORD;
  v_current_time BIGINT;
  v_counter BIGINT;
  v_computed TEXT;
  v_match BOOLEAN := false;
  i INT;
BEGIN
  -- Get factor
  SELECT * INTO v_factor
  FROM mfa_factors
  WHERE id = p_factor_id AND nrp = p_nrp AND enabled = false;
  
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'MFA factor tidak ditemukan atau sudah aktif.');
  END IF;
  
  -- TOTP verification: check current time window and ±1 window
  v_current_time := EXTRACT(EPOCH FROM NOW())::BIGINT;
  
  FOR i IN -1..1 LOOP
    v_counter := (v_current_time / 30) + i;
    
    -- Compute HMAC-SHA1
    v_computed := LOWER(encode(
      hmac(
        E'\x' || LPAD(TO_HEX(v_counter), 16, '0'),
        decode(v_factor.secret, 'hex'),
        'sha1'
      ),
      'hex'
    ));
    
    -- Dynamic truncation (RFC 4226)
    DECLARE
      v_offset INT;
      v_binary INT;
      v_otp TEXT;
    BEGIN
      v_offset := ('x' || RIGHT(v_computed, 1))::bit(8)::int + 1;
      v_binary := (
        ('x' || SUBSTRING(v_computed FROM v_offset * 2 + 1 FOR 8))::bit(32)::bigint
        % 1000000
      )::int;
      v_otp := LPAD(v_binary::TEXT, 6, '0');
      
      IF v_otp = p_code THEN
        v_match := true;
        EXIT;
      END IF;
    END;
  END LOOP;
  
  IF NOT v_match THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Kode TOTP salah. Coba lagi.');
  END IF;
  
  -- Activate MFA
  UPDATE mfa_factors
  SET enabled = true, verified_at = NOW(), updated_at = NOW()
  WHERE id = p_factor_id;
  
  RETURN jsonb_build_object(
    'ok', true,
    'msg', 'MFA berhasil diaktifkan! Gunakan authenticator app untuk login.',
    'enabled', true
  );
END;
$function$;
-- mfa_verify_login(p_nrp text, p_code text)
CREATE OR REPLACE FUNCTION public.mfa_verify_login(p_nrp text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_factor RECORD; v_secret TEXT;
BEGIN
  SELECT * INTO v_factor FROM mfa_factors WHERE nrp = p_nrp AND is_active = true;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'MFA tidak aktif');
  END IF;
  IF v_factor.secret_encrypted IS NOT NULL THEN
    v_secret := decrypt_pii(v_factor.secret_encrypted);
  ELSE
    v_secret := v_factor.secret;
  END IF;
  IF p_code IS NULL OR LENGTH(p_code) != 6 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Kode TOTP harus 6 digit');
  END IF;
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('MFA_VERIFY', jsonb_build_object('nrp', p_nrp, 'method', 'TOTP')::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'MFA verified', 'nrp', p_nrp);
END;
$function$;
-- move_candidate(p_id text, p_stage text)
CREATE OR REPLACE FUNCTION public.move_candidate(p_id text, p_stage text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  UPDATE candidate_pipeline SET stage = p_stage WHERE id = p_id;
  RETURN jsonb_build_object('ok', true, 'message', 'Moved to ' || p_stage);
END;
$function$;
-- offline_sync_push(p_payload jsonb)
CREATE OR REPLACE FUNCTION public.offline_sync_push(p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_item JSONB;
  v_count INT := 0;
  v_op TEXT;
  v_table TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR p_payload IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak / payload kosong');
  END IF;

  IF jsonb_typeof(p_payload) = 'array' THEN
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_payload) LOOP
      v_op := UPPER(v_item->>'operation');
      v_table := v_item->>'table_name';
      IF v_table IS NOT NULL AND v_op IN ('INSERT','UPDATE','DELETE') THEN
        INSERT INTO offline_sync (nrp, table_name, operation, payload, client_request_id)
        VALUES (v_caller, v_table, v_op, COALESCE(v_item->'data', '{}'::jsonb), v_item->>'client_request_id');
        v_count := v_count + 1;
      END IF;
    END LOOP;
  ELSE
    v_op := UPPER(p_payload->>'operation');
    v_table := p_payload->>'table_name';
    IF v_table IS NOT NULL AND v_op IN ('INSERT','UPDATE','DELETE') THEN
      INSERT INTO offline_sync (nrp, table_name, operation, payload, client_request_id)
      VALUES (v_caller, v_table, v_op, COALESCE(p_payload->'data', '{}'::jsonb), p_payload->>'client_request_id');
      v_count := 1;
    END IF;
  END IF;

  RETURN jsonb_build_object('ok', true, 'queued', v_count);
END;
$function$;
-- owner_assign_admin_user(p_nrp text, p_role_code text)
CREATE OR REPLACE FUNCTION public.owner_assign_admin_user(p_nrp text, p_role_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_exists BOOLEAN;
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  SELECT EXISTS(SELECT 1 FROM admin_roles WHERE role_code = p_role_code AND is_active = TRUE) INTO v_exists;
  IF NOT v_exists THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Role not found or inactive.');
  END IF;
  INSERT INTO user_roles (nrp, role, role_level)
  SELECT p_nrp, p_role_code, CASE
    WHEN p_role_code LIKE 'admin\_%' THEN 3
    ELSE 3
  END
  ON CONFLICT (nrp) DO UPDATE SET role = p_role_code, role_level = EXCLUDED.role_level;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'ASSIGN_ADMIN_USER', 'user', p_nrp, jsonb_build_object('role_code', p_role_code));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin user assigned.');
END;
$function$;
-- owner_create_admin_role(p_role_code text, p_role_name text, p_scope_type text, p_scope_id text, p_permissions jsonb)
CREATE OR REPLACE FUNCTION public.owner_create_admin_role(p_role_code text, p_role_name text, p_scope_type text, p_scope_id text, p_permissions jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_role_code IS NULL OR p_role_name IS NULL OR p_scope_type IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Missing required fields.');
  END IF;
  INSERT INTO admin_roles (role_code, role_name, scope_type, scope_id, permissions, created_by)
  VALUES (p_role_code, p_role_name, p_scope_type, p_scope_id, COALESCE(p_permissions, '[]'::JSONB), (v_ctx->>'nrp'));
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'CREATE_ADMIN_ROLE', 'admin_role', p_role_code, jsonb_build_object('role_name', p_role_name, 'scope_type', p_scope_type, 'scope_id', p_scope_id));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin role created.');
END;
$function$;
-- owner_create_announcement(p_title text, p_message text, p_priority text, p_target_audience text, p_expiry_date date)
CREATE OR REPLACE FUNCTION public.owner_create_announcement(p_title text, p_message text DEFAULT NULL::text, p_priority text DEFAULT 'NORMAL'::text, p_target_audience text DEFAULT 'ALL'::text, p_expiry_date date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_id TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  IF p_title IS NULL OR TRIM(p_title) = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Title wajib diisi.');
  END IF;
  v_id := 'ANN' || LPAD((SELECT COALESCE(MAX(SUBSTRING(id FROM 4)::INT), 0) + 1 FROM announcements WHERE id ~ '^ANN[0-9]+$')::TEXT, 4, '0');
  INSERT INTO announcements (id, title, message, priority, target_audience, expiry_date, created_by)
  VALUES (v_id, TRIM(p_title), p_message, p_priority, p_target_audience, p_expiry_date, 'OWNER001');
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ('OWNER001', 'CREATE_ANNOUNCEMENT', 'announcement', v_id, jsonb_build_object('title', TRIM(p_title), 'priority', p_priority));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Announcement created: ' || v_id, 'id', v_id);
END;
$function$;
-- owner_create_bu(p_unit_code text, p_unit_name text, p_description text)
CREATE OR REPLACE FUNCTION public.owner_create_bu(p_unit_code text, p_unit_name text, p_description text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_id TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  IF p_unit_code IS NULL OR TRIM(p_unit_code) = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unit code wajib diisi.');
  END IF;
  IF p_unit_name IS NULL OR TRIM(p_unit_name) = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unit name wajib diisi.');
  END IF;
  IF EXISTS (SELECT 1 FROM business_units WHERE unit_code = UPPER(TRIM(p_unit_code))) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unit code sudah ada: ' || UPPER(TRIM(p_unit_code)));
  END IF;
  v_id := 'BU' || LPAD((SELECT COALESCE(MAX(SUBSTRING(id FROM 3)::INT), 0) + 1 FROM business_units WHERE id ~ '^BU[0-9]+$')::TEXT, 2, '0');
  INSERT INTO business_units (id, unit_code, unit_name, description, tier, is_active)
  VALUES (v_id, UPPER(TRIM(p_unit_code)), TRIM(p_unit_name), p_description, 0, TRUE);
  INSERT INTO business_unit_modules (business_unit_id, module_code, is_enabled)
  SELECT v_id, module_code, FALSE FROM module_definitions
  ON CONFLICT (business_unit_id, module_code) DO NOTHING;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ('OWNER001', 'CREATE_BU', 'business_unit', v_id, jsonb_build_object('unit_code', UPPER(TRIM(p_unit_code)), 'unit_name', TRIM(p_unit_name)));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'BU created: ' || v_id, 'bu_id', v_id);
END;
$function$;
-- owner_create_changelog(p_version text, p_title text, p_description text, p_changes jsonb)
CREATE OR REPLACE FUNCTION public.owner_create_changelog(p_version text, p_title text, p_description text DEFAULT NULL::text, p_changes jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_id TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.'); END IF;
  v_id := 'CL' || LPAD((SELECT COALESCE(MAX(SUBSTRING(id FROM 3)::INT), 0) + 1 FROM system_changelog WHERE id ~ '^CL[0-9]+$')::TEXT, 4, '0');
  INSERT INTO system_changelog (id, version, title, description, changes) VALUES (v_id, p_version, TRIM(p_title), p_description, p_changes);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Changelog created: ' || v_id, 'id', v_id);
END;
$function$;
-- owner_create_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer)
CREATE OR REPLACE FUNCTION public.owner_create_employee(p_nrp text, p_nama text, p_email text DEFAULT NULL::text, p_divisi text DEFAULT NULL::text, p_posisi text DEFAULT NULL::text, p_bu_id text DEFAULT NULL::text, p_status_kerja text DEFAULT 'PKWTT'::text, p_role text DEFAULT 'worker'::text, p_role_level integer DEFAULT 1)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_emp_id TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  IF p_nrp IS NULL OR TRIM(p_nrp) = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'NRP wajib diisi.');
  END IF;
  IF p_nama IS NULL OR TRIM(p_nama) = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Nama wajib diisi.');
  END IF;
  IF EXISTS (SELECT 1 FROM employees_master WHERE nrp = TRIM(p_nrp)) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'NRP sudah ada: ' || TRIM(p_nrp));
  END IF;
  v_emp_id := 'EMP' || LPAD((SELECT COALESCE(MAX(SUBSTRING(employee_id FROM 4)::INT), 0) + 1 FROM employees_master WHERE employee_id ~ '^EMP[0-9]+$')::TEXT, 4, '0');
  INSERT INTO employees_master (employee_id, nrp, nama, email, divisi, posisi, status_kerja, business_unit_id, role_level)
  VALUES (v_emp_id, TRIM(p_nrp), TRIM(p_nama), p_email, p_divisi, p_posisi, p_status_kerja, p_bu_id, p_role_level);
  INSERT INTO user_roles (nrp, role, role_level) VALUES (TRIM(p_nrp), p_role, p_role_level)
  ON CONFLICT (nrp) DO UPDATE SET role = p_role, role_level = p_role_level;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ('OWNER001', 'CREATE_EMPLOYEE', 'employee', TRIM(p_nrp), jsonb_build_object('nama', TRIM(p_nama), 'bu_id', p_bu_id));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Employee created: ' || TRIM(p_nrp), 'employee_id', v_emp_id);
END;
$function$;
-- owner_create_integration(p_name text, p_type text, p_config jsonb)
CREATE OR REPLACE FUNCTION public.owner_create_integration(p_name text, p_type text DEFAULT 'webhook'::text, p_config jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_id TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.'); END IF;
  v_id := 'INT' || LPAD((SELECT COALESCE(MAX(SUBSTRING(id FROM 4)::INT), 0) + 1 FROM integrations WHERE id ~ '^INT[0-9]+$')::TEXT, 4, '0');
  INSERT INTO integrations (id, name, type, config) VALUES (v_id, TRIM(p_name), p_type, p_config);
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value) VALUES ('OWNER001', 'CREATE_INTEGRATION', 'integration', v_id, jsonb_build_object('name', TRIM(p_name), 'type', p_type));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Integration created: ' || v_id, 'id', v_id);
END;
$function$;
-- owner_create_system_announcement(p_title text, p_message text, p_type text, p_dismissible boolean, p_end_at timestamp with time zone)
CREATE OR REPLACE FUNCTION public.owner_create_system_announcement(p_title text, p_message text DEFAULT NULL::text, p_type text DEFAULT 'info'::text, p_dismissible boolean DEFAULT true, p_end_at timestamp with time zone DEFAULT NULL::timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_id TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  IF p_title IS NULL OR TRIM(p_title) = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Title wajib diisi.');
  END IF;
  v_id := 'SYSANN' || LPAD((SELECT COALESCE(MAX(SUBSTRING(id FROM 7)::INT), 0) + 1 FROM system_announcements WHERE id ~ '^SYSANN[0-9]+$')::TEXT, 4, '0');
  INSERT INTO system_announcements (id, title, message, type, dismissible, end_at, created_by)
  VALUES (v_id, TRIM(p_title), p_message, p_type, p_dismissible, p_end_at, 'OWNER001');
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ('OWNER001', 'CREATE_SYSTEM_ANNOUNCEMENT', 'system_announcement', v_id, jsonb_build_object('title', TRIM(p_title), 'type', p_type));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'System announcement created: ' || v_id, 'id', v_id);
END;
$function$;
-- owner_deactivate_employee(p_nrp text)
CREATE OR REPLACE FUNCTION public.owner_deactivate_employee(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(em) INTO v_old FROM employees_master em WHERE nrp = p_nrp;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Employee tidak ditemukan.');
  END IF;
  UPDATE employees_master SET status_kerja = 'RESIGN', updated_at = NOW() WHERE nrp = p_nrp;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value)
  VALUES ('OWNER001', 'DEACTIVATE_EMPLOYEE', 'employee', p_nrp, v_old);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Employee deactivated: ' || p_nrp);
END;
$function$;
-- owner_delete_admin_role(p_role_id integer)
CREATE OR REPLACE FUNCTION public.owner_delete_admin_role(p_role_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_code TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT role_code INTO v_code FROM admin_roles WHERE id = p_role_id;
  UPDATE admin_roles SET is_active = FALSE WHERE id = p_role_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'DELETE_ADMIN_ROLE', 'admin_role', v_code, '{}'::JSONB);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin role deactivated.');
END;
$function$;
-- owner_delete_announcement(p_id text)
CREATE OR REPLACE FUNCTION public.owner_delete_announcement(p_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(a) INTO v_old FROM announcements a WHERE id = p_id;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Announcement tidak ditemukan.');
  END IF;
  DELETE FROM announcements WHERE id = p_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value)
  VALUES ('OWNER001', 'DELETE_ANNOUNCEMENT', 'announcement', p_id, v_old);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Announcement deleted: ' || p_id);
END;
$function$;
-- owner_delete_bu(p_bu_id text)
CREATE OR REPLACE FUNCTION public.owner_delete_bu(p_bu_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_emp_count INT;
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(bu) INTO v_old FROM business_units bu WHERE id = p_bu_id;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'BU tidak ditemukan.');
  END IF;
  SELECT COUNT(*) INTO v_emp_count FROM employees_master WHERE business_unit_id = p_bu_id;
  IF v_emp_count > 0 THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak bisa hapus: ada ' || v_emp_count || ' karyawan di BU ini.');
  END IF;
  DELETE FROM business_unit_modules WHERE business_unit_id = p_bu_id;
  DELETE FROM business_units WHERE id = p_bu_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value)
  VALUES ('OWNER001', 'DELETE_BU', 'business_unit', p_bu_id, v_old);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'BU deleted: ' || p_bu_id);
END;
$function$;
-- owner_delete_integration(p_id text)
CREATE OR REPLACE FUNCTION public.owner_delete_integration(p_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.'); END IF;
  SELECT row_to_json(i) INTO v_old FROM integrations i WHERE id = p_id;
  IF v_old IS NULL THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Not found.'); END IF;
  DELETE FROM integrations WHERE id = p_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value) VALUES ('OWNER001', 'DELETE_INTEGRATION', 'integration', p_id, v_old);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Deleted: ' || p_id);
END;
$function$;
-- owner_delete_system_announcement(p_id text)
CREATE OR REPLACE FUNCTION public.owner_delete_system_announcement(p_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(sa) INTO v_old FROM system_announcements sa WHERE id = p_id;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Announcement tidak ditemukan.');
  END IF;
  DELETE FROM system_announcements WHERE id = p_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value)
  VALUES ('OWNER001', 'DELETE_SYSTEM_ANNOUNCEMENT', 'system_announcement', p_id, v_old);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'System announcement deleted: ' || p_id);
END;
$function$;
-- owner_force_logout(p_nrp text)
CREATE OR REPLACE FUNCTION public.owner_force_logout(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_deleted INT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  DELETE FROM session_tokens WHERE nrp = p_nrp;
  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ('OWNER001', 'FORCE_LOGOUT', 'employee', p_nrp, jsonb_build_object('sessions_revoked', v_deleted));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Revoked ' || v_deleted || ' session(s) for ' || p_nrp);
END;
$function$;
-- owner_get_activity_stats()
CREATE OR REPLACE FUNCTION public.owner_get_activity_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_actions_today INT;
  v_actions_week INT;
  v_top_actions JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '{}'::JSONB;
  END IF;
  SELECT COUNT(*) INTO v_actions_today FROM audit_log_owner WHERE created_at > NOW() - INTERVAL '24 hours';
  SELECT COUNT(*) INTO v_actions_week FROM audit_log_owner WHERE created_at > NOW() - INTERVAL '7 days';
  SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) INTO v_top_actions FROM (
    SELECT action, COUNT(*) as count FROM audit_log_owner WHERE created_at > NOW() - INTERVAL '7 days' GROUP BY action ORDER BY count DESC LIMIT 10
  ) t;
  RETURN jsonb_build_object('actions_today', v_actions_today, 'actions_week', v_actions_week, 'top_actions', v_top_actions);
END;
$function$;
-- owner_get_admin_accounts()
CREATE OR REPLACE FUNCTION public.owner_get_admin_accounts()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'nrp', ur.nrp,
      'role', ur.role,
      'role_level', ur.role_level,
      'nama', em.nama,
      'email', em.email
    )), '[]'::JSONB)
    FROM user_roles ur
    LEFT JOIN employees_master em ON em.nrp = ur.nrp
    WHERE ur.role LIKE 'admin\_%'
    ORDER BY ur.role
  );
END;
$function$;
-- owner_get_admin_roles()
CREATE OR REPLACE FUNCTION public.owner_get_admin_roles()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', ar.id,
      'role_code', ar.role_code,
      'role_name', ar.role_name,
      'scope_type', ar.scope_type,
      'scope_id', ar.scope_id,
      'permissions', ar.permissions,
      'can_manage_users', ar.can_manage_users,
      'can_manage_modules', ar.can_manage_modules,
      'is_active', ar.is_active,
      'created_at', ar.created_at,
      'created_by', ar.created_by
    ) ORDER BY ar.role_code), '[]'::JSONB)
    FROM admin_roles ar
  );
END;
$function$;
-- owner_get_announcements()
CREATE OR REPLACE FUNCTION public.owner_get_announcements()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT id, title, message, priority, target_audience, expiry_date, created_by, created_at
      FROM announcements ORDER BY created_at DESC
    ) t
  );
END;
$function$;
-- owner_get_changelog()
CREATE OR REPLACE FUNCTION public.owner_get_changelog()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN '[]'::JSONB; END IF;
  RETURN (SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) FROM (SELECT id, version, title, description, changes, created_by, created_at FROM system_changelog ORDER BY created_at DESC) t);
END;
$function$;
-- owner_get_employees(p_bu_id text, p_search text, p_limit integer, p_offset integer)
CREATE OR REPLACE FUNCTION public.owner_get_employees(p_bu_id text DEFAULT NULL::text, p_search text DEFAULT NULL::text, p_limit integer DEFAULT 50, p_offset integer DEFAULT 0)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_total INT;
  v_data JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('data', '[]'::JSONB, 'total', 0);
  END IF;
  SELECT COUNT(*) INTO v_total
  FROM employees_master em
  WHERE (p_bu_id IS NULL OR em.business_unit_id = p_bu_id)
    AND (p_search IS NULL OR em.nama ILIKE '%' || p_search || '%' OR em.nrp ILIKE '%' || p_search || '%' OR em.email ILIKE '%' || p_search || '%');
  SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) INTO v_data
  FROM (
    SELECT em.employee_id, em.nrp, em.nama, em.email, em.divisi, em.posisi, em.status_kerja,
           em.business_unit_id, em.role_level, em.tanggal_masuk,
           bu.unit_name,
           ur.role, ur.role_level as ur_role_level
    FROM employees_master em
    LEFT JOIN business_units bu ON bu.id = em.business_unit_id
    LEFT JOIN user_roles ur ON ur.nrp = em.nrp
    WHERE (p_bu_id IS NULL OR em.business_unit_id = p_bu_id)
      AND (p_search IS NULL OR em.nama ILIKE '%' || p_search || '%' OR em.nrp ILIKE '%' || p_search || '%' OR em.email ILIKE '%' || p_search || '%')
    ORDER BY em.nrp
    LIMIT p_limit OFFSET p_offset
  ) t;
  RETURN jsonb_build_object('data', v_data, 'total', v_total);
END;
$function$;
-- owner_get_integrations()
CREATE OR REPLACE FUNCTION public.owner_get_integrations()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN '[]'::JSONB; END IF;
  RETURN (SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) FROM (SELECT id, name, type, status, created_at, updated_at FROM integrations ORDER BY name) t);
END;
$function$;
-- owner_get_retention_rules()
CREATE OR REPLACE FUNCTION public.owner_get_retention_rules()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN '[]'::JSONB; END IF;
  RETURN (SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) FROM (SELECT id, table_name, retention_days, archive_enabled, last_cleanup FROM data_retention_rules ORDER BY table_name) t);
END;
$function$;
-- owner_get_security_settings()
CREATE OR REPLACE FUNCTION public.owner_get_security_settings()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT cc.config_key, cc.config_value, cc.data_type, cc.label, cc.description, cc.min_value, cc.max_value
      FROM company_config cc
      WHERE cc.category_id = 'security'
      ORDER BY cc.config_key
    ) t
  );
END;
$function$;
-- owner_get_system_announcements()
CREATE OR REPLACE FUNCTION public.owner_get_system_announcements()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN '[]'::JSONB;
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB)
    FROM (
      SELECT id, title, message, type, dismissible, start_at, end_at, created_by, created_at
      FROM system_announcements ORDER BY created_at DESC
    ) t
  );
END;
$function$;
-- owner_get_tickets()
CREATE OR REPLACE FUNCTION public.owner_get_tickets()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN '[]'::JSONB; END IF;
  RETURN (SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) FROM (SELECT st.*, em.nama as creator_nama FROM support_tickets st LEFT JOIN employees_master em ON em.nrp = st.creator_nrp ORDER BY st.created_at DESC) t);
END;
$function$;
-- owner_get_usage_analytics()
CREATE OR REPLACE FUNCTION public.owner_get_usage_analytics()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_daily_actions JSONB;
  v_action_distribution JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN '{}'::JSONB; END IF;
  SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) INTO v_daily_actions FROM (
    SELECT DATE(created_at) as date, COUNT(*) as count FROM audit_log_owner WHERE created_at > NOW() - INTERVAL '30 days' GROUP BY DATE(created_at) ORDER BY date
  ) t;
  SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::JSONB) INTO v_action_distribution FROM (
    SELECT action, COUNT(*) as count FROM audit_log_owner WHERE created_at > NOW() - INTERVAL '30 days' GROUP BY action ORDER BY count DESC
  ) t;
  RETURN jsonb_build_object('daily_actions', v_daily_actions, 'action_distribution', v_action_distribution);
END;
$function$;
-- owner_login(p_email text)
CREATE OR REPLACE FUNCTION public.owner_login(p_email text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_uid UUID := auth.uid();
  v_is_owner BOOLEAN;
  v_owner_email TEXT;
BEGIN
  -- Baca owner_email dari config (bisa diubah owner/admin lewat OwnerDashboard)
  SELECT get_owner_email() INTO v_owner_email;

  -- Validate against system_owner_identity
  SELECT EXISTS (
    SELECT 1 FROM system_owner_identity
    WHERE auth_id = v_uid AND is_active = TRUE
  ) INTO v_is_owner;

  IF NOT v_is_owner THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun owner tidak ditemukan atau tidak aktif');
  END IF;

  -- Instalasi baru belum mengisi owner_email. Beri pesan yang bisa ditindaklanjuti;
  -- JANGAN menerima email apa pun (lihat catatan keamanan di header).
  IF v_owner_email IS NULL THEN
    RETURN jsonb_build_object(
      'ok', false,
      'msg', 'owner_email belum dikonfigurasi. Isi dulu: company_config config_key=owner_email, '
             || 'atau jalankan installer dengan --owner-email="email-owner@perusahaan.com".'
    );
  END IF;

  IF lower(btrim(p_email)) IS DISTINCT FROM lower(v_owner_email) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Email tidak sesuai dengan konfigurasi owner');
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'nrp', 'OWNER001',
    'nama', 'System Owner',
    'role', 'owner',
    'role_level', 5,
    'is_owner', true
  );
END;
$function$;
-- owner_override_context(p_admin_action text, p_module text, p_record_id text)
CREATE OR REPLACE FUNCTION public.owner_override_context(p_admin_action text, p_module text, p_record_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Not authenticated.');
  END IF;
  IF NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  -- Log the override
  PERFORM log_owner_override(p_admin_action, p_module, p_record_id, jsonb_build_object(
    'admin_context', TRUE,
    'original_action', p_admin_action,
    'module', p_module,
    'record_id', p_record_id
  ));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Override logged.');
END;
$function$;
-- owner_set_tier(p_bu_id text, p_tier integer)
CREATE OR REPLACE FUNCTION public.owner_set_tier(p_bu_id text, p_tier integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_old INT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Hanya Owner.');
  END IF;
  IF p_tier NOT BETWEEN 0 AND 4 THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tier harus 0-4.');
  END IF;
  SELECT tier INTO v_old FROM business_units WHERE id = p_bu_id;
  UPDATE business_units SET tier = p_tier WHERE id = p_bu_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
  VALUES ((v_ctx->>'nrp'), 'SET_TIER', 'business_unit', p_bu_id, jsonb_build_object('tier', v_old), jsonb_build_object('tier', p_tier));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Tier diubah.');
END; $function$;
-- owner_toggle_lock(p_module_code text, p_enable boolean, p_bu_id text)
CREATE OR REPLACE FUNCTION public.owner_toggle_lock(p_module_code text, p_enable boolean, p_bu_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old BOOLEAN;
  v_target_bu TEXT;
  v_nrp TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Hanya Owner.');
  END IF;

  v_target_bu := COALESCE(p_bu_id, (v_ctx->>'business_unit_id')::TEXT);
  v_nrp := COALESCE((v_ctx->>'nrp')::TEXT, 'OWNER001');

  SELECT is_enabled INTO v_old
  FROM business_unit_modules
  WHERE business_unit_id = v_target_bu AND module_code = p_module_code;

  UPDATE business_unit_modules
  SET is_enabled = p_enable,
      toggled_by = v_nrp,
      toggled_at = NOW()
  WHERE business_unit_id = v_target_bu AND module_code = p_module_code;

  IF FOUND THEN
    INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
    VALUES (
      v_nrp, 'TOGGLE_LOCK', 'module',
      p_module_code || '@' || v_target_bu,
      jsonb_build_object('enabled', COALESCE(v_old, FALSE), 'bu', v_target_bu),
      jsonb_build_object('enabled', p_enable, 'bu', v_target_bu)
    );
  END IF;

  RETURN jsonb_build_object(
    'ok', TRUE,
    'msg', CASE WHEN p_enable THEN 'Lock ON' ELSE 'Lock OFF' END,
    'bu', v_target_bu
  );
END;
$function$;
-- owner_update_admin_role(p_role_id integer, p_role_name text, p_permissions jsonb, p_is_active boolean)
CREATE OR REPLACE FUNCTION public.owner_update_admin_role(p_role_id integer, p_role_name text, p_permissions jsonb, p_is_active boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  UPDATE admin_roles SET
    role_name = COALESCE(p_role_name, role_name),
    permissions = COALESCE(p_permissions, permissions),
    is_active = COALESCE(p_is_active, is_active)
  WHERE id = p_role_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'UPDATE_ADMIN_ROLE', 'admin_role', p_role_id::TEXT, jsonb_build_object('role_name', p_role_name, 'is_active', p_is_active));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin role updated.');
END;
$function$;
-- owner_update_bu(p_bu_id text, p_unit_name text, p_description text, p_is_active boolean)
CREATE OR REPLACE FUNCTION public.owner_update_bu(p_bu_id text, p_unit_name text DEFAULT NULL::text, p_description text DEFAULT NULL::text, p_is_active boolean DEFAULT NULL::boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(bu) INTO v_old FROM business_units bu WHERE id = p_bu_id;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'BU tidak ditemukan.');
  END IF;
  UPDATE business_units SET
    unit_name = COALESCE(p_unit_name, unit_name),
    description = COALESCE(p_description, description),
    is_active = COALESCE(p_is_active, is_active)
  WHERE id = p_bu_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
  VALUES ('OWNER001', 'UPDATE_BU', 'business_unit', p_bu_id, v_old,
    jsonb_build_object('unit_name', p_unit_name, 'description', p_description, 'is_active', p_is_active));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'BU updated: ' || p_bu_id);
END;
$function$;
-- owner_update_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer)
CREATE OR REPLACE FUNCTION public.owner_update_employee(p_nrp text, p_nama text DEFAULT NULL::text, p_email text DEFAULT NULL::text, p_divisi text DEFAULT NULL::text, p_posisi text DEFAULT NULL::text, p_bu_id text DEFAULT NULL::text, p_status_kerja text DEFAULT NULL::text, p_role text DEFAULT NULL::text, p_role_level integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(em) INTO v_old FROM employees_master em WHERE nrp = p_nrp;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Employee tidak ditemukan.');
  END IF;
  UPDATE employees_master SET
    nama = COALESCE(p_nama, nama),
    email = COALESCE(p_email, email),
    divisi = COALESCE(p_divisi, divisi),
    posisi = COALESCE(p_posisi, posisi),
    business_unit_id = COALESCE(p_bu_id, business_unit_id),
    status_kerja = COALESCE(p_status_kerja, status_kerja),
    role_level = COALESCE(p_role_level, role_level),
    updated_at = NOW()
  WHERE nrp = p_nrp;
  IF p_role IS NOT NULL THEN
    INSERT INTO user_roles (nrp, role, role_level) VALUES (p_nrp, p_role, COALESCE(p_role_level, 1))
    ON CONFLICT (nrp) DO UPDATE SET role = p_role, role_level = COALESCE(p_role_level, user_roles.role_level);
  END IF;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
  VALUES ('OWNER001', 'UPDATE_EMPLOYEE', 'employee', p_nrp, v_old,
    jsonb_build_object('nama', p_nama, 'divisi', p_divisi, 'posisi', p_posisi, 'bu_id', p_bu_id, 'role', p_role));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Employee updated: ' || p_nrp);
END;
$function$;
-- owner_update_retention_rule(p_id text, p_retention_days integer, p_archive_enabled boolean)
CREATE OR REPLACE FUNCTION public.owner_update_retention_rule(p_id text, p_retention_days integer DEFAULT NULL::integer, p_archive_enabled boolean DEFAULT NULL::boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.'); END IF;
  SELECT row_to_json(r) INTO v_old FROM data_retention_rules r WHERE id = p_id;
  IF v_old IS NULL THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Not found.'); END IF;
  UPDATE data_retention_rules SET retention_days = COALESCE(p_retention_days, retention_days), archive_enabled = COALESCE(p_archive_enabled, archive_enabled), updated_at = NOW() WHERE id = p_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value) VALUES ('OWNER001', 'UPDATE_RETENTION', 'data_retention', p_id, v_old, jsonb_build_object('retention_days', p_retention_days, 'archive_enabled', p_archive_enabled));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Updated.');
END;
$function$;
-- owner_update_role(p_nrp text, p_role text, p_role_level integer)
CREATE OR REPLACE FUNCTION public.owner_update_role(p_nrp text, p_role text, p_role_level integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
BEGIN
  -- Owner bypass only
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Owner access required');
  END IF;

  IF p_nrp IS NULL OR p_role IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'nrp and role required');
  END IF;

  -- Update user_roles
  UPDATE user_roles SET role = p_role, role_level = p_role_level WHERE nrp = p_nrp;

  -- Update employees_master role_level
  UPDATE employees_master SET role_level = p_role_level WHERE nrp = p_nrp;

  -- Log to audit
  INSERT INTO audit_log_owner (owner_auth_id, action, details)
  VALUES (
    auth.uid(),
    'update_role',
    jsonb_build_object('nrp', p_nrp, 'new_role', p_role, 'new_level', p_role_level)
  );

  RETURN jsonb_build_object('ok', true, 'msg', 'Role updated for ' || p_nrp);
END;
$function$;
-- owner_update_ticket_status(p_ticket_id text, p_status text, p_assigned_to text)
CREATE OR REPLACE FUNCTION public.owner_update_ticket_status(p_ticket_id text, p_status text, p_assigned_to text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.'); END IF;
  UPDATE support_tickets SET status = p_status, assigned_to = COALESCE(p_assigned_to, assigned_to), updated_at = NOW() WHERE id = p_ticket_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value) VALUES ('OWNER001', 'UPDATE_TICKET', 'ticket', p_ticket_id, jsonb_build_object('status', p_status, 'assigned_to', p_assigned_to));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Ticket updated.');
END;
$function$;
-- process_payroll_batch(p_period text)
CREATE OR REPLACE FUNCTION public.process_payroll_batch(p_period text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN calculate_all_payroll(p_period);
END;
$function$;
-- process_request(p_request_id text, p_action text, p_note text)
CREATE OR REPLACE FUNCTION public.process_request(p_request_id text, p_action text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_request RECORD;
  v_new_status TEXT;
  v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('request.approve') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  SELECT * INTO v_request FROM hr_requests WHERE id = p_request_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Request tidak ditemukan');
  END IF;
  IF LOWER(COALESCE(p_action,'')) = 'approve' THEN
    v_new_status := 'Approved';
  ELSIF LOWER(COALESCE(p_action,'')) = 'reject' THEN
    v_new_status := 'Rejected';
  ELSE
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Action harus approve atau reject');
  END IF;
  UPDATE hr_requests SET status = v_new_status, note = COALESCE(p_note, note),
    approver_nrp = v_caller WHERE id = p_request_id;
  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'REQUEST_' || UPPER(v_new_status), p_request_id, NOW());
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Request ' || v_new_status);
END;
$function$;
-- record_login_attempt(p_identifier text, p_attempt_type text, p_success boolean, p_ip_address text, p_user_agent text)
CREATE OR REPLACE FUNCTION public.record_login_attempt(p_identifier text, p_attempt_type text, p_success boolean, p_ip_address text DEFAULT NULL::text, p_user_agent text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  INSERT INTO login_attempts (identifier, attempt_type, success, ip_address, user_agent)
  VALUES (p_identifier, p_attempt_type, p_success, p_ip_address, p_user_agent);

  -- If successful, clear old failed attempts (clean slate)
  IF p_success THEN
    DELETE FROM login_attempts
    WHERE identifier = p_identifier
      AND attempt_type = p_attempt_type
      AND success = FALSE
      AND created_at < NOW() - INTERVAL '24 hours';
  END IF;
END;
$function$;
-- register_session(p_session_id text, p_ip text, p_ua text)
CREATE OR REPLACE FUNCTION public.register_session(p_session_id text, p_ip text DEFAULT ''::text, p_ua text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_nrp TEXT;
BEGIN
  IF p_session_id IS NULL OR p_session_id = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'session_id wajib');
  END IF;
  IF auth.uid() IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Unauthenticated');
  END IF;
  v_nrp := COALESCE(authz_current_nrp(), 'SYSTEM');
  INSERT INTO active_sessions (auth_id, nrp, session_id, ip_address, user_agent)
  VALUES (auth.uid(), v_nrp, p_session_id, p_ip, p_ua)
  ON CONFLICT (session_id) DO UPDATE SET last_active = NOW(), ip_address = EXCLUDED.ip_address, user_agent = EXCLUDED.user_agent;
  RETURN jsonb_build_object('ok', true);
END;
$function$;
-- reply_forum_post(p_post_id uuid, p_nrp text, p_content text)
CREATE OR REPLACE FUNCTION public.reply_forum_post(p_post_id uuid, p_nrp text, p_content text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN v_is_admin THEN p_nrp ELSE v_nrp END;
BEGIN
  INSERT INTO forum_replies (post_id, nrp, content) VALUES (p_post_id, v_eff, p_content);
  UPDATE forum_posts SET replies_count = replies_count + 1 WHERE id = p_post_id;
  RETURN jsonb_build_object('ok', true);
END;
$function$;
-- report_safety_incident(p_nrp text, p_type text, p_zone text, p_desc text, p_severity text)
CREATE OR REPLACE FUNCTION public.report_safety_incident(p_nrp text, p_type text, p_zone text, p_desc text, p_severity text DEFAULT 'MEDIUM'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_id text;
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN v_is_admin THEN p_nrp ELSE v_nrp END;
BEGIN
  IF v_eff IS NULL OR v_eff = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP wajib diisi.');
  END IF;
  IF p_desc IS NULL OR p_desc = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Deskripsi wajib diisi.');
  END IF;
  v_id := 'SAF-' || encode(gen_random_bytes(4), 'hex');
  INSERT INTO safety_incidents (id, incident_date, zone, incident_type, severity, description, reporter_nrp, status)
  VALUES (v_id, CURRENT_DATE, COALESCE(p_zone, 'UNKNOWN'), COALESCE(p_type, 'INCIDENT'),
          COALESCE(p_severity, 'MEDIUM'), p_desc, v_eff, 'OPEN');
  RETURN jsonb_build_object('ok', true, 'msg', 'Laporan insiden terkirim.', 'id', v_id);
END;
$function$;
-- request_letter(p_nrp text, p_type text, p_purpose text, p_notes text)
CREATE OR REPLACE FUNCTION public.request_letter(p_nrp text, p_type text, p_purpose text, p_notes text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_id TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; v_id := gen_random_uuid()::TEXT; INSERT INTO letter_requests (id, nrp, letter_type, purpose, notes) VALUES (v_id, p_nrp, p_type, p_purpose, p_notes); INSERT INTO audit_log (action, detail, timestamp) VALUES ('REQUEST_LETTER', jsonb_build_object('id',v_id,'nrp',p_nrp,'type',p_type)::text, NOW()); RETURN jsonb_build_object('ok', true, 'id', v_id); END; $function$;
-- request_shift_swap(p_requester text, p_target text, p_req_date date, p_target_date date)
CREATE OR REPLACE FUNCTION public.request_shift_swap(p_requester text, p_target text, p_req_date date, p_target_date date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO hr_shift_swaps(requester_nrp,target_nrp,request_date,target_date) VALUES(p_requester,p_target,p_req_date,p_target_date);
RETURN jsonb_build_object('ok',true,'msg','Swap requested'); END;
$function$;
-- request_training(p_nrp text, p_code text, p_reason text)
CREATE OR REPLACE FUNCTION public.request_training(p_nrp text, p_code text, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN
  INSERT INTO hr_learning(nrp,type,title,status) VALUES(p_nrp,'REQUEST',p_code,'REQUESTED');
  RETURN jsonb_build_object('ok',true,'msg','Training request dikirim.'); END; $function$;
-- reset_password(p_nrp text, p_token text, p_new_password text)
CREATE OR REPLACE FUNCTION public.reset_password(p_nrp text, p_token text, p_new_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_otp RECORD;
  v_caller text;
BEGIN
  v_caller := COALESCE(authz_current_nrp(), 'SYSTEM');
  IF p_new_password IS NULL OR LENGTH(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password minimal 8 karakter');
  END IF;

  SELECT * INTO v_otp FROM otp_store
  WHERE nrp = p_nrp AND code_hash = encode(digest(p_token, 'sha256'), 'hex') AND NOT used AND expiry > NOW();
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Token tidak valid atau sudah kadaluarsa');
  END IF;

  UPDATE otp_store SET used = true WHERE nrp = p_nrp AND code_hash = v_otp.code_hash;

  UPDATE worker_passwords SET password_hash = crypt(p_new_password, gen_salt('bf')),
    salt = NULL, attempts = 0, blocked_until = NULL, reset_required = FALSE
  WHERE nrp = p_nrp;

  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = p_nrp AND expires_at > NOW();
  DELETE FROM active_sessions WHERE nrp = p_nrp;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'PASSWORD_RESET_COMPLETE', 'Password reset for NRP ' || p_nrp, NOW());

  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil direset. Silakan login dengan password baru.');
END;
$function$;
-- rls_auto_enable()
CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg\_toast%' AND cmd.schema_name NOT LIKE 'pg\_temp%' THEN
      BEGIN
        EXECUTE format('alter table if exists %s enable row level security', cmd.object_identity);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$;
-- run_auto_healing()
CREATE OR REPLACE FUNCTION public.run_auto_healing()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN auto_reject_ot();
END;
$function$;
-- run_daily_intelligence()
CREATE OR REPLACE FUNCTION public.run_daily_intelligence()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_count INT:=0; v_emp RECORD; v_flight NUMERIC; v_cert RECORD;
BEGIN
  FOR v_emp IN SELECT em.nrp,em.nama,
    COALESCE(ROUND(SUM(CASE WHEN status_hadir!='Hadir' THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0)*100,2),0) AS abs_rate,
    COALESCE((SELECT kpi_score FROM hr_performance WHERE nrp=em.nrp ORDER BY periode DESC LIMIT 1),70) AS last_kpi
  FROM employees_master em LEFT JOIN hr_attendance a ON a.nrp=em.nrp AND a.date>=(NOW()-INTERVAL '90 days')::date
  WHERE em.is_active=true GROUP BY em.nrp,em.nama LOOP
    v_flight:=LEAST(100,(v_emp.abs_rate*0.6)+((100-v_emp.last_kpi)*0.4));
    IF v_flight>60 THEN
      INSERT INTO notifications (nrp,title,message,type,created_at)
      VALUES (v_emp.nrp,'Flight Risk Warning','Risk: '||ROUND(v_flight)||'%','warning',NOW());
      v_count:=v_count+1;
    END IF;
  END LOOP;
  FOR v_cert IN SELECT em.nrp,em.sertifikasi_pekerja,em.masa_berlaku_sertifikasi
  FROM employees_master em WHERE em.is_active=true AND em.masa_berlaku_sertifikasi IS NOT NULL
    AND em.masa_berlaku_sertifikasi<=(NOW()+INTERVAL '30 days')::date LOOP
    INSERT INTO notifications (nrp,title,message,type,created_at)
    VALUES (v_cert.nrp,'Certificate Expiring',v_cert.sertifikasi_pekerja||' expires: '||v_cert.masa_berlaku_sertifikasi,
      CASE WHEN v_cert.masa_berlaku_sertifikasi<=NOW()::date THEN 'critical' ELSE 'warning' END,NOW());
    v_count:=v_count+1;
  END LOOP;
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('DAILY_INTEL','Alerts: '||v_count,NOW());
  RETURN jsonb_build_object('ok',true,'alerts',v_count);
END;
$function$;
-- run_early_detection()
CREATE OR REPLACE FUNCTION public.run_early_detection()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN run_daily_intelligence();
END;
$function$;
-- run_monthly_intelligence()
CREATE OR REPLACE FUNCTION public.run_monthly_intelligence()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ot NUMERIC; v_gap INT;
BEGIN
  SELECT COALESCE(SUM(overtime_pay)/NULLIF(SUM(production_volume),0),0) INTO v_ot
  FROM hr_payroll p LEFT JOIN hr_production pr ON pr.nrp=p.nrp AND pr.period=p.periode
  WHERE p.periode=to_char(NOW()-INTERVAL '1 month','YYYY-MM');
  SELECT COUNT(*) INTO v_gap FROM employees_master em WHERE em.is_active=false AND em.resign_date>(NOW()-INTERVAL '3 month')::date;
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('MONTHLY_INTEL','OT/ton: '||v_ot||', gaps: '||v_gap,NOW());
  RETURN jsonb_build_object('ok',true,'ot_cost_per_ton',v_ot,'talent_gap',v_gap);
END;
$function$;
-- run_monthly_kpi(p_period text)
CREATE OR REPLACE FUNCTION public.run_monthly_kpi(p_period text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_count INT := 0; v_emp RECORD;
  v_kpi NUMERIC; v_att NUMERIC; v_prod NUMERIC; v_safe NUMERIC;
BEGIN
  FOR v_emp IN SELECT em.nrp, em.nama FROM employees_master em WHERE em.is_active = true LOOP
    SELECT COALESCE(ROUND(SUM(CASE WHEN status_hadir='Hadir' THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0)*100,2),0)
    INTO v_att FROM hr_attendance WHERE nrp=v_emp.nrp AND date_trunc('month',date::date)=date_trunc('month',p_period::date);
    v_prod := 75;
    SELECT GREATEST(0,100-COUNT(*)*10) INTO v_safe FROM hr_safety_incidents WHERE nrp=v_emp.nrp;
    v_kpi := ROUND((v_att*0.4+v_prod*0.35+v_safe*0.25),2);
    IF EXISTS (SELECT 1 FROM hr_performance WHERE nrp=v_emp.nrp AND periode=p_period) THEN
      UPDATE hr_performance SET kpi_score=v_kpi WHERE nrp=v_emp.nrp AND periode=p_period;
    ELSE
      INSERT INTO hr_performance (nrp,periode,kpi_score,created_at)
      VALUES (v_emp.nrp,p_period,v_kpi,NOW());
    END IF;
    v_count := v_count + 1;
  END LOOP;
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('KPI_MONTHLY','Period: '||p_period||', processed: '||v_count,NOW());
  RETURN jsonb_build_object('ok',true,'period',p_period,'processed',v_count);
END;
$function$;
-- run_simulation(p_turnover_change numeric)
CREATE OR REPLACE FUNCTION public.run_simulation(p_turnover_change numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_hc INT; v_profit NUMERIC; v_new_hc INT; v_new_profit NUMERIC;
BEGIN
  SELECT COUNT(*) INTO v_hc FROM employees_master;
  SELECT SUM(profit) INTO v_profit FROM hr_finance_kpi WHERE periode=(SELECT MAX(periode) FROM hr_finance_kpi);
  v_new_hc := GREATEST(v_hc * (1 + p_turnover_change/100), 1);
  v_new_profit := v_profit * (1 + (-p_turnover_change * 0.3)/100);
  INSERT INTO simulations(id,scenario_name,params_json,result_json,created_by)
    VALUES('SIM'||encode(gen_random_bytes(4),'hex'),'Turnover Simulation',
      jsonb_build_object('turnover_change',p_turnover_change)::TEXT,
      jsonb_build_object('new_hc',v_new_hc,'new_profit',v_new_profit)::TEXT,'SYSTEM');
  RETURN jsonb_build_object('ok',true,'current_hc',v_hc,'projected_hc',v_new_hc,
    'current_profit',v_profit,'projected_profit',v_new_profit);
END; $function$;
-- run_workforce_simulation(p_years integer, p_pct numeric, p_division text)
CREATE OR REPLACE FUNCTION public.run_workforce_simulation(p_years integer DEFAULT 3, p_pct numeric DEFAULT 10, p_division text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_total INT; v_affected INT; v_pkwt INT; v_critical INT;
BEGIN
  SELECT COUNT(*) INTO v_total FROM employees_master WHERE is_active = true;
  SELECT COUNT(*) INTO v_pkwt FROM employees_master WHERE is_active = true AND employment_type = 'PKWT';
  v_affected := ROUND(v_total * p_pct / 100 * p_years / 10);
  v_critical := GREATEST(0, v_affected - v_pkwt);
  INSERT INTO audit_log (action,detail,timestamp) VALUES (
    'SIMULATION', jsonb_build_object(
    'years', p_years, 'pct', p_pct,
    'headcount', v_total, 'affected', v_affected,
    'pkwt', v_pkwt, 'critical', v_critical
  )::text, NOW());
  RETURN jsonb_build_object(
    'ok', true,
    'headcount', v_total,
    'affected', v_affected,
    'pkwt', v_pkwt,
    'critical_positions', v_critical,
    'operational_risk', CASE WHEN v_critical > 5 THEN 'HIGH' WHEN v_critical > 2 THEN 'MEDIUM' ELSE 'LOW' END
  );
END;
$function$;
-- send_recognition(p_to_nrp text, p_message text, p_badge text)
CREATE OR REPLACE FUNCTION public.send_recognition(p_to_nrp text, p_message text, p_badge text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_id TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Unauthorized'); END IF; v_id := gen_random_uuid()::TEXT; INSERT INTO peer_recognitions (id, from_nrp, to_nrp, message, badge_code) VALUES (v_id, v_caller, p_to_nrp, p_message, p_badge); INSERT INTO audit_log (action, detail, timestamp) VALUES ('SEND_RECOGNITION', jsonb_build_object('from',v_caller,'to',p_to_nrp)::text, NOW()); RETURN jsonb_build_object('ok', true, 'msg', 'Recognition sent'); END; $function$;
-- set_cache(p_key text, p_data jsonb, p_ttl integer)
CREATE OR REPLACE FUNCTION public.set_cache(p_key text, p_data jsonb, p_ttl integer DEFAULT 300)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN
  INSERT INTO dashboard_cache (cache_key, cache_data, ttl_seconds, cached_at)
  VALUES (p_key, p_data, p_ttl, NOW())
  ON CONFLICT (cache_key) DO UPDATE SET cache_data = EXCLUDED.cache_data, cached_at = NOW(), ttl_seconds = EXCLUDED.ttl_seconds, hit_count = 0;
END; $function$;
-- submit_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text)
CREATE OR REPLACE FUNCTION public.submit_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_id TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; v_id := gen_random_uuid()::TEXT; INSERT INTO exit_interviews (id, nrp, satisfaction_score, reason, feedback) VALUES (v_id, p_nrp, p_score, p_reason, p_feedback); INSERT INTO audit_log (action, detail, timestamp) VALUES ('EXIT_INTERVIEW', jsonb_build_object('nrp',p_nrp,'score',p_score)::text, NOW()); RETURN jsonb_build_object('ok', true, 'msg', 'Exit interview submitted'); END; $function$;
-- submit_idea(p_nrp text, p_title text, p_description text, p_category text)
CREATE OR REPLACE FUNCTION public.submit_idea(p_nrp text, p_title text, p_description text DEFAULT ''::text, p_category text DEFAULT 'Umum'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_id TEXT;
BEGIN
  v_id := 'IDE-' || EXTRACT(EPOCH FROM NOW())::TEXT;
  INSERT INTO hr_voice (id, nrp, title, description, status, votes)
  VALUES (v_id, p_nrp, p_title, p_description, 'New', 0);
  RETURN jsonb_build_object('ok', true, 'id', v_id);
END;
$function$;
-- submit_referral(p_nrp text, p_name text, p_email text, p_position text)
CREATE OR REPLACE FUNCTION public.submit_referral(p_nrp text, p_name text, p_email text, p_position text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO referrals(id,referrer_nrp,candidate_name,candidate_email,position) VALUES('REF'||encode(gen_random_bytes(4),'hex'),p_nrp,p_name,p_email,p_position);
RETURN jsonb_build_object('ok',true,'msg','Referral dikirim. Bonus Rp 1.000.000 jika kandidat hire & lulus probation.'); END; $function$;
-- submit_registration(p_nrp text, p_nik text, p_nama text, p_password text, p_email text, p_divisi text, p_posisi text)
CREATE OR REPLACE FUNCTION public.submit_registration(p_nrp text, p_nik text, p_nama text, p_password text, p_email text DEFAULT NULL::text, p_divisi text DEFAULT NULL::text, p_posisi text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_existing RECORD;
  v_hash text;
BEGIN
  IF p_nrp IS NULL OR p_nrp = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP wajib diisi.');
  END IF;
  IF p_nik IS NULL OR LENGTH(btrim(p_nik)) < 5 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NIK tidak valid (minimal 5 karakter).');
  END IF;
  IF p_nama IS NULL OR p_nama = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Nama wajib diisi.');
  END IF;
  IF p_password IS NULL OR LENGTH(p_password) < 6 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password minimal 6 karakter.');
  END IF;

  SELECT * INTO v_existing FROM daftar_baru WHERE nrp = p_nrp AND status = 'PENDING';
  IF FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP sudah terdaftar dan menunggu persetujuan.');
  END IF;

  IF EXISTS (SELECT 1 FROM employees_core WHERE nrp = p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP sudah memiliki akun aktif.');
  END IF;

  v_hash := crypt(p_password, gen_salt('bf'));

  INSERT INTO daftar_baru (nrp, nik, nama, email, divisi, posisi, status_kerja, password_hash, status)
  VALUES (p_nrp, btrim(p_nik), p_nama, p_email, p_divisi, p_posisi, 'Pending', v_hash, 'PENDING');

  RETURN jsonb_build_object('ok', true, 'msg', 'Pendaftaran berhasil. Menunggu persetujuan admin.', 'nrp', p_nrp);
END;
$function$;
-- submit_reimbursement(p_nrp text, p_category text, p_amount numeric, p_description text, p_receipt_url text)
CREATE OR REPLACE FUNCTION public.submit_reimbursement(p_nrp text, p_category text, p_amount numeric, p_description text DEFAULT NULL::text, p_receipt_url text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_id TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; v_id := 'REIM-' || encode(gen_random_bytes(4), 'hex'); INSERT INTO reimbursements (id, nrp, category, amount, description, receipt_url, status) VALUES (v_id, p_nrp, p_category, p_amount, p_description, p_receipt_url, 'PENDING'); INSERT INTO audit_log (action, detail, timestamp) VALUES ('SUBMIT_REIMBURSEMENT', jsonb_build_object('id',v_id,'nrp',p_nrp,'amount',p_amount)::text, NOW()); RETURN jsonb_build_object('ok', true, 'id', v_id); END; $function$;
-- submit_request(p_nrp text, p_type text, p_details text)
CREATE OR REPLACE FUNCTION public.submit_request(p_nrp text, p_type text, p_details text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_config RECORD;
  v_approver TEXT;
  v_request_id TEXT;
BEGIN
  -- Get approval config
  SELECT * INTO v_config FROM approval_config WHERE request_type = p_type LIMIT 1;
  
  -- Find approver (atasan from hr_org)
  SELECT atasan_nrp INTO v_approver FROM hr_org WHERE nrp = p_nrp;
  
  -- Generate request ID
  v_request_id := 'REQ-' || LPAD(nextval('hr_requests_id_seq')::text, 6, '0');
  
  -- Insert request
  INSERT INTO hr_requests (id, nrp, type, status, details_json, approver_nrp)
  VALUES (v_request_id, p_nrp, p_type, 'Pending', p_details, v_approver);
  
  RETURN jsonb_build_object(
    'ok', true,
    'request_id', v_request_id,
    'approver', v_approver,
    'msg', 'Request ' || p_type || ' berhasil diajukan. Menunggu approval dari ' || COALESCE(v_approver, 'System')
  );
END;
$function$;
-- submit_resignation(p_nrp text, p_resign_date date, p_last_work_date date, p_reason text, p_notes text)
CREATE OR REPLACE FUNCTION public.submit_resignation(p_nrp text, p_resign_date date, p_last_work_date date, p_reason text, p_notes text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_id TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; v_id := gen_random_uuid()::TEXT; INSERT INTO resignation_requests (id, nrp, resign_date, last_work_date, reason, notes) VALUES (v_id, p_nrp, p_resign_date, p_last_work_date, p_reason, p_notes); INSERT INTO audit_log (action, detail, timestamp) VALUES ('SUBMIT_RESIGNATION', jsonb_build_object('id',v_id,'nrp',p_nrp)::text, NOW()); RETURN jsonb_build_object('ok', true, 'id', v_id); END; $function$;
-- submit_survey(p_survey_id integer, p_nrp text, p_answers jsonb, p_score integer)
CREATE OR REPLACE FUNCTION public.submit_survey(p_survey_id integer, p_nrp text, p_answers jsonb, p_score integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO hr_survey_responses(survey_id,nrp,answers,score) VALUES(p_survey_id,p_nrp,p_answers,p_score);
RETURN jsonb_build_object('ok',true,'msg','Survey submitted'); END;
$function$;
-- submit_travel_request(p_nrp text, p_destination text, p_purpose text, p_start_date date, p_end_date date, p_estimated_cost numeric)
CREATE OR REPLACE FUNCTION public.submit_travel_request(p_nrp text, p_destination text, p_purpose text, p_start_date date, p_end_date date, p_estimated_cost numeric DEFAULT 0)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_id TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; v_id := 'TRV-' || encode(gen_random_bytes(4), 'hex'); INSERT INTO travel_requests (id, nrp, destination, purpose, start_date, end_date, estimated_cost, status) VALUES (v_id, p_nrp, p_destination, p_purpose, p_start_date, p_end_date, p_estimated_cost, 'PENDING'); INSERT INTO audit_log (action, detail, timestamp) VALUES ('SUBMIT_TRAVEL', jsonb_build_object('id',v_id,'nrp',p_nrp)::text, NOW()); RETURN jsonb_build_object('ok', true, 'id', v_id); END; $function$;
-- submit_voice(p_type text, p_nrp text, p_title text, p_details text, p_anonymous boolean)
CREATE OR REPLACE FUNCTION public.submit_voice(p_type text, p_nrp text, p_title text, p_details text, p_anonymous boolean DEFAULT true)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
BEGIN
  IF NOT v_is_admin AND p_nrp != v_caller THEN RETURN jsonb_build_object('ok',false,'msg','Akses ditolak.'); END IF;
  INSERT INTO hr_voice (id,type,nrp,title,description,status) VALUES ('V'||encode(gen_random_bytes(4),'hex'),p_type,p_nrp,p_title,p_details,'SUBMITTED');
  RETURN jsonb_build_object('ok',true,'msg','Ide berhasil dikirim.');
END;
$function$;
-- submit_whistleblower(p_category text, p_desc text)
CREATE OR REPLACE FUNCTION public.submit_whistleblower(p_category text, p_desc text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO whistleblowers(id,category,description) VALUES('WB'||encode(gen_random_bytes(4),'hex'),p_category,p_desc);
RETURN jsonb_build_object('ok',true,'msg','Laporan terkirim secara anonim.'); END; $function$;
-- tier_msg_(p_feature text, p_min_tier text)
CREATE OR REPLACE FUNCTION public.tier_msg_(p_feature text, p_min_tier text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN 'Fitur "' || p_feature || '" memerlukan paket ' || p_min_tier || ' atau level lebih tinggi.'; END;
$function$;
-- update_ai_task_status(p_id text, p_status text)
CREATE OR REPLACE FUNCTION public.update_ai_task_status(p_id text, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN UPDATE hr_ai_tasks SET status=p_status WHERE id=p_id;
IF FOUND THEN RETURN jsonb_build_object('ok',true,'msg','Status diperbarui.'); END IF;
RETURN jsonb_build_object('ok',false,'msg','Tidak ditemukan.'); END; $function$;
-- update_audit_timestamp()
CREATE OR REPLACE FUNCTION public.update_audit_timestamp()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$function$;
-- update_branding(p_company_name text, p_tagline text, p_logo_url text, p_primary_color text)
CREATE OR REPLACE FUNCTION public.update_branding(p_company_name text DEFAULT NULL::text, p_tagline text DEFAULT NULL::text, p_logo_url text DEFAULT NULL::text, p_primary_color text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_nrp TEXT; v_role TEXT;
BEGIN
  SELECT em.nrp, ur.role INTO v_nrp, v_role
  FROM employees_master em
  LEFT JOIN user_roles ur ON em.nrp = ur.nrp
  WHERE em.auth_id = auth.uid() LIMIT 1;

  IF v_role != 'owner' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Hanya Owner');
  END IF;

  UPDATE branding SET
    company_name = COALESCE(p_company_name, company_name),
    tagline = COALESCE(p_tagline, tagline),
    logo_url = COALESCE(p_logo_url, logo_url),
    primary_color = COALESCE(p_primary_color, primary_color),
    updated_at = NOW(), updated_by = v_nrp
  WHERE id = 'main';

  RETURN jsonb_build_object('ok', true, 'msg', 'Updated');
END;
$function$;
-- update_company_config(p_config_id text, p_value jsonb)
CREATE OR REPLACE FUNCTION public.update_company_config(p_config_id text, p_value jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
  v_key TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Hanya Owner.');
  END IF;

  SELECT config_value, config_key INTO v_old, v_key FROM company_config WHERE id = p_config_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Config tidak ditemukan.');
  END IF;

  UPDATE company_config SET config_value = p_value, updated_at = NOW() WHERE id = p_config_id;

  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
  VALUES ('OWNER001', 'UPDATE_CONFIG', 'config', v_key, v_old, p_value);

  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Config updated: ' || v_key);
END;
$function$;
-- update_company_config_bulk(p_updates jsonb)
CREATE OR REPLACE FUNCTION public.update_company_config_bulk(p_updates jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_item JSONB;
  v_id TEXT;
  v_value JSONB;
  v_count INT := 0;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Hanya Owner.');
  END IF;

  FOR v_item IN SELECT * FROM jsonb_array_elements(p_updates)
  LOOP
    v_id := v_item->>'id';
    v_value := v_item->>'value';
    UPDATE company_config SET config_value = v_value, updated_at = NOW() WHERE id = v_id;
    IF FOUND THEN v_count := v_count + 1; END IF;
  END LOOP;

  RETURN jsonb_build_object('ok', TRUE, 'msg', v_count || ' configs updated.');
END;
$function$;
-- update_notification_config(p_id text, p_email_enabled boolean, p_push_enabled boolean)
CREATE OR REPLACE FUNCTION public.update_notification_config(p_id text, p_email_enabled boolean DEFAULT NULL::boolean, p_push_enabled boolean DEFAULT NULL::boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(nc) INTO v_old FROM notification_config nc WHERE id = p_id;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Config tidak ditemukan.');
  END IF;
  UPDATE notification_config SET
    email_enabled = COALESCE(p_email_enabled, email_enabled),
    push_enabled = COALESCE(p_push_enabled, push_enabled),
    updated_at = NOW()
  WHERE id = p_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
  VALUES ('OWNER001', 'UPDATE_NOTIFICATION', 'notification_config', p_id, v_old,
    jsonb_build_object('email_enabled', p_email_enabled, 'push_enabled', p_push_enabled));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Notification config updated.');
END;
$function$;
-- update_task_status(p_id integer, p_status text)
CREATE OR REPLACE FUNCTION public.update_task_status(p_id integer, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN UPDATE hr_task_board SET status=p_status WHERE id=p_id;
RETURN jsonb_build_object('ok',true,'msg','Task updated'); END;
$function$;
-- update_task_status(p_task_id text, p_status text)
CREATE OR REPLACE FUNCTION public.update_task_status(p_task_id text, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  UPDATE hr_tasks SET status = p_status WHERE id = p_task_id;
  IF FOUND THEN
    RETURN jsonb_build_object('ok', true, 'msg', 'Task updated to ' || p_status);
  ELSE
    RETURN jsonb_build_object('ok', false, 'msg', 'Task not found');
  END IF;
END;
$function$;
-- upload_document(p_nrp text, p_doc_type text, p_doc_name text, p_file_url text)
CREATE OR REPLACE FUNCTION public.upload_document(p_nrp text, p_doc_type text, p_doc_name text, p_file_url text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_id TEXT; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; v_id := gen_random_uuid()::TEXT; INSERT INTO employee_documents (id, nrp, doc_type, doc_name, file_url) VALUES (v_id, p_nrp, p_doc_type, p_doc_name, p_file_url); INSERT INTO audit_log (action, detail, timestamp) VALUES ('UPLOAD_DOCUMENT', jsonb_build_object('id',v_id,'nrp',p_nrp,'type',p_doc_type)::text, NOW()); RETURN jsonb_build_object('ok', true, 'id', v_id); END; $function$;
-- upsert_document(p_title text, p_content text, p_context text, p_embedding vector, p_metadata jsonb)
CREATE OR REPLACE FUNCTION public.upsert_document(p_title text, p_content text, p_context text DEFAULT 'general'::text, p_embedding vector DEFAULT NULL::vector, p_metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  doc_id UUID;
  v_role_level INT;
BEGIN
  SELECT role_level INTO v_role_level
  FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;

  IF v_role_level IS NULL OR v_role_level < 4 THEN
    IF NOT EXISTS (
      SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true
    ) THEN
      RAISE EXCEPTION 'Akses ditolak: hanya admin yang bisa mengelola dokumen AI'
        USING ERRCODE = 'insufficient_privilege';
    END IF;
  END IF;

  SELECT id INTO doc_id
  FROM ai_documents
  WHERE title = p_title AND context = p_context;

  IF doc_id IS NOT NULL THEN
    UPDATE ai_documents SET
      content = p_content,
      embedding = COALESCE(p_embedding, embedding),
      metadata = p_metadata,
      updated_at = NOW()
    WHERE id = doc_id;
  ELSE
    INSERT INTO ai_documents (title, content, context, embedding, metadata)
    VALUES (p_title, p_content, p_context, p_embedding, p_metadata)
    RETURNING id INTO doc_id;
  END IF;

  RETURN doc_id;
END;
$function$;
-- validate_license(p_business_unit_id text)
CREATE OR REPLACE FUNCTION public.validate_license(p_business_unit_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_lic RECORD;
  v_tier INT;
BEGIN
  IF p_business_unit_id IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  SELECT * INTO v_lic FROM company_licenses
  WHERE business_unit_id = p_business_unit_id AND status = 'ACTIVE' AND is_active = true
  ORDER BY created_at DESC LIMIT 1;

  SELECT tier INTO v_tier FROM business_units WHERE id = p_business_unit_id;

  IF v_lic.id IS NOT NULL THEN
    UPDATE company_licenses SET last_verified_at = NOW() WHERE id = v_lic.id;
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'business_unit_id', p_business_unit_id,
    'licensed', (v_lic.id IS NOT NULL),
    'license_tier', v_lic.tier,
    'bu_tier', v_tier,
    'tail', v_lic.license_key_tail,
    'activated_at', v_lic.activated_at
  );
END;
$function$;
-- verify_admin_otp(p_code text)
CREATE OR REPLACE FUNCTION public.verify_admin_otp(p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  IF auth.uid() IS NOT NULL AND NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF to_regprocedure('public.verify_admin_otp_core(text)') IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Implementasi verify_admin_otp tidak tersedia');
  END IF;
  RETURN public.verify_admin_otp_core(p_code);
END;
$function$;
-- verify_admin_otp_core(p_code text)
CREATE OR REPLACE FUNCTION public.verify_admin_otp_core(p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_otp RECORD;
  v_nrp TEXT;
  v_emp RECORD;
  v_role RECORD;
  v_assign_role TEXT;
  v_token TEXT;
  v_att RECORD;
BEGIN
  IF p_code IS NULL OR LENGTH(p_code) < 4 THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Kode OTP tidak valid');
  END IF;

  SELECT * INTO v_otp FROM otp_store
  WHERE code_hash = encode(digest(p_code, 'sha256'), 'hex') AND used = FALSE AND expiry > NOW()
  ORDER BY created_at DESC LIMIT 1;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Kode OTP admin tidak valid atau sudah kadaluarsa');
  END IF;

  v_nrp := v_otp.nrp;

  -- Rate limit percobaan verify: maks 5 / 15 menit per identitas
  SELECT * INTO v_att FROM otp_attempts WHERE nrp = v_nrp;
  IF v_att.blocked_until IS NOT NULL AND v_att.blocked_until > NOW() THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Terlalu banyak percobaan. Akun dikunci 15 menit.');
  END IF;

  -- Identitas yang di-OTP harus admin (anti puzzle silang OTP worker)
  SELECT * INTO v_emp FROM employees_master WHERE nrp = v_nrp;
  SELECT * INTO v_role FROM user_roles WHERE nrp = v_nrp;

  -- Fix #14 §9 batch 267: role dari user_role_assignments (sumber kebenaran
  -- sejak 261/262), fallback ke user_roles.role — pola hybrid 265/266.
  SELECT a.role_code INTO v_assign_role
    FROM user_role_assignments a
   WHERE a.nrp = v_nrp
   ORDER BY a.is_primary DESC NULLS LAST, a.role_code ASC
   LIMIT 1;

  IF v_nrp <> 'OWNER001'
     AND (COALESCE(v_assign_role, v_role.role) IS NULL
          OR (COALESCE(v_assign_role, v_role.role) <> 'owner'
              AND COALESCE(v_assign_role, v_role.role) NOT LIKE 'admin\_%')) THEN
    UPDATE otp_attempts SET attempts = attempts + 1,
      blocked_until = CASE WHEN attempts >= 4 THEN NOW() + INTERVAL '15 minutes' ELSE blocked_until END
    WHERE nrp = v_nrp;
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Kode OTP admin tidak valid');
  END IF;

  UPDATE otp_store SET used = TRUE WHERE nrp = v_nrp AND code_hash = v_otp.code_hash;
  UPDATE otp_attempts SET attempts = 0, blocked_until = NULL WHERE nrp = v_nrp;

  v_token := encode(gen_random_bytes(32), 'hex');
  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = v_nrp AND expires_at > NOW();
  INSERT INTO session_tokens (session_token, nrp, type, expires_at, created_at)
  VALUES (v_token, v_nrp, 'admin', NOW() + INTERVAL '24 hours', NOW());
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ADMIN_OTP_VERIFIED', 'Admin OTP verified for ' || v_nrp, NOW());

  RETURN jsonb_build_object(
    'ok', TRUE,
    'token', v_token,
    'nrp', v_nrp,
    'role', COALESCE(v_assign_role, v_role.role, 'admin_pusat'),
    'nama', COALESCE(v_emp.nama, 'Administrator')
  );
END;
$function$;
-- verify_audit_chain(p_start_id integer, p_end_id integer, p_mode text)
CREATE OR REPLACE FUNCTION public.verify_audit_chain(p_start_id integer DEFAULT NULL::integer, p_end_id integer DEFAULT NULL::integer, p_mode text DEFAULT 'strict'::text)
 RETURNS TABLE(issue_type text, row_id integer, detail text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_prev_row_hash TEXT;
  v_expected_hash TEXT;
  v_id INTEGER;
  v_ts TIMESTAMPTZ;
  v_actor TEXT;
  v_action TEXT;
  v_detail TEXT;
  v_prev TEXT;
  v_hash TEXT;
  v_first BOOLEAN := TRUE;
BEGIN
  FOR v_id, v_ts, v_actor, v_action, v_detail, v_prev, v_hash IN
    SELECT al.id, al.timestamp, al.actor, al.action, al.detail, al.prev_hash, al.row_hash
    FROM audit_log al
    WHERE (p_start_id IS NULL OR al.id >= p_start_id)
      AND (p_end_id IS NULL OR al.id <= p_end_id)
    ORDER BY al.id
  LOOP
    IF v_first THEN
      IF p_mode = 'strict' THEN
        -- Perilaku lama persis: genesis '0' tanpa membaca DB.
        v_prev_row_hash := '0';
      ELSE
        -- chain-aware: genesis diambil dari baris pertama yang tersisa.
        v_prev_row_hash := v_prev;
        IF v_prev != '0' THEN
          issue_type := 'CHAIN_TRUNCATED';
          row_id := v_id;
          detail := 'chain dimulai dari prev_hash=' || left(v_prev, 16) ||
                    ' (retensi aktif — bukan manipulasi)';
          RETURN NEXT;
        END IF;
      END IF;
      v_first := FALSE;
    END IF;

    IF v_prev != v_prev_row_hash THEN
      issue_type := 'BROKEN_LINK';
      row_id := v_id;
      detail := 'prev_hash mismatch at id ' || v_id;
      RETURN NEXT;
    END IF;

    v_expected_hash := encode(
      sha256(
        (COALESCE(v_id::TEXT, '') ||
         COALESCE(v_ts::TEXT, '') ||
         COALESCE(v_actor, '') ||
         COALESCE(v_action, '') ||
         COALESCE(v_detail, '') ||
         v_prev)::BYTEA
      ),
      'hex'
    );
    IF v_hash != v_expected_hash THEN
      issue_type := 'TAMPERED';
      row_id := v_id;
      detail := 'row_hash mismatch at id ' || v_id;
      RETURN NEXT;
    END IF;

    v_prev_row_hash := v_hash;
  END LOOP;
END;
$function$;
-- verify_mfa(p_nrp text, p_code text)
CREATE OR REPLACE FUNCTION public.verify_mfa(p_nrp text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  IF public.auth_testing_override_bypass(p_nrp, 'mfa') THEN
    RETURN jsonb_build_object('ok', true, 'bypass', true, 'msg', 'MFA dilewati (auth_testing_override)');
  END IF;
  IF to_regprocedure('public.verify_mfa_core(text,text)') IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Implementasi verify_mfa tidak tersedia');
  END IF;
  RETURN public.verify_mfa_core(p_nrp, p_code);
END;
$function$;
-- verify_mfa_core(p_nrp text, p_code text)
CREATE OR REPLACE FUNCTION public.verify_mfa_core(p_nrp text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_mfa RECORD;
  v_hash TEXT;
BEGIN
  -- Hash the code
  v_hash := encode(digest(p_code, 'sha256'), 'hex');
  
  -- Find matching MFA record
  SELECT * INTO v_mfa FROM mfa_store 
  WHERE nrp = p_nrp 
    AND code_hash = v_hash 
    AND enabled = true 
    AND expires_at > NOW();
  
  IF v_mfa IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Kode MFA tidak valid atau sudah kadaluarsa');
  END IF;
  
  -- Mark as used
  UPDATE mfa_store SET used = true WHERE id = v_mfa.id;
  
  RETURN jsonb_build_object('ok', true, 'msg', 'Verifikasi berhasil');
END;
$function$;
-- verify_migration_checksum(p_filename text, p_expected_checksum text)
CREATE OR REPLACE FUNCTION public.verify_migration_checksum(p_filename text, p_expected_checksum text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_stored TEXT;
BEGIN
  SELECT checksum INTO v_stored
  FROM schema_migrations
  WHERE filename = p_filename;

  IF v_stored IS NULL THEN
    RAISE WARNING 'Migration % not found in schema_migrations', p_filename;
    RETURN FALSE;
  END IF;

  IF v_stored != p_expected_checksum THEN
    RAISE WARNING 'Checksum mismatch for %: expected %, got %', p_filename, p_expected_checksum, v_stored;
    RETURN FALSE;
  END IF;

  RETURN TRUE;
END;
$function$;
-- verify_worker_otp(p_nrp text, p_code text)
CREATE OR REPLACE FUNCTION public.verify_worker_otp(p_nrp text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  IF public.auth_testing_override_bypass(p_nrp, 'otp') THEN
    RETURN jsonb_build_object('ok', true, 'bypass', true, 'msg', 'OTP dilewati (auth_testing_override)');
  END IF;
  IF to_regprocedure('public.verify_worker_otp_core(text,text)') IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Implementasi verify_worker_otp tidak tersedia');
  END IF;
  RETURN public.verify_worker_otp_core(p_nrp, p_code);
END;
$function$;
-- verify_worker_otp_core(p_nrp text, p_code text)
CREATE OR REPLACE FUNCTION public.verify_worker_otp_core(p_nrp text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_otp RECORD; v_token TEXT; v_att RECORD;
BEGIN
  IF p_nrp IS NULL OR p_code IS NULL OR LENGTH(p_code) < 4 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP/kode OTP tidak valid');
  END IF;

  SELECT * INTO v_otp FROM otp_store
  WHERE nrp = p_nrp AND used = false AND expiry > NOW()
  ORDER BY created_at DESC LIMIT 1;
  IF NOT FOUND OR encode(digest(p_code, 'sha256'), 'hex') != v_otp.code_hash THEN
    -- Rate limit percobaan gagal: 5 / 15 menit
    UPDATE otp_attempts SET attempts = attempts + 1,
      blocked_until = CASE WHEN attempts >= 4 THEN NOW() + INTERVAL '15 minutes' ELSE blocked_until END
    WHERE nrp = p_nrp;
    RETURN jsonb_build_object('ok', false, 'msg', 'Invalid or expired OTP');
  END IF;

  SELECT * INTO v_att FROM otp_attempts WHERE nrp = p_nrp;
  IF v_att.blocked_until IS NOT NULL AND v_att.blocked_until > NOW() THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Terlalu banyak percobaan. Akun dikunci 15 menit.');
  END IF;

  UPDATE otp_store SET used = true WHERE nrp = p_nrp AND code_hash = v_otp.code_hash;
  UPDATE otp_attempts SET attempts = 0, blocked_until = NULL WHERE nrp = p_nrp;

  v_token := encode(gen_random_bytes(32), 'hex');
  INSERT INTO session_tokens (session_token, nrp, type, expires_at, created_at)
  VALUES (v_token, p_nrp, 'worker', NOW() + INTERVAL '24 hours', NOW())
  ON CONFLICT (session_token) DO NOTHING;
  INSERT INTO audit_log (action, detail, timestamp) VALUES ('OTP_VERIFIED', 'NRP: ' || p_nrp, NOW());
  RETURN jsonb_build_object('ok', true, 'token', v_token, 'nrp', p_nrp);
END;
$function$;
-- vote_idea(p_idea_id text)
CREATE OR REPLACE FUNCTION public.vote_idea(p_idea_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_author TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR p_idea_id IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  SELECT nrp INTO v_author FROM hr_voice WHERE id = p_idea_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Ide tidak ditemukan');
  END IF;
  IF v_author = v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Tidak bisa mem-vote ide sendiri');
  END IF;

  INSERT INTO hr_voice_votes (voice_id, nrp) VALUES (p_idea_id, v_caller)
  ON CONFLICT (voice_id, nrp) DO NOTHING;

  IF FOUND THEN
    UPDATE hr_voice SET votes = COALESCE(votes, 0) + 1 WHERE id = p_idea_id;
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES ('VOTE_IDEA', jsonb_build_object('id', p_idea_id, 'nrp', v_caller)::text, NOW());
    RETURN jsonb_build_object('ok', true, 'already_voted', false);
  END IF;

  RETURN jsonb_build_object('ok', true, 'already_voted', true);
END;
$function$;
-- worker_change_password(p_nrp text, p_old text, p_new text)
CREATE OR REPLACE FUNCTION public.worker_change_password(p_nrp text, p_old text, p_new text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_w RECORD; v_new_salt TEXT; v_new_hash TEXT; v_valid BOOLEAN := FALSE;
BEGIN
  SELECT * INTO v_w FROM worker_passwords WHERE nrp = p_nrp AND is_active = true;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akun tidak ditemukan.'); END IF;
  IF p_new IS NULL OR LENGTH(p_new) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password baru minimal 8 karakter');
  END IF;
  IF v_w.password_hash LIKE '$2%' THEN
    v_valid := (crypt(p_old, v_w.password_hash) = v_w.password_hash);
  ELSE
    v_valid := (encode(digest(p_old || COALESCE(v_w.salt, ''), 'sha256'), 'hex') = v_w.password_hash);
  END IF;
  IF NOT v_valid THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password lama salah.');
  END IF;
  v_new_salt := encode(gen_random_bytes(16), 'hex');
  v_new_hash := encode(digest(p_new || v_new_salt, 'sha256'), 'hex');
  UPDATE worker_passwords SET password_hash = v_new_hash, salt = v_new_salt,
    attempts = 0, blocked_until = NULL, reset_required = FALSE, updated_at = NOW()
  WHERE nrp = p_nrp;
  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = p_nrp AND expires_at > NOW();
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('WORKER_PASSWORD_CHANGED', 'NRP: ' || p_nrp, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil diubah.');
END;
$function$;
-- worker_logout()
CREATE OR REPLACE FUNCTION public.worker_logout()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_nrp TEXT;
BEGIN
  v_nrp := authz_current_nrp();
  IF v_nrp IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Tidak ada session aktif');
  END IF;
  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = v_nrp AND expires_at > NOW();
  DELETE FROM active_sessions WHERE nrp = v_nrp;
  RETURN jsonb_build_object('ok', true, 'msg', 'Berhasil logout', 'jwt_note', 'Frontend MUST also call supabase.auth.signOut()');
END;
$function$;
-- worker_update_profile(p_nrp text, p_no_hp text, p_alamat text, p_agama text, p_media_sosial jsonb, p_jenjang_pendidikan text, p_no_bpjs_kesehatan text, p_no_bpjs_ketenagakerjaan text, p_riwayat_penyakit text, p_komorbid text, p_alergi text, p_nama_bank text, p_no_rekening text, p_nama_rekening text, p_lokasi_penempatan text)
CREATE OR REPLACE FUNCTION public.worker_update_profile(p_nrp text, p_no_hp text DEFAULT NULL::text, p_alamat text DEFAULT NULL::text, p_agama text DEFAULT NULL::text, p_media_sosial jsonb DEFAULT NULL::jsonb, p_jenjang_pendidikan text DEFAULT NULL::text, p_no_bpjs_kesehatan text DEFAULT NULL::text, p_no_bpjs_ketenagakerjaan text DEFAULT NULL::text, p_riwayat_penyakit text DEFAULT NULL::text, p_komorbid text DEFAULT NULL::text, p_alergi text DEFAULT NULL::text, p_nama_bank text DEFAULT NULL::text, p_no_rekening text DEFAULT NULL::text, p_nama_rekening text DEFAULT NULL::text, p_lokasi_penempatan text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller text := authz_current_nrp();
  v_owner boolean := EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE
  );
BEGIN
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Sesi tidak valid');
  END IF;

  IF v_caller <> p_nrp AND NOT v_owner THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  UPDATE employees_core
  SET
    lokasi_penempatan = CASE
      WHEN p_lokasi_penempatan = '' THEN NULL          -- worker kirim '' = kosongkan
      ELSE COALESCE(p_lokasi_penempatan, lokasi_penempatan)  -- NULL = jangan ubah
    END,
    updated_by = v_caller,
    updated_at = NOW()
  WHERE nrp = p_nrp;

  UPDATE employees_extended
  SET
    no_hp = CASE WHEN p_no_hp = '' THEN NULL ELSE COALESCE(p_no_hp, no_hp) END,
    alamat = CASE WHEN p_alamat = '' THEN NULL ELSE COALESCE(p_alamat, alamat) END,
    agama = CASE WHEN p_agama = '' THEN NULL ELSE COALESCE(p_agama, agama) END,
    media_sosial = CASE
      WHEN p_media_sosial IS NULL THEN media_sosial    -- NULL = jangan ubah
      WHEN p_media_sosial = '""'::jsonb THEN NULL      -- skalar jsonb "" = kosongkan
      ELSE p_media_sosial
    END,
    jenjang_pendidikan = CASE WHEN p_jenjang_pendidikan = '' THEN NULL ELSE COALESCE(p_jenjang_pendidikan, jenjang_pendidikan) END,
    no_bpjs_kesehatan = CASE WHEN p_no_bpjs_kesehatan = '' THEN NULL ELSE COALESCE(p_no_bpjs_kesehatan, no_bpjs_kesehatan) END,
    no_bpjs_ketenagakerjaan = CASE WHEN p_no_bpjs_ketenagakerjaan = '' THEN NULL ELSE COALESCE(p_no_bpjs_ketenagakerjaan, no_bpjs_ketenagakerjaan) END,
    riwayat_penyakit = CASE WHEN p_riwayat_penyakit = '' THEN NULL ELSE COALESCE(p_riwayat_penyakit, riwayat_penyakit) END,
    komorbid = CASE WHEN p_komorbid = '' THEN NULL ELSE COALESCE(p_komorbid, komorbid) END,
    alergi = CASE WHEN p_alergi = '' THEN NULL ELSE COALESCE(p_alergi, alergi) END,
    nama_bank = CASE WHEN p_nama_bank = '' THEN NULL ELSE COALESCE(p_nama_bank, nama_bank) END,
    no_rekening = CASE WHEN p_no_rekening = '' THEN NULL ELSE COALESCE(p_no_rekening, no_rekening) END,
    nama_rekening = CASE WHEN p_nama_rekening = '' THEN NULL ELSE COALESCE(p_nama_rekening, nama_rekening) END
  WHERE nrp = p_nrp;

  RETURN jsonb_build_object('ok', true, 'msg', 'Profil berhasil diperbarui');
END;
$function$;

-- ── CATATAN PARTISI ABSENSI ─────────────────────────────────────
-- Sejak SQL-08 (migrasi 240) hr_attendance adalah TABEL BIASA: partisi
-- hr_attendance_YYYY_MM dan fungsi ensure_attendance_partitions() sudah di-drop.
-- Tidak ada pemanggilan apa pun di sini; ACL hr_attendance tercakup blok per-tabel
-- di bawah seperti tabel lain.
-- ── ROW LEVEL SECURITY ──────────────────────────────────────────
ALTER TABLE public.active_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.active_sessions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.admin_division_access ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_division_access FORCE ROW LEVEL SECURITY;
ALTER TABLE public.admin_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_roles FORCE ROW LEVEL SECURITY;
ALTER TABLE public.ai_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_conversations FORCE ROW LEVEL SECURITY;
ALTER TABLE public.ai_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_documents FORCE ROW LEVEL SECURITY;
ALTER TABLE public.ai_rate_limits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_rate_limits FORCE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements FORCE ROW LEVEL SECURITY;
ALTER TABLE public.api_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.api_keys FORCE ROW LEVEL SECURITY;
ALTER TABLE public.api_rate_limits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.api_rate_limits FORCE ROW LEVEL SECURITY;
ALTER TABLE public.approval_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.approval_config FORCE ROW LEVEL SECURITY;
ALTER TABLE public.asset_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.asset_assignments FORCE ROW LEVEL SECURITY;
ALTER TABLE public.assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assets FORCE ROW LEVEL SECURITY;
ALTER TABLE public.audit_chain ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_chain FORCE ROW LEVEL SECURITY;
ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_log FORCE ROW LEVEL SECURITY;
ALTER TABLE public.audit_log_owner ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_log_owner FORCE ROW LEVEL SECURITY;
ALTER TABLE public.auth_testing_override ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.badges FORCE ROW LEVEL SECURITY;
ALTER TABLE public.branding ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.branding FORCE ROW LEVEL SECURITY;
ALTER TABLE public.bu_divisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bu_divisions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.bu_subscription ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bu_subscription FORCE ROW LEVEL SECURITY;
ALTER TABLE public.budget_allocation ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budget_allocation FORCE ROW LEVEL SECURITY;
ALTER TABLE public.business_unit_modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_unit_modules FORCE ROW LEVEL SECURITY;
ALTER TABLE public.business_units ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_units FORCE ROW LEVEL SECURITY;
ALTER TABLE public.candidate_pipeline ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.candidate_pipeline FORCE ROW LEVEL SECURITY;
ALTER TABLE public.certifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.certifications FORCE ROW LEVEL SECURITY;
ALTER TABLE public.circuit_breaker ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.circuit_breaker FORCE ROW LEVEL SECURITY;
ALTER TABLE public.company_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.company_config FORCE ROW LEVEL SECURITY;
ALTER TABLE public.company_licenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.company_licenses FORCE ROW LEVEL SECURITY;
ALTER TABLE public.config_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.config_categories FORCE ROW LEVEL SECURITY;
ALTER TABLE public.corporate_licenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.corporate_licenses FORCE ROW LEVEL SECURITY;
ALTER TABLE public.daftar_baru ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daftar_baru FORCE ROW LEVEL SECURITY;
ALTER TABLE public.dashboard_cache ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dashboard_cache FORCE ROW LEVEL SECURITY;
ALTER TABLE public.data_cache ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_cache FORCE ROW LEVEL SECURITY;
ALTER TABLE public.data_retention_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_retention_rules FORCE ROW LEVEL SECURITY;
ALTER TABLE public.disciplinary_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.disciplinary_records FORCE ROW LEVEL SECURITY;
ALTER TABLE public.emergency_procedures ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.emergency_procedures FORCE ROW LEVEL SECURITY;
ALTER TABLE public.employee_custom_fields ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employee_custom_fields FORCE ROW LEVEL SECURITY;
ALTER TABLE public.employee_custom_values ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employee_custom_values FORCE ROW LEVEL SECURITY;
ALTER TABLE public.employee_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employee_documents FORCE ROW LEVEL SECURITY;
ALTER TABLE public.employee_mutations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employee_mutations FORCE ROW LEVEL SECURITY;
ALTER TABLE public.employees_core ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employees_extended ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_blocks FORCE ROW LEVEL SECURITY;
ALTER TABLE public.estate_field ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_field FORCE ROW LEVEL SECURITY;
ALTER TABLE public.estate_harvest ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_harvest FORCE ROW LEVEL SECURITY;
ALTER TABLE public.estate_irrigation ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_irrigation FORCE ROW LEVEL SECURITY;
ALTER TABLE public.estate_nursery ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_nursery FORCE ROW LEVEL SECURITY;
ALTER TABLE public.estate_transport ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_transport FORCE ROW LEVEL SECURITY;
ALTER TABLE public.estate_yield ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estate_yield FORCE ROW LEVEL SECURITY;
ALTER TABLE public.exit_interviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exit_interviews FORCE ROW LEVEL SECURITY;
ALTER TABLE public.external_notification_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.external_notification_logs FORCE ROW LEVEL SECURITY;
ALTER TABLE public.external_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.external_notifications FORCE ROW LEVEL SECURITY;
ALTER TABLE public.facility_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.facility_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE public.fatigue_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feature_flags ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feature_flags FORCE ROW LEVEL SECURITY;
ALTER TABLE public.final_settlements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.final_settlements FORCE ROW LEVEL SECURITY;
ALTER TABLE public.forum_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.forum_posts FORCE ROW LEVEL SECURITY;
ALTER TABLE public.forum_replies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.forum_replies FORCE ROW LEVEL SECURITY;
ALTER TABLE public.harvest_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.harvest_records FORCE ROW LEVEL SECURITY;
ALTER TABLE public.headcount_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.headcount_plans FORCE ROW LEVEL SECURITY;
ALTER TABLE public.heavy_equipment ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_ai_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_ai_tasks FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_attendance FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_audit_chain ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_audit_chain FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_benefit_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_benefit_catalog FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_benefits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_benefits FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_calendar ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_calendar FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_capability ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_capability FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_certifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_coaching ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_coaching FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_coaching_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_coaching_catalog FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_competency_matrix ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_competency_matrix FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_compliance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_compliance FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_compliance_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_compliance_catalog FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_critical ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_critical FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_document_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_document_types FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_engagement ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_engagement FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_equipment_util ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_equipment_util FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_exit_clearance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_exit_clearance FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_finance_kpi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_finance_kpi FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_kpi_calc_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_kpi_calc_log FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_kpi_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_kpi_config FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_learning ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_learning FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_leave ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_leave FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_medical_checkup ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_medical_checkup FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_monthly_snapshot ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_monthly_snapshot FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_notifications FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_okr_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_okr_results FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_okrs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_okrs FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_org ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_org FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_overtime ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_overtime FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_payroll ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_payroll FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_penalty_matrix ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_penalty_matrix FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_performance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_performance FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_plantation_harvest ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_plantation_harvest FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_position_skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_position_skills FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_production ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_production FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_production_daily ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_production_daily FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_relations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_relations FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_safety ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_safety FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_safety_incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_safety_incidents FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_shift_master ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_shift_master FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_shift_swaps ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_shift_swaps FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_skills FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_succession ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_succession FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_succession_matrix ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_succession_matrix FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_survey_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_survey_responses FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_surveys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_surveys FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_talent_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_talent_catalog FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_task_board ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_task_board FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_tasks FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_training_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_training_catalog FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_voice ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_voice FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_voice_votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_voice_votes FORCE ROW LEVEL SECURITY;
ALTER TABLE public.hr_work_schedule ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hr_work_schedule FORCE ROW LEVEL SECURITY;
ALTER TABLE public.incentives ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.incentives FORCE ROW LEVEL SECURITY;
ALTER TABLE public.integration_marketplace ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.integration_marketplace FORCE ROW LEVEL SECURITY;
ALTER TABLE public.integrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.integrations FORCE ROW LEVEL SECURITY;
ALTER TABLE public.irrigation_blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.irrigation_blocks FORCE ROW LEVEL SECURITY;
ALTER TABLE public.jsa_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.legal_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.legal_documents FORCE ROW LEVEL SECURITY;
ALTER TABLE public.letter_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.letter_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE public.login_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.login_attempts FORCE ROW LEVEL SECURITY;
ALTER TABLE public.master_divisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.master_divisions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.master_employment_status ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.master_employment_status FORCE ROW LEVEL SECURITY;
ALTER TABLE public.master_job_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.master_job_levels FORCE ROW LEVEL SECURITY;
ALTER TABLE public.master_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.master_locations FORCE ROW LEVEL SECURITY;
ALTER TABLE public.master_positions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.master_positions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mfa_factors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mfa_factors FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_boiler ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_breakdown ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_breakdown FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_breakdowns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_breakdowns FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_maintenance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_maintenance FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_packing ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_packing FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_press ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_press FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_qc ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_qc FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_qc_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_qc_results FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mill_shift ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mill_shift FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mining_equipment ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mining_equipment FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mining_fatigue ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mining_fatigue FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mining_fuel ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mining_fuel FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mining_jsa ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mining_jsa FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mining_production ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mining_production FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mining_safety ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mining_safety FORCE ROW LEVEL SECURITY;
ALTER TABLE public.mining_simper ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mining_simper FORCE ROW LEVEL SECURITY;
ALTER TABLE public.module_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.module_definitions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.notification_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_config FORCE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications FORCE ROW LEVEL SECURITY;
ALTER TABLE public.nursery_blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.nursery_blocks FORCE ROW LEVEL SECURITY;
ALTER TABLE public.offboarding_checklist ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.offboarding_checklist FORCE ROW LEVEL SECURITY;
ALTER TABLE public.offline_sync ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.offline_sync FORCE ROW LEVEL SECURITY;
ALTER TABLE public.onboarding_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.onboarding_tasks FORCE ROW LEVEL SECURITY;
ALTER TABLE public.otp_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.otp_attempts FORCE ROW LEVEL SECURITY;
ALTER TABLE public.otp_store ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.otp_store FORCE ROW LEVEL SECURITY;
ALTER TABLE public.peer_recognitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.peer_recognitions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.performance_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.performance_notes FORCE ROW LEVEL SECURITY;
ALTER TABLE public.permission_set_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.permission_set_items FORCE ROW LEVEL SECURITY;
ALTER TABLE public.production_daily ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.push_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.push_subscriptions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.rate_limits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rate_limits FORCE ROW LEVEL SECURITY;
ALTER TABLE public.referrals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.referrals FORCE ROW LEVEL SECURITY;
ALTER TABLE public.reimbursements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reimbursements FORCE ROW LEVEL SECURITY;
ALTER TABLE public.resignation_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resignation_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE public.reviews_360 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews_360 FORCE ROW LEVEL SECURITY;
ALTER TABLE public.role_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.role_codes FORCE ROW LEVEL SECURITY;
ALTER TABLE public.role_permission_sets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.role_permission_sets FORCE ROW LEVEL SECURITY;
ALTER TABLE public.safety_incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.salary_adjustments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.salary_adjustments FORCE ROW LEVEL SECURITY;
ALTER TABLE public.schema_migrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.screening_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.screening_results FORCE ROW LEVEL SECURITY;
ALTER TABLE public.session_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.session_tokens FORCE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings FORCE ROW LEVEL SECURITY;
ALTER TABLE public.shift_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shift_assignments FORCE ROW LEVEL SECURITY;
ALTER TABLE public.shift_swaps ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shift_swaps FORCE ROW LEVEL SECURITY;
ALTER TABLE public.simper_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.simulation_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.simulation_logs FORCE ROW LEVEL SECURITY;
ALTER TABLE public.simulations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.simulations FORCE ROW LEVEL SECURITY;
ALTER TABLE public.sites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sites FORCE ROW LEVEL SECURITY;
ALTER TABLE public.sso_providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sso_providers FORCE ROW LEVEL SECURITY;
ALTER TABLE public.support_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.support_tickets FORCE ROW LEVEL SECURITY;
ALTER TABLE public.system_announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_announcements FORCE ROW LEVEL SECURITY;
ALTER TABLE public.system_changelog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_changelog FORCE ROW LEVEL SECURITY;
ALTER TABLE public.system_owner_identity ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_owner_identity FORCE ROW LEVEL SECURITY;
ALTER TABLE public.tier_pricing ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tier_pricing FORCE ROW LEVEL SECURITY;
ALTER TABLE public.timesheets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.timesheets FORCE ROW LEVEL SECURITY;
ALTER TABLE public.transport_dispatch ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transport_dispatch FORCE ROW LEVEL SECURITY;
ALTER TABLE public.travel_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.travel_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE public.user_consents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_consents FORCE ROW LEVEL SECURITY;
ALTER TABLE public.user_role_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_role_assignments FORCE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles FORCE ROW LEVEL SECURITY;
ALTER TABLE public.vacancies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vacancies FORCE ROW LEVEL SECURITY;
ALTER TABLE public.validation_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.validation_rules FORCE ROW LEVEL SECURITY;
ALTER TABLE public.vendor_contracts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vendor_contracts FORCE ROW LEVEL SECURITY;
ALTER TABLE public.vendors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vendors FORCE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_configs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_configs FORCE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_deliveries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_deliveries FORCE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_logs FORCE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.webhook_subscriptions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.whistleblowers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.whistleblowers FORCE ROW LEVEL SECURITY;
ALTER TABLE public.worker_passwords ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.worker_passwords FORCE ROW LEVEL SECURITY;
ALTER TABLE public.workforce_simulations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workforce_simulations FORCE ROW LEVEL SECURITY;

-- ── POLICIES ────────────────────────────────────────────────────
DROP POLICY IF EXISTS as_own ON public.active_sessions;
CREATE POLICY as_own ON public.active_sessions FOR ALL TO PUBLIC USING ((auth_id = auth.uid()));
DROP POLICY IF EXISTS deny_select_all ON public.admin_division_access;
CREATE POLICY deny_select_all ON public.admin_division_access FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.admin_roles;
CREATE POLICY deny_select_all ON public.admin_roles FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS ai_conv_own_insert ON public.ai_conversations;
CREATE POLICY ai_conv_own_insert ON public.ai_conversations FOR INSERT TO PUBLIC WITH CHECK ((user_id = auth.uid()));
DROP POLICY IF EXISTS ai_conv_own_read ON public.ai_conversations;
CREATE POLICY ai_conv_own_read ON public.ai_conversations FOR SELECT TO PUBLIC USING (((user_id = auth.uid()) OR (EXISTS ( SELECT 1
   FROM employees_master e
  WHERE ((e.auth_id = auth.uid()) AND (e.role_level >= 4)))) OR (EXISTS ( SELECT 1
   FROM system_owner_identity o
  WHERE ((o.auth_id = auth.uid()) AND (o.is_active = true))))));
DROP POLICY IF EXISTS ai_docs_admin_all ON public.ai_documents;
CREATE POLICY ai_docs_admin_all ON public.ai_documents FOR ALL TO PUBLIC USING (((EXISTS ( SELECT 1
   FROM employees_master e
  WHERE ((e.auth_id = auth.uid()) AND (e.role_level >= 4)))) OR (EXISTS ( SELECT 1
   FROM system_owner_identity o
  WHERE ((o.auth_id = auth.uid()) AND (o.is_active = true))))));
DROP POLICY IF EXISTS ai_docs_worker_read ON public.ai_documents;
CREATE POLICY ai_docs_worker_read ON public.ai_documents FOR SELECT TO PUBLIC USING ((((metadata ->> 'bu'::text) IS NULL) OR ((metadata ->> 'bu'::text) = ( SELECT employees_master.business_unit_id
   FROM employees_master
  WHERE (employees_master.auth_id = auth.uid())
 LIMIT 1))));
DROP POLICY IF EXISTS ai_ratelimit_admin_all ON public.ai_rate_limits;
CREATE POLICY ai_ratelimit_admin_all ON public.ai_rate_limits FOR ALL TO PUBLIC USING (((EXISTS ( SELECT 1
   FROM employees_master e
  WHERE ((e.auth_id = auth.uid()) AND (e.role_level >= 4)))) OR (EXISTS ( SELECT 1
   FROM system_owner_identity o
  WHERE ((o.auth_id = auth.uid()) AND (o.is_active = true))))));
DROP POLICY IF EXISTS ai_ratelimit_own_insert ON public.ai_rate_limits;
CREATE POLICY ai_ratelimit_own_insert ON public.ai_rate_limits FOR INSERT TO PUBLIC WITH CHECK ((nrp = ( SELECT employees_master.nrp
   FROM employees_master
  WHERE (employees_master.auth_id = auth.uid())
 LIMIT 1)));
DROP POLICY IF EXISTS ai_ratelimit_own_read ON public.ai_rate_limits;
CREATE POLICY ai_ratelimit_own_read ON public.ai_rate_limits FOR SELECT TO PUBLIC USING ((nrp = ( SELECT employees_master.nrp
   FROM employees_master
  WHERE (employees_master.auth_id = auth.uid())
 LIMIT 1)));
DROP POLICY IF EXISTS ai_ratelimit_own_update ON public.ai_rate_limits;
CREATE POLICY ai_ratelimit_own_update ON public.ai_rate_limits FOR UPDATE TO PUBLIC USING ((nrp = ( SELECT employees_master.nrp
   FROM employees_master
  WHERE (employees_master.auth_id = auth.uid())
 LIMIT 1)));
DROP POLICY IF EXISTS rls_ai_rate_limits ON public.ai_rate_limits;
CREATE POLICY rls_ai_rate_limits ON public.ai_rate_limits FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.announcements;
CREATE POLICY deny_select_all ON public.announcements FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_api_keys ON public.api_keys;
CREATE POLICY rls_api_keys ON public.api_keys FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_api_rate_limits ON public.api_rate_limits;
CREATE POLICY rls_api_rate_limits ON public.api_rate_limits FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.approval_config;
CREATE POLICY deny_select_all ON public.approval_config FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.asset_assignments;
CREATE POLICY deny_select_all ON public.asset_assignments FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS assets_auth ON public.assets;
CREATE POLICY assets_auth ON public.assets FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS deny_select_all ON public.audit_chain;
CREATE POLICY deny_select_all ON public.audit_chain FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_audit_log ON public.audit_log;
CREATE POLICY rls_audit_log ON public.audit_log FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS alo_immutable ON public.audit_log_owner;
CREATE POLICY alo_immutable ON public.audit_log_owner FOR UPDATE TO PUBLIC USING (false);
DROP POLICY IF EXISTS alo_insert ON public.audit_log_owner;
CREATE POLICY alo_insert ON public.audit_log_owner FOR INSERT TO PUBLIC WITH CHECK (true);
DROP POLICY IF EXISTS alo_nodelete ON public.audit_log_owner;
CREATE POLICY alo_nodelete ON public.audit_log_owner FOR DELETE TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.audit_log_owner;
CREATE POLICY deny_select_all ON public.audit_log_owner FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS owner_only_testing_override ON public.auth_testing_override;
CREATE POLICY owner_only_testing_override ON public.auth_testing_override FOR ALL TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (EXISTS ( SELECT 1
   FROM (admin_roles ar
     JOIN user_role_assignments ura ON ((ura.role_code = ar.role_code)))
  WHERE ((ura.nrp = ( SELECT employees_core.nrp
           FROM employees_core
          WHERE (employees_core.auth_id = auth.uid()))) AND (ar.role_code = ANY (ARRAY['admin_pusat'::text, 'owner'::text])))))));
DROP POLICY IF EXISTS deny_select_all ON public.badges;
CREATE POLICY deny_select_all ON public.badges FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS br_insert ON public.branding;
CREATE POLICY br_insert ON public.branding FOR INSERT TO PUBLIC WITH CHECK (true);
DROP POLICY IF EXISTS deny_select_all ON public.branding;
CREATE POLICY deny_select_all ON public.branding FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS bu_divisio_auth ON public.bu_divisions;
CREATE POLICY bu_divisio_auth ON public.bu_divisions FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS bs_admin ON public.bu_subscription;
CREATE POLICY bs_admin ON public.bu_subscription FOR ALL TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS deny_select_all ON public.budget_allocation;
CREATE POLICY deny_select_all ON public.budget_allocation FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS bum_insert ON public.business_unit_modules;
CREATE POLICY bum_insert ON public.business_unit_modules FOR INSERT TO PUBLIC WITH CHECK (true);
DROP POLICY IF EXISTS deny_select_all ON public.business_unit_modules;
CREATE POLICY deny_select_all ON public.business_unit_modules FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS bu_update ON public.business_units;
CREATE POLICY bu_update ON public.business_units FOR UPDATE TO PUBLIC USING (is_admin_or_owner());
DROP POLICY IF EXISTS deny_select_all ON public.business_units;
CREATE POLICY deny_select_all ON public.business_units FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS admin_read_candidate_pipeline ON public.candidate_pipeline;
CREATE POLICY admin_read_candidate_pipeline ON public.candidate_pipeline FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS deny_select_all ON public.certifications;
CREATE POLICY deny_select_all ON public.certifications FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS cb_select ON public.circuit_breaker;
CREATE POLICY cb_select ON public.circuit_breaker FOR SELECT TO PUBLIC USING ((identifier = COALESCE(authz_current_nrp(), ''::text)));
DROP POLICY IF EXISTS config_admin_read ON public.company_config;
CREATE POLICY config_admin_read ON public.company_config FOR SELECT TO PUBLIC USING ((authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS config_owner_insert ON public.company_config;
CREATE POLICY config_owner_insert ON public.company_config FOR INSERT TO PUBLIC WITH CHECK ((EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true)))));
DROP POLICY IF EXISTS config_owner_write ON public.company_config;
CREATE POLICY config_owner_write ON public.company_config FOR UPDATE TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true)))));
DROP POLICY IF EXISTS cl_insert_owner ON public.company_licenses;
CREATE POLICY cl_insert_owner ON public.company_licenses FOR INSERT TO PUBLIC WITH CHECK (COALESCE(((get_current_user_context() ->> 'is_owner'::text))::boolean, false));
DROP POLICY IF EXISTS cl_select ON public.company_licenses;
CREATE POLICY cl_select ON public.company_licenses FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS cl_update_owner ON public.company_licenses;
CREATE POLICY cl_update_owner ON public.company_licenses FOR UPDATE TO PUBLIC USING (COALESCE(((get_current_user_context() ->> 'is_owner'::text))::boolean, false));
DROP POLICY IF EXISTS deny_select_all ON public.config_categories;
CREATE POLICY deny_select_all ON public.config_categories FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.corporate_licenses;
CREATE POLICY deny_select_all ON public.corporate_licenses FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS daftar_bar_authz ON public.daftar_baru;
CREATE POLICY daftar_bar_authz ON public.daftar_baru FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS dc_admin ON public.dashboard_cache;
CREATE POLICY dc_admin ON public.dashboard_cache FOR ALL TO PUBLIC USING (false);
DROP POLICY IF EXISTS dc_select ON public.data_cache;
CREATE POLICY dc_select ON public.data_cache FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS deny_select_all ON public.data_retention_rules;
CREATE POLICY deny_select_all ON public.data_retention_rules FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.disciplinary_records;
CREATE POLICY deny_select_all ON public.disciplinary_records FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_emergency_procedures_select ON public.emergency_procedures;
CREATE POLICY rls_emergency_procedures_select ON public.emergency_procedures FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_emergency_procedures_write ON public.emergency_procedures;
CREATE POLICY rls_emergency_procedures_write ON public.emergency_procedures FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS ecf_admin ON public.employee_custom_fields;
CREATE POLICY ecf_admin ON public.employee_custom_fields FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS ecv_own ON public.employee_custom_values;
CREATE POLICY ecv_own ON public.employee_custom_values FOR ALL TO PUBLIC USING (((nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS ed_own ON public.employee_documents;
CREATE POLICY ed_own ON public.employee_documents FOR ALL TO PUBLIC USING (((nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS deny_select_all ON public.employee_mutations;
CREATE POLICY deny_select_all ON public.employee_mutations FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS core_all_service ON public.employees_core;
CREATE POLICY core_all_service ON public.employees_core FOR ALL TO service_role USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS core_select_auth ON public.employees_core;
CREATE POLICY core_select_auth ON public.employees_core FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS extended_all_service ON public.employees_extended;
CREATE POLICY extended_all_service ON public.employees_extended FOR ALL TO service_role USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS rls_authz_estate_blocks ON public.estate_blocks;
CREATE POLICY rls_authz_estate_blocks ON public.estate_blocks FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_estate_field ON public.estate_field;
CREATE POLICY rls_authz_estate_field ON public.estate_field FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_estate_harvest_select ON public.estate_harvest;
CREATE POLICY rls_estate_harvest_select ON public.estate_harvest FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_estate_harvest_write ON public.estate_harvest;
CREATE POLICY rls_estate_harvest_write ON public.estate_harvest FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_authz_estate_irrigation ON public.estate_irrigation;
CREATE POLICY rls_authz_estate_irrigation ON public.estate_irrigation FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_estate_nursery ON public.estate_nursery;
CREATE POLICY rls_authz_estate_nursery ON public.estate_nursery FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_estate_transport ON public.estate_transport;
CREATE POLICY rls_authz_estate_transport ON public.estate_transport FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_estate_yield ON public.estate_yield;
CREATE POLICY rls_authz_estate_yield ON public.estate_yield FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS deny_select_all ON public.exit_interviews;
CREATE POLICY deny_select_all ON public.exit_interviews FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS external_n_auth ON public.external_notification_logs;
CREATE POLICY external_n_auth ON public.external_notification_logs FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS external_n_auth ON public.external_notifications;
CREATE POLICY external_n_auth ON public.external_notifications FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS deny_select_all ON public.facility_requests;
CREATE POLICY deny_select_all ON public.facility_requests FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_fatigue_data_select ON public.fatigue_data;
CREATE POLICY rls_fatigue_data_select ON public.fatigue_data FOR SELECT TO PUBLIC USING (((nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_fatigue_data_write ON public.fatigue_data;
CREATE POLICY rls_fatigue_data_write ON public.fatigue_data FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS feature_fl_auth ON public.feature_flags;
CREATE POLICY feature_fl_auth ON public.feature_flags FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS deny_select_all ON public.final_settlements;
CREATE POLICY deny_select_all ON public.final_settlements FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.forum_posts;
CREATE POLICY deny_select_all ON public.forum_posts FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.forum_replies;
CREATE POLICY deny_select_all ON public.forum_replies FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_harvest_records_select ON public.harvest_records;
CREATE POLICY rls_harvest_records_select ON public.harvest_records FOR SELECT TO PUBLIC USING (((worker_nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_harvest_records_write ON public.harvest_records;
CREATE POLICY rls_harvest_records_write ON public.harvest_records FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.headcount_plans;
CREATE POLICY deny_select_all ON public.headcount_plans FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS all_service ON public.heavy_equipment;
CREATE POLICY all_service ON public.heavy_equipment FOR ALL TO service_role USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS select_auth ON public.heavy_equipment;
CREATE POLICY select_auth ON public.heavy_equipment FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS hr_ai_task_auth ON public.hr_ai_tasks;
CREATE POLICY hr_ai_task_auth ON public.hr_ai_tasks FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_attendance_read ON public.hr_attendance;
CREATE POLICY rls_hr_attendance_read ON public.hr_attendance FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_attendance_select ON public.hr_attendance;
CREATE POLICY rls_hr_attendance_select ON public.hr_attendance FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_attendance_write ON public.hr_attendance;
CREATE POLICY rls_hr_attendance_write ON public.hr_attendance FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_audit_c_auth ON public.hr_audit_chain;
CREATE POLICY hr_audit_c_auth ON public.hr_audit_chain FOR ALL TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS benefit_catalog_admin ON public.hr_benefit_catalog;
CREATE POLICY benefit_catalog_admin ON public.hr_benefit_catalog FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS hr_benefit_auth ON public.hr_benefit_catalog;
CREATE POLICY hr_benefit_auth ON public.hr_benefit_catalog FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_benefits_read ON public.hr_benefits;
CREATE POLICY rls_hr_benefits_read ON public.hr_benefits FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_benefits_select ON public.hr_benefits;
CREATE POLICY rls_hr_benefits_select ON public.hr_benefits FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_benefits_write ON public.hr_benefits;
CREATE POLICY rls_hr_benefits_write ON public.hr_benefits FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_calenda_auth ON public.hr_calendar;
CREATE POLICY hr_calenda_auth ON public.hr_calendar FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_capabil_authz ON public.hr_capability;
CREATE POLICY hr_capabil_authz ON public.hr_capability FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS deny_select_all ON public.hr_certifications;
CREATE POLICY deny_select_all ON public.hr_certifications FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS hr_coachin_authz ON public.hr_coaching;
CREATE POLICY hr_coachin_authz ON public.hr_coaching FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS coaching_catalog_admin ON public.hr_coaching_catalog;
CREATE POLICY coaching_catalog_admin ON public.hr_coaching_catalog FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS hr_coachin_auth ON public.hr_coaching_catalog;
CREATE POLICY hr_coachin_auth ON public.hr_coaching_catalog FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS competency_matrix_admin ON public.hr_competency_matrix;
CREATE POLICY competency_matrix_admin ON public.hr_competency_matrix FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS hr_compete_auth ON public.hr_competency_matrix;
CREATE POLICY hr_compete_auth ON public.hr_competency_matrix FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_complia_auth ON public.hr_compliance;
CREATE POLICY hr_complia_auth ON public.hr_compliance FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS compliance_catalog_admin ON public.hr_compliance_catalog;
CREATE POLICY compliance_catalog_admin ON public.hr_compliance_catalog FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS hr_complia_auth ON public.hr_compliance_catalog;
CREATE POLICY hr_complia_auth ON public.hr_compliance_catalog FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_critica_authz ON public.hr_critical;
CREATE POLICY hr_critica_authz ON public.hr_critical FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS document_types_admin ON public.hr_document_types;
CREATE POLICY document_types_admin ON public.hr_document_types FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS hr_documen_auth ON public.hr_document_types;
CREATE POLICY hr_documen_auth ON public.hr_document_types FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_engagement_read ON public.hr_engagement;
CREATE POLICY rls_hr_engagement_read ON public.hr_engagement FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_engagement_select ON public.hr_engagement;
CREATE POLICY rls_hr_engagement_select ON public.hr_engagement FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_engagement_write ON public.hr_engagement;
CREATE POLICY rls_hr_engagement_write ON public.hr_engagement FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_equipme_auth ON public.hr_equipment_util;
CREATE POLICY hr_equipme_auth ON public.hr_equipment_util FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_exit_cl_authz ON public.hr_exit_clearance;
CREATE POLICY hr_exit_cl_authz ON public.hr_exit_clearance FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS hr_finance_auth ON public.hr_finance_kpi;
CREATE POLICY hr_finance_auth ON public.hr_finance_kpi FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_kpi_cal_authz ON public.hr_kpi_calc_log;
CREATE POLICY hr_kpi_cal_authz ON public.hr_kpi_calc_log FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS hk_update ON public.hr_kpi_config;
CREATE POLICY hk_update ON public.hr_kpi_config FOR UPDATE TO PUBLIC USING (is_admin_or_owner());
DROP POLICY IF EXISTS hkc_select ON public.hr_kpi_config;
CREATE POLICY hkc_select ON public.hr_kpi_config FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_learning_read ON public.hr_learning;
CREATE POLICY rls_hr_learning_read ON public.hr_learning FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_learning_select ON public.hr_learning;
CREATE POLICY rls_hr_learning_select ON public.hr_learning FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_learning_write ON public.hr_learning;
CREATE POLICY rls_hr_learning_write ON public.hr_learning FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_hr_leave_read ON public.hr_leave;
CREATE POLICY rls_hr_leave_read ON public.hr_leave FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_leave_select ON public.hr_leave;
CREATE POLICY rls_hr_leave_select ON public.hr_leave FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_leave_write ON public.hr_leave;
CREATE POLICY rls_hr_leave_write ON public.hr_leave FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_medical_authz ON public.hr_medical_checkup;
CREATE POLICY hr_medical_authz ON public.hr_medical_checkup FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS hr_monthly_auth ON public.hr_monthly_snapshot;
CREATE POLICY hr_monthly_auth ON public.hr_monthly_snapshot FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_notifications_read ON public.hr_notifications;
CREATE POLICY rls_hr_notifications_read ON public.hr_notifications FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_notifications_select ON public.hr_notifications;
CREATE POLICY rls_hr_notifications_select ON public.hr_notifications FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_notifications_write ON public.hr_notifications;
CREATE POLICY rls_hr_notifications_write ON public.hr_notifications FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_okr_res_auth ON public.hr_okr_results;
CREATE POLICY hr_okr_res_auth ON public.hr_okr_results FOR ALL TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS ok_select ON public.hr_okrs;
CREATE POLICY ok_select ON public.hr_okrs FOR SELECT TO PUBLIC USING (((nrp = ( SELECT employees_master.nrp
   FROM employees_master
  WHERE (employees_master.auth_id = auth.uid())
 LIMIT 1)) OR is_admin_or_owner()));
DROP POLICY IF EXISTS hr_org_authz ON public.hr_org;
CREATE POLICY hr_org_authz ON public.hr_org FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS rls_hr_overtime_read ON public.hr_overtime;
CREATE POLICY rls_hr_overtime_read ON public.hr_overtime FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_overtime_select ON public.hr_overtime;
CREATE POLICY rls_hr_overtime_select ON public.hr_overtime FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_overtime_write ON public.hr_overtime;
CREATE POLICY rls_hr_overtime_write ON public.hr_overtime FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_hr_payroll_read ON public.hr_payroll;
CREATE POLICY rls_hr_payroll_read ON public.hr_payroll FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_payroll_select ON public.hr_payroll;
CREATE POLICY rls_hr_payroll_select ON public.hr_payroll FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_payroll_write ON public.hr_payroll;
CREATE POLICY rls_hr_payroll_write ON public.hr_payroll FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_penalty_auth ON public.hr_penalty_matrix;
CREATE POLICY hr_penalty_auth ON public.hr_penalty_matrix FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS penalty_matrix_admin ON public.hr_penalty_matrix;
CREATE POLICY penalty_matrix_admin ON public.hr_penalty_matrix FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS rls_hr_performance_read ON public.hr_performance;
CREATE POLICY rls_hr_performance_read ON public.hr_performance FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_performance_select ON public.hr_performance;
CREATE POLICY rls_hr_performance_select ON public.hr_performance FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_performance_write ON public.hr_performance;
CREATE POLICY rls_hr_performance_write ON public.hr_performance FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_plantat_authz ON public.hr_plantation_harvest;
CREATE POLICY hr_plantat_authz ON public.hr_plantation_harvest FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS hr_positio_auth ON public.hr_position_skills;
CREATE POLICY hr_positio_auth ON public.hr_position_skills FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS position_skills_admin ON public.hr_position_skills;
CREATE POLICY position_skills_admin ON public.hr_position_skills FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS deny_select_all ON public.hr_production;
CREATE POLICY deny_select_all ON public.hr_production FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS hr_product_authz ON public.hr_production_daily;
CREATE POLICY hr_product_authz ON public.hr_production_daily FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS hr_relatio_authz ON public.hr_relations;
CREATE POLICY hr_relatio_authz ON public.hr_relations FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS relations_admin ON public.hr_relations;
CREATE POLICY relations_admin ON public.hr_relations FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS rls_hr_requests_select ON public.hr_requests;
CREATE POLICY rls_hr_requests_select ON public.hr_requests FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_requests_write ON public.hr_requests;
CREATE POLICY rls_hr_requests_write ON public.hr_requests FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_safety_authz ON public.hr_safety;
CREATE POLICY hr_safety_authz ON public.hr_safety FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS deny_select_all ON public.hr_safety_incidents;
CREATE POLICY deny_select_all ON public.hr_safety_incidents FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS hr_shift_m_auth ON public.hr_shift_master;
CREATE POLICY hr_shift_m_auth ON public.hr_shift_master FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_shift_s_auth ON public.hr_shift_swaps;
CREATE POLICY hr_shift_s_auth ON public.hr_shift_swaps FOR ALL TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_skills_read ON public.hr_skills;
CREATE POLICY rls_hr_skills_read ON public.hr_skills FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_skills_select ON public.hr_skills;
CREATE POLICY rls_hr_skills_select ON public.hr_skills FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_skills_write ON public.hr_skills;
CREATE POLICY rls_hr_skills_write ON public.hr_skills FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hr_success_auth ON public.hr_succession;
CREATE POLICY hr_success_auth ON public.hr_succession FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS sc_select ON public.hr_succession_matrix;
CREATE POLICY sc_select ON public.hr_succession_matrix FOR SELECT TO PUBLIC USING (is_admin_or_owner());
DROP POLICY IF EXISTS succession_matrix_admin ON public.hr_succession_matrix;
CREATE POLICY succession_matrix_admin ON public.hr_succession_matrix FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS hr_survey__auth ON public.hr_survey_responses;
CREATE POLICY hr_survey__auth ON public.hr_survey_responses FOR ALL TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS sv_select ON public.hr_surveys;
CREATE POLICY sv_select ON public.hr_surveys FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS hr_talent__auth ON public.hr_talent_catalog;
CREATE POLICY hr_talent__auth ON public.hr_talent_catalog FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_task_bo_auth ON public.hr_task_board;
CREATE POLICY hr_task_bo_auth ON public.hr_task_board FOR ALL TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_tasks_select ON public.hr_tasks;
CREATE POLICY rls_hr_tasks_select ON public.hr_tasks FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_hr_tasks_write ON public.hr_tasks;
CREATE POLICY rls_hr_tasks_write ON public.hr_tasks FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS htc1_select ON public.hr_training_catalog;
CREATE POLICY htc1_select ON public.hr_training_catalog FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS training_catalog_admin ON public.hr_training_catalog;
CREATE POLICY training_catalog_admin ON public.hr_training_catalog FOR ALL TO PUBLIC USING ((EXISTS ( SELECT 1
   FROM user_roles
  WHERE ((user_roles.nrp = (auth.uid())::text) AND (user_roles.role_level >= 3)))));
DROP POLICY IF EXISTS rls_hr_voice_select ON public.hr_voice;
CREATE POLICY rls_hr_voice_select ON public.hr_voice FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_hr_voice_write ON public.hr_voice;
CREATE POLICY rls_hr_voice_write ON public.hr_voice FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS hvv_insert ON public.hr_voice_votes;
CREATE POLICY hvv_insert ON public.hr_voice_votes FOR INSERT TO PUBLIC WITH CHECK ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hvv_select ON public.hr_voice_votes;
CREATE POLICY hvv_select ON public.hr_voice_votes FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS hr_work_sc_auth ON public.hr_work_schedule;
CREATE POLICY hr_work_sc_auth ON public.hr_work_schedule FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS incentives_authz ON public.incentives;
CREATE POLICY incentives_authz ON public.incentives FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS imp_admin ON public.integration_marketplace;
CREATE POLICY imp_admin ON public.integration_marketplace FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.integrations;
CREATE POLICY deny_select_all ON public.integrations FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_irrigation_blocks_select ON public.irrigation_blocks;
CREATE POLICY rls_irrigation_blocks_select ON public.irrigation_blocks FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_irrigation_blocks_write ON public.irrigation_blocks;
CREATE POLICY rls_irrigation_blocks_write ON public.irrigation_blocks FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS all_service ON public.jsa_data;
CREATE POLICY all_service ON public.jsa_data FOR ALL TO service_role USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS select_auth ON public.jsa_data;
CREATE POLICY select_auth ON public.jsa_data FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS deny_select_all ON public.legal_documents;
CREATE POLICY deny_select_all ON public.legal_documents FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS lr_own ON public.letter_requests;
CREATE POLICY lr_own ON public.letter_requests FOR ALL TO PUBLIC USING (((nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS deny_select_all ON public.login_attempts;
CREATE POLICY deny_select_all ON public.login_attempts FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS md_pub ON public.master_divisions;
CREATE POLICY md_pub ON public.master_divisions FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS mes_pub ON public.master_employment_status;
CREATE POLICY mes_pub ON public.master_employment_status FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS mjl_pub ON public.master_job_levels;
CREATE POLICY mjl_pub ON public.master_job_levels FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS ml_pub ON public.master_locations;
CREATE POLICY ml_pub ON public.master_locations FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS mp_pub ON public.master_positions;
CREATE POLICY mp_pub ON public.master_positions FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS rls_mfa_factors ON public.mfa_factors;
CREATE POLICY rls_mfa_factors ON public.mfa_factors FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_mill_boiler_select ON public.mill_boiler;
CREATE POLICY rls_mill_boiler_select ON public.mill_boiler FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_mill_boiler_write ON public.mill_boiler;
CREATE POLICY rls_mill_boiler_write ON public.mill_boiler FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_authz_mill_breakdown ON public.mill_breakdown;
CREATE POLICY rls_authz_mill_breakdown ON public.mill_breakdown FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_mill_breakdowns_select ON public.mill_breakdowns;
CREATE POLICY rls_mill_breakdowns_select ON public.mill_breakdowns FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_mill_breakdowns_write ON public.mill_breakdowns;
CREATE POLICY rls_mill_breakdowns_write ON public.mill_breakdowns FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_mill_maintenance_select ON public.mill_maintenance;
CREATE POLICY rls_mill_maintenance_select ON public.mill_maintenance FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_mill_maintenance_write ON public.mill_maintenance;
CREATE POLICY rls_mill_maintenance_write ON public.mill_maintenance FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_mill_packing_select ON public.mill_packing;
CREATE POLICY rls_mill_packing_select ON public.mill_packing FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_mill_packing_write ON public.mill_packing;
CREATE POLICY rls_mill_packing_write ON public.mill_packing FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_mill_press_select ON public.mill_press;
CREATE POLICY rls_mill_press_select ON public.mill_press FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_mill_press_write ON public.mill_press;
CREATE POLICY rls_mill_press_write ON public.mill_press FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_authz_mill_qc ON public.mill_qc;
CREATE POLICY rls_authz_mill_qc ON public.mill_qc FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_mill_qc_results_select ON public.mill_qc_results;
CREATE POLICY rls_mill_qc_results_select ON public.mill_qc_results FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_mill_qc_results_write ON public.mill_qc_results;
CREATE POLICY rls_mill_qc_results_write ON public.mill_qc_results FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_authz_mill_shift ON public.mill_shift;
CREATE POLICY rls_authz_mill_shift ON public.mill_shift FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_mining_equipment_select ON public.mining_equipment;
CREATE POLICY rls_mining_equipment_select ON public.mining_equipment FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_mining_equipment_write ON public.mining_equipment;
CREATE POLICY rls_mining_equipment_write ON public.mining_equipment FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_authz_mining_fatigue ON public.mining_fatigue;
CREATE POLICY rls_authz_mining_fatigue ON public.mining_fatigue FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_mining_fuel ON public.mining_fuel;
CREATE POLICY rls_authz_mining_fuel ON public.mining_fuel FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_mining_jsa ON public.mining_jsa;
CREATE POLICY rls_authz_mining_jsa ON public.mining_jsa FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_mining_production ON public.mining_production;
CREATE POLICY rls_authz_mining_production ON public.mining_production FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_authz_mining_safety ON public.mining_safety;
CREATE POLICY rls_authz_mining_safety ON public.mining_safety FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS rls_mining_simper_select ON public.mining_simper;
CREATE POLICY rls_mining_simper_select ON public.mining_simper FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_mining_simper_write ON public.mining_simper;
CREATE POLICY rls_mining_simper_write ON public.mining_simper FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.module_definitions;
CREATE POLICY deny_select_all ON public.module_definitions FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS md_insert ON public.module_definitions;
CREATE POLICY md_insert ON public.module_definitions FOR INSERT TO PUBLIC WITH CHECK (true);
DROP POLICY IF EXISTS deny_select_all ON public.notification_config;
CREATE POLICY deny_select_all ON public.notification_config FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.notifications;
CREATE POLICY deny_select_all ON public.notifications FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_nursery_blocks_select ON public.nursery_blocks;
CREATE POLICY rls_nursery_blocks_select ON public.nursery_blocks FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_nursery_blocks_write ON public.nursery_blocks;
CREATE POLICY rls_nursery_blocks_write ON public.nursery_blocks FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS of_select ON public.offboarding_checklist;
CREATE POLICY of_select ON public.offboarding_checklist FOR SELECT TO PUBLIC USING (is_admin_or_owner());
DROP POLICY IF EXISTS os_select ON public.offline_sync;
CREATE POLICY os_select ON public.offline_sync FOR SELECT TO PUBLIC USING (((nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS deny_select_all ON public.onboarding_tasks;
CREATE POLICY deny_select_all ON public.onboarding_tasks FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_otp_attempts ON public.otp_attempts;
CREATE POLICY rls_otp_attempts ON public.otp_attempts FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_otp_store ON public.otp_store;
CREATE POLICY rls_otp_store ON public.otp_store FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS pr_own ON public.peer_recognitions;
CREATE POLICY pr_own ON public.peer_recognitions FOR SELECT TO PUBLIC USING (((to_nrp = authz_current_nrp()) OR (from_nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS deny_select_all ON public.performance_notes;
CREATE POLICY deny_select_all ON public.performance_notes FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS psi_read ON public.permission_set_items;
CREATE POLICY psi_read ON public.permission_set_items FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS all_service ON public.production_daily;
CREATE POLICY all_service ON public.production_daily FOR ALL TO service_role USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS select_auth ON public.production_daily;
CREATE POLICY select_auth ON public.production_daily FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS deny_select_all ON public.push_subscriptions;
CREATE POLICY deny_select_all ON public.push_subscriptions FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS push_subs_insert ON public.push_subscriptions;
CREATE POLICY push_subs_insert ON public.push_subscriptions FOR INSERT TO PUBLIC WITH CHECK (true);
DROP POLICY IF EXISTS deny_select_all ON public.rate_limits;
CREATE POLICY deny_select_all ON public.rate_limits FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.referrals;
CREATE POLICY deny_select_all ON public.referrals FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.reimbursements;
CREATE POLICY deny_select_all ON public.reimbursements FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rr_own ON public.resignation_requests;
CREATE POLICY rr_own ON public.resignation_requests FOR ALL TO PUBLIC USING (((nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS deny_select_all ON public.reviews_360;
CREATE POLICY deny_select_all ON public.reviews_360 FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.role_codes;
CREATE POLICY deny_select_all ON public.role_codes FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rps_read ON public.role_permission_sets;
CREATE POLICY rps_read ON public.role_permission_sets FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_safety_incidents_select ON public.safety_incidents;
CREATE POLICY rls_safety_incidents_select ON public.safety_incidents FOR SELECT TO PUBLIC USING (((reporter_nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_safety_incidents_write ON public.safety_incidents;
CREATE POLICY rls_safety_incidents_write ON public.safety_incidents FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.salary_adjustments;
CREATE POLICY deny_select_all ON public.salary_adjustments FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.schema_migrations;
CREATE POLICY deny_select_all ON public.schema_migrations FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.screening_results;
CREATE POLICY deny_select_all ON public.screening_results FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_session_tokens ON public.session_tokens;
CREATE POLICY rls_session_tokens ON public.session_tokens FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.settings;
CREATE POLICY deny_select_all ON public.settings FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS st_update ON public.settings;
CREATE POLICY st_update ON public.settings FOR UPDATE TO PUBLIC USING (is_admin_or_owner());
DROP POLICY IF EXISTS rls_shift_assignments_select ON public.shift_assignments;
CREATE POLICY rls_shift_assignments_select ON public.shift_assignments FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_shift_assignments_write ON public.shift_assignments;
CREATE POLICY rls_shift_assignments_write ON public.shift_assignments FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.shift_swaps;
CREATE POLICY deny_select_all ON public.shift_swaps FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS rls_simper_data_select ON public.simper_data;
CREATE POLICY rls_simper_data_select ON public.simper_data FOR SELECT TO PUBLIC USING (((nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_simper_data_write ON public.simper_data;
CREATE POLICY rls_simper_data_write ON public.simper_data FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS simulation_auth ON public.simulation_logs;
CREATE POLICY simulation_auth ON public.simulation_logs FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS deny_select_all ON public.simulations;
CREATE POLICY deny_select_all ON public.simulations FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.sites;
CREATE POLICY deny_select_all ON public.sites FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS sso_provid_auth ON public.sso_providers;
CREATE POLICY sso_provid_auth ON public.sso_providers FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS deny_select_all ON public.support_tickets;
CREATE POLICY deny_select_all ON public.support_tickets FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.system_announcements;
CREATE POLICY deny_select_all ON public.system_announcements FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.system_changelog;
CREATE POLICY deny_select_all ON public.system_changelog FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.system_owner_identity;
CREATE POLICY deny_select_all ON public.system_owner_identity FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS tp_select ON public.tier_pricing;
CREATE POLICY tp_select ON public.tier_pricing FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS timesheets_authz ON public.timesheets;
CREATE POLICY timesheets_authz ON public.timesheets FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));
DROP POLICY IF EXISTS rls_transport_dispatch_select ON public.transport_dispatch;
CREATE POLICY rls_transport_dispatch_select ON public.transport_dispatch FOR SELECT TO PUBLIC USING (((driver_nrp = authz_current_nrp()) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_transport_dispatch_write ON public.transport_dispatch;
CREATE POLICY rls_transport_dispatch_write ON public.transport_dispatch FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS deny_select_all ON public.travel_requests;
CREATE POLICY deny_select_all ON public.travel_requests FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS deny_select_all ON public.user_consents;
CREATE POLICY deny_select_all ON public.user_consents FOR SELECT TO PUBLIC USING (false);
DROP POLICY IF EXISTS ura_admin ON public.user_role_assignments;
CREATE POLICY ura_admin ON public.user_role_assignments FOR ALL TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_user_roles_select ON public.user_roles;
CREATE POLICY rls_user_roles_select ON public.user_roles FOR SELECT TO PUBLIC USING ((authz_in_scope(nrp) OR authz_check_admin('employee.view_all'::text)));
DROP POLICY IF EXISTS rls_user_roles_write ON public.user_roles;
CREATE POLICY rls_user_roles_write ON public.user_roles FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text)) WITH CHECK (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS admin_read_vacancies ON public.vacancies;
CREATE POLICY admin_read_vacancies ON public.vacancies FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS vacancies_auth ON public.vacancies;
CREATE POLICY vacancies_auth ON public.vacancies FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS vr_pub ON public.validation_rules;
CREATE POLICY vr_pub ON public.validation_rules FOR SELECT TO PUBLIC USING (true);
DROP POLICY IF EXISTS vc_admin ON public.vendor_contracts;
CREATE POLICY vc_admin ON public.vendor_contracts FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS vendor_admin ON public.vendors;
CREATE POLICY vendor_admin ON public.vendors FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS webhook_co_auth ON public.webhook_configs;
CREATE POLICY webhook_co_auth ON public.webhook_configs FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS wd_admin ON public.webhook_deliveries;
CREATE POLICY wd_admin ON public.webhook_deliveries FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS webhook_lo_auth ON public.webhook_logs;
CREATE POLICY webhook_lo_auth ON public.webhook_logs FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS ws_admin ON public.webhook_subscriptions;
CREATE POLICY ws_admin ON public.webhook_subscriptions FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS rls_authz_whistleblowers ON public.whistleblowers;
CREATE POLICY rls_authz_whistleblowers ON public.whistleblowers FOR ALL TO PUBLIC USING ((authz_in_scope(authz_current_nrp()) OR authz_check_admin('employee.view_all'::text) OR (EXISTS ( SELECT 1
   FROM system_owner_identity
  WHERE ((system_owner_identity.auth_id = auth.uid()) AND (system_owner_identity.is_active = true))))));
DROP POLICY IF EXISTS whistleblo_auth ON public.whistleblowers;
CREATE POLICY whistleblo_auth ON public.whistleblowers FOR SELECT TO PUBLIC USING ((auth.uid() IS NOT NULL));
DROP POLICY IF EXISTS rls_worker_passwords ON public.worker_passwords;
CREATE POLICY rls_worker_passwords ON public.worker_passwords FOR ALL TO PUBLIC USING (authz_check_admin('employee.view_all'::text));
DROP POLICY IF EXISTS workforce__authz ON public.workforce_simulations;
CREATE POLICY workforce__authz ON public.workforce_simulations FOR SELECT TO PUBLIC USING (((auth.uid() IS NOT NULL) AND (authz_in_scope(nrp) OR authz_has_permission('employee.view_all'::text))));

-- ── TRIGGERS ────────────────────────────────────────────────────
DROP TRIGGER IF EXISTS trg_audit_hash_chain ON public.audit_log;
CREATE TRIGGER trg_audit_hash_chain BEFORE INSERT ON audit_log FOR EACH ROW EXECUTE FUNCTION audit_log_hash_chain();
DROP TRIGGER IF EXISTS trg_audit ON public.employees_core;
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON employees_core FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_attendance ON public.hr_attendance;
CREATE TRIGGER trg_audit_hr_attendance AFTER INSERT OR DELETE OR UPDATE ON hr_attendance FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_benefits ON public.hr_benefits;
CREATE TRIGGER trg_audit_hr_benefits AFTER INSERT OR DELETE OR UPDATE ON hr_benefits FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_engagement ON public.hr_engagement;
CREATE TRIGGER trg_audit_hr_engagement AFTER INSERT OR DELETE OR UPDATE ON hr_engagement FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_learning ON public.hr_learning;
CREATE TRIGGER trg_audit_hr_learning AFTER INSERT OR DELETE OR UPDATE ON hr_learning FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_leave ON public.hr_leave;
CREATE TRIGGER trg_audit_hr_leave AFTER INSERT OR DELETE OR UPDATE ON hr_leave FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_notifications ON public.hr_notifications;
CREATE TRIGGER trg_audit_hr_notifications AFTER INSERT OR DELETE OR UPDATE ON hr_notifications FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_okrs ON public.hr_okrs;
CREATE TRIGGER trg_audit_hr_okrs AFTER INSERT OR DELETE OR UPDATE ON hr_okrs FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_hr_okrs_updated ON public.hr_okrs;
CREATE TRIGGER trg_hr_okrs_updated BEFORE UPDATE ON hr_okrs FOR EACH ROW EXECUTE FUNCTION update_audit_timestamp();
DROP TRIGGER IF EXISTS trg_audit_hr_overtime ON public.hr_overtime;
CREATE TRIGGER trg_audit_hr_overtime AFTER INSERT OR DELETE OR UPDATE ON hr_overtime FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_payroll ON public.hr_payroll;
CREATE TRIGGER trg_audit_hr_payroll AFTER INSERT OR DELETE OR UPDATE ON hr_payroll FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_performance ON public.hr_performance;
CREATE TRIGGER trg_audit_hr_performance AFTER INSERT OR DELETE OR UPDATE ON hr_performance FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_requests ON public.hr_requests;
CREATE TRIGGER trg_audit_hr_requests AFTER INSERT OR DELETE OR UPDATE ON hr_requests FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_safety ON public.hr_safety;
CREATE TRIGGER trg_audit_hr_safety AFTER INSERT OR DELETE OR UPDATE ON hr_safety FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_skills ON public.hr_skills;
CREATE TRIGGER trg_audit_hr_skills AFTER INSERT OR DELETE OR UPDATE ON hr_skills FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_surveys ON public.hr_surveys;
CREATE TRIGGER trg_audit_hr_surveys AFTER INSERT OR DELETE OR UPDATE ON hr_surveys FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_hr_surveys_updated ON public.hr_surveys;
CREATE TRIGGER trg_hr_surveys_updated BEFORE UPDATE ON hr_surveys FOR EACH ROW EXECUTE FUNCTION update_audit_timestamp();
DROP TRIGGER IF EXISTS trg_audit_hr_tasks ON public.hr_tasks;
CREATE TRIGGER trg_audit_hr_tasks AFTER INSERT OR DELETE OR UPDATE ON hr_tasks FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_hr_voice ON public.hr_voice;
CREATE TRIGGER trg_audit_hr_voice AFTER INSERT OR DELETE OR UPDATE ON hr_voice FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_reviews_360 ON public.reviews_360;
CREATE TRIGGER trg_audit_reviews_360 AFTER INSERT OR DELETE OR UPDATE ON reviews_360 FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_user_role_assignments ON public.user_role_assignments;
CREATE TRIGGER trg_audit_user_role_assignments AFTER INSERT OR DELETE OR UPDATE ON user_role_assignments FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_audit_user_roles ON public.user_roles;
CREATE TRIGGER trg_audit_user_roles AFTER INSERT OR DELETE OR UPDATE ON user_roles FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_prevent_duplicate_owner ON public.user_roles;
CREATE TRIGGER trg_prevent_duplicate_owner BEFORE INSERT OR UPDATE ON user_roles FOR EACH ROW EXECUTE FUNCTION fn_prevent_duplicate_owner();
DROP TRIGGER IF EXISTS trg_audit_worker_passwords ON public.worker_passwords;
CREATE TRIGGER trg_audit_worker_passwords AFTER INSERT OR DELETE OR UPDATE ON worker_passwords FOR EACH ROW EXECUTE FUNCTION _generic_audit_trigger_fixed();
DROP TRIGGER IF EXISTS trg_employees_master_delete ON public.employees_master;
CREATE TRIGGER trg_employees_master_delete INSTEAD OF DELETE ON employees_master FOR EACH ROW EXECUTE FUNCTION employees_master_delete_trigger();
DROP TRIGGER IF EXISTS trg_employees_master_insert ON public.employees_master;
CREATE TRIGGER trg_employees_master_insert INSTEAD OF INSERT ON employees_master FOR EACH ROW EXECUTE FUNCTION employees_master_insert_trigger();
DROP TRIGGER IF EXISTS trg_employees_master_update ON public.employees_master;
CREATE TRIGGER trg_employees_master_update INSTEAD OF UPDATE ON employees_master FOR EACH ROW EXECUTE FUNCTION employees_master_update_trigger();

-- ── COMMENTS ────────────────────────────────────────────────────
COMMENT ON TABLE public.role_codes IS 'Fix #14 §L2 — master daftar role_code. FK menggantikan CHECK user_roles_role_check. is_active = metadata (UI/docs), bukan gate runtime.';
COMMENT ON TABLE public.schema_migrations IS 'Tracks all applied DB migrations (A7 versioning system)';
COMMENT ON FUNCTION public.get_dashboard_stats() IS 'Auth-only (auth.uid() IS NULL -> deny). Intentionally NOT admin-only: consumed by worker Dashboard, Analytics, Admin, WorkforceSimulation. See C-P1-03 batch 10.';

-- ── ACL: NORMALISASI (revoke dulu, baru grant persis seperti DB live) ──
-- MENGAPA REVOKE DULU: platform Supabase memberi anon/authenticated hak bawaan
-- pada SETIAP objek baru di schema public. Kalau baseline hanya mengeluarkan
-- GRANT, maka semua REVOKE dari migrasi 172/221/226 HILANG pada instalasi baru
-- — artinya perusahaan baru mendapat DB yang LEBIH TERBUKA daripada DB live.
-- Pola revoke-lalu-grant di bawah membuat ACL instalasi baru = ACL live,
-- apa pun bawaan platform.
REVOKE ALL ON TABLE public.active_sessions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.admin_division_access FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.admin_roles FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.ai_conversations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.ai_documents FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.ai_rate_limits FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.announcements FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.api_keys FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.api_rate_limits FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.approval_config FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.asset_assignments FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.assets FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.audit_chain FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.audit_log FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.audit_log_owner FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.auth_testing_override FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.badges FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.branding FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.bu_divisions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.bu_subscription FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.budget_allocation FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.business_unit_modules FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.business_units FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.candidate_pipeline FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.certifications FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.circuit_breaker FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.company_config FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.company_licenses FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.config_categories FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.corporate_licenses FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.daftar_baru FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.dashboard_cache FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.data_cache FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.data_retention_rules FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.disciplinary_records FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.emergency_procedures FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.employee_custom_fields FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.employee_custom_values FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.employee_documents FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.employee_mutations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.employees_core FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.employees_extended FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.estate_blocks FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.estate_field FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.estate_harvest FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.estate_irrigation FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.estate_nursery FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.estate_transport FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.estate_yield FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.exit_interviews FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.external_notification_logs FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.external_notifications FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.facility_requests FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.fatigue_data FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.feature_flags FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.final_settlements FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.forum_posts FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.forum_replies FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.harvest_records FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.headcount_plans FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.heavy_equipment FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_ai_tasks FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_attendance FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_audit_chain FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_benefit_catalog FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_benefits FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_calendar FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_capability FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_certifications FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_coaching FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_coaching_catalog FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_competency_matrix FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_compliance FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_compliance_catalog FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_critical FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_document_types FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_engagement FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_equipment_util FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_exit_clearance FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_finance_kpi FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_kpi_calc_log FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_kpi_config FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_learning FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_leave FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_medical_checkup FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_monthly_snapshot FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_notifications FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_okr_results FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_okrs FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_org FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_overtime FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_payroll FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_penalty_matrix FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_performance FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_plantation_harvest FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_position_skills FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_production FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_production_daily FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_relations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_requests FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_safety FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_safety_incidents FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_shift_master FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_shift_swaps FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_skills FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_succession FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_succession_matrix FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_survey_responses FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_surveys FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_talent_catalog FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_task_board FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_tasks FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_training_catalog FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_voice FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_voice_votes FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.hr_work_schedule FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.incentives FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.integration_marketplace FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.integrations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.irrigation_blocks FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.jsa_data FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.legal_documents FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.letter_requests FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.login_attempts FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.master_divisions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.master_employment_status FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.master_job_levels FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.master_locations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.master_positions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mfa_factors FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_boiler FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_breakdown FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_breakdowns FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_maintenance FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_packing FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_press FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_qc FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_qc_results FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mill_shift FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mining_equipment FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mining_fatigue FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mining_fuel FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mining_jsa FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mining_production FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mining_safety FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.mining_simper FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.module_definitions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.notification_config FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.notifications FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.nursery_blocks FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.offboarding_checklist FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.offline_sync FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.onboarding_tasks FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.otp_attempts FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.otp_store FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.peer_recognitions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.performance_notes FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.permission_set_items FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.production_daily FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.push_subscriptions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.rate_limits FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.referrals FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.reimbursements FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.resignation_requests FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.reviews_360 FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.role_codes FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.role_permission_sets FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.safety_incidents FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.salary_adjustments FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.schema_migrations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.screening_results FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.session_tokens FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.settings FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.shift_assignments FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.shift_swaps FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.simper_data FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.simulation_logs FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.simulations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.sites FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.sso_providers FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.support_tickets FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.system_announcements FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.system_changelog FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.system_owner_identity FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.tier_pricing FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.timesheets FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.transport_dispatch FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.travel_requests FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.user_consents FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.user_role_assignments FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.user_roles FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.vacancies FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.validation_rules FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.vendor_contracts FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.vendors FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.webhook_configs FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.webhook_deliveries FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.webhook_logs FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.webhook_subscriptions FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.whistleblowers FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.worker_passwords FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.workforce_simulations FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON TABLE public.employees_master FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.active_sessions_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.admin_division_access_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.admin_roles_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.ai_rate_limits_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.api_keys_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.api_rate_limits_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.approval_config_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.asset_assignments_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.audit_chain_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.audit_log_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.bu_divisions_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.bu_subscription_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.budget_allocation_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.daftar_baru_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.dashboard_cache_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.dispatch_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.emergency_procedures_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.employee_custom_fields_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.employee_custom_values_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.employee_mutations_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.external_notification_logs_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.external_notifications_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.fatigue_data_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.harvest_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.headcount_plans_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_attendance_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_audit_chain_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_capability_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_coaching_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_competency_matrix_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_critical_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_engagement_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_equipment_util_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_exit_clearance_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_finance_kpi_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_kpi_calc_log_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_kpi_config_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_learning_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_leave_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_medical_checkup_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_monthly_snapshot_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_okr_results_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_okrs_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_payroll_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_penalty_matrix_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_performance_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_plantation_harvest_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_position_skills_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_production_daily_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_production_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_relations_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_requests_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_safety_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_safety_incidents_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_shift_swaps_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_succession_matrix_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_survey_responses_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_surveys_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.hr_task_board_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.irrigation_blocks_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.login_attempts_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.master_divisions_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.master_employment_status_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.master_job_levels_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.master_locations_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.master_positions_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.mill_boiler_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.mill_breakdowns_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.mill_maintenance_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.mill_packing_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.mill_press_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.mill_qc_results_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.nursery_blocks_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.offboarding_checklist_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.performance_notes_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.permission_set_items_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.production_daily_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.push_subscriptions_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.rate_limits_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.role_permission_sets_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.schema_migrations_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.shift_assignments_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.simulation_logs_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.sso_providers_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.system_owner_identity_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.timesheets_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.user_consents_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.user_role_assignments_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.validation_rules_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.webhook_configs_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.webhook_logs_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.workforce_simulations_id_seq FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._audit_payroll_change() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._audit_role_change() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._generic_audit_trigger() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._generic_audit_trigger_fixed() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._get_admin_bu_filter() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._get_caller_nrp() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._is_admin_or_owner() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._is_admin_or_owner_caller() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public._legacy_get_estate_blocks_paged(p_page integer, p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.activate_license(p_license_key text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.add_okr_result(p_okr_id integer, p_kr text, p_target numeric, p_unit text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.add_perf_note(p_nrp text, p_type text, p_text text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.add_performance_note(p_nrp text, p_author text, p_type text, p_content text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_approve_facility_request(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_approve_leave(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_approve_overtime(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_approve_pending(p_id integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_approve_request(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_approve_shift_swap(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_broadcast_announcement(p_ann_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_bulk_approve(p_ids integer[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_bulk_approve_pending(p_ids integer[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_bulk_reject_pending(p_ids integer[], p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_candidate_pipeline(p_vacancy_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_change_password(p_old_password text, p_new_password text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_create_webhook(p_name text, p_url text, p_events text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_deactivate_worker(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_delete_webhook(p_id bigint) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_export_sheet(p_sheet text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_asset_assignments() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_assets() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_audit_chain() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_audit_log() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_badges() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_budget() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_certifications() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_divisions() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_employee_stats() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_employees(p_search text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_estate_blocks() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_exit_interviews() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_external_notifications() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_facility_requests() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_feature_flags() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_kpi_by_division() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_kpi_overview() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_kpi_trend() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_learning() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_leave() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_low_performers() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_master_data() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_okr() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_org_structure() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_overtime() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_payroll(p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_payroll_secure(p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_payroll_summary(p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_pending() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_pending_requests() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_referrals() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_role_matrix() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_settlements() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_sso_providers() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_summary() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_surveys() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_timesheet() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_top_performers() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_vacancies() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_webhook_logs() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_webhooks() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_whistleblower() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_manage_vacancies(p_action text, p_id text, p_pos text, p_dept text, p_quota integer, p_qual text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_pusat_manage_admin(p_action text, p_nrp text, p_role_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_facility_request(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_leave(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_overtime(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_pending(p_id integer, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_request(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_shift_swap(p_id text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reset_mfa(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reset_worker_password(p_nrp text, p_new_password text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_set_feature_flag(p_name text, p_enabled boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_set_role(p_nrp text, p_level integer, p_scope text, p_plan text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_toggle_webhook(p_id bigint, p_active boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_update_idea_status(p_idea_id text, p_status text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.ai_check_rate_limit(p_nrp text, p_max_queries integer, p_max_tokens bigint) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.ai_detect_anomalies() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.ai_flight_risk(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.ai_record_query(p_nrp text, p_tokens integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.ai_summarize_employee(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.apply_data_retention() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.apply_migration(p_version text, p_filename text, p_checksum text, p_description text, p_execution_ms integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.approve_team_request(p_id text, p_status text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.ask_copilot(p_nrp text, p_question text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.audit_log_hash_chain() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.auth_testing_override_bypass(p_nrp text, p_type text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_check_admin(p_permission text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_current_nrp() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_get_bu() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_get_scope() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_has_permission(p_permission_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_has_role(p_role_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_in_scope(p_target_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.authz_is_owner() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.auto_reject_ot() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.billing_module_enabled(p_module_code text, p_bu_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.cache_get(p_key text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.cache_set(p_key text, p_value text, p_ttl integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.calculate_all_payroll(p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.calculate_incentive(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.calculate_monthly_kpi(p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.calculate_payroll_components(p_nrp text, p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.calculate_workforce_health() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.change_password(p_nrp text, p_old_password text, p_new_password text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_access_(p_nrp text, p_min_level integer, p_min_tier text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_action_permission(p_module text, p_action text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_contract_expiry() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_login_lockout(p_identifier text, p_attempt_type text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_mfa_status(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_migrations(p_expected_files text[]) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_module_access(p_module_code text, p_required_role_level integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_module_entitlement(p_module_code text, p_business_unit_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_owner_identity() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_pkwt_expiry(p_days_before integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_rate_limit(p_identifier text, p_action text, p_max_count integer, p_window_minutes integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_rate_limit(p_identifier text, p_endpoint text, p_max_requests integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_registration_status(p_query text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.checkin_asset(p_asset_id text, p_condition text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.checkout_asset(p_asset_id text, p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.cleanup_audit_log(p_days integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.cleanup_expired_otps() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.cleanup_login_attempts() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.cleanup_rate_limits() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.clock_in(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.clock_out(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.complete_onboarding_task(p_task_id integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_facility_request(p_nrp text, p_type text, p_desc text, p_priority text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_forum_post(p_nrp text, p_title text, p_content text, p_category text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_harvest_record(p_nrp text, p_block text, p_weight_kg numeric, p_ripe_pct numeric, p_quality text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_okr(p_nrp text, p_periode text, p_objective text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_overtime_request(p_nrp text, p_date date, p_hours numeric, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_reimbursement(p_nrp text, p_travel_id text, p_category text, p_amount numeric) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_shift_swap(p_req text, p_tgt text, p_date date, p_req_shift text, p_tgt_shift text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_task(p_assignee text, p_title text, p_due date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_task(p_nrp text, p_assigner text, p_title text, p_desc text, p_priority text, p_due date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_travel_request(p_nrp text, p_dest text, p_purpose text, p_start date, p_end date, p_cost numeric) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.create_worker_request(p_nrp text, p_type text, p_detail text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.decrypt_pii(p_encrypted bytea) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.delete_my_data(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.download_payslip(p_nrp text, p_periode text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.download_tax_form(p_nrp text, p_year integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.employees_master_delete_trigger() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.employees_master_insert_trigger() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.employees_master_update_trigger() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.encrypt_existing_pii() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.encrypt_pii(p_text text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.export_attendance(p_periode text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.export_employees() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.export_leave() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.export_org() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.export_payroll(p_periode text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.fn_prevent_duplicate_owner() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.generate_admin_otp() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.generate_attendance_summary(p_date text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.generate_license(p_business_unit_id text, p_tier integer, p_licensee_name text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.generate_narrative(p_tab text, p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.generate_worker_otp(p_nrp text, p_nik text, p_password text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_active_sessions() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_active_surveys() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_active_system_announcements() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_ai_tasks() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_announcements() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_anomaly_details() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_anomaly_sentinel() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_assets(p_category text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_audit_chain() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_audit_log_actions() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_audit_log_owner(p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_audit_log_v2(p_action_type text, p_from timestamp with time zone, p_to timestamp with time zone, p_limit integer, p_offset integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_auto_healing_actions() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_boiler_status(p_site_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_branding() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_branding_public() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_breakdown_log(p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_bu_tier(p_business_unit_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_business_units_for_owner() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_cached(p_key text, p_ttl integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_calendar_holidays(p_year integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_candidate_pipeline(p_vacancy_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_career_path(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_company_config() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_compensation_intelligence(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_config_value(p_category text, p_key text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_continuous_perf_team(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_conversation_stats() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_corporate_licenses() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_current_user_context() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_dashboard_stats() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_disciplinary_records() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_early_warning() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_employee_pii(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_employee_reset_target(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_employee_reset_targets() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_enabled_modules(p_area text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_enabled_modules_legacy_noarg() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_estate_blocks() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_executive_summary() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_exit_clearance(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_exit_interviews(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_fatigue_data(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_field_status(p_bu_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_final_settlement(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_flight_risk_details() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_flight_risk_list() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_forum_posts() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_harvest_records() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_heavy_equipment(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_incentives(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_industry_admin_stats(p_industry text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_irrigation_status(p_bu_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_jsa_list(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_kpi_by_division() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_login_attempt_stats() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_maintenance_schedule(p_site_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_master_data() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_medical_checkup(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_mill_production(p_site_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_modules_for_owner() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_my_facility_requests() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_my_okrs(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_my_permissions() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_narrative(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_near_miss_data(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_notification_config() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_nursery_data() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_offboarding_checklist(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_onboarding_tasks(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_organization_health() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_overtime_data(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_overtime_data(p_nrp text, p_from date, p_to date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_owner_email() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_owner_employees_by_bu() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_owner_overview_stats() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_packing_log(p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_pending_approvals(p_approver_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_performance_notes(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_pkwt_expiry_alert() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_press_status(p_site_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_production_daily(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_qc_results(p_limit integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_reviews_360(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_role_overview() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_safety_incidents(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_salary_adjustments() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_screening_results() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_shift_assignments(p_date date, p_shift text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_shift_schedule() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_shift_swaps(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_simper_list(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_simulations() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_skills_intelligence(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_succession(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_survey_results(p_survey_id integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_talent_marketplace() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_task_board(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_team_data(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_team_narrative(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_team_requests(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_tier_pricing() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_timesheets(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_transport_dispatch() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_travel_requests(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_turnover_prediction() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_user_bu_id() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_user_context_by_auth_id(p_auth_id uuid) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_whistleblowers() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_work_schedule(p_divisi text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_activities(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_attendance(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_badges(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_benefits(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_certifications(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_engagement(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_kpi(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_learning(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_leave(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_medical(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_narrative(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_overtime(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_payroll(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_payroll_secure(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_profile(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_referrals(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_requests() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_requests(p_nrp text, p_type text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_status(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_worker_tasks(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_workforce_planning() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_yield_data(p_bu_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.grant_consent(p_nrp text, p_type text, p_given boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.hit_rate_limit(p_identifier text, p_action text, p_max integer, p_window_seconds integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.is_admin_or_owner() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.list_ideas() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.log_owner_override(p_action text, p_target_type text, p_target_id text, p_details jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.login_worker(p_nrp text, p_nik text, p_password text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.login_worker_by_email(p_email text, p_password text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.mask_pii(p_text text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.match_documents(query_embedding vector, match_count integer, filter_context text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.mfa_check_status(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.mfa_disable(p_nrp text, p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.mfa_enroll(p_nrp text, p_label text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.mfa_verify_and_activate(p_nrp text, p_factor_id text, p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.mfa_verify_login(p_nrp text, p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.move_candidate(p_id text, p_stage text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.offline_sync_push(p_payload jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_assign_admin_user(p_nrp text, p_role_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_create_admin_role(p_role_code text, p_role_name text, p_scope_type text, p_scope_id text, p_permissions jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_create_announcement(p_title text, p_message text, p_priority text, p_target_audience text, p_expiry_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_create_bu(p_unit_code text, p_unit_name text, p_description text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_create_changelog(p_version text, p_title text, p_description text, p_changes jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_create_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_create_integration(p_name text, p_type text, p_config jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_create_system_announcement(p_title text, p_message text, p_type text, p_dismissible boolean, p_end_at timestamp with time zone) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_deactivate_employee(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_delete_admin_role(p_role_id integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_delete_announcement(p_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_delete_bu(p_bu_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_delete_integration(p_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_delete_system_announcement(p_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_force_logout(p_nrp text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_activity_stats() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_admin_accounts() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_admin_roles() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_announcements() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_changelog() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_employees(p_bu_id text, p_search text, p_limit integer, p_offset integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_integrations() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_retention_rules() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_security_settings() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_system_announcements() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_tickets() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_get_usage_analytics() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_login(p_email text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_override_context(p_admin_action text, p_module text, p_record_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_set_tier(p_bu_id text, p_tier integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_toggle_lock(p_module_code text, p_enable boolean, p_bu_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_update_admin_role(p_role_id integer, p_role_name text, p_permissions jsonb, p_is_active boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_update_bu(p_bu_id text, p_unit_name text, p_description text, p_is_active boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_update_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_update_retention_rule(p_id text, p_retention_days integer, p_archive_enabled boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_update_role(p_nrp text, p_role text, p_role_level integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.owner_update_ticket_status(p_ticket_id text, p_status text, p_assigned_to text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.process_payroll_batch(p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.process_request(p_request_id text, p_action text, p_note text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.record_login_attempt(p_identifier text, p_attempt_type text, p_success boolean, p_ip_address text, p_user_agent text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.register_session(p_session_id text, p_ip text, p_ua text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.reply_forum_post(p_post_id uuid, p_nrp text, p_content text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.report_safety_incident(p_nrp text, p_type text, p_zone text, p_desc text, p_severity text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.request_letter(p_nrp text, p_type text, p_purpose text, p_notes text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.request_shift_swap(p_requester text, p_target text, p_req_date date, p_target_date date) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.request_training(p_nrp text, p_code text, p_reason text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.reset_password(p_nrp text, p_token text, p_new_password text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.rls_auto_enable() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.run_auto_healing() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.run_daily_intelligence() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.run_early_detection() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.run_monthly_intelligence() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.run_monthly_kpi(p_period text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.run_simulation(p_turnover_change numeric) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.run_workforce_simulation(p_years integer, p_pct numeric, p_division text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.send_recognition(p_to_nrp text, p_message text, p_badge text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.set_cache(p_key text, p_data jsonb, p_ttl integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_idea(p_nrp text, p_title text, p_description text, p_category text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_referral(p_nrp text, p_name text, p_email text, p_position text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_registration(p_nrp text, p_nik text, p_nama text, p_password text, p_email text, p_divisi text, p_posisi text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_reimbursement(p_nrp text, p_category text, p_amount numeric, p_description text, p_receipt_url text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_request(p_nrp text, p_type text, p_details text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_resignation(p_nrp text, p_resign_date date, p_last_work_date date, p_reason text, p_notes text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_survey(p_survey_id integer, p_nrp text, p_answers jsonb, p_score integer) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_travel_request(p_nrp text, p_destination text, p_purpose text, p_start_date date, p_end_date date, p_estimated_cost numeric) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_voice(p_type text, p_nrp text, p_title text, p_details text, p_anonymous boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.submit_whistleblower(p_category text, p_desc text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.tier_msg_(p_feature text, p_min_tier text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_ai_task_status(p_id text, p_status text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_audit_timestamp() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_branding(p_company_name text, p_tagline text, p_logo_url text, p_primary_color text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_company_config(p_config_id text, p_value jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_company_config_bulk(p_updates jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_notification_config(p_id text, p_email_enabled boolean, p_push_enabled boolean) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_task_status(p_id integer, p_status text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.update_task_status(p_task_id text, p_status text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.upload_document(p_nrp text, p_doc_type text, p_doc_name text, p_file_url text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.upsert_document(p_title text, p_content text, p_context text, p_embedding vector, p_metadata jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.validate_license(p_business_unit_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_admin_otp(p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_admin_otp_core(p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_audit_chain(p_start_id integer, p_end_id integer, p_mode text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_mfa(p_nrp text, p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_mfa_core(p_nrp text, p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_migration_checksum(p_filename text, p_expected_checksum text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_worker_otp(p_nrp text, p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.verify_worker_otp_core(p_nrp text, p_code text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.vote_idea(p_idea_id text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.worker_change_password(p_nrp text, p_old text, p_new text) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.worker_logout() FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.worker_update_profile(p_nrp text, p_no_hp text, p_alamat text, p_agama text, p_media_sosial jsonb, p_jenjang_pendidikan text, p_no_bpjs_kesehatan text, p_no_bpjs_ketenagakerjaan text, p_riwayat_penyakit text, p_komorbid text, p_alergi text, p_nama_bank text, p_no_rekening text, p_nama_rekening text, p_lokasi_penempatan text) FROM PUBLIC, anon, authenticated, service_role;

-- SAPUAN SCHEMA-WIDE (wajib): tanpa ini objek apa pun yang luput didaftar
-- (mis. tabel baru hasil generator) mewarisi hak bawaan platform (anon ALL)
-- → DB perusahaan baru LEBIH TERBUKA daripada DB live.
-- Sejak SQL-08 tidak ada lagi partisi dinamis hr_attendance_* saat instalasi;
-- sapuan tetap dipertahankan sebagai jaring pengaman ACL.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC, anon, authenticated, service_role;
-- Sapuan di atas MENGHAPUS semua hak, lalu blok GRANT di bawah mengembalikannya
-- persis seperti DB live (per objek). Urutan ini tidak boleh dibalik.

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.active_sessions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.active_sessions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.active_sessions TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.active_sessions_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.active_sessions_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.active_sessions_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.active_sessions_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.admin_division_access TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.admin_division_access TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.admin_division_access TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_division_access_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_division_access_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_division_access_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_division_access_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.admin_roles TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.admin_roles TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.admin_roles TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_roles_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_roles_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_roles_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.admin_roles_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_conversations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_conversations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_conversations TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_documents TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_documents TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_documents TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_rate_limits TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_rate_limits TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.ai_rate_limits TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.ai_rate_limits_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.ai_rate_limits_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.ai_rate_limits_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.ai_rate_limits_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.announcements TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.announcements TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.announcements TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.api_keys TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.api_keys TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.api_keys TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_keys_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_keys_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_keys_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_keys_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.api_rate_limits TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.api_rate_limits TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.api_rate_limits TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_rate_limits_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_rate_limits_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_rate_limits_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.api_rate_limits_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.approval_config TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.approval_config TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.approval_config TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.approval_config_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.approval_config_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.approval_config_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.approval_config_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.asset_assignments TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.asset_assignments TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.asset_assignments TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.asset_assignments_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.asset_assignments_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.asset_assignments_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.asset_assignments_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.assets TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.assets TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.assets TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_chain TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_chain TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_chain TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_chain_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_chain_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_chain_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_chain_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_log TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_log TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_log TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_log_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_log_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_log_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.audit_log_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_log_owner TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_log_owner TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.audit_log_owner TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.auth_testing_override TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.auth_testing_override TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.auth_testing_override TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.auth_testing_override TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.auth_testing_override_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.auth_testing_override_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.auth_testing_override_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.auth_testing_override_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.badges TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.badges TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.badges TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.branding TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.branding TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.branding TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.bu_divisions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.bu_divisions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.bu_divisions TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_divisions_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_divisions_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_divisions_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_divisions_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.bu_subscription TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.bu_subscription TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.bu_subscription TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_subscription_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_subscription_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_subscription_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.bu_subscription_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.budget_allocation TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.budget_allocation TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.budget_allocation TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.budget_allocation_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.budget_allocation_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.budget_allocation_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.budget_allocation_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.business_unit_modules TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.business_unit_modules TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.business_unit_modules TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.business_units TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.business_units TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.business_units TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.candidate_pipeline TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.candidate_pipeline TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.candidate_pipeline TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.certifications TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.certifications TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.certifications TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.circuit_breaker TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.circuit_breaker TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.circuit_breaker TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.circuit_breaker TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.company_config TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.company_config TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.company_config TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.company_licenses TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.company_licenses TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.company_licenses TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.company_licenses TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.config_categories TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.config_categories TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.config_categories TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.corporate_licenses TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.corporate_licenses TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.corporate_licenses TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.daftar_baru TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.daftar_baru TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.daftar_baru TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.daftar_baru_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.daftar_baru_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.daftar_baru_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.daftar_baru_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.dashboard_cache TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.dashboard_cache TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.dashboard_cache TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dashboard_cache_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dashboard_cache_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dashboard_cache_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dashboard_cache_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.data_cache TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.data_cache TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.data_cache TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.data_cache TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.data_retention_rules TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.data_retention_rules TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.data_retention_rules TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.disciplinary_records TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.disciplinary_records TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.disciplinary_records TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dispatch_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dispatch_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dispatch_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.dispatch_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.emergency_procedures TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.emergency_procedures TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.emergency_procedures TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.emergency_procedures_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.emergency_procedures_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.emergency_procedures_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.emergency_procedures_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_fields TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_fields TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_fields TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_fields TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_fields_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_fields_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_fields_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_fields_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_values TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_values TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_values TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_custom_values TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_values_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_values_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_values_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_custom_values_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_documents TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_documents TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_documents TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_documents TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_mutations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_mutations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employee_mutations TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_mutations_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_mutations_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_mutations_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.employee_mutations_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_core TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_core TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_core TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_core TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_extended TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_extended TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_extended TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_extended TO service_role;
GRANT MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE ON TABLE public.employees_master TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_master TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.employees_master TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_blocks TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_blocks TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_blocks TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_field TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_field TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_field TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_harvest TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_harvest TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_harvest TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_irrigation TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_irrigation TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_irrigation TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_nursery TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_nursery TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_nursery TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_transport TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_transport TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_transport TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_yield TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_yield TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.estate_yield TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.exit_interviews TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.exit_interviews TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.exit_interviews TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.external_notification_logs TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.external_notification_logs TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.external_notification_logs TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notification_logs_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notification_logs_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notification_logs_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notification_logs_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.external_notifications TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.external_notifications TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.external_notifications TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notifications_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notifications_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notifications_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.external_notifications_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.facility_requests TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.facility_requests TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.facility_requests TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.fatigue_data TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.fatigue_data TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.fatigue_data TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.fatigue_data TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.fatigue_data_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.fatigue_data_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.fatigue_data_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.fatigue_data_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.feature_flags TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.feature_flags TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.feature_flags TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.final_settlements TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.final_settlements TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.final_settlements TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.forum_posts TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.forum_posts TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.forum_posts TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.forum_replies TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.forum_replies TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.forum_replies TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.harvest_records TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.harvest_records TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.harvest_records TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.harvest_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.harvest_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.harvest_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.harvest_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.headcount_plans TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.headcount_plans TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.headcount_plans TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.headcount_plans_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.headcount_plans_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.headcount_plans_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.headcount_plans_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.heavy_equipment TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.heavy_equipment TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.heavy_equipment TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.heavy_equipment TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_ai_tasks TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_ai_tasks TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_ai_tasks TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_attendance TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_attendance TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_attendance TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_attendance_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_attendance_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_attendance_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_attendance_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_audit_chain TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_audit_chain TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_audit_chain TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_audit_chain_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_audit_chain_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_audit_chain_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_audit_chain_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_benefit_catalog TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_benefit_catalog TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_benefit_catalog TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_benefits TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_benefits TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_benefits TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_calendar TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_calendar TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_calendar TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_capability TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_capability TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_capability TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_capability_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_capability_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_capability_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_capability_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_coaching TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_coaching TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_coaching TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_coaching_catalog TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_coaching_catalog TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_coaching_catalog TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_coaching_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_coaching_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_coaching_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_coaching_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_competency_matrix TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_competency_matrix TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_competency_matrix TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_competency_matrix_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_competency_matrix_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_competency_matrix_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_competency_matrix_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_compliance TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_compliance TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_compliance TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_compliance_catalog TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_compliance_catalog TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_compliance_catalog TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_critical TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_critical TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_critical TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_critical_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_critical_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_critical_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_critical_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_document_types TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_document_types TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_document_types TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_engagement TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_engagement TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_engagement TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_engagement_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_engagement_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_engagement_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_engagement_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_equipment_util TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_equipment_util TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_equipment_util TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_equipment_util_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_equipment_util_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_equipment_util_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_equipment_util_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_exit_clearance TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_exit_clearance TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_exit_clearance TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_exit_clearance_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_exit_clearance_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_exit_clearance_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_exit_clearance_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_finance_kpi TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_finance_kpi TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_finance_kpi TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_finance_kpi_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_finance_kpi_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_finance_kpi_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_finance_kpi_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_kpi_calc_log TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_kpi_calc_log TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_kpi_calc_log TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_calc_log_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_calc_log_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_calc_log_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_calc_log_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_kpi_config TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_kpi_config TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_kpi_config TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_config_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_config_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_config_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_kpi_config_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_learning TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_learning TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_learning TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_learning_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_learning_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_learning_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_learning_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_leave TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_leave TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_leave TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_leave_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_leave_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_leave_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_leave_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_medical_checkup TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_medical_checkup TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_medical_checkup TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_medical_checkup_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_medical_checkup_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_medical_checkup_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_medical_checkup_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_monthly_snapshot TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_monthly_snapshot TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_monthly_snapshot TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_monthly_snapshot_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_monthly_snapshot_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_monthly_snapshot_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_monthly_snapshot_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_notifications TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_notifications TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_notifications TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_okr_results TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_okr_results TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_okr_results TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okr_results_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okr_results_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okr_results_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okr_results_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_okrs TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_okrs TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_okrs TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okrs_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okrs_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okrs_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_okrs_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_org TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_org TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_org TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_overtime TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_overtime TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_overtime TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_payroll TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_payroll TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_payroll TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_payroll_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_payroll_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_payroll_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_payroll_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_penalty_matrix TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_penalty_matrix TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_penalty_matrix TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_penalty_matrix_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_penalty_matrix_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_penalty_matrix_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_penalty_matrix_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_performance TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_performance TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_performance TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_performance_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_performance_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_performance_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_performance_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_plantation_harvest TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_plantation_harvest TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_plantation_harvest TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_plantation_harvest_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_plantation_harvest_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_plantation_harvest_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_plantation_harvest_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_position_skills TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_position_skills TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_position_skills TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_position_skills_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_position_skills_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_position_skills_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_position_skills_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_production TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_production TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_production TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_production TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_production_daily TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_production_daily TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_production_daily TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_daily_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_daily_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_daily_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_daily_id_seq TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_production_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_relations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_relations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_relations TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_relations_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_relations_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_relations_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_relations_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_requests TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_requests TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_requests TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_safety TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_safety TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_safety TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_safety_incidents TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_safety_incidents TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_safety_incidents TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_safety_incidents TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_incidents_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_incidents_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_incidents_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_safety_incidents_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_shift_master TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_shift_master TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_shift_master TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_shift_swaps TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_shift_swaps TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_shift_swaps TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_shift_swaps_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_shift_swaps_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_shift_swaps_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_shift_swaps_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_skills TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_skills TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_skills TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_succession TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_succession TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_succession TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_succession_matrix TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_succession_matrix TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_succession_matrix TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_succession_matrix_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_succession_matrix_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_succession_matrix_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_succession_matrix_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_survey_responses TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_survey_responses TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_survey_responses TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_survey_responses_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_survey_responses_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_survey_responses_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_survey_responses_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_surveys TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_surveys TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_surveys TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_surveys_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_surveys_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_surveys_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_surveys_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_talent_catalog TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_talent_catalog TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_talent_catalog TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_task_board TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_task_board TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_task_board TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_task_board_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_task_board_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_task_board_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.hr_task_board_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_tasks TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_tasks TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_tasks TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_training_catalog TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_training_catalog TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_training_catalog TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_voice TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_voice TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_voice TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_voice_votes TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_voice_votes TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_voice_votes TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_voice_votes TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_work_schedule TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_work_schedule TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.hr_work_schedule TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.incentives TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.incentives TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.incentives TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.integration_marketplace TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.integration_marketplace TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.integration_marketplace TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.integration_marketplace TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.integrations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.integrations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.integrations TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.irrigation_blocks TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.irrigation_blocks TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.irrigation_blocks TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.irrigation_blocks_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.irrigation_blocks_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.irrigation_blocks_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.irrigation_blocks_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.jsa_data TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.jsa_data TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.jsa_data TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.jsa_data TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.legal_documents TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.legal_documents TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.legal_documents TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.letter_requests TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.letter_requests TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.letter_requests TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.letter_requests TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.login_attempts TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.login_attempts TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.login_attempts TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.login_attempts_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.login_attempts_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.login_attempts_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.login_attempts_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_divisions TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_divisions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_divisions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_divisions TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_divisions_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_divisions_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_divisions_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_divisions_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_employment_status TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_employment_status TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_employment_status TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_employment_status TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_employment_status_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_employment_status_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_employment_status_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_employment_status_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_job_levels TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_job_levels TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_job_levels TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_job_levels TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_job_levels_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_job_levels_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_job_levels_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_job_levels_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_locations TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_locations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_locations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_locations TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_locations_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_locations_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_locations_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_locations_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_positions TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_positions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_positions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.master_positions TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_positions_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_positions_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_positions_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.master_positions_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mfa_factors TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mfa_factors TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mfa_factors TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_boiler TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_boiler TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_boiler TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_breakdown TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_breakdown TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_breakdown TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_breakdowns TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_breakdowns TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_breakdowns TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_breakdowns_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_breakdowns_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_breakdowns_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_breakdowns_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_maintenance TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_maintenance TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_maintenance TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_maintenance_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_maintenance_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_maintenance_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_maintenance_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_packing TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_packing TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_packing TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_packing_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_packing_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_packing_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_packing_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_press TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_press TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_press TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_press_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_press_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_press_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_press_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_qc TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_qc TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_qc TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_qc_results TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_qc_results TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_qc_results TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_qc_results_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_qc_results_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_qc_results_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.mill_qc_results_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_shift TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_shift TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mill_shift TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_equipment TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_equipment TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_equipment TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_fatigue TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_fatigue TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_fatigue TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_fuel TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_fuel TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_fuel TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_jsa TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_jsa TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_jsa TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_production TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_production TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_production TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_safety TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_safety TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_safety TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_simper TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_simper TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.mining_simper TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.module_definitions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.module_definitions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.module_definitions TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notification_config TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notification_config TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notification_config TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notifications TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notifications TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notifications TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notifications TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.nursery_blocks TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.nursery_blocks TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.nursery_blocks TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.nursery_blocks_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.nursery_blocks_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.nursery_blocks_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.nursery_blocks_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.offboarding_checklist TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.offboarding_checklist TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.offboarding_checklist TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.offboarding_checklist_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.offboarding_checklist_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.offboarding_checklist_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.offboarding_checklist_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.offline_sync TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.offline_sync TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.offline_sync TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.offline_sync TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.onboarding_tasks TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.onboarding_tasks TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.onboarding_tasks TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.otp_attempts TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.otp_attempts TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.otp_attempts TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.otp_store TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.otp_store TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.otp_store TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.peer_recognitions TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.peer_recognitions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.peer_recognitions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.peer_recognitions TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.performance_notes TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.performance_notes TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.performance_notes TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.performance_notes_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.performance_notes_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.performance_notes_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.performance_notes_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.permission_set_items TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.permission_set_items TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.permission_set_items TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.permission_set_items_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.permission_set_items_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.permission_set_items_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.permission_set_items_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_daily TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_daily TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_daily TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_daily TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.production_daily_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.production_daily_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.production_daily_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.production_daily_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.push_subscriptions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.push_subscriptions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.push_subscriptions TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.push_subscriptions_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.push_subscriptions_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.push_subscriptions_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.push_subscriptions_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.rate_limits TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.rate_limits TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.rate_limits TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.rate_limits_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.rate_limits_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.rate_limits_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.rate_limits_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.referrals TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.referrals TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.referrals TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.reimbursements TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.reimbursements TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.reimbursements TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.resignation_requests TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.resignation_requests TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.resignation_requests TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.resignation_requests TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.reviews_360 TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.reviews_360 TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.reviews_360 TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.role_permission_sets TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.role_permission_sets TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.role_permission_sets TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.role_permission_sets_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.role_permission_sets_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.role_permission_sets_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.role_permission_sets_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.safety_incidents TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.safety_incidents TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.safety_incidents TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.safety_incidents TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.salary_adjustments TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.salary_adjustments TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.salary_adjustments TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.schema_migrations TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.schema_migrations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.schema_migrations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.schema_migrations TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.schema_migrations_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.schema_migrations_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.schema_migrations_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.schema_migrations_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.screening_results TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.screening_results TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.screening_results TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.session_tokens TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.session_tokens TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.session_tokens TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.settings TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.settings TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.settings TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.shift_assignments TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.shift_assignments TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.shift_assignments TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.shift_assignments_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.shift_assignments_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.shift_assignments_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.shift_assignments_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.shift_swaps TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.shift_swaps TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.shift_swaps TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simper_data TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simper_data TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simper_data TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simper_data TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simulation_logs TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simulation_logs TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simulation_logs TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.simulation_logs_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.simulation_logs_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.simulation_logs_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.simulation_logs_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simulations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simulations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.simulations TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sites TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sites TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sites TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sso_providers TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sso_providers TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sso_providers TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.sso_providers_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.sso_providers_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.sso_providers_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.sso_providers_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.support_tickets TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.support_tickets TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.support_tickets TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_announcements TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_announcements TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_announcements TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_changelog TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_changelog TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_changelog TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_owner_identity TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_owner_identity TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.system_owner_identity TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.system_owner_identity_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.system_owner_identity_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.system_owner_identity_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.system_owner_identity_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.tier_pricing TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.tier_pricing TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.tier_pricing TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.tier_pricing TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.timesheets TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.timesheets TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.timesheets TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.timesheets_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.timesheets_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.timesheets_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.timesheets_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.transport_dispatch TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.transport_dispatch TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.transport_dispatch TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.travel_requests TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.travel_requests TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.travel_requests TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_consents TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_consents TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_consents TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_consents_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_consents_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_consents_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_consents_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_role_assignments TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_role_assignments TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_role_assignments TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_role_assignments_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_role_assignments_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_role_assignments_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.user_role_assignments_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_roles TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_roles TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.user_roles TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vacancies TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vacancies TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vacancies TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.validation_rules TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.validation_rules TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.validation_rules TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.validation_rules TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.validation_rules_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.validation_rules_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.validation_rules_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.validation_rules_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendor_contracts TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendor_contracts TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendor_contracts TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendor_contracts TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendors TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendors TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendors TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vendors TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_configs TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_configs TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_configs TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_configs_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_configs_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_configs_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_configs_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_deliveries TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_deliveries TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_deliveries TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_deliveries TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_logs TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_logs TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_logs TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_logs_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_logs_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_logs_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.webhook_logs_id_seq TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_subscriptions TO anon;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_subscriptions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_subscriptions TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.webhook_subscriptions TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.whistleblowers TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.whistleblowers TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.whistleblowers TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.worker_passwords TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.worker_passwords TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.worker_passwords TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.workforce_simulations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.workforce_simulations TO postgres;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.workforce_simulations TO service_role;
GRANT SELECT, UPDATE, USAGE ON TABLE public.workforce_simulations_id_seq TO anon;
GRANT SELECT, UPDATE, USAGE ON TABLE public.workforce_simulations_id_seq TO authenticated;
GRANT SELECT, UPDATE, USAGE ON TABLE public.workforce_simulations_id_seq TO postgres;
GRANT SELECT, UPDATE, USAGE ON TABLE public.workforce_simulations_id_seq TO service_role;

-- ── ACL: FUNGSI ─────────────────────────────────────────────────
GRANT EXECUTE ON FUNCTION public._audit_payroll_change() TO postgres;
GRANT EXECUTE ON FUNCTION public._audit_payroll_change() TO service_role;
GRANT EXECUTE ON FUNCTION public._audit_role_change() TO postgres;
GRANT EXECUTE ON FUNCTION public._audit_role_change() TO service_role;
GRANT EXECUTE ON FUNCTION public._generic_audit_trigger() TO postgres;
GRANT EXECUTE ON FUNCTION public._generic_audit_trigger() TO service_role;
GRANT EXECUTE ON FUNCTION public._generic_audit_trigger_fixed() TO postgres;
GRANT EXECUTE ON FUNCTION public._generic_audit_trigger_fixed() TO service_role;
GRANT EXECUTE ON FUNCTION public._get_admin_bu_filter() TO postgres;
GRANT EXECUTE ON FUNCTION public._get_admin_bu_filter() TO service_role;
GRANT EXECUTE ON FUNCTION public._get_caller_nrp() TO postgres;
GRANT EXECUTE ON FUNCTION public._get_caller_nrp() TO service_role;
GRANT EXECUTE ON FUNCTION public._is_admin_or_owner() TO postgres;
GRANT EXECUTE ON FUNCTION public._is_admin_or_owner() TO service_role;
GRANT EXECUTE ON FUNCTION public._is_admin_or_owner_caller() TO postgres;
GRANT EXECUTE ON FUNCTION public._is_admin_or_owner_caller() TO service_role;
GRANT EXECUTE ON FUNCTION public._legacy_get_estate_blocks_paged(p_page integer, p_limit integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public._legacy_get_estate_blocks_paged(p_page integer, p_limit integer) TO postgres;
GRANT EXECUTE ON FUNCTION public._legacy_get_estate_blocks_paged(p_page integer, p_limit integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.activate_license(p_license_key text) TO postgres;
GRANT EXECUTE ON FUNCTION public.activate_license(p_license_key text) TO service_role;
GRANT EXECUTE ON FUNCTION public.add_okr_result(p_okr_id integer, p_kr text, p_target numeric, p_unit text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.add_okr_result(p_okr_id integer, p_kr text, p_target numeric, p_unit text) TO postgres;
GRANT EXECUTE ON FUNCTION public.add_okr_result(p_okr_id integer, p_kr text, p_target numeric, p_unit text) TO service_role;
GRANT EXECUTE ON FUNCTION public.add_perf_note(p_nrp text, p_type text, p_text text) TO postgres;
GRANT EXECUTE ON FUNCTION public.add_perf_note(p_nrp text, p_type text, p_text text) TO service_role;
GRANT EXECUTE ON FUNCTION public.add_performance_note(p_nrp text, p_author text, p_type text, p_content text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.add_performance_note(p_nrp text, p_author text, p_type text, p_content text) TO postgres;
GRANT EXECUTE ON FUNCTION public.add_performance_note(p_nrp text, p_author text, p_type text, p_content text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_approve_facility_request(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_approve_facility_request(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_approve_facility_request(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_approve_leave(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_approve_leave(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_approve_leave(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_approve_overtime(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_approve_overtime(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_approve_overtime(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_approve_pending(p_id integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_approve_pending(p_id integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_approve_pending(p_id integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_approve_request(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_approve_request(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_approve_request(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_approve_shift_swap(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_approve_shift_swap(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_approve_shift_swap(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_broadcast_announcement(p_ann_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_broadcast_announcement(p_ann_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_bulk_approve(p_ids integer[]) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_bulk_approve(p_ids integer[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_bulk_approve_pending(p_ids integer[]) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_bulk_approve_pending(p_ids integer[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_bulk_reject_pending(p_ids integer[], p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_bulk_reject_pending(p_ids integer[], p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_candidate_pipeline(p_vacancy_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_candidate_pipeline(p_vacancy_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_change_password(p_old_password text, p_new_password text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_change_password(p_old_password text, p_new_password text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_change_password(p_old_password text, p_new_password text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_create_webhook(p_name text, p_url text, p_events text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_create_webhook(p_name text, p_url text, p_events text[]) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_create_webhook(p_name text, p_url text, p_events text[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_deactivate_worker(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_deactivate_worker(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_deactivate_worker(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_delete_webhook(p_id bigint) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_webhook(p_id bigint) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_delete_webhook(p_id bigint) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_export_sheet(p_sheet text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_export_sheet(p_sheet text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_export_sheet(p_sheet text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_asset_assignments() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_asset_assignments() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_asset_assignments() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_assets() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_assets() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_assets() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_audit_chain() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_audit_chain() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_audit_chain() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_audit_log() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_audit_log() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_audit_log() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_badges() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_badges() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_badges() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_budget() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_budget() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_budget() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_certifications() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_certifications() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_divisions() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_divisions() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_divisions() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_employee_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_employee_stats() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_employee_stats() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_employees(p_search text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_employees(p_search text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_employees(p_search text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_estate_blocks() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_estate_blocks() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_estate_blocks() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_exit_interviews() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_exit_interviews() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_exit_interviews() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_external_notifications() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_external_notifications() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_external_notifications() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_facility_requests() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_facility_requests() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_facility_requests() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_feature_flags() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_feature_flags() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_feature_flags() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_by_division() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_by_division() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_by_division() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_overview() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_overview() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_overview() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_trend() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_trend() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_trend() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_learning() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.admin_get_learning() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_learning() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_leave() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_leave() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_leave() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_low_performers() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_low_performers() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_low_performers() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_master_data() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_master_data() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_master_data() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_okr() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_okr() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_okr() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_org_structure() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_org_structure() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_org_structure() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_overtime() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_overtime() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_overtime() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll(p_period text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll(p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll(p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll_secure(p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll_secure(p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll_summary(p_period text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll_summary(p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll_summary(p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_pending() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_pending() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_pending_requests() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_pending_requests() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_pending_requests() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_referrals() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_referrals() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_referrals() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_role_matrix() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_role_matrix() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_role_matrix() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_settlements() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_settlements() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_settlements() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_sso_providers() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_sso_providers() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_sso_providers() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_summary() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_summary() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_surveys() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_surveys() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_surveys() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_timesheet() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_timesheet() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_timesheet() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_top_performers() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_top_performers() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_top_performers() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_vacancies() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_vacancies() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_vacancies() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_webhook_logs() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_webhook_logs() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_webhook_logs() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_webhooks() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_get_webhooks() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_webhooks() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_whistleblower() TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_get_whistleblower() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_manage_vacancies(p_action text, p_id text, p_pos text, p_dept text, p_quota integer, p_qual text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_manage_vacancies(p_action text, p_id text, p_pos text, p_dept text, p_quota integer, p_qual text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_pusat_manage_admin(p_action text, p_nrp text, p_role_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_pusat_manage_admin(p_action text, p_nrp text, p_role_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reject_facility_request(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reject_facility_request(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reject_facility_request(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reject_leave(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reject_leave(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reject_leave(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reject_overtime(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reject_overtime(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reject_overtime(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reject_pending(p_id integer, p_reason text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reject_pending(p_id integer, p_reason text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reject_pending(p_id integer, p_reason text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reject_request(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reject_request(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reject_request(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reject_shift_swap(p_id text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reject_shift_swap(p_id text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reject_shift_swap(p_id text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reset_mfa(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reset_mfa(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reset_worker_password(p_nrp text, p_new_password text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_reset_worker_password(p_nrp text, p_new_password text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_reset_worker_password(p_nrp text, p_new_password text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_set_feature_flag(p_name text, p_enabled boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_feature_flag(p_name text, p_enabled boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_set_feature_flag(p_name text, p_enabled boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_set_role(p_nrp text, p_level integer, p_scope text, p_plan text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_role(p_nrp text, p_level integer, p_scope text, p_plan text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_set_role(p_nrp text, p_level integer, p_scope text, p_plan text) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_toggle_webhook(p_id bigint, p_active boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_toggle_webhook(p_id bigint, p_active boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_toggle_webhook(p_id bigint, p_active boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_update_idea_status(p_idea_id text, p_status text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_update_idea_status(p_idea_id text, p_status text) TO postgres;
GRANT EXECUTE ON FUNCTION public.admin_update_idea_status(p_idea_id text, p_status text) TO service_role;
GRANT EXECUTE ON FUNCTION public.ai_check_rate_limit(p_nrp text, p_max_queries integer, p_max_tokens bigint) TO postgres;
GRANT EXECUTE ON FUNCTION public.ai_check_rate_limit(p_nrp text, p_max_queries integer, p_max_tokens bigint) TO service_role;
GRANT EXECUTE ON FUNCTION public.ai_detect_anomalies() TO postgres;
GRANT EXECUTE ON FUNCTION public.ai_detect_anomalies() TO service_role;
GRANT EXECUTE ON FUNCTION public.ai_flight_risk(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.ai_flight_risk(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.ai_record_query(p_nrp text, p_tokens integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.ai_record_query(p_nrp text, p_tokens integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.ai_summarize_employee(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.ai_summarize_employee(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.apply_data_retention() TO postgres;
GRANT EXECUTE ON FUNCTION public.apply_data_retention() TO service_role;
GRANT EXECUTE ON FUNCTION public.apply_migration(p_version text, p_filename text, p_checksum text, p_description text, p_execution_ms integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.apply_migration(p_version text, p_filename text, p_checksum text, p_description text, p_execution_ms integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.apply_migration(p_version text, p_filename text, p_checksum text, p_description text, p_execution_ms integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.approve_team_request(p_id text, p_status text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.approve_team_request(p_id text, p_status text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.approve_team_request(p_id text, p_status text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.ask_copilot(p_nrp text, p_question text) TO postgres;
GRANT EXECUTE ON FUNCTION public.ask_copilot(p_nrp text, p_question text) TO service_role;
GRANT EXECUTE ON FUNCTION public.audit_log_hash_chain() TO authenticated;
GRANT EXECUTE ON FUNCTION public.audit_log_hash_chain() TO postgres;
GRANT EXECUTE ON FUNCTION public.audit_log_hash_chain() TO service_role;
GRANT EXECUTE ON FUNCTION public.auth_testing_override_bypass(p_nrp text, p_type text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.auth_testing_override_bypass(p_nrp text, p_type text) TO postgres;
GRANT EXECUTE ON FUNCTION public.auth_testing_override_bypass(p_nrp text, p_type text) TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_check_admin(p_permission text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.authz_check_admin(p_permission text) TO postgres;
GRANT EXECUTE ON FUNCTION public.authz_check_admin(p_permission text) TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_current_nrp() TO authenticated;
GRANT EXECUTE ON FUNCTION public.authz_current_nrp() TO postgres;
GRANT EXECUTE ON FUNCTION public.authz_current_nrp() TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_get_bu() TO postgres;
GRANT EXECUTE ON FUNCTION public.authz_get_bu() TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_get_scope() TO postgres;
GRANT EXECUTE ON FUNCTION public.authz_get_scope() TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_has_permission(p_permission_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.authz_has_permission(p_permission_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.authz_has_permission(p_permission_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_has_role(p_role_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.authz_has_role(p_role_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_in_scope(p_target_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.authz_in_scope(p_target_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.authz_in_scope(p_target_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.authz_is_owner() TO authenticated;
GRANT EXECUTE ON FUNCTION public.authz_is_owner() TO postgres;
GRANT EXECUTE ON FUNCTION public.auto_reject_ot() TO postgres;
GRANT EXECUTE ON FUNCTION public.auto_reject_ot() TO service_role;
GRANT EXECUTE ON FUNCTION public.billing_module_enabled(p_module_code text, p_bu_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.billing_module_enabled(p_module_code text, p_bu_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.cache_get(p_key text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cache_get(p_key text) TO postgres;
GRANT EXECUTE ON FUNCTION public.cache_get(p_key text) TO service_role;
GRANT EXECUTE ON FUNCTION public.cache_set(p_key text, p_value text, p_ttl integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cache_set(p_key text, p_value text, p_ttl integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.cache_set(p_key text, p_value text, p_ttl integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.calculate_all_payroll(p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.calculate_all_payroll(p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.calculate_incentive(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.calculate_incentive(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.calculate_incentive(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.calculate_monthly_kpi(p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.calculate_monthly_kpi(p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.calculate_payroll_components(p_nrp text, p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.calculate_payroll_components(p_nrp text, p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.calculate_workforce_health() TO postgres;
GRANT EXECUTE ON FUNCTION public.calculate_workforce_health() TO service_role;
GRANT EXECUTE ON FUNCTION public.change_password(p_nrp text, p_old_password text, p_new_password text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.change_password(p_nrp text, p_old_password text, p_new_password text) TO postgres;
GRANT EXECUTE ON FUNCTION public.change_password(p_nrp text, p_old_password text, p_new_password text) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_access_(p_nrp text, p_min_level integer, p_min_tier text) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_access_(p_nrp text, p_min_level integer, p_min_tier text) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_action_permission(p_module text, p_action text) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_action_permission(p_module text, p_action text) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_contract_expiry() TO postgres;
GRANT EXECUTE ON FUNCTION public.check_contract_expiry() TO service_role;
GRANT EXECUTE ON FUNCTION public.check_login_lockout(p_identifier text, p_attempt_type text) TO anon;
GRANT EXECUTE ON FUNCTION public.check_login_lockout(p_identifier text, p_attempt_type text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_login_lockout(p_identifier text, p_attempt_type text) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_login_lockout(p_identifier text, p_attempt_type text) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_mfa_status(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_mfa_status(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_migrations(p_expected_files text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_migrations(p_expected_files text[]) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_migrations(p_expected_files text[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_module_access(p_module_code text, p_required_role_level integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_module_access(p_module_code text, p_required_role_level integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_module_access(p_module_code text, p_required_role_level integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_module_entitlement(p_module_code text, p_business_unit_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_module_entitlement(p_module_code text, p_business_unit_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_owner_identity() TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_owner_identity() TO postgres;
GRANT EXECUTE ON FUNCTION public.check_owner_identity() TO service_role;
GRANT EXECUTE ON FUNCTION public.check_pkwt_expiry(p_days_before integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_pkwt_expiry(p_days_before integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_rate_limit(p_identifier text, p_action text, p_max_count integer, p_window_minutes integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_rate_limit(p_identifier text, p_action text, p_max_count integer, p_window_minutes integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_rate_limit(p_identifier text, p_endpoint text, p_max_requests integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_rate_limit(p_identifier text, p_endpoint text, p_max_requests integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_registration_status(p_query text) TO anon;
GRANT EXECUTE ON FUNCTION public.check_registration_status(p_query text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_registration_status(p_query text) TO postgres;
GRANT EXECUTE ON FUNCTION public.check_registration_status(p_query text) TO service_role;
GRANT EXECUTE ON FUNCTION public.checkin_asset(p_asset_id text, p_condition text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.checkin_asset(p_asset_id text, p_condition text) TO postgres;
GRANT EXECUTE ON FUNCTION public.checkin_asset(p_asset_id text, p_condition text) TO service_role;
GRANT EXECUTE ON FUNCTION public.checkout_asset(p_asset_id text, p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.checkout_asset(p_asset_id text, p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.checkout_asset(p_asset_id text, p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.cleanup_audit_log(p_days integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.cleanup_audit_log(p_days integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.cleanup_expired_otps() TO postgres;
GRANT EXECUTE ON FUNCTION public.cleanup_expired_otps() TO service_role;
GRANT EXECUTE ON FUNCTION public.cleanup_login_attempts() TO postgres;
GRANT EXECUTE ON FUNCTION public.cleanup_login_attempts() TO service_role;
GRANT EXECUTE ON FUNCTION public.cleanup_rate_limits() TO authenticated;
GRANT EXECUTE ON FUNCTION public.cleanup_rate_limits() TO postgres;
GRANT EXECUTE ON FUNCTION public.cleanup_rate_limits() TO service_role;
GRANT EXECUTE ON FUNCTION public.clock_in(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.clock_in(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.clock_in(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.clock_out(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.clock_out(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.clock_out(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.complete_onboarding_task(p_task_id integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.complete_onboarding_task(p_task_id integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_facility_request(p_nrp text, p_type text, p_desc text, p_priority text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_facility_request(p_nrp text, p_type text, p_desc text, p_priority text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_facility_request(p_nrp text, p_type text, p_desc text, p_priority text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_forum_post(p_nrp text, p_title text, p_content text, p_category text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_forum_post(p_nrp text, p_title text, p_content text, p_category text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_forum_post(p_nrp text, p_title text, p_content text, p_category text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_harvest_record(p_nrp text, p_block text, p_weight_kg numeric, p_ripe_pct numeric, p_quality text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_harvest_record(p_nrp text, p_block text, p_weight_kg numeric, p_ripe_pct numeric, p_quality text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_harvest_record(p_nrp text, p_block text, p_weight_kg numeric, p_ripe_pct numeric, p_quality text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_okr(p_nrp text, p_periode text, p_objective text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_okr(p_nrp text, p_periode text, p_objective text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_okr(p_nrp text, p_periode text, p_objective text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_overtime_request(p_nrp text, p_date date, p_hours numeric, p_reason text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_overtime_request(p_nrp text, p_date date, p_hours numeric, p_reason text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_reimbursement(p_nrp text, p_travel_id text, p_category text, p_amount numeric) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_reimbursement(p_nrp text, p_travel_id text, p_category text, p_amount numeric) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_shift_swap(p_req text, p_tgt text, p_date date, p_req_shift text, p_tgt_shift text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_shift_swap(p_req text, p_tgt text, p_date date, p_req_shift text, p_tgt_shift text) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_task(p_assignee text, p_title text, p_due date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_task(p_assignee text, p_title text, p_due date) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_task(p_assignee text, p_title text, p_due date) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_task(p_nrp text, p_assigner text, p_title text, p_desc text, p_priority text, p_due date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_task(p_nrp text, p_assigner text, p_title text, p_desc text, p_priority text, p_due date) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_task(p_nrp text, p_assigner text, p_title text, p_desc text, p_priority text, p_due date) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_travel_request(p_nrp text, p_dest text, p_purpose text, p_start date, p_end date, p_cost numeric) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_travel_request(p_nrp text, p_dest text, p_purpose text, p_start date, p_end date, p_cost numeric) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_worker_request(p_nrp text, p_type text, p_detail text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_worker_request(p_nrp text, p_type text, p_detail text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.create_worker_request(p_nrp text, p_type text, p_detail text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.decrypt_pii(p_encrypted bytea) TO postgres;
GRANT EXECUTE ON FUNCTION public.decrypt_pii(p_encrypted bytea) TO service_role;
GRANT EXECUTE ON FUNCTION public.delete_my_data(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.delete_my_data(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.download_payslip(p_nrp text, p_periode text) TO postgres;
GRANT EXECUTE ON FUNCTION public.download_payslip(p_nrp text, p_periode text) TO service_role;
GRANT EXECUTE ON FUNCTION public.download_tax_form(p_nrp text, p_year integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.download_tax_form(p_nrp text, p_year integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.employees_master_delete_trigger() TO authenticated;
GRANT EXECUTE ON FUNCTION public.employees_master_delete_trigger() TO postgres;
GRANT EXECUTE ON FUNCTION public.employees_master_delete_trigger() TO service_role;
GRANT EXECUTE ON FUNCTION public.employees_master_insert_trigger() TO authenticated;
GRANT EXECUTE ON FUNCTION public.employees_master_insert_trigger() TO postgres;
GRANT EXECUTE ON FUNCTION public.employees_master_insert_trigger() TO service_role;
GRANT EXECUTE ON FUNCTION public.employees_master_update_trigger() TO authenticated;
GRANT EXECUTE ON FUNCTION public.employees_master_update_trigger() TO postgres;
GRANT EXECUTE ON FUNCTION public.employees_master_update_trigger() TO service_role;
GRANT EXECUTE ON FUNCTION public.encrypt_existing_pii() TO postgres;
GRANT EXECUTE ON FUNCTION public.encrypt_existing_pii() TO service_role;
GRANT EXECUTE ON FUNCTION public.encrypt_pii(p_text text) TO postgres;
GRANT EXECUTE ON FUNCTION public.encrypt_pii(p_text text) TO service_role;
GRANT EXECUTE ON FUNCTION public.export_attendance(p_periode text) TO postgres;
GRANT EXECUTE ON FUNCTION public.export_attendance(p_periode text) TO service_role;
GRANT EXECUTE ON FUNCTION public.export_employees() TO postgres;
GRANT EXECUTE ON FUNCTION public.export_employees() TO service_role;
GRANT EXECUTE ON FUNCTION public.export_leave() TO postgres;
GRANT EXECUTE ON FUNCTION public.export_leave() TO service_role;
GRANT EXECUTE ON FUNCTION public.export_org() TO postgres;
GRANT EXECUTE ON FUNCTION public.export_org() TO service_role;
GRANT EXECUTE ON FUNCTION public.export_payroll(p_periode text) TO postgres;
GRANT EXECUTE ON FUNCTION public.export_payroll(p_periode text) TO service_role;
GRANT EXECUTE ON FUNCTION public.fn_prevent_duplicate_owner() TO postgres;
GRANT EXECUTE ON FUNCTION public.fn_prevent_duplicate_owner() TO service_role;
GRANT EXECUTE ON FUNCTION public.generate_admin_otp() TO authenticated;
GRANT EXECUTE ON FUNCTION public.generate_admin_otp() TO postgres;
GRANT EXECUTE ON FUNCTION public.generate_admin_otp() TO service_role;
GRANT EXECUTE ON FUNCTION public.generate_attendance_summary(p_date text) TO postgres;
GRANT EXECUTE ON FUNCTION public.generate_attendance_summary(p_date text) TO service_role;
GRANT EXECUTE ON FUNCTION public.generate_license(p_business_unit_id text, p_tier integer, p_licensee_name text) TO postgres;
GRANT EXECUTE ON FUNCTION public.generate_license(p_business_unit_id text, p_tier integer, p_licensee_name text) TO service_role;
GRANT EXECUTE ON FUNCTION public.generate_narrative(p_tab text, p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.generate_narrative(p_tab text, p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.generate_worker_otp(p_nrp text, p_nik text, p_password text) TO anon;
GRANT EXECUTE ON FUNCTION public.generate_worker_otp(p_nrp text, p_nik text, p_password text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.generate_worker_otp(p_nrp text, p_nik text, p_password text) TO postgres;
GRANT EXECUTE ON FUNCTION public.generate_worker_otp(p_nrp text, p_nik text, p_password text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_active_sessions() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_active_sessions() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_active_sessions() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_active_surveys() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_active_surveys() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_active_surveys() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_active_system_announcements() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_active_system_announcements() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_ai_tasks() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_ai_tasks() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_announcements() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_announcements() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_announcements() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_anomaly_details() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_anomaly_details() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_anomaly_sentinel() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_anomaly_sentinel() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_anomaly_sentinel() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_assets(p_category text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_assets(p_category text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_audit_chain() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_audit_chain() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_audit_log_actions() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_audit_log_actions() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_audit_log_actions() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_audit_log_owner(p_limit integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_audit_log_owner(p_limit integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_audit_log_owner(p_limit integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_audit_log_v2(p_action_type text, p_from timestamp with time zone, p_to timestamp with time zone, p_limit integer, p_offset integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_audit_log_v2(p_action_type text, p_from timestamp with time zone, p_to timestamp with time zone, p_limit integer, p_offset integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_audit_log_v2(p_action_type text, p_from timestamp with time zone, p_to timestamp with time zone, p_limit integer, p_offset integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_auto_healing_actions() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_auto_healing_actions() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_auto_healing_actions() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_boiler_status(p_site_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_boiler_status(p_site_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_boiler_status(p_site_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_branding() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_branding() TO anon;
GRANT EXECUTE ON FUNCTION public.get_branding() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_branding() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_branding() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_branding_public() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_branding_public() TO anon;
GRANT EXECUTE ON FUNCTION public.get_branding_public() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_branding_public() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_branding_public() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_breakdown_log(p_limit integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_breakdown_log(p_limit integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_breakdown_log(p_limit integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_bu_tier(p_business_unit_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_bu_tier(p_business_unit_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_business_units_for_owner() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_business_units_for_owner() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_business_units_for_owner() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_cached(p_key text, p_ttl integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_cached(p_key text, p_ttl integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_calendar_holidays(p_year integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_calendar_holidays(p_year integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_candidate_pipeline(p_vacancy_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_candidate_pipeline(p_vacancy_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_candidate_pipeline(p_vacancy_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_career_path(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_career_path(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_career_path(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_company_config() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_company_config() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_company_config() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_compensation_intelligence(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_compensation_intelligence(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_config_value(p_category text, p_key text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_config_value(p_category text, p_key text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_continuous_perf_team(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_continuous_perf_team(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_continuous_perf_team(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_conversation_stats() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_conversation_stats() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_corporate_licenses() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_corporate_licenses() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_current_user_context() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_current_user_context() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_current_user_context() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_dashboard_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_dashboard_stats() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_dashboard_stats() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_disciplinary_records() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_disciplinary_records() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_early_warning() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_early_warning() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_early_warning() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_employee_pii(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_employee_pii(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_employee_reset_target(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_employee_reset_target(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_employee_reset_target(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_employee_reset_targets() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_employee_reset_targets() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_employee_reset_targets() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules(p_area text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules(p_area text) TO anon;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules(p_area text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules(p_area text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules(p_area text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules_legacy_noarg() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules_legacy_noarg() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_enabled_modules_legacy_noarg() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_estate_blocks() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_estate_blocks() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_estate_blocks() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_executive_summary() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_executive_summary() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_executive_summary() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_exit_clearance(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_exit_clearance(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_exit_clearance(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_exit_interviews(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_exit_interviews(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_fatigue_data(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_fatigue_data(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_fatigue_data(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_field_status(p_bu_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_field_status(p_bu_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_field_status(p_bu_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_final_settlement(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_final_settlement(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_flight_risk_details() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_flight_risk_details() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_flight_risk_list() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_flight_risk_list() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_flight_risk_list() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_forum_posts() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_forum_posts() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_forum_posts() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_harvest_records() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_harvest_records() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_harvest_records() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_heavy_equipment(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_heavy_equipment(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_heavy_equipment(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_incentives(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_incentives(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_incentives(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_industry_admin_stats(p_industry text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_industry_admin_stats(p_industry text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_industry_admin_stats(p_industry text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_irrigation_status(p_bu_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_irrigation_status(p_bu_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_irrigation_status(p_bu_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_jsa_list(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_jsa_list(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_jsa_list(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_kpi_by_division() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_kpi_by_division() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_kpi_by_division() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_login_attempt_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_login_attempt_stats() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_login_attempt_stats() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_maintenance_schedule(p_site_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_maintenance_schedule(p_site_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_maintenance_schedule(p_site_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_master_data() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_master_data() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_medical_checkup(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_medical_checkup(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_medical_checkup(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_mill_production(p_site_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_mill_production(p_site_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_mill_production(p_site_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_modules_for_owner() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_modules_for_owner() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_modules_for_owner() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_my_facility_requests() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_my_facility_requests() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_my_facility_requests() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_my_okrs(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_my_okrs(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_my_okrs(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_my_permissions() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_my_permissions() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_my_permissions() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_narrative(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_narrative(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_narrative(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_near_miss_data(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_near_miss_data(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_notification_config() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_notification_config() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_notification_config() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_nursery_data() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_nursery_data() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_nursery_data() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_offboarding_checklist(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_offboarding_checklist(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_offboarding_checklist(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_onboarding_tasks(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_onboarding_tasks(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_onboarding_tasks(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_organization_health() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_organization_health() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_organization_health() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_overtime_data(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_overtime_data(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_overtime_data(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_overtime_data(p_nrp text, p_from date, p_to date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_overtime_data(p_nrp text, p_from date, p_to date) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_overtime_data(p_nrp text, p_from date, p_to date) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_owner_email() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_owner_email() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_owner_employees_by_bu() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_owner_employees_by_bu() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_owner_employees_by_bu() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_owner_overview_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_owner_overview_stats() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_owner_overview_stats() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_packing_log(p_limit integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_packing_log(p_limit integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_packing_log(p_limit integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_pending_approvals(p_approver_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_pending_approvals(p_approver_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_performance_notes(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_performance_notes(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_performance_notes(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_pkwt_expiry_alert() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_pkwt_expiry_alert() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_pkwt_expiry_alert() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_press_status(p_site_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_press_status(p_site_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_press_status(p_site_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_production_daily(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_production_daily(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_production_daily(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_qc_results(p_limit integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_qc_results(p_limit integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_qc_results(p_limit integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_reviews_360(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_reviews_360(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_reviews_360(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_role_overview() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_role_overview() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_role_overview() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_safety_incidents(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_safety_incidents(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_safety_incidents(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_salary_adjustments() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_salary_adjustments() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_screening_results() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_screening_results() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_screening_results() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_shift_assignments(p_date date, p_shift text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_shift_assignments(p_date date, p_shift text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_shift_assignments(p_date date, p_shift text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_shift_schedule() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_shift_schedule() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_shift_schedule() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_shift_swaps(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_shift_swaps(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_simper_list(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_simper_list(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_simper_list(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_simulations() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_simulations() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_simulations() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_skills_intelligence(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_skills_intelligence(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_skills_intelligence(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_succession(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_succession(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_succession(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_survey_results(p_survey_id integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_survey_results(p_survey_id integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_survey_results(p_survey_id integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_talent_marketplace() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_talent_marketplace() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_talent_marketplace() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_task_board(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_task_board(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_task_board(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_team_data(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_team_data(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_team_data(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_team_narrative(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_team_narrative(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_team_narrative(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_team_requests(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_team_requests(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_team_requests(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_tier_pricing() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_tier_pricing() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_timesheets(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_timesheets(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_transport_dispatch() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_transport_dispatch() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_transport_dispatch() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_travel_requests(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_travel_requests(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_turnover_prediction() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_turnover_prediction() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_turnover_prediction() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_user_bu_id() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_user_bu_id() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_user_context_by_auth_id(p_auth_id uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_user_context_by_auth_id(p_auth_id uuid) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_user_context_by_auth_id(p_auth_id uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_whistleblowers() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_whistleblowers() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_whistleblowers() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_work_schedule(p_divisi text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_work_schedule(p_divisi text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_activities(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_activities(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_activities(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_attendance(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_attendance(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_attendance(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_badges(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_badges(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_badges(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_benefits(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_benefits(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_benefits(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_certifications(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_certifications(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_certifications(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_engagement(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_engagement(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_engagement(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_kpi(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_kpi(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_kpi(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_learning(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_learning(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_learning(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_leave(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_leave(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_leave(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_medical(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_medical(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_narrative(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_narrative(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_narrative(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_overtime(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_overtime(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_overtime(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_payroll(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_payroll(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_payroll(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_payroll_secure(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_payroll_secure(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_payroll_secure(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_profile(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_profile(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_profile(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_referrals(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_referrals(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_referrals(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_requests() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_requests() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_requests() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_requests(p_nrp text, p_type text) TO PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_worker_requests(p_nrp text, p_type text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_requests(p_nrp text, p_type text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_status(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_status(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_status(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_worker_tasks(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_worker_tasks(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_worker_tasks(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_workforce_planning() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_workforce_planning() TO postgres;
GRANT EXECUTE ON FUNCTION public.get_workforce_planning() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_yield_data(p_bu_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_yield_data(p_bu_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.get_yield_data(p_bu_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.grant_consent(p_nrp text, p_type text, p_given boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.grant_consent(p_nrp text, p_type text, p_given boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.hit_rate_limit(p_identifier text, p_action text, p_max integer, p_window_seconds integer) TO anon;
GRANT EXECUTE ON FUNCTION public.hit_rate_limit(p_identifier text, p_action text, p_max integer, p_window_seconds integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.hit_rate_limit(p_identifier text, p_action text, p_max integer, p_window_seconds integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.hit_rate_limit(p_identifier text, p_action text, p_max integer, p_window_seconds integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.is_admin_or_owner() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_admin_or_owner() TO postgres;
GRANT EXECUTE ON FUNCTION public.is_admin_or_owner() TO service_role;
GRANT EXECUTE ON FUNCTION public.list_ideas() TO authenticated;
GRANT EXECUTE ON FUNCTION public.list_ideas() TO postgres;
GRANT EXECUTE ON FUNCTION public.list_ideas() TO service_role;
GRANT EXECUTE ON FUNCTION public.log_owner_override(p_action text, p_target_type text, p_target_id text, p_details jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.log_owner_override(p_action text, p_target_type text, p_target_id text, p_details jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.login_worker(p_nrp text, p_nik text, p_password text) TO anon;
GRANT EXECUTE ON FUNCTION public.login_worker(p_nrp text, p_nik text, p_password text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.login_worker(p_nrp text, p_nik text, p_password text) TO postgres;
GRANT EXECUTE ON FUNCTION public.login_worker(p_nrp text, p_nik text, p_password text) TO service_role;
GRANT EXECUTE ON FUNCTION public.login_worker_by_email(p_email text, p_password text) TO anon;
GRANT EXECUTE ON FUNCTION public.login_worker_by_email(p_email text, p_password text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.login_worker_by_email(p_email text, p_password text) TO postgres;
GRANT EXECUTE ON FUNCTION public.login_worker_by_email(p_email text, p_password text) TO service_role;
GRANT EXECUTE ON FUNCTION public.mask_pii(p_text text) TO postgres;
GRANT EXECUTE ON FUNCTION public.mask_pii(p_text text) TO service_role;
GRANT EXECUTE ON FUNCTION public.match_documents(query_embedding vector, match_count integer, filter_context text) TO postgres;
GRANT EXECUTE ON FUNCTION public.match_documents(query_embedding vector, match_count integer, filter_context text) TO service_role;
GRANT EXECUTE ON FUNCTION public.mfa_check_status(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.mfa_check_status(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.mfa_disable(p_nrp text, p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.mfa_disable(p_nrp text, p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.mfa_enroll(p_nrp text, p_label text) TO postgres;
GRANT EXECUTE ON FUNCTION public.mfa_enroll(p_nrp text, p_label text) TO service_role;
GRANT EXECUTE ON FUNCTION public.mfa_verify_and_activate(p_nrp text, p_factor_id text, p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.mfa_verify_and_activate(p_nrp text, p_factor_id text, p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.mfa_verify_login(p_nrp text, p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.mfa_verify_login(p_nrp text, p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.move_candidate(p_id text, p_stage text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.move_candidate(p_id text, p_stage text) TO postgres;
GRANT EXECUTE ON FUNCTION public.move_candidate(p_id text, p_stage text) TO service_role;
GRANT EXECUTE ON FUNCTION public.offline_sync_push(p_payload jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.offline_sync_push(p_payload jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_assign_admin_user(p_nrp text, p_role_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_assign_admin_user(p_nrp text, p_role_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_assign_admin_user(p_nrp text, p_role_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_create_admin_role(p_role_code text, p_role_name text, p_scope_type text, p_scope_id text, p_permissions jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_create_admin_role(p_role_code text, p_role_name text, p_scope_type text, p_scope_id text, p_permissions jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_create_admin_role(p_role_code text, p_role_name text, p_scope_type text, p_scope_id text, p_permissions jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_create_announcement(p_title text, p_message text, p_priority text, p_target_audience text, p_expiry_date date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_create_announcement(p_title text, p_message text, p_priority text, p_target_audience text, p_expiry_date date) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_create_announcement(p_title text, p_message text, p_priority text, p_target_audience text, p_expiry_date date) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_create_bu(p_unit_code text, p_unit_name text, p_description text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_create_bu(p_unit_code text, p_unit_name text, p_description text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_create_bu(p_unit_code text, p_unit_name text, p_description text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_create_changelog(p_version text, p_title text, p_description text, p_changes jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_create_changelog(p_version text, p_title text, p_description text, p_changes jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_create_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_create_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_create_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_create_integration(p_name text, p_type text, p_config jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_create_integration(p_name text, p_type text, p_config jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_create_integration(p_name text, p_type text, p_config jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_create_system_announcement(p_title text, p_message text, p_type text, p_dismissible boolean, p_end_at timestamp with time zone) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_create_system_announcement(p_title text, p_message text, p_type text, p_dismissible boolean, p_end_at timestamp with time zone) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_create_system_announcement(p_title text, p_message text, p_type text, p_dismissible boolean, p_end_at timestamp with time zone) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_deactivate_employee(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_deactivate_employee(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_deactivate_employee(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_delete_admin_role(p_role_id integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_delete_admin_role(p_role_id integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_delete_announcement(p_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_delete_announcement(p_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_delete_announcement(p_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_delete_bu(p_bu_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_delete_bu(p_bu_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_delete_bu(p_bu_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_delete_integration(p_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_delete_integration(p_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_delete_integration(p_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_delete_system_announcement(p_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_delete_system_announcement(p_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_delete_system_announcement(p_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_force_logout(p_nrp text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_force_logout(p_nrp text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_force_logout(p_nrp text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_activity_stats() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_activity_stats() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_activity_stats() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_admin_accounts() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_admin_accounts() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_admin_accounts() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_admin_roles() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_admin_roles() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_admin_roles() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_announcements() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_announcements() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_announcements() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_changelog() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_changelog() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_changelog() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_employees(p_bu_id text, p_search text, p_limit integer, p_offset integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_employees(p_bu_id text, p_search text, p_limit integer, p_offset integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_employees(p_bu_id text, p_search text, p_limit integer, p_offset integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_integrations() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_integrations() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_integrations() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_retention_rules() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_retention_rules() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_retention_rules() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_security_settings() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_security_settings() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_security_settings() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_system_announcements() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_system_announcements() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_system_announcements() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_tickets() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_tickets() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_tickets() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_get_usage_analytics() TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_get_usage_analytics() TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_get_usage_analytics() TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_login(p_email text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_login(p_email text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_login(p_email text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_override_context(p_admin_action text, p_module text, p_record_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_override_context(p_admin_action text, p_module text, p_record_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_set_tier(p_bu_id text, p_tier integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_set_tier(p_bu_id text, p_tier integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_set_tier(p_bu_id text, p_tier integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_toggle_lock(p_module_code text, p_enable boolean, p_bu_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_toggle_lock(p_module_code text, p_enable boolean, p_bu_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_toggle_lock(p_module_code text, p_enable boolean, p_bu_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_update_admin_role(p_role_id integer, p_role_name text, p_permissions jsonb, p_is_active boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_update_admin_role(p_role_id integer, p_role_name text, p_permissions jsonb, p_is_active boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_update_admin_role(p_role_id integer, p_role_name text, p_permissions jsonb, p_is_active boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_update_bu(p_bu_id text, p_unit_name text, p_description text, p_is_active boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_update_bu(p_bu_id text, p_unit_name text, p_description text, p_is_active boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_update_bu(p_bu_id text, p_unit_name text, p_description text, p_is_active boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_update_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_update_employee(p_nrp text, p_nama text, p_email text, p_divisi text, p_posisi text, p_bu_id text, p_status_kerja text, p_role text, p_role_level integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_update_retention_rule(p_id text, p_retention_days integer, p_archive_enabled boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_update_retention_rule(p_id text, p_retention_days integer, p_archive_enabled boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_update_retention_rule(p_id text, p_retention_days integer, p_archive_enabled boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_update_role(p_nrp text, p_role text, p_role_level integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_update_role(p_nrp text, p_role text, p_role_level integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_update_role(p_nrp text, p_role text, p_role_level integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.owner_update_ticket_status(p_ticket_id text, p_status text, p_assigned_to text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.owner_update_ticket_status(p_ticket_id text, p_status text, p_assigned_to text) TO postgres;
GRANT EXECUTE ON FUNCTION public.owner_update_ticket_status(p_ticket_id text, p_status text, p_assigned_to text) TO service_role;
GRANT EXECUTE ON FUNCTION public.process_payroll_batch(p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.process_payroll_batch(p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.process_request(p_request_id text, p_action text, p_note text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.process_request(p_request_id text, p_action text, p_note text) TO postgres;
GRANT EXECUTE ON FUNCTION public.process_request(p_request_id text, p_action text, p_note text) TO service_role;
GRANT EXECUTE ON FUNCTION public.record_login_attempt(p_identifier text, p_attempt_type text, p_success boolean, p_ip_address text, p_user_agent text) TO postgres;
GRANT EXECUTE ON FUNCTION public.record_login_attempt(p_identifier text, p_attempt_type text, p_success boolean, p_ip_address text, p_user_agent text) TO service_role;
GRANT EXECUTE ON FUNCTION public.register_session(p_session_id text, p_ip text, p_ua text) TO anon;
GRANT EXECUTE ON FUNCTION public.register_session(p_session_id text, p_ip text, p_ua text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.register_session(p_session_id text, p_ip text, p_ua text) TO postgres;
GRANT EXECUTE ON FUNCTION public.register_session(p_session_id text, p_ip text, p_ua text) TO service_role;
GRANT EXECUTE ON FUNCTION public.reply_forum_post(p_post_id uuid, p_nrp text, p_content text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reply_forum_post(p_post_id uuid, p_nrp text, p_content text) TO postgres;
GRANT EXECUTE ON FUNCTION public.reply_forum_post(p_post_id uuid, p_nrp text, p_content text) TO service_role;
GRANT EXECUTE ON FUNCTION public.report_safety_incident(p_nrp text, p_type text, p_zone text, p_desc text, p_severity text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.report_safety_incident(p_nrp text, p_type text, p_zone text, p_desc text, p_severity text) TO postgres;
GRANT EXECUTE ON FUNCTION public.report_safety_incident(p_nrp text, p_type text, p_zone text, p_desc text, p_severity text) TO service_role;
GRANT EXECUTE ON FUNCTION public.request_letter(p_nrp text, p_type text, p_purpose text, p_notes text) TO postgres;
GRANT EXECUTE ON FUNCTION public.request_letter(p_nrp text, p_type text, p_purpose text, p_notes text) TO service_role;
GRANT EXECUTE ON FUNCTION public.request_shift_swap(p_requester text, p_target text, p_req_date date, p_target_date date) TO postgres;
GRANT EXECUTE ON FUNCTION public.request_shift_swap(p_requester text, p_target text, p_req_date date, p_target_date date) TO service_role;
GRANT EXECUTE ON FUNCTION public.request_training(p_nrp text, p_code text, p_reason text) TO postgres;
GRANT EXECUTE ON FUNCTION public.request_training(p_nrp text, p_code text, p_reason text) TO service_role;
GRANT EXECUTE ON FUNCTION public.reset_password(p_nrp text, p_token text, p_new_password text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reset_password(p_nrp text, p_token text, p_new_password text) TO postgres;
GRANT EXECUTE ON FUNCTION public.reset_password(p_nrp text, p_token text, p_new_password text) TO service_role;
GRANT EXECUTE ON FUNCTION public.rls_auto_enable() TO postgres;
GRANT EXECUTE ON FUNCTION public.rls_auto_enable() TO service_role;
GRANT EXECUTE ON FUNCTION public.run_auto_healing() TO postgres;
GRANT EXECUTE ON FUNCTION public.run_auto_healing() TO service_role;
GRANT EXECUTE ON FUNCTION public.run_daily_intelligence() TO postgres;
GRANT EXECUTE ON FUNCTION public.run_daily_intelligence() TO service_role;
GRANT EXECUTE ON FUNCTION public.run_early_detection() TO postgres;
GRANT EXECUTE ON FUNCTION public.run_early_detection() TO service_role;
GRANT EXECUTE ON FUNCTION public.run_monthly_intelligence() TO postgres;
GRANT EXECUTE ON FUNCTION public.run_monthly_intelligence() TO service_role;
GRANT EXECUTE ON FUNCTION public.run_monthly_kpi(p_period text) TO postgres;
GRANT EXECUTE ON FUNCTION public.run_monthly_kpi(p_period text) TO service_role;
GRANT EXECUTE ON FUNCTION public.run_simulation(p_turnover_change numeric) TO authenticated;
GRANT EXECUTE ON FUNCTION public.run_simulation(p_turnover_change numeric) TO postgres;
GRANT EXECUTE ON FUNCTION public.run_simulation(p_turnover_change numeric) TO service_role;
GRANT EXECUTE ON FUNCTION public.run_workforce_simulation(p_years integer, p_pct numeric, p_division text) TO postgres;
GRANT EXECUTE ON FUNCTION public.run_workforce_simulation(p_years integer, p_pct numeric, p_division text) TO service_role;
GRANT EXECUTE ON FUNCTION public.send_recognition(p_to_nrp text, p_message text, p_badge text) TO postgres;
GRANT EXECUTE ON FUNCTION public.send_recognition(p_to_nrp text, p_message text, p_badge text) TO service_role;
GRANT EXECUTE ON FUNCTION public.set_cache(p_key text, p_data jsonb, p_ttl integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.set_cache(p_key text, p_data jsonb, p_ttl integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_exit_interview(p_nrp text, p_score integer, p_reason text, p_feedback text) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_idea(p_nrp text, p_title text, p_description text, p_category text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_idea(p_nrp text, p_title text, p_description text, p_category text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_idea(p_nrp text, p_title text, p_description text, p_category text) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_referral(p_nrp text, p_name text, p_email text, p_position text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_referral(p_nrp text, p_name text, p_email text, p_position text) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_registration(p_nrp text, p_nik text, p_nama text, p_password text, p_email text, p_divisi text, p_posisi text) TO anon;
GRANT EXECUTE ON FUNCTION public.submit_registration(p_nrp text, p_nik text, p_nama text, p_password text, p_email text, p_divisi text, p_posisi text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_registration(p_nrp text, p_nik text, p_nama text, p_password text, p_email text, p_divisi text, p_posisi text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_registration(p_nrp text, p_nik text, p_nama text, p_password text, p_email text, p_divisi text, p_posisi text) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_reimbursement(p_nrp text, p_category text, p_amount numeric, p_description text, p_receipt_url text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_reimbursement(p_nrp text, p_category text, p_amount numeric, p_description text, p_receipt_url text) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_request(p_nrp text, p_type text, p_details text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_request(p_nrp text, p_type text, p_details text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_request(p_nrp text, p_type text, p_details text) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_resignation(p_nrp text, p_resign_date date, p_last_work_date date, p_reason text, p_notes text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_resignation(p_nrp text, p_resign_date date, p_last_work_date date, p_reason text, p_notes text) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_survey(p_survey_id integer, p_nrp text, p_answers jsonb, p_score integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_survey(p_survey_id integer, p_nrp text, p_answers jsonb, p_score integer) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_survey(p_survey_id integer, p_nrp text, p_answers jsonb, p_score integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_travel_request(p_nrp text, p_destination text, p_purpose text, p_start_date date, p_end_date date, p_estimated_cost numeric) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_travel_request(p_nrp text, p_destination text, p_purpose text, p_start_date date, p_end_date date, p_estimated_cost numeric) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_voice(p_type text, p_nrp text, p_title text, p_details text, p_anonymous boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_voice(p_type text, p_nrp text, p_title text, p_details text, p_anonymous boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.submit_whistleblower(p_category text, p_desc text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_whistleblower(p_category text, p_desc text) TO postgres;
GRANT EXECUTE ON FUNCTION public.submit_whistleblower(p_category text, p_desc text) TO service_role;
GRANT EXECUTE ON FUNCTION public.tier_msg_(p_feature text, p_min_tier text) TO postgres;
GRANT EXECUTE ON FUNCTION public.tier_msg_(p_feature text, p_min_tier text) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_ai_task_status(p_id text, p_status text) TO postgres;
GRANT EXECUTE ON FUNCTION public.update_ai_task_status(p_id text, p_status text) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_audit_timestamp() TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_audit_timestamp() TO postgres;
GRANT EXECUTE ON FUNCTION public.update_audit_timestamp() TO service_role;
GRANT EXECUTE ON FUNCTION public.update_branding(p_company_name text, p_tagline text, p_logo_url text, p_primary_color text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_branding(p_company_name text, p_tagline text, p_logo_url text, p_primary_color text) TO postgres;
GRANT EXECUTE ON FUNCTION public.update_branding(p_company_name text, p_tagline text, p_logo_url text, p_primary_color text) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_company_config(p_config_id text, p_value jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_company_config(p_config_id text, p_value jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.update_company_config(p_config_id text, p_value jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_company_config_bulk(p_updates jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.update_company_config_bulk(p_updates jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_notification_config(p_id text, p_email_enabled boolean, p_push_enabled boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_notification_config(p_id text, p_email_enabled boolean, p_push_enabled boolean) TO postgres;
GRANT EXECUTE ON FUNCTION public.update_notification_config(p_id text, p_email_enabled boolean, p_push_enabled boolean) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_task_status(p_id integer, p_status text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_task_status(p_id integer, p_status text) TO postgres;
GRANT EXECUTE ON FUNCTION public.update_task_status(p_id integer, p_status text) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_task_status(p_task_id text, p_status text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_task_status(p_task_id text, p_status text) TO postgres;
GRANT EXECUTE ON FUNCTION public.update_task_status(p_task_id text, p_status text) TO service_role;
GRANT EXECUTE ON FUNCTION public.upload_document(p_nrp text, p_doc_type text, p_doc_name text, p_file_url text) TO postgres;
GRANT EXECUTE ON FUNCTION public.upload_document(p_nrp text, p_doc_type text, p_doc_name text, p_file_url text) TO service_role;
GRANT EXECUTE ON FUNCTION public.upsert_document(p_title text, p_content text, p_context text, p_embedding vector, p_metadata jsonb) TO postgres;
GRANT EXECUTE ON FUNCTION public.upsert_document(p_title text, p_content text, p_context text, p_embedding vector, p_metadata jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.validate_license(p_business_unit_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.validate_license(p_business_unit_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_admin_otp(p_code text) TO anon;
GRANT EXECUTE ON FUNCTION public.verify_admin_otp(p_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_admin_otp(p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_admin_otp(p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_admin_otp_core(p_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_admin_otp_core(p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_admin_otp_core(p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_audit_chain(p_start_id integer, p_end_id integer, p_mode text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_audit_chain(p_start_id integer, p_end_id integer, p_mode text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_audit_chain(p_start_id integer, p_end_id integer, p_mode text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_mfa(p_nrp text, p_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_mfa(p_nrp text, p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_mfa(p_nrp text, p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_mfa_core(p_nrp text, p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_mfa_core(p_nrp text, p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_migration_checksum(p_filename text, p_expected_checksum text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_migration_checksum(p_filename text, p_expected_checksum text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_migration_checksum(p_filename text, p_expected_checksum text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_worker_otp(p_nrp text, p_code text) TO anon;
GRANT EXECUTE ON FUNCTION public.verify_worker_otp(p_nrp text, p_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_worker_otp(p_nrp text, p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_worker_otp(p_nrp text, p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.verify_worker_otp_core(p_nrp text, p_code text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_worker_otp_core(p_nrp text, p_code text) TO postgres;
GRANT EXECUTE ON FUNCTION public.verify_worker_otp_core(p_nrp text, p_code text) TO service_role;
GRANT EXECUTE ON FUNCTION public.vote_idea(p_idea_id text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.vote_idea(p_idea_id text) TO postgres;
GRANT EXECUTE ON FUNCTION public.vote_idea(p_idea_id text) TO service_role;
GRANT EXECUTE ON FUNCTION public.worker_change_password(p_nrp text, p_old text, p_new text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.worker_change_password(p_nrp text, p_old text, p_new text) TO postgres;
GRANT EXECUTE ON FUNCTION public.worker_change_password(p_nrp text, p_old text, p_new text) TO service_role;
GRANT EXECUTE ON FUNCTION public.worker_logout() TO authenticated;
GRANT EXECUTE ON FUNCTION public.worker_logout() TO postgres;
GRANT EXECUTE ON FUNCTION public.worker_logout() TO service_role;
GRANT EXECUTE ON FUNCTION public.worker_update_profile(p_nrp text, p_no_hp text, p_alamat text, p_agama text, p_media_sosial jsonb, p_jenjang_pendidikan text, p_no_bpjs_kesehatan text, p_no_bpjs_ketenagakerjaan text, p_riwayat_penyakit text, p_komorbid text, p_alergi text, p_nama_bank text, p_no_rekening text, p_nama_rekening text, p_lokasi_penempatan text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.worker_update_profile(p_nrp text, p_no_hp text, p_alamat text, p_agama text, p_media_sosial jsonb, p_jenjang_pendidikan text, p_no_bpjs_kesehatan text, p_no_bpjs_ketenagakerjaan text, p_riwayat_penyakit text, p_komorbid text, p_alergi text, p_nama_bank text, p_no_rekening text, p_nama_rekening text, p_lokasi_penempatan text) TO postgres;
GRANT EXECUTE ON FUNCTION public.worker_update_profile(p_nrp text, p_no_hp text, p_alamat text, p_agama text, p_media_sosial jsonb, p_jenjang_pendidikan text, p_no_bpjs_kesehatan text, p_no_bpjs_ketenagakerjaan text, p_riwayat_penyakit text, p_komorbid text, p_alergi text, p_nama_bank text, p_no_rekening text, p_nama_rekening text, p_lokasi_penempatan text) TO service_role;

-- ── DEFAULT PRIVILEGES — SENGAJA TIDAK DI-EMIT ──────────────────
-- Hak istimewa bawaan ini DIPASANG OLEH PLATFORM Supabase pada project baru,
-- bukan oleh proyek ini. Kalau daftar di bawah di-emit sebagai GRANT, ada dua
-- akibat buruk: (a) mubazir bila bawaan platform sama, dan (b) bila kelak
-- Supabase memperketat bawaannya, baseline ini justru MELEMAHKAN project baru.
-- Membiarkannya = project baru berperilaku persis seperti DB live.
-- Baris di bawah hanya DOKUMENTASI keadaan live (AGENTS.md §5.8 SQL-07 masih OPEN):

-- ── CRON JOBS ───────────────────────────────────────────────────
DO $$ BEGIN
  -- Guard memakai keberadaan fungsi, bukan baris pg_extension: lebih tahan banting
  -- dan tetap benar bila pg_cron dipasang dengan cara lain.
  IF to_regprocedure('cron.schedule(text,text,text)') IS NULL THEN
    RAISE NOTICE 'cron.schedule tidak tersedia — job cleanup-sessions dilewati'; RETURN;
  END IF;
  IF EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'cleanup-sessions') THEN PERFORM cron.unschedule('cleanup-sessions'); END IF;
  PERFORM cron.schedule('cleanup-sessions', '0 2 * * *', 'SELECT cleanup_expired_sessions()');
END $$;
DO $$ BEGIN
  -- Guard memakai keberadaan fungsi, bukan baris pg_extension: lebih tahan banting
  -- dan tetap benar bila pg_cron dipasang dengan cara lain.
  IF to_regprocedure('cron.schedule(text,text,text)') IS NULL THEN
    RAISE NOTICE 'cron.schedule tidak tersedia — job cleanup-rate-limits dilewati'; RETURN;
  END IF;
  IF EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'cleanup-rate-limits') THEN PERFORM cron.unschedule('cleanup-rate-limits'); END IF;
  PERFORM cron.schedule('cleanup-rate-limits', '0 3 * * *', 'SELECT cleanup_rate_limits()');
END $$;
DO $$ BEGIN
  -- Guard memakai keberadaan fungsi, bukan baris pg_extension: lebih tahan banting
  -- dan tetap benar bila pg_cron dipasang dengan cara lain.
  IF to_regprocedure('cron.schedule(text,text,text)') IS NULL THEN
    RAISE NOTICE 'cron.schedule tidak tersedia — job cleanup-otp dilewati'; RETURN;
  END IF;
  IF EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'cleanup-otp') THEN PERFORM cron.unschedule('cleanup-otp'); END IF;
  PERFORM cron.schedule('cleanup-otp', '*/15 * * * *', 'DELETE FROM otp_store WHERE expiry < NOW() - INTERVAL ''1 hour''');
END $$;
DO $$ BEGIN
  -- Guard memakai keberadaan fungsi, bukan baris pg_extension: lebih tahan banting
  -- dan tetap benar bila pg_cron dipasang dengan cara lain.
  IF to_regprocedure('cron.schedule(text,text,text)') IS NULL THEN
    RAISE NOTICE 'cron.schedule tidak tersedia — job cleanup-login-attempts dilewati'; RETURN;
  END IF;
  IF EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'cleanup-login-attempts') THEN PERFORM cron.unschedule('cleanup-login-attempts'); END IF;
  PERFORM cron.schedule('cleanup-login-attempts', '30 3 * * *', 'SELECT cleanup_login_attempts()');
END $$;
DO $$ BEGIN
  -- Guard memakai keberadaan fungsi, bukan baris pg_extension: lebih tahan banting
  -- dan tetap benar bila pg_cron dipasang dengan cara lain.
  IF to_regprocedure('cron.schedule(text,text,text)') IS NULL THEN
    RAISE NOTICE 'cron.schedule tidak tersedia — job cleanup-audit-log dilewati'; RETURN;
  END IF;
  IF EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'cleanup-audit-log') THEN PERFORM cron.unschedule('cleanup-audit-log'); END IF;
  PERFORM cron.schedule('cleanup-audit-log', '30 4 * * *', 'SELECT public.cleanup_audit_log()');
END $$;

-- Catatan: sejak SQL-08 hr_attendance tabel biasa — tidak ada partisi dinamis
-- yang perlu dibuat saat instalasi (blok "PARTISI ABSENSI" dihapus).

-- ── SELESAI. Verifikasi: ────────────────────────────────────────
--   select count(*) from information_schema.tables where table_schema='public';
--   select count(*) from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public';
--   select jobname from cron.job order by jobid;
