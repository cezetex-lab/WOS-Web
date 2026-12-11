-- 362_drop_dead_batch6_7.sql
-- P3-F14-BZ batch 6+7: drop 18 dead-code functions.
-- Batch 6 (legacy duplicate / replaced): get_hr_leave, get_hr_overtime, get_hr_payroll,
--   admin_reset_password, admin_logout, owner_logout, create_session,
--   check_api_rate_limit, record_failure, reset_circuit_breaker, cache_invalidate.
-- Batch 7 (getter lama, pengganti live): get_badges, get_referrals, get_certifications,
--   get_benefit_data, get_budget_allocation, get_learning_recommendations, get_succession_matrix.
-- Verifikasi 2026-12-11 (7 sumber): src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 ·
--   pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0. Semua auth_exec=false.
DROP FUNCTION IF EXISTS public.get_hr_leave(text);
DROP FUNCTION IF EXISTS public.get_hr_overtime(text);
DROP FUNCTION IF EXISTS public.get_hr_payroll(text);
DROP FUNCTION IF EXISTS public.admin_reset_password(text);
DROP FUNCTION IF EXISTS public.admin_logout();
DROP FUNCTION IF EXISTS public.owner_logout();
DROP FUNCTION IF EXISTS public.create_session(text, text, integer, text, jsonb, integer);
DROP FUNCTION IF EXISTS public.check_api_rate_limit(text);
DROP FUNCTION IF EXISTS public.record_failure(text, text, integer, integer);
DROP FUNCTION IF EXISTS public.reset_circuit_breaker(text, text);
DROP FUNCTION IF EXISTS public.cache_invalidate(text);
DROP FUNCTION IF EXISTS public.get_badges(text);
DROP FUNCTION IF EXISTS public.get_referrals(text);
DROP FUNCTION IF EXISTS public.get_certifications(text);
DROP FUNCTION IF EXISTS public.get_benefit_data(text);
DROP FUNCTION IF EXISTS public.get_budget_allocation(integer);
DROP FUNCTION IF EXISTS public.get_learning_recommendations(text);
DROP FUNCTION IF EXISTS public.get_succession_matrix();
