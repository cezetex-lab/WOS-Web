-- 363_drop_dead_auto_coaching.sql
-- P3-F14-BZ: drop 3 dead-code auto_* functions.
-- Verifikasi 2026-12-11 (7 sumber): src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 ·
--   pg_policy 0 · pg_trigger 0 · pg_depend 0. Satu match di prosrc fungsi lain
--   (`get_auto_healing_actions`) adalah literal string 'AUTO_COACHING', bukan pemanggilan fungsi.
--   Semua auth_exec=false.
DROP FUNCTION IF EXISTS public.auto_coaching(text, text, text);
DROP FUNCTION IF EXISTS public.auto_deactivate_expired_pkwt();
DROP FUNCTION IF EXISTS public.auto_learn(text, text);
