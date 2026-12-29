-- Rollback 379 — hapus RPC + prosedur seed (pre-image: emergency_procedures 0 baris).
DROP FUNCTION IF EXISTS public.get_emergency_procedures();
DELETE FROM public.emergency_procedures
WHERE code IN ('EP-001','EP-002','EP-003','EP-004','EP-005','EP-006');
SELECT 1 AS migration_379_rollback_ok;
