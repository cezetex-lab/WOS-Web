-- ============================================================
-- 305_document_dashboard_stats_auth_only.sql
-- ============================================================
-- Description: C-P1-03 (decision) — get_dashboard_stats() tetap auth-only
--              (cek auth.uid() IS NULL), BUKAN admin-only, karena dipakai
--              oleh Dashboard (semua user), Analytics, Admin, dan
--              WorkforceSimulation. Hardening ke 42501 akan mematahkan
--              dashboard worker. Keputusan: dokumentasikan sebagai auth-only
--              by design. Tidak ada perubahan perilaku.
--              RPC lain yang di-harden ke 42501: lihat migrasi 300-304.
-- ============================================================

COMMENT ON FUNCTION public.get_dashboard_stats() IS
  'Auth-only (auth.uid() IS NULL -> deny). Intentionally NOT admin-only: consumed by worker Dashboard, Analytics, Admin, WorkforceSimulation. See C-P1-03 batch 10.';

SELECT 1 AS migration_305_ok;