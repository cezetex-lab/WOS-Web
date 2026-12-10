-- Worker-scoped overload for get_worker_requests (called by WorkerLeave with p_nrp, p_type).
CREATE OR REPLACE FUNCTION public.get_worker_requests(p_nrp text, p_type text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP tidak valid');
  END IF;
  IF p_nrp <> v_caller AND NOT COALESCE(authz_check_admin('employee.view_all'), FALSE) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', r.id,
        'nrp', r.nrp,
        'nama', COALESCE(e.nama, r.nrp),
        'divisi', e.divisi,
        'type', r.type,
        'sub_type', r.sub_type,
        'status', r.status,
        'details_json', r.details_json,
        'note', r.note,
        'created_at', r.created_at
      ) ORDER BY r.created_at DESC
    ), '[]'::jsonb))
    FROM hr_requests r
    LEFT JOIN employees_master e ON e.nrp = r.nrp
    WHERE r.nrp = p_nrp
      AND (p_type IS NULL OR p_type = '' OR r.type = p_type)
    LIMIT 100
  );
END;
$function$;

GRANT EXECUTE ON FUNCTION public.get_worker_requests(text, text) TO authenticated;