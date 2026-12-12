-- Rollback 373 — pre-image byte-exact dari DB live SEBELUM apply.
-- Jalankan lewat wrapper: npm run db:migrate -- rollback/373_rollback.sql

-- (a) kembalikan grant admin_set_role ke authenticated (dicabut oleh 373)
GRANT EXECUTE ON FUNCTION public.admin_set_role(text, integer, text, text) TO authenticated;

-- ─── public.admin_pusat_manage_admin(text,text,text) ───
CREATE OR REPLACE FUNCTION public.admin_pusat_manage_admin(p_action text, p_nrp text, p_role_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_role TEXT; v_can_manage BOOLEAN;
BEGIN
  IF v_ctx IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Not authenticated.');
  END IF;
  -- Owner always allowed
  IF (v_ctx->>'is_owner')::BOOLEAN THEN
    -- proceed below
  ELSE
    v_role := v_ctx->>'role';
    IF v_role != 'admin_pusat' THEN
      RETURN jsonb_build_object('ok', FALSE, 'msg', 'Admin Pusat only.');
    END IF;
    -- Check can_manage_users in admin_roles
    SELECT can_manage_users INTO v_can_manage FROM admin_roles WHERE role_code = v_role;
    IF NOT COALESCE(v_can_manage, FALSE) THEN
      RETURN jsonb_build_object('ok', FALSE, 'msg', 'No permission to manage users.');
    END IF;
  END IF;

  -- Block: cannot create/modify Owner
  IF p_role_code = 'owner' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Cannot modify Owner.');
  END IF;

  -- Execute action
  IF p_action = 'assign' THEN
    PERFORM owner_assign_admin_user(p_nrp, p_role_code);
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin user assigned.');
  ELSIF p_action = 'deactivate' THEN
    UPDATE user_roles SET role = 'worker', role_level = 1 WHERE nrp = p_nrp;
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin deactivated.');
  END IF;

  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unknown action.');
END;
$function$;

-- ─── public.get_exit_interviews(text) ───
CREATE OR REPLACE FUNCTION public.get_exit_interviews(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',nrp,'score',satisfaction_score,'reason',reason,'feedback',feedback)),'[]'::jsonb))
FROM exit_interviews WHERE p_nrp IS NULL OR nrp=p_nrp); END; $function$;

-- ─── public.get_audit_chain() ───
CREATE OR REPLACE FUNCTION public.get_audit_chain()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'actor',actor,'action',action,'log_hash',log_hash,'created_at',created_at) ORDER BY id DESC),'[]'::jsonb))
FROM (SELECT * FROM audit_chain ORDER BY id DESC LIMIT 50) audit_chain); END; $function$;

-- ─── public.get_master_data() ───
CREATE OR REPLACE FUNCTION public.get_master_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN jsonb_build_object('ok', true,
    'divisions', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_divisions WHERE is_active ORDER BY division_name) t),
    'positions', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_positions WHERE is_active ORDER BY position_name) t),
    'job_levels', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_job_levels WHERE is_active ORDER BY level_order) t),
    'employment_status', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_employment_status WHERE is_active) t),
    'locations', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM master_locations WHERE is_active) t),
    'validation_rules', (SELECT COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb) FROM (SELECT * FROM validation_rules WHERE is_active) t)
  );
END; $function$;

-- ─── public.get_config_value(text,text) ───
CREATE OR REPLACE FUNCTION public.get_config_value(p_category text, p_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_result JSONB;
BEGIN
  SELECT config_value INTO v_result FROM company_config
  WHERE category_id = p_category AND config_key = p_key;
  RETURN COALESCE(v_result, 'null'::JSONB);
END;
$function$;

-- ─── public.check_rate_limit(text,text,integer,integer) ───
CREATE OR REPLACE FUNCTION public.check_rate_limit(p_identifier text, p_action text, p_max_count integer DEFAULT 10, p_window_minutes integer DEFAULT 15)
 RETURNS boolean
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_count INTEGER;
BEGIN
  -- Count requests in window
  SELECT count(*) INTO v_count
  FROM rate_limits
  WHERE identifier = p_identifier
    AND action = p_action
    AND window_start > NOW() - (p_window_minutes || ' minutes')::interval;
  
  -- Allow if under limit
  IF v_count < p_max_count THEN
    INSERT INTO rate_limits (identifier, action) VALUES (p_identifier, p_action);
    RETURN true;
  END IF;
  
  RETURN false;
END;
$function$;

-- ─── public.check_rate_limit(text,text,integer) ───
CREATE OR REPLACE FUNCTION public.check_rate_limit(p_identifier text, p_endpoint text, p_max_requests integer DEFAULT 60)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_row circuit_breaker%ROWTYPE;
  v_retry INT := 0;
BEGIN
  IF p_identifier IS NULL OR p_endpoint IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'allowed', false, 'msg', 'Parameter tidak valid');
  END IF;

  INSERT INTO circuit_breaker (identifier, endpoint)
  VALUES (p_identifier, p_endpoint)
  ON CONFLICT (identifier, endpoint) DO NOTHING;

  SELECT * INTO v_row FROM circuit_breaker
  WHERE identifier = p_identifier AND endpoint = p_endpoint;

  -- Circuit OPEN: tolak selama cooldown 300 detik sejak dibuka
  IF v_row.state = 'OPEN' AND v_row.opened_at IS NOT NULL THEN
    v_retry := GREATEST(0, 300 - EXTRACT(EPOCH FROM (NOW() - v_row.opened_at))::INT);
    IF v_retry > 0 THEN
      RETURN jsonb_build_object('ok', true, 'allowed', false, 'state', 'OPEN', 'retry_after_seconds', v_retry);
    END IF;
    -- Cooldown habis: tutup kembali
    UPDATE circuit_breaker SET state = 'CLOSED', opened_at = NULL, failure_count = 0
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
    SELECT * INTO v_row FROM circuit_breaker
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
  END IF;

  -- Window baru jika sudah lewat 60 detik
  IF v_row.window_start < NOW() - INTERVAL '60 seconds' THEN
    UPDATE circuit_breaker
    SET window_start = NOW(), request_count = 0, updated_at = NOW()
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
    SELECT * INTO v_row FROM circuit_breaker
    WHERE identifier = p_identifier AND endpoint = p_endpoint;
  END IF;

  IF v_row.request_count >= p_max_requests THEN
    RETURN jsonb_build_object('ok', true, 'allowed', false, 'state', v_row.state,
                              'request_count', v_row.request_count, 'max', p_max_requests);
  END IF;

  UPDATE circuit_breaker
  SET request_count = request_count + 1, updated_at = NOW()
  WHERE identifier = p_identifier AND endpoint = p_endpoint;

  RETURN jsonb_build_object('ok', true, 'allowed', true, 'state', 'CLOSED',
                            'request_count', v_row.request_count + 1, 'max', p_max_requests);
END;
$function$;

-- ─── public.record_login_attempt(text,text,boolean,text,text) ───
CREATE OR REPLACE FUNCTION public.record_login_attempt(p_identifier text, p_attempt_type text, p_success boolean, p_ip_address text DEFAULT NULL::text, p_user_agent text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  INSERT INTO login_attempts (identifier, attempt_type, success, ip_address, user_agent)
  VALUES (p_identifier, p_attempt_type, p_success, p_ip_address, p_user_agent);

  -- If successful, clear old failed attempts (clean slate)
  IF p_success THEN
    DELETE FROM login_attempts
    WHERE identifier = p_identifier
      AND attempt_type = p_attempt_type
      AND success = FALSE
      AND created_at < NOW() - INTERVAL '24 hours';
  END IF;
END;
$function$;

-- ─── public.check_contract_expiry() ───
CREATE OR REPLACE FUNCTION public.check_contract_expiry()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',nrp,'nama',nama,'contract_end',contract_end_date,
    'days_left',contract_end_date::DATE - CURRENT_DATE)),'[]'::jsonb))
FROM employees_master WHERE status_kerja='PKWT' AND contract_end_date IS NOT NULL
AND contract_end_date <= CURRENT_DATE + INTERVAL '90 days' ORDER BY contract_end_date ASC); END; $function$;

-- GRANT asli (proacl sebelum apply; hanya postgres + service_role):
-- semua 9 fungsi: {postgres=X/postgres,service_role=X/postgres}
-- tidak ada grant `authenticated` yang perlu dikembalikan.
