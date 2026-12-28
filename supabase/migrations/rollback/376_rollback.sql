-- Rollback 376 — membatalkan constraint Fix #6 dan audit trigger employees_extended.
-- Jalankan lewat wrapper: node supabase/scripts/apply-migration.mjs 376_rollback.sql --apply
-- (wrapper mencari file di supabase/migrations; salin dulu ke folder itu bila perlu).

DROP TRIGGER IF EXISTS trg_audit ON public.employees_extended;

ALTER TABLE public.hr_attendance
  DROP CONSTRAINT IF EXISTS hr_attendance_nrp_date_unique;

ALTER TABLE public.hr_leave
  DROP CONSTRAINT IF EXISTS hr_leave_nrp_tahun_unique;

ALTER TABLE public.hr_payroll
  DROP CONSTRAINT IF EXISTS hr_payroll_nominal_valid;

SELECT 1 AS migration_376_rollback_ok;
