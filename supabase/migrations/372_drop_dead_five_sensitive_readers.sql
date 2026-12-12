-- 372_drop_dead_five_sensitive_readers.sql
-- P3-F14-BZ: DROP 5 nama hasil tinjauan 25 nama "perlu dicek dulu".
-- Keputusan user 2026-12-12: DROP.
-- Nama: admin_get_certifications(), get_assets(text), get_final_settlement(text),
--       get_near_miss_data(text), get_user_bu_id().
-- Verifikasi ulang 2026-12-12 (7 sumber, .agents/logs/drop5-check.log):
--   semua auth_exec=false, anon_exec=false, svc_exec=true; 0 hit views/matviews/policies/
--   triggers/body fungsi lain/cron/pg_depend/edge; src/ 1 hit HANYA komentar
--   `AssetManagement.tsx:3` (layar memakai admin_get_assets).
-- Tabel yang dibaca tetap utuh: certifications=9, assets=0, hr_payroll=9, hr_leave=9, hr_safety=3.
DROP FUNCTION IF EXISTS public.admin_get_certifications();
DROP FUNCTION IF EXISTS public.get_assets(text);
DROP FUNCTION IF EXISTS public.get_final_settlement(text);
DROP FUNCTION IF EXISTS public.get_near_miss_data(text);
DROP FUNCTION IF EXISTS public.get_user_bu_id();
