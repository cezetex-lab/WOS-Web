-- ============================================================
-- 376_add_hr_constraints_and_extended_audit.sql
-- ============================================================
-- Description:
--   Fix #6 (P1-27-01/02/03) — constraint database yang hilang:
--     * hr_payroll      : CHECK semua 15 kolom nominal 0..1e15 (menolak negatif/1e20)
--     * hr_leave        : UNIQUE (nrp, tahun)
--     * hr_attendance   : UNIQUE (nrp, date)
--   P2-F14-V (sisa) — audit trail karyawan:
--     * employees_core sudah punya trg_audit (migrasi 287).
--     * employees_master adalah VIEW; perubahan lewat view sudah memicu audit
--       employees_core, tetapi employees_extended belum punya audit trigger.
--       Pasang trg_audit pada tabel dasar employees_extended.
-- Dependencies: 251/286 (_generic_audit_trigger_fixed), 287 (trg_audit core).
-- Data precheck (live 2026-12-28):
--   hr_payroll     9 baris, 0 negatif, max nominal 8.454.933,00, 0 NULL base/net
--   hr_leave       9 baris, 0 duplikat (nrp, tahun)
--   hr_attendance  459 baris, 0 duplikat (nrp, date)
--   employees_core UNIQUE (email) sudah ada
-- Rollback: supabase/migrations/rollback/376_rollback.sql
-- ============================================================

-- P1-27-01: semua nominal payroll tidak boleh negatif dan tidak boleh > 1e15.
ALTER TABLE public.hr_payroll
  ADD CONSTRAINT hr_payroll_nominal_valid CHECK (
    COALESCE(base_salary, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(allowance, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(deduction, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(overtime_pay, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(gross_salary, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(net_salary, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(bpjs_jht, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(bpjs_jp, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(bpjs_jkk, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(bpjs_jkm, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(bpjs_jkp, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(tapera_employee, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(tapera_employer, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(pph21_ter, 0) BETWEEN 0 AND 1000000000000000
    AND COALESCE(thr_amount, 0) BETWEEN 0 AND 1000000000000000
  );

-- P1-27-02
ALTER TABLE public.hr_leave
  ADD CONSTRAINT hr_leave_nrp_tahun_unique UNIQUE (nrp, tahun);

-- P1-27-03
ALTER TABLE public.hr_attendance
  ADD CONSTRAINT hr_attendance_nrp_date_unique UNIQUE (nrp, date);

-- P2-F14-V (sisa): employees_extended belum tercakup audit_log.
DROP TRIGGER IF EXISTS trg_audit ON public.employees_extended;
CREATE TRIGGER trg_audit
  AFTER INSERT OR UPDATE OR DELETE ON public.employees_extended
  FOR EACH ROW
  EXECUTE FUNCTION public._generic_audit_trigger_fixed();

SELECT 1 AS migration_376_ok;
