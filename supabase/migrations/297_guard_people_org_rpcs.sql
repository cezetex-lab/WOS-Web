-- ============================================================
-- 297_guard_people_org_rpcs.sql
-- ============================================================
-- Description: C-P1-03 A batch 3 (Core — People/Org) — tambah admin guard
--              ke admin_get_employee_stats() dan admin_deactivate_worker()
--              yang sebelumnya tanpa guard. Konsisten dengan Employees page:
--              admin_pusat + admin_hrd + owner bypass.
--              Fungsi lain batch ini (admin_get_employees, admin_get_divisions,
--              admin_get_org_structure, admin_get_master_data,
--              admin_get_role_matrix) sudah punya guard — tidak diubah.
-- Dependencies: 263 (authz_is_owner, authz_current_nrp).
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_get_employee_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (
    SELECT jsonb_build_object(
      'total', (SELECT COUNT(*) FROM employees_master),
      'active', (SELECT COUNT(*) FROM employees_master WHERE status_kerja = 'Aktif'),
      'pkwt', (SELECT COUNT(*) FROM employees_master WHERE status_kerja ILIKE '%PKWT%'),
      'pkwtt', (SELECT COUNT(*) FROM employees_master WHERE status_kerja ILIKE '%PKWTT%'),
      'expiring_soon', (SELECT COUNT(*) FROM employees_master
        WHERE tanggal_masuk IS NOT NULL
        AND (tanggal_masuk + interval '2 year')::date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '90 days')
    )
  );
END; $function$;

CREATE OR REPLACE FUNCTION public.admin_deactivate_worker(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_emp RECORD;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Cek employee
  SELECT * INTO v_emp FROM employees_master WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Karyawan tidak ditemukan');
  END IF;

  -- Disable password
  UPDATE worker_passwords SET is_active = false WHERE nrp = p_nrp;

  -- Log
  INSERT INTO audit_log (actor, action, detail)
  VALUES ('admin', 'DEACTIVATE_WORKER', 'Deactivated ' || p_nrp || ' (' || v_emp.nama || ')');

  RETURN jsonb_build_object('ok', true, 'msg', 'Akses ' || p_nrp || ' (' || v_emp.nama || ') berhasil dinonaktifkan');
END; $function$;

REVOKE ALL ON FUNCTION public.admin_get_employee_stats() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_get_employee_stats() TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_deactivate_worker(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_deactivate_worker(text) TO authenticated, service_role;

SELECT 1 AS migration_297_ok;