-- 368_drop_dead_dashboard_analytics_readers.sql
-- P3-F14-BZ batch 11: drop 30 nama pembaca dashboard/analitik (31 signature, `get_ceo_command_data` 2 overload).
-- Dikecualikan: `admin_get_kpi_by_division()` — `auth_exec=true` (bisa dipanggil authenticated) dan
--   disebut di komentar `src/features/core/performance/Kpi.tsx:3`. Butuh keputusan user, tidak di-DROP.
-- Verifikasi ulang 2026-12-12 (7 sumber): src/ 1 hit (HANYA komentar Kpi.tsx:3; 0 pemanggilan) ·
--   edge 0 · cron 0 · pg_views 0 · pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 ·
--   pg_depend 0. Semua signature di bawah `auth_exec=false` dan `anon_exec=false`.
-- Bukti: .agents/logs/p3-bz-batch11-probe.log
DROP FUNCTION IF EXISTS public.admin_get_headcount_plan();
DROP FUNCTION IF EXISTS public.get_action_center();
DROP FUNCTION IF EXISTS public.get_ceo_command_data();
DROP FUNCTION IF EXISTS public.get_ceo_command_data(text);
DROP FUNCTION IF EXISTS public.get_ceo_email();
DROP FUNCTION IF EXISTS public.get_compliance_rate(text);
DROP FUNCTION IF EXISTS public.get_continuous_performance(text);
DROP FUNCTION IF EXISTS public.get_cost_per_unit();
DROP FUNCTION IF EXISTS public.get_dashboard_cached();
DROP FUNCTION IF EXISTS public.get_dashboard_data();
DROP FUNCTION IF EXISTS public.get_edp_data(text);
DROP FUNCTION IF EXISTS public.get_equipment_util(text, date, date);
DROP FUNCTION IF EXISTS public.get_executive_brief();
DROP FUNCTION IF EXISTS public.get_financial_stats();
DROP FUNCTION IF EXISTS public.get_financial_trend();
DROP FUNCTION IF EXISTS public.get_headcount_plans(integer);
DROP FUNCTION IF EXISTS public.get_hr_command_data();
DROP FUNCTION IF EXISTS public.get_irrigation_data();
DROP FUNCTION IF EXISTS public.get_kpi_calc_log();
DROP FUNCTION IF EXISTS public.get_kpi_calc_log_all();
DROP FUNCTION IF EXISTS public.get_kpi_config_all();
DROP FUNCTION IF EXISTS public.get_manager_command_data(text);
DROP FUNCTION IF EXISTS public.get_monthly_snapshot_trend(text);
DROP FUNCTION IF EXISTS public.get_plantation_harvest(text, date, date);
DROP FUNCTION IF EXISTS public.get_preview_data(text);
DROP FUNCTION IF EXISTS public.get_production_output(text, date, date);
DROP FUNCTION IF EXISTS public.get_realtime_alerts();
DROP FUNCTION IF EXISTS public.get_realtime_notifications(text, timestamptz);
DROP FUNCTION IF EXISTS public.get_subtree_data(text);
DROP FUNCTION IF EXISTS public.get_turnover_data();
DROP FUNCTION IF EXISTS public.get_workforce_health_score();
