-- 364_drop_dead_calc_export_log.sql
-- P3-F14-BZ batch 8: drop 7 dead-code calculate_/export_/log_* functions.
-- calculate_*: calculate_ltifr, calculate_preview_data.
-- export_*: export_my_data, export_sheet.
-- log_*: log_access_denial, log_conversation, log_simulation_event.
-- Verifikasi 2026-12-11 (7 sumber): src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 ·
--   pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0. Semua auth_exec=false.
-- Catatan: `admin_export_sheet` (dipakai ExportPage + test guard) BUKAN fungsi ini dan tetap ada.
DROP FUNCTION IF EXISTS public.calculate_ltifr(text);
DROP FUNCTION IF EXISTS public.calculate_preview_data();
DROP FUNCTION IF EXISTS public.export_my_data(text);
DROP FUNCTION IF EXISTS public.export_sheet(text);
DROP FUNCTION IF EXISTS public.log_access_denial(text, text);
DROP FUNCTION IF EXISTS public.log_conversation(uuid, text, text, text, integer, integer);
DROP FUNCTION IF EXISTS public.log_simulation_event(text, jsonb);
