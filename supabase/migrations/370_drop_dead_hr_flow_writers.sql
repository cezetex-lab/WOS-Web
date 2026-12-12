-- 370_drop_dead_hr_flow_writers.sql
-- P3-F14-BZ batch 12: drop 18 dead-code penulis alur HR.
-- add_perf_note, complete_onboarding_task, create_exit_interview, create_overtime_request,
-- create_reimbursement, create_shift_swap, create_travel_request, offline_sync_push,
-- request_letter, request_shift_swap, request_training, send_recognition, submit_exit_interview,
-- submit_referral, submit_reimbursement, submit_resignation, submit_travel_request, submit_voice.
-- Verifikasi ulang 2026-12-12 (7 sumber): src/ 0 · edge 0 · cron 0 · pg_views 0 · pg_matviews 0 ·
--   pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0.
-- Semua `auth_exec=false` dan `anon_exec=false` -> tidak ada alur klien yang bisa memanggilnya,
--   jadi tidak ada penulis pengganti yang perlu dicocokkan (tidak ada pemakai).
-- Bukti: .agents/logs/p3-bz-batch12-probe.log
DROP FUNCTION IF EXISTS public.add_perf_note(text, text, text);
DROP FUNCTION IF EXISTS public.complete_onboarding_task(integer);
DROP FUNCTION IF EXISTS public.create_exit_interview(text, integer, text, text);
DROP FUNCTION IF EXISTS public.create_overtime_request(text, date, numeric, text);
DROP FUNCTION IF EXISTS public.create_reimbursement(text, text, text, numeric);
DROP FUNCTION IF EXISTS public.create_shift_swap(text, text, date, text, text);
DROP FUNCTION IF EXISTS public.create_travel_request(text, text, text, date, date, numeric);
DROP FUNCTION IF EXISTS public.offline_sync_push(jsonb);
DROP FUNCTION IF EXISTS public.request_letter(text, text, text, text);
DROP FUNCTION IF EXISTS public.request_shift_swap(text, text, date, date);
DROP FUNCTION IF EXISTS public.request_training(text, text, text);
DROP FUNCTION IF EXISTS public.send_recognition(text, text, text);
DROP FUNCTION IF EXISTS public.submit_exit_interview(text, integer, text, text);
DROP FUNCTION IF EXISTS public.submit_referral(text, text, text, text);
DROP FUNCTION IF EXISTS public.submit_reimbursement(text, text, numeric, text, text);
DROP FUNCTION IF EXISTS public.submit_resignation(text, date, date, text, text);
DROP FUNCTION IF EXISTS public.submit_travel_request(text, text, text, date, date, numeric);
DROP FUNCTION IF EXISTS public.submit_voice(text, text, text, text, boolean);
