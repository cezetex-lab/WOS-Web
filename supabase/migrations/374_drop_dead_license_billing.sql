-- 374_drop_dead_license_billing.sql
-- P3-F14-BZ batch 14: 8 fungsi lisensi/billing/tier yang MATI.
--
-- Bukti 7 sumber (probe read-only 2026-12-12, .agents/scripts/probe-batch14-374.mjs):
--   src/ 0 · supabase/functions 0 · cron.job 0 · views 0 · matviews 0 ·
--   policies 0 · triggers 0 · body fungsi lain 0 · pg_depend 0.
--   ACL semua 8: authenticated=false, anon=false, service_role=true (tidak ada grant
--   ke role aplikasi; pemanggil satu-satunya = service_role, dan 0 pemanggil).
--
-- Tidak ada di daftar roadmap: ROADMAP.md/FuturePlans.md 0 rujukan; OPEN_WORK.md
-- hanya menyebut `ai_flight_risk` (AI, bukan batch ini — sengaja tidak disentuh).
--
-- Tabel sumber TIDAK dihapus. Rollback pre-image:
-- supabase/migrations/rollback/374_rollback.sql

DROP FUNCTION IF EXISTS public.activate_license(text);
DROP FUNCTION IF EXISTS public.generate_license(text, integer, text);
DROP FUNCTION IF EXISTS public.validate_license(text);
DROP FUNCTION IF EXISTS public.billing_module_enabled(text, text);
DROP FUNCTION IF EXISTS public.check_module_entitlement(text, text);
DROP FUNCTION IF EXISTS public.get_bu_tier(text);
DROP FUNCTION IF EXISTS public.get_corporate_licenses();
DROP FUNCTION IF EXISTS public.get_tier_pricing();
