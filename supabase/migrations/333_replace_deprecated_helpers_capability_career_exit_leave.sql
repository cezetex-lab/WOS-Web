-- Replace deprecated _get_caller_nrp / _is_admin_or_owner_caller with authz helpers
-- in worker-scoped RPCs: capability, career, exit, leave.

CREATE OR REPLACE FUNCTION public.get_worker_capability(p_nrp text)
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
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('kompetensi',kompetensi,'level_sekarang',level_sekarang,'level_target',level_target,'gap',gap,'is_mandatory',is_mandatory)),'[]'::jsonb))
  FROM hr_capability WHERE nrp=p_nrp);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_career(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
  v_emp RECORD; v_role RECORD;
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  SELECT * INTO v_emp FROM employees_master WHERE nrp=p_nrp;
  SELECT * INTO v_role FROM user_roles WHERE nrp=p_nrp;
  RETURN jsonb_build_object('ok',true,
    'current_position',COALESCE(v_emp.posisi,'-'),
    'current_level',COALESCE(v_role.role_level,1),
    'division',COALESCE(v_emp.divisi,'-'),
    'data',COALESCE((SELECT jsonb_agg(jsonb_build_object('skill',skill_name,'level',level,'target_level',target_level)) FROM hr_skills WHERE nrp=p_nrp),'[]'::jsonb));
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_exit(p_nrp text)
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
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('resign_date',resign_date,'last_work_date',last_work_date,'clearance_status',clearance_status)),'[]'::jsonb))
  FROM hr_exit_clearance WHERE nrp=p_nrp);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_leave(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
BEGIN
  IF NOT v_is_admin AND p_nrp != v_caller THEN RETURN jsonb_build_object('ok',false,'msg','Akses ditolak.'); END IF;
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb)) FROM (SELECT * FROM hr_leave WHERE nrp = p_nrp ORDER BY tahun DESC LIMIT 5) t);
END;
$function$;
