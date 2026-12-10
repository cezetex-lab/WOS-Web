-- Replace deprecated helpers in get_worker_attendance and get_worker_activities.

CREATE OR REPLACE FUNCTION public.get_worker_attendance(p_nrp text DEFAULT NULL::text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
  v_target TEXT;
BEGIN
  IF NOT v_is_admin THEN
    IF p_nrp IS NOT NULL AND p_nrp <> v_caller THEN
      RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
    END IF;
    v_target := v_caller;
  ELSE
    v_target := p_nrp;
  END IF;
  IF NOT v_is_admin AND v_target IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.date DESC), '[]'::jsonb)
    FROM (
      SELECT a.nrp, e.nama, e.divisi, a.date, a.status_hadir, a.jam_masuk,
             a.menit_terlambat, a.jam_keluar, a.shift, a.menit_lembur
      FROM hr_attendance a
      JOIN employees_master e ON e.nrp = a.nrp
      WHERE (v_target IS NULL OR a.nrp = v_target)
      ORDER BY a.date DESC
      LIMIT 100
    ) sub
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_activities(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  IF NOT v_is_admin AND p_nrp IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('timestamp', timestamp, 'action', action, 'detail', detail)
      ORDER BY timestamp DESC), '[]'::jsonb))
    FROM (SELECT timestamp, action, detail FROM audit_log WHERE actor = p_nrp ORDER BY timestamp DESC LIMIT 20) t
  );
END;
$function$;