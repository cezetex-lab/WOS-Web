-- Standardize is_admin_or_owner() -> authz_check_admin('employee.view_all') in remaining RPCs.

CREATE OR REPLACE FUNCTION public.admin_get_estate_blocks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', eb.id, 'block_name', eb.block_name, 'area_hectare', eb.area_hectare,
      'terrain', eb.terrain, 'division', eb.division, 'status', eb.status)
    ORDER BY eb.block_name), '[]'::jsonb))
  FROM (
    SELECT eb.id, eb.block_name, eb.area_hectare, eb.terrain, eb.division, eb.status
    FROM estate_blocks eb
    ORDER BY eb.block_name
    LIMIT 50
  ) eb);
END;
$function$
;

CREATE OR REPLACE FUNCTION public.admin_get_facility_requests()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',sub.id,'nrp',sub.nrp,'type',sub.type,'status',sub.status,'note',sub.note,'created_at',sub.created_at)
      ORDER BY sub.created_at DESC),'[]'::jsonb))
    FROM (
      SELECT id, nrp, type, status, note, created_at
      FROM hr_requests
      WHERE (type ILIKE '%facility%' OR type ILIKE '%aset%')
      ORDER BY created_at DESC
      LIMIT 30
    ) sub);
END;
$function$
;

CREATE OR REPLACE FUNCTION public.admin_get_surveys()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', s.id, 'title', s.title, 'questions', s.questions,
      'status', s.status,
      'response_count', (SELECT COUNT(*) FROM hr_survey_responses sr WHERE sr.survey_id = s.id),
      'avg_score', (SELECT ROUND(AVG(sr.score), 1) FROM hr_survey_responses sr WHERE sr.survey_id = s.id),
      'created_at', s.created_at)
    ORDER BY s.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT s.id, s.title, s.questions, s.status, s.created_at
    FROM hr_surveys s
    ORDER BY s.created_at DESC
    LIMIT 30
  ) s);
END;
$function$
;

CREATE OR REPLACE FUNCTION public.create_facility_request(p_nrp text, p_type text, p_desc text, p_priority text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := COALESCE(
    CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END,
    authz_current_nrp());
BEGIN
  IF v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  INSERT INTO facility_requests(id,nrp,facility_type,description,priority)
  VALUES(encode(gen_random_bytes(8),'hex'),v_eff,p_type,p_desc,COALESCE(p_priority,'NORMAL'));
  RETURN jsonb_build_object('ok',true,'msg','Pengajuan fasilitas dikirim.'); END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_anomaly_sentinel()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_build_object('ok', true, 'data', jsonb_agg(sub.*)), jsonb_build_object('ok', true, 'data', '[]'::jsonb))
    FROM (
      SELECT
        a.id,
        COALESCE(a.agent_name, 'System') AS agent_name,
        a.task_type AS type,
        COALESCE(a.title, a.details_json, 'No detail') AS detail,
        a.priority AS severity,
        a.status,
        a.created_at
      FROM hr_ai_tasks a
      WHERE a.status = 'PENDING'
      ORDER BY a.created_at DESC
      LIMIT 10
    ) sub
  );
END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_auto_healing_actions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',id,'agent',agent_name,'type',task_type,'title',title,'status',status,'details',details_json)
      ORDER BY created_at DESC),'[]'::jsonb))
    FROM hr_ai_tasks WHERE task_type IN ('AUTO_COACHING','AUTO_ENROLL','AUTO_REJECT') LIMIT 20);
END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_exit_clearance(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', ec.id, 'nrp', ec.nrp,
        'resign_date', ec.resign_date, 'last_work_date', ec.last_work_date,
        'status', ec.clearance_status, 'created_at', ec.created_at
      ) ORDER BY ec.id
    ), '[]'::jsonb))
    FROM hr_exit_clearance ec
    WHERE (v_is_admin AND v_eff IS NULL) OR ec.nrp = v_eff
    LIMIT 20
  );
END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_industry_admin_stats(p_industry text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_role TEXT; v_scope TEXT; v_result JSONB;
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF v_ctx IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  v_role := v_ctx->>'role';

  -- Verify user has industry admin role
  SELECT scope_id INTO v_scope FROM admin_roles WHERE role_code = v_role AND scope_type = 'industry' AND is_active = TRUE;
  IF v_scope IS NULL AND v_role != 'admin_pusat' AND NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Return industry-specific stats based on type
  IF p_industry = 'mining' THEN
    RETURN jsonb_build_object(
      'industry', 'mining',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%')),
      'equipment', (SELECT COUNT(*) FROM mining_equipment WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%')),
      'safety_incidents', (SELECT COUNT(*) FROM mining_safety WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%'))
    );
  ELSIF p_industry = 'mill' THEN
    RETURN jsonb_build_object(
      'industry', 'mill',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%')),
      'boilers', (SELECT COUNT(*) FROM mill_boiler WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%')),
      'maintenance', (SELECT COUNT(*) FROM mill_maintenance WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%'))
    );
  ELSIF p_industry = 'estate' THEN
    RETURN jsonb_build_object(
      'industry', 'estate',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%')),
      'blocks', (SELECT COUNT(*) FROM estate_blocks WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%')),
      'harvest', (SELECT COUNT(*) FROM estate_harvest WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%'))
    );
  END IF;

  RETURN '{}'::JSONB;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_overtime_data(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', r.id, 'nrp', r.nrp, 'type', r.type, 'status', r.status,
        'note', r.note, 'created_at', r.created_at
      ) ORDER BY r.created_at DESC
    ), '[]'::jsonb))
    FROM hr_requests r
    WHERE (r.type ILIKE '%overtime%' OR r.type ILIKE '%lembur%')
      AND ((v_is_admin AND v_eff IS NULL) OR r.nrp = v_eff)
    LIMIT 50
  );
END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_overtime_data(p_nrp text, p_from date, p_to date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',nrp,'date',date,'hours',hours,'reason',reason,'status',status) ORDER BY date DESC),'[]'::jsonb))
  FROM hr_overtime
  WHERE ((v_is_admin AND v_eff IS NULL) OR nrp = v_eff)
    AND (p_from IS NULL OR date >= p_from)
    AND (p_to IS NULL OR date <= p_to)
  LIMIT 30); END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_worker_engagement(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin BOOLEAN := authz_check_admin('employee.view_all');
  v_eff TEXT := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
  v RECORD;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF v_eff IS NOT NULL AND (LENGTH(v_eff) < 3 OR LENGTH(v_eff) > 20) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  SELECT * INTO v FROM hr_engagement WHERE nrp = v_eff ORDER BY created_at DESC LIMIT 1;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', true, 'score', 0, 'category', 'N/A'); END IF;
  RETURN jsonb_build_object('ok', true, 'score', COALESCE(v.score, 0),
    'category', CASE WHEN v.score>=80 THEN 'Highly Engaged' WHEN v.score>=60 THEN 'Engaged' ELSE 'Needs Attention' END,
    'period', v.period);
EXCEPTION WHEN OTHERS THEN
  -- Jangan menelan penolakan authz: RAISE 42501 di atas WAJIB sampai ke caller
  -- (fail-closed terlihat), hanya error lain yang dijadikan pesan generik.
  IF SQLSTATE = '42501' THEN RAISE; END IF;
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_worker_tasks(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'title',title,'status',status,'due_date',due_date)
    ORDER BY due_date),'[]'::jsonb))
  FROM hr_tasks
  WHERE (v_is_admin AND v_eff IS NULL) OR assignee_nrp = v_eff
  LIMIT 20); END;
$function$
;

