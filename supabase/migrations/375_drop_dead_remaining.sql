-- 375_drop_dead_remaining.sql
-- P3-F14-BZ batch 15: 41 nama / 41 signature fungsi MATI (sisa daftar 234).
--
-- Bukti 7 sumber (probe read-only 2026-12-12, .agents/scripts/probe-all-dead.mjs):
--   per nama: src/ 0 · supabase/functions 0 · cron.job 0 · views 0 · matviews 0 ·
--   policies 0 · triggers 0 · body fungsi lain 0 · pg_depend 0.
--   ACL: authenticated=false dan anon=false untuk SEMUA signature di bawah
--   (diperiksa ulang oleh generator; kalau ada grant, generator menolak jalan).
--
-- SENGAJA TIDAK DISENTUH: admin_set_role (body dipakai, grant dicabut di migrasi 373).
-- Nama yang masuk batch ini:
--   admin_get_payroll_secure
--   admin_get_whistleblower
--   admin_reset_mfa
--   ai_detect_anomalies
--   ai_flight_risk
--   ai_summarize_employee
--   apply_data_retention
--   ask_copilot
--   authz_get_scope
--   authz_has_role
--   check_access_
--   check_action_permission
--   check_mfa_status
--   delete_my_data
--   download_payslip
--   download_tax_form
--   encrypt_existing_pii
--   generate_narrative
--   get_ai_tasks
--   get_anomaly_details
--   get_compensation_intelligence
--   get_conversation_stats
--   get_disciplinary_records
--   get_employee_pii
--   get_flight_risk_details
--   get_salary_adjustments
--   get_worker_medical
--   grant_consent
--   match_documents
--   mfa_check_status
--   mfa_disable
--   mfa_enroll
--   mfa_verify_and_activate
--   owner_create_changelog
--   owner_delete_admin_role
--   owner_override_context
--   owner_update_employee
--   run_monthly_intelligence
--   run_workforce_simulation
--   tier_msg_
--   update_ai_task_status
--
-- Tabel sumber TIDAK dihapus. Rollback pre-image:
-- supabase/migrations/rollback/375_rollback.sql

DROP FUNCTION IF EXISTS admin_get_payroll_secure(text);
DROP FUNCTION IF EXISTS admin_get_whistleblower();
DROP FUNCTION IF EXISTS admin_reset_mfa(text);
DROP FUNCTION IF EXISTS ai_detect_anomalies();
DROP FUNCTION IF EXISTS ai_flight_risk(text);
DROP FUNCTION IF EXISTS ai_summarize_employee(text);
DROP FUNCTION IF EXISTS apply_data_retention();
DROP FUNCTION IF EXISTS ask_copilot(text,text);
DROP FUNCTION IF EXISTS authz_get_scope();
DROP FUNCTION IF EXISTS authz_has_role(text);
DROP FUNCTION IF EXISTS check_access_(text,integer,text);
DROP FUNCTION IF EXISTS check_action_permission(text,text);
DROP FUNCTION IF EXISTS check_mfa_status(text);
DROP FUNCTION IF EXISTS delete_my_data(text);
DROP FUNCTION IF EXISTS download_payslip(text,text);
DROP FUNCTION IF EXISTS download_tax_form(text,integer);
DROP FUNCTION IF EXISTS encrypt_existing_pii();
DROP FUNCTION IF EXISTS generate_narrative(text,text);
DROP FUNCTION IF EXISTS get_ai_tasks();
DROP FUNCTION IF EXISTS get_anomaly_details();
DROP FUNCTION IF EXISTS get_compensation_intelligence(text);
DROP FUNCTION IF EXISTS get_conversation_stats();
DROP FUNCTION IF EXISTS get_disciplinary_records();
DROP FUNCTION IF EXISTS get_employee_pii(text);
DROP FUNCTION IF EXISTS get_flight_risk_details();
DROP FUNCTION IF EXISTS get_salary_adjustments();
DROP FUNCTION IF EXISTS get_worker_medical(text);
DROP FUNCTION IF EXISTS grant_consent(text,text,boolean);
DROP FUNCTION IF EXISTS match_documents(vector,integer,text);
DROP FUNCTION IF EXISTS mfa_check_status(text);
DROP FUNCTION IF EXISTS mfa_disable(text,text);
DROP FUNCTION IF EXISTS mfa_enroll(text,text);
DROP FUNCTION IF EXISTS mfa_verify_and_activate(text,text,text);
DROP FUNCTION IF EXISTS owner_create_changelog(text,text,text,jsonb);
DROP FUNCTION IF EXISTS owner_delete_admin_role(integer);
DROP FUNCTION IF EXISTS owner_override_context(text,text,text);
DROP FUNCTION IF EXISTS owner_update_employee(text,text,text,text,text,text,text,text,integer);
DROP FUNCTION IF EXISTS run_monthly_intelligence();
DROP FUNCTION IF EXISTS run_workforce_simulation(integer,numeric,text);
DROP FUNCTION IF EXISTS tier_msg_(text,text);
DROP FUNCTION IF EXISTS update_ai_task_status(text,text);
