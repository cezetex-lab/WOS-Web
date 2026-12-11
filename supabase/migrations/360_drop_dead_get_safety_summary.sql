-- 360_drop_dead_get_safety_summary.sql
-- P2-F14-BQ (mining/safety sisa) + P3-F14-BZ: drop get_safety_summary dead-code.
-- Verifikasi 2026-12-11 (7 sumber): src/ 0 hit, edge 0, cron 0, views 0,
-- matviews 0, policies 0, triggers 0, body fungsi lain 0.
-- auth_exec=false (tanpa EXECUTE authenticated). get_safety_incidents(text)
-- TETAP ada (dipakai SafetyK3.tsx, sudah di-scope migrasi 355).
DROP FUNCTION IF EXISTS public.get_safety_summary();
