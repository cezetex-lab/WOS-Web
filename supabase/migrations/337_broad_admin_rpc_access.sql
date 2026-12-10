-- Restore broad admin access for admin-only RPCs (standardized via authz helpers).

CREATE OR REPLACE FUNCTION public.admin_get_estate_blocks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin_%') OR authz_is_owner()) THEN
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
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin_%') OR authz_is_owner()) THEN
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
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin_%') OR authz_is_owner()) THEN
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

CREATE OR REPLACE FUNCTION public.get_anomaly_sentinel()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin_%') OR authz_is_owner()) THEN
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
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin_%') OR authz_is_owner()) THEN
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

