-- 354_drop_dead_cleanup_batch1.sql
-- P3-F14-BZ batch 1: drop 3 fungsi cleanup dead-code (0 rujukan, 7 sumber).
-- Pilihan: keluarga cleanup_* yang tidak punya pemanggil (audit P1-POST-HARDENING).
-- Verifikasi: src/, supabase/functions/, cron.job, view/attrdef, body fungsi lain = 0 hit.
DROP FUNCTION IF EXISTS public.cleanup_expired_cache();
DROP FUNCTION IF EXISTS public.cleanup_dashboard_cache();
DROP FUNCTION IF EXISTS public.cleanup_expired_data();
