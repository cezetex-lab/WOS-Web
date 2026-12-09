-- ============================================================
-- 290_extend_admin_get_timesheet.sql
-- ============================================================
-- Description: Extend admin_get_timesheet (P2-F14-BJ) — tambah kolom
--              nama (join employees_master), shift, overtime_hours
--              (dari menit_lembur). Gate tetap 3-role.
-- Dependencies: 275.
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_get_timesheet()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat', 'admin_finance', 'admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat, admin_finance, admin_operasional.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'nrp', sub.nrp, 'nama', sub.nama, 'date', sub.date, 'check_in', sub.check_in,
        'check_out', sub.check_out, 'status', sub.status, 'hours', sub.hours,
        'shift', sub.shift, 'overtime_hours', sub.overtime_hours
      )
    ), '[]'::jsonb))
    FROM (
      SELECT a.nrp, em.nama, a.date, a.jam_masuk AS check_in, a.jam_keluar AS check_out, a.status_hadir AS status,
        ROUND(EXTRACT(EPOCH FROM (a.jam_keluar - a.jam_masuk)) / 3600, 1) as hours,
        a.shift, ROUND(a.menit_lembur / 60.0, 2) as overtime_hours
      FROM hr_attendance a
      LEFT JOIN employees_master em ON em.nrp = a.nrp
      ORDER BY a.date DESC
      LIMIT 100
    ) sub
  );
END;
$function$;

REVOKE EXECUTE ON FUNCTION public.admin_get_timesheet() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_get_timesheet() TO authenticated, service_role;

SELECT 1 AS migration_290_ok;