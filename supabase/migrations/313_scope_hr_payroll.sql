-- ============================================================
-- 313_scope_hr_payroll.sql
-- ============================================================
-- Description: get_hr_payroll(p_nrp) returned payroll rows for ANY p_nrp
--              without caller validation (IDOR leak). Add owner bypass +
--              authz_in_scope guard, matching get_hr_leave/get_hr_overtime.
-- ============================================================

CREATE OR REPLACE FUNCTION public.get_hr_payroll(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (SELECT COALESCE(
    jsonb_build_object('ok', TRUE, 'data', jsonb_agg(p.*)),
    jsonb_build_object('ok', TRUE, 'data', '[]'::jsonb)
  ) FROM (
    SELECT periode AS payroll_period,
           base_salary AS basic_salary,
           allowance AS allowances,
           deduction AS deductions,
           overtime_pay, net_salary, created_at
    FROM hr_payroll
    WHERE nrp = p_nrp
    ORDER BY created_at DESC
    LIMIT 12
  ) p);
END;
$function$;

SELECT 1 AS migration_313_ok;