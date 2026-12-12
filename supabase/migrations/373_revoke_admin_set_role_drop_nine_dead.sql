-- 373_revoke_admin_set_role_drop_nine_dead.sql
-- P3-F14-BZ: 9 nama yang DITAHAN pada tinjauan 25 → 9 aman DROP + 1 cukup cabut grant.
-- Keputusan user 2026-12-12 (lanjutan klasifikasi "aman DROP vs cukup cabut grant").
--
-- (a) REVOKE — admin_set_role(text,integer,text,text)
--     Satu-satunya dari 9 nama yang masih `authenticated=X/postgres`. Badan sudah
--     bergerbang authz_check_admin('employee.update'), tetapi 0 pemanggil di src/
--     dan edge, dan ada pengganti admin_set_employee_role(text,text,text) (gate=true).
--     Dicabut, TIDAK di-DROP: badan tetap tersimpan untuk audit.
--
-- (b) DROP 9 signature — semuanya sudah tanpa grant `authenticated` (proacl hanya
--     postgres + service_role), 0 rujukan di src/ + supabase/functions, 0 rujukan
--     di views/matviews/policies/triggers/body fungsi lain/cron/pg_depend.
--     Bukti: .agents/logs/review9-keep-entry.md (probe 2026-12-12).
--       admin_pusat_manage_admin(text,text,text)      → pengganti owner_* role management
--       get_exit_interviews(text)                     → admin_get_exit_interviews()
--       get_audit_chain()                             → admin_get_audit_chain()
--       get_master_data()                             → admin_get_master_data()
--       get_config_value(text,text)                   → get_company_config()
--       check_rate_limit(text,text,integer,integer)   → hit_rate_limit(...)
--       check_rate_limit(text,text,integer)           → hit_rate_limit(...) / check_login_lockout
--       record_login_attempt(text,text,boolean,text,text) → login_worker* menulis langsung
--       check_contract_expiry()                       → belum ada pengganti (recreate saat cron kontrak)
--     Tabel sumber tetap utuh: admin_roles=7, user_roles=17, exit_interviews=1,
--     audit_chain=0, company_config=83, rate_limits=3, circuit_breaker=0,
--     login_attempts=111.
--
-- Rollback: supabase/migrations/rollback/373_rollback.sql

REVOKE EXECUTE ON FUNCTION public.admin_set_role(text, integer, text, text) FROM authenticated;

DROP FUNCTION IF EXISTS public.admin_pusat_manage_admin(text, text, text);
DROP FUNCTION IF EXISTS public.get_exit_interviews(text);
DROP FUNCTION IF EXISTS public.get_audit_chain();
DROP FUNCTION IF EXISTS public.get_master_data();
DROP FUNCTION IF EXISTS public.get_config_value(text, text);
DROP FUNCTION IF EXISTS public.check_rate_limit(text, text, integer, integer);
DROP FUNCTION IF EXISTS public.check_rate_limit(text, text, integer);
DROP FUNCTION IF EXISTS public.record_login_attempt(text, text, boolean, text, text);
DROP FUNCTION IF EXISTS public.check_contract_expiry();
