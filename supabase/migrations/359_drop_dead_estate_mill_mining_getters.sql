-- 359_drop_dead_estate_mill_mining_getters.sql
-- P3-F14-BZ batch 3: drop 21 dead-code getters (estate/mill/mining).
-- Verifikasi 2026-12-11 (7 sumber):
--   src/ = 0 hit · supabase/functions/ = 0 hit · cron.job = 0 · pg_views/pg_matviews = 0
--   pg_policy/pg_trigger = 0 · pg_depend (body fungsi lain) = 0 · prosrc fungsi lain = 0
-- Semua SECURITY DEFINER tanpa EXECUTE authenticated (auth_exec=false).
DROP FUNCTION IF EXISTS public.get_estate_field(date);
DROP FUNCTION IF EXISTS public.get_estate_harvest(date);
DROP FUNCTION IF EXISTS public.get_estate_irrigation(date);
DROP FUNCTION IF EXISTS public.get_estate_nursery(integer, integer);
DROP FUNCTION IF EXISTS public.get_estate_transport(date);
DROP FUNCTION IF EXISTS public.get_estate_yield(text);
DROP FUNCTION IF EXISTS public.get_mill_boiler(date);
DROP FUNCTION IF EXISTS public.get_mill_breakdown(integer, integer);
DROP FUNCTION IF EXISTS public.get_mill_maintenance(integer, integer);
DROP FUNCTION IF EXISTS public.get_mill_packing(date);
DROP FUNCTION IF EXISTS public.get_mill_press(date);
DROP FUNCTION IF EXISTS public.get_mill_qc(date);
DROP FUNCTION IF EXISTS public.get_mill_shift(date);
DROP FUNCTION IF EXISTS public.get_mill_summary();
DROP FUNCTION IF EXISTS public.get_mining_equipment(integer, integer);
DROP FUNCTION IF EXISTS public.get_mining_fatigue(integer, integer);
DROP FUNCTION IF EXISTS public.get_mining_fuel(date);
DROP FUNCTION IF EXISTS public.get_mining_jsa(integer, integer);
DROP FUNCTION IF EXISTS public.get_mining_production(date);
DROP FUNCTION IF EXISTS public.get_mining_safety(date);
DROP FUNCTION IF EXISTS public.get_mining_simper(integer, integer);
