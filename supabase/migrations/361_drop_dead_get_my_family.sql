-- 361_drop_dead_get_my_family.sql
-- P3-F14-BZ batch 5: drop 14 dead-code get_my_* functions.
-- Verifikasi 2026-12-11 (7 sumber): src/ 0 hit · edge 0 · cron 0 · pg_views 0 ·
-- pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0.
-- Semua SECURITY DEFINER tanpa EXECUTE authenticated (auth_exec=false).
DROP FUNCTION IF EXISTS public.get_my_admin_modules(text);
DROP FUNCTION IF EXISTS public.get_my_compensation_intelligence(text);
DROP FUNCTION IF EXISTS public.get_my_consents(text);
DROP FUNCTION IF EXISTS public.get_my_continuous_performance(text);
DROP FUNCTION IF EXISTS public.get_my_documents(text);
DROP FUNCTION IF EXISTS public.get_my_letters(text);
DROP FUNCTION IF EXISTS public.get_my_pending_syncs();
DROP FUNCTION IF EXISTS public.get_my_plan(text);
DROP FUNCTION IF EXISTS public.get_my_reimbursements(text);
DROP FUNCTION IF EXISTS public.get_my_requests(text);
DROP FUNCTION IF EXISTS public.get_my_role(text);
DROP FUNCTION IF EXISTS public.get_my_tasks(text);
DROP FUNCTION IF EXISTS public.get_my_training_requests(text);
DROP FUNCTION IF EXISTS public.get_my_travels(text);
