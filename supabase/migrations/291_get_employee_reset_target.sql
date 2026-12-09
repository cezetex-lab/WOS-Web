-- ============================================================
-- 291_get_employee_reset_target.sql
-- ============================================================
-- Description: RPC baru `get_employee_reset_target(p_nrp)` — lookup satu
--              karyawan target reset password (C-P2-11). Mengembalikan
--              objek employee (nrp, nik, nama, email, divisi, status) atau
--              NULL bila tidak ada. Gate sama dengan admin_get_employees
--              (employee.view_all) → fail-closed 42501.
-- Dependencies: 273.
-- ============================================================

CREATE OR REPLACE FUNCTION public.get_employee_reset_target(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_data JSONB;
BEGIN
  IF NOT authz_check_admin('employee.view_all') THEN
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

REVOKE ALL ON FUNCTION public.get_employee_reset_target(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_employee_reset_target(text) TO authenticated, service_role;

SELECT 1 AS migration_291_ok;