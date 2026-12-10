-- 343: P2-F14-BB/BK — list RPC for reset password targets, sempit columns, HRD-accessible.
CREATE OR REPLACE FUNCTION get_employee_reset_targets()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_caller text;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF NOT (
    EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = v_caller AND role_code IN ('admin_pusat','admin_hrd'))
    OR authz_is_owner()
  ) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(jsonb_build_object(
      'nrp', em.nrp,
      'nama', em.nama,
      'divisi', em.divisi,
      'status', CASE WHEN em.is_active THEN 'Aktif' ELSE 'Non-Aktif' END
    ) ORDER BY em.nama), '[]'::jsonb))
    FROM employees_master em
    WHERE em.is_active = true
  );
END;
$function$;

GRANT EXECUTE ON FUNCTION get_employee_reset_targets() TO authenticated;
