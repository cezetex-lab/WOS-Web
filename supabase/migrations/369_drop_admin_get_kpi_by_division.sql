-- 369_drop_admin_get_kpi_by_division.sql
-- Keputusan user 2026-12-12: cabut grant `authenticated` dulu, lalu DROP.
-- Fungsi ini satu-satunya sisa Batch 11: `auth_exec=true`, 0 pemanggil nyata di src/
--   (hanya komentar `src/features/core/performance/Kpi.tsx:3`), 0 hit edge/cron/view/
--   matview/policy/trigger/body fungsi lain/depend.
-- Urutan sengaja: REVOKE dulu supaya jendela "masih bisa dipanggil klien" tertutup
--   sebelum objeknya hilang; DROP lalu membersihkan.
REVOKE ALL ON FUNCTION public.admin_get_kpi_by_division() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.admin_get_kpi_by_division() FROM authenticated;
REVOKE ALL ON FUNCTION public.admin_get_kpi_by_division() FROM anon;
REVOKE ALL ON FUNCTION public.admin_get_kpi_by_division() FROM service_role;
DROP FUNCTION IF EXISTS public.admin_get_kpi_by_division();
