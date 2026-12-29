-- Rollback 380 — hapus RPC admin_update_emergency_contact.
DROP FUNCTION IF EXISTS public.admin_update_emergency_contact(text, text);
SELECT 1 AS migration_380_rollback_ok;
