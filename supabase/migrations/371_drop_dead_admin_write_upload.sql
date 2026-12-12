-- 371_drop_dead_admin_write_upload.sql
-- P3-F14-BZ batch 13: drop 17 dead-code admin tulis + unggah dokumen.
-- admin_broadcast_announcement, admin_bulk_approve, admin_bulk_approve_pending,
-- admin_bulk_reject_pending, admin_candidate_pipeline, admin_manage_vacancies, admin_get_pending,
-- get_pending_approvals, get_shift_swaps, get_timesheets, get_travel_requests, get_work_schedule,
-- get_active_system_announcements, get_calendar_holidays, update_company_config_bulk,
-- upload_document, upsert_document.
-- Verifikasi ulang 2026-12-12 (7 sumber): src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 ·
--   pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0.
-- Semua `auth_exec=false` dan `anon_exec=false` (termasuk `admin_get_pending` yang sempat diisi
--   data oleh migrasi 352: tetap tanpa grant, jadi tidak bisa dipanggil klien).
-- Bukti: .agents/logs/p3-bz-batch13-probe.log
DROP FUNCTION IF EXISTS public.admin_broadcast_announcement(text);
DROP FUNCTION IF EXISTS public.admin_bulk_approve(integer[]);
DROP FUNCTION IF EXISTS public.admin_bulk_approve_pending(integer[]);
DROP FUNCTION IF EXISTS public.admin_bulk_reject_pending(integer[], text);
DROP FUNCTION IF EXISTS public.admin_candidate_pipeline(text);
DROP FUNCTION IF EXISTS public.admin_get_pending();
DROP FUNCTION IF EXISTS public.admin_manage_vacancies(text, text, text, text, integer, text);
DROP FUNCTION IF EXISTS public.get_active_system_announcements();
DROP FUNCTION IF EXISTS public.get_calendar_holidays(integer);
DROP FUNCTION IF EXISTS public.get_pending_approvals(text);
DROP FUNCTION IF EXISTS public.get_shift_swaps(text);
DROP FUNCTION IF EXISTS public.get_timesheets(text);
DROP FUNCTION IF EXISTS public.get_travel_requests(text);
DROP FUNCTION IF EXISTS public.get_work_schedule(text);
DROP FUNCTION IF EXISTS public.update_company_config_bulk(jsonb);
DROP FUNCTION IF EXISTS public.upload_document(text, text, text, text);
DROP FUNCTION IF EXISTS public.upsert_document(text, text, text, vector, jsonb);
