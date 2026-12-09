-- ============================================================
-- 287_add_audit_trigger_employees.sql
-- ============================================================
-- Description: Pasang trigger audit generik (trg_audit) pada employees_master
--              dan employees_core, supaya setiap INSERT/UPDATE/DELETE tercatat
--              di audit_log dengan actor terisi (C-P2-08).
-- Dependencies: 286 (fix _generic_audit_trigger_fixed to_jsonb).
-- ============================================================

-- Catatan: employees_master adalah VIEW atas employees_core LEFT JOIN employees_extended,
-- jadi trigger dipasang di tabel dasar employees_core (cakupan tulis nyata).
DROP TRIGGER IF EXISTS trg_audit ON public.employees_core;
CREATE TRIGGER trg_audit
  AFTER INSERT OR UPDATE OR DELETE ON public.employees_core
  FOR EACH ROW
  EXECUTE FUNCTION public._generic_audit_trigger_fixed();

SELECT 1 AS migration_287_ok;