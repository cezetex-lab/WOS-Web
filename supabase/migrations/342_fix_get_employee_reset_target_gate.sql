-- 342: P2-F14-BK — allow HRD (admin_hrd) + admin_pusat + owner to fetch reset target.
CREATE OR REPLACE FUNCTION get_employee_reset_target(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_data JSONB;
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

  SELECT row_to_json(t)::jsonb INTO v_data
  FROM (
    SELECT
      em.nrp,
      em.nik,
      em.nama,
      em.email,
      em.no_hp,
      em.divisi,
      em.jabatan,
      CASE WHEN em.is_active THEN 'Aktif' ELSE 'Non-Aktif' END AS status,
      em.is_active
    FROM employees_master em
    WHERE em.nrp = p_nrp
    LIMIT 1
  ) t;

  RETURN COALESCE(v_data, 'null'::jsonb);
END;
$function$;

GRANT EXECUTE ON FUNCTION get_employee_reset_target(text) TO authenticated;
