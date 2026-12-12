-- 365_drop_dead_webhook_vendor.sql
-- P3-F14-BZ batch 9: drop 5 dead-code webhook/vendor functions.
-- create_webhook, list_webhooks, trigger_webhook, create_vendor, list_vendors.
-- Verifikasi ulang 2026-12-11 (7 sumber): src/ 0 (satu-satunya kemiripan `admin_create_webhook`
--   di Integrations.tsx adalah fungsi LAIN dan tetap ada) · edge 0 · cron 0 · pg_views 0 ·
--   pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 · pg_depend 0.
-- Semua auth_exec=false, secdef=true. UI Integrations memakai admin_get_webhooks,
-- admin_create_webhook, admin_get_webhook_logs; vendor tidak punya UI.
DROP FUNCTION IF EXISTS public.create_webhook(text, text, text);
DROP FUNCTION IF EXISTS public.list_webhooks();
DROP FUNCTION IF EXISTS public.trigger_webhook(text, jsonb);
DROP FUNCTION IF EXISTS public.create_vendor(text, text, text, text, text);
DROP FUNCTION IF EXISTS public.list_vendors();
