-- Rollback 375 — pre-image byte-exact dari DB live SEBELUM apply.
-- Jalankan lewat wrapper: node supabase/scripts/apply-migration.mjs supabase/migrations/rollback/375_rollback.sql --apply
-- 41 signature dari 41 nama yang di-DROP migrasi 375.

-- ─── admin_get_payroll_secure(text) ───
CREATE OR REPLACE FUNCTION public.admin_get_payroll_secure(p_period text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_role TEXT;
BEGIN
  v_role := COALESCE(
    current_setting('request.jwt.claims', true)::json->>'role',
    ''
  );
  
  -- Only admin_pusat, admin_hrd, admin_finance can see full payroll
  IF v_role NOT IN ('admin_pusat', 'admin_hrd', 'admin_finance') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  
  RETURN COALESCE((
    SELECT jsonb_build_object('ok', true, 'data', jsonb_agg(
      jsonb_build_object(
        'nrp', nrp,
        'periode', periode,
        'base_salary', base_salary,
        'allowance', allowance,
        'deduction', deduction,
        'overtime_pay', overtime_pay,
        'bonus', bonus,
        'net_salary', net_salary,
        'created_at', created_at
      )
    ))
    FROM hr_payroll
    WHERE p_period IS NULL OR periode = p_period
    ORDER BY created_at DESC
  ), jsonb_build_object('ok', true, 'data', '[]'::jsonb));
END;
$function$;

-- ─── admin_get_whistleblower() ───
CREATE OR REPLACE FUNCTION public.admin_get_whistleblower()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$

BEGIN RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', w.id, 'category', w.category, 'description', w.description,
      'status', w.status, 'investigator_nrp', w.investigator_nrp,
      'resolution_notes', w.resolution_notes, 'created_at', w.created_at)
    ORDER BY w.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT w.id, w.category, w.description, w.status, w.investigator_nrp,
           w.resolution_notes, w.created_at
    FROM whistleblowers w
    ORDER BY w.created_at DESC
    LIMIT 30
  ) w);
END;

$function$;

-- ─── admin_reset_mfa(text) ───
CREATE OR REPLACE FUNCTION public.admin_reset_mfa(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF NOT authz_check_admin('employee.manage') AND NOT EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true
  ) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  DELETE FROM mfa_factors WHERE nrp = p_nrp;
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ADMIN_RESET_MFA', jsonb_build_object('admin_nrp', v_caller, 'target_nrp', p_nrp)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'MFA untuk ' || p_nrp || ' berhasil direset');
END;
$function$;

-- ─── ai_detect_anomalies() ───
CREATE OR REPLACE FUNCTION public.ai_detect_anomalies()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN IF NOT authz_check_admin('employee.view_all') THEN RETURN jsonb_build_object('ok', false, 'msg', 'Admin only'); END IF; RETURN (SELECT jsonb_build_object('ok', true, 'anomalies', COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb)) FROM (SELECT nrp, date, status_hadir, menit_terlambat FROM hr_attendance WHERE menit_terlambat > 60 AND date >= NOW()-INTERVAL '30 days' ORDER BY menit_terlambat DESC LIMIT 20) t); END; $function$;

-- ─── ai_flight_risk(text) ───
CREATE OR REPLACE FUNCTION public.ai_flight_risk(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_tenure_months INT; v_avg_kpi NUMERIC; v_leave_ratio NUMERIC; v_risk TEXT; v_score NUMERIC; BEGIN SELECT EXTRACT(EPOCH FROM (NOW()-tanggal_masuk))/2592000 INTO v_tenure_months FROM employees_master WHERE nrp=p_nrp; SELECT AVG(kpi_score) INTO v_avg_kpi FROM hr_performance WHERE nrp=p_nrp; SELECT cuti_terpakai::NUMERIC/NULLIF(kuota_cuti,0) INTO v_leave_ratio FROM hr_leave WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 1; v_score := 0; IF COALESCE(v_tenure_months,12) < 6 THEN v_score := v_score + 30; END IF; IF COALESCE(v_avg_kpi,70) < 60 THEN v_score := v_score + 30; END IF; IF COALESCE(v_leave_ratio,0) > 0.8 THEN v_score := v_score + 20; END IF; IF v_score >= 70 THEN v_risk := 'HIGH'; ELSIF v_score >= 40 THEN v_risk := 'MEDIUM'; ELSE v_risk := 'LOW'; END IF; RETURN jsonb_build_object('ok', true, 'nrp', p_nrp, 'risk_score', v_score, 'risk_level', v_risk, 'factors', jsonb_build_object('tenure_months', v_tenure_months, 'avg_kpi', v_avg_kpi, 'leave_ratio', v_leave_ratio)); END; $function$;

-- ─── ai_summarize_employee(text) ───
CREATE OR REPLACE FUNCTION public.ai_summarize_employee(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_emp RECORD; v_perf JSONB; v_att JSONB; v_result JSONB; BEGIN IF NOT authz_check_admin('employee.view_all') THEN RETURN jsonb_build_object('ok', false, 'msg', 'Admin only'); END IF; SELECT nama, divisi, posisi, business_unit INTO v_emp FROM employees_master WHERE nrp=p_nrp; IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'msg', 'Employee not found'); END IF; SELECT jsonb_build_object('avg_kpi', ROUND(AVG(kpi_score),1), 'periods', COUNT(*)) INTO v_perf FROM hr_performance WHERE nrp=p_nrp; SELECT jsonb_build_object('attendance_rate', ROUND(COUNT(*) FILTER(WHERE status_hadir='Hadir')::NUMERIC/NULLIF(COUNT(*),0)*100,1)) INTO v_att FROM hr_attendance WHERE nrp=p_nrp AND date >= NOW() - INTERVAL '6 months'; v_result := jsonb_build_object('employee', jsonb_build_object('nrp',p_nrp,'nama',v_emp.nama,'divisi',v_emp.divisi,'posisi',v_emp.posisi), 'performance', COALESCE(v_perf, '{}'::jsonb), 'attendance', COALESCE(v_att, '{}'::jsonb), 'summary', 'Performance summary for ' || v_emp.nama); INSERT INTO audit_log (action, detail, timestamp) VALUES ('AI_SUMMARIZE', jsonb_build_object('nrp',p_nrp)::text, NOW()); RETURN jsonb_build_object('ok', true, 'data', v_result); END; $function$;

-- ─── apply_data_retention() ───
CREATE OR REPLACE FUNCTION public.apply_data_retention()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE
  v_rule RECORD; v_deleted INT; v_total INT := 0; v_results JSONB := '[]'::jsonb;
BEGIN
  FOR v_rule IN SELECT * FROM data_retention_rules WHERE is_active = true LOOP
    IF v_rule.table_name = 'session_tokens' THEN
      EXECUTE format('DELETE FROM %I WHERE expires_at < NOW() - INTERVAL %L', v_rule.table_name, v_rule.retention_days || ' days');
    ELSIF v_rule.table_name = 'login_attempts' THEN
      -- FIX: login_attempts uses created_at, NOT attempt_time
      EXECUTE format('DELETE FROM %I WHERE created_at < NOW() - INTERVAL %L', v_rule.table_name, v_rule.retention_days || ' days');
    ELSE
      BEGIN
        EXECUTE format('DELETE FROM %I WHERE created_at < NOW() - INTERVAL %L', v_rule.table_name, v_rule.retention_days || ' days');
      EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Retention skip %: %', v_rule.table_name, SQLERRM;
      END;
    END IF;
    GET DIAGNOSTICS v_deleted = ROW_COUNT;
    v_total := v_total + v_deleted;
    v_results := v_results || jsonb_build_object('table', v_rule.table_name, 'deleted', v_deleted);
  END LOOP;
  INSERT INTO audit_log (action, result, message, created_at)
  VALUES ('DATA_RETENTION_CLEANUP', 'INFO', jsonb_build_object('total_deleted', v_total, 'details', v_results)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'total_deleted', v_total, 'details', v_results);
END; $function$;

-- ─── ask_copilot(text,text) ───
CREATE OR REPLACE FUNCTION public.ask_copilot(p_nrp text, p_question text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_answer TEXT;
BEGIN
  v_answer := 'Ini adalah jawaban demo untuk: "'||p_question||'". ';
  v_answer := v_answer || 'Untuk jawaban AI nyata, integrasikan OpenAI/Gemini API dengan RAG.';
  INSERT INTO audit_log(actor,action,detail) VALUES(p_nrp,'COPILOT_ASK',p_question);
  RETURN jsonb_build_object('ok',true,'answer',v_answer);
END; $function$;

-- ─── authz_get_scope() ───
CREATE OR REPLACE FUNCTION public.authz_get_scope()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
  SELECT scope_type FROM user_role_assignments
  WHERE nrp = authz_current_nrp() AND is_primary = TRUE LIMIT 1;
$function$;

-- ─── authz_has_role(text) ───
CREATE OR REPLACE FUNCTION public.authz_has_role(p_role_code text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) THEN
    RETURN TRUE;
  END IF;
  RETURN EXISTS (
    SELECT 1 FROM user_role_assignments
    WHERE nrp = authz_current_nrp() AND role_code = p_role_code
  );
END;
$function$;

-- ─── check_access_(text,integer,text) ───
CREATE OR REPLACE FUNCTION public.check_access_(p_nrp text, p_min_level integer, p_min_tier text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
  v_has_perm BOOLEAN;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF v_is_owner THEN RETURN TRUE; END IF;
  CASE p_min_tier
    WHEN 'MINIMALIS' THEN v_has_perm := authz_has_permission('profile.view');
    WHEN 'STANDAR' THEN v_has_perm := authz_has_permission('payroll.view_own');
    WHEN 'PREMIUM' THEN v_has_perm := authz_has_permission('kpi.view_team');
    WHEN 'ENTERPRISE' THEN v_has_perm := authz_has_permission('employee.view_all');
    ELSE v_has_perm := TRUE;
  END CASE;
  RETURN v_has_perm;
END;
$function$;

-- ─── check_action_permission(text,text) ───
CREATE OR REPLACE FUNCTION public.check_action_permission(p_module text, p_action text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB;
  v_role TEXT;
  v_permissions JSONB;
  v_perm TEXT;
BEGIN
  v_ctx := get_current_user_context();
  IF v_ctx IS NULL THEN RETURN FALSE; END IF;

  -- Owner bypasses all action checks
  IF (v_ctx->>'is_owner')::BOOLEAN THEN RETURN TRUE; END IF;

  v_role := v_ctx->>'role';

  -- Get permissions from admin_roles
  SELECT permissions INTO v_permissions
  FROM admin_roles
  WHERE role_code = v_role AND is_active = TRUE;

  IF v_permissions IS NULL THEN
    -- Fallback: check role_page_access for basic access
    IF v_role = 'admin_pusat' THEN RETURN TRUE; END IF;
    RETURN FALSE;
  END IF;

  -- Check wildcard permission
  IF v_permissions ? '*' THEN RETURN TRUE; END IF;

  -- Check module.action permission (e.g. leave.approve)
  v_perm := p_module || '.' || p_action;
  IF v_permissions ? v_perm THEN RETURN TRUE; END IF;

  -- Check module.* permission
  IF v_permissions ? (p_module || '.*') THEN RETURN TRUE; END IF;

  RETURN FALSE;
END;
$function$;

-- ─── check_mfa_status(text) ───
CREATE OR REPLACE FUNCTION public.check_mfa_status(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_mfa RECORD;
BEGIN
  SELECT * INTO v_mfa FROM mfa_store WHERE nrp = p_nrp AND enabled = true;
  
  IF v_mfa IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'enabled', false);
  END IF;
  
  RETURN jsonb_build_object('ok', true, 'enabled', true);
END;
$function$;

-- ─── delete_my_data(text) ───
CREATE OR REPLACE FUNCTION public.delete_my_data(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
  v_caller TEXT;
  v_is_self BOOLEAN;
BEGIN
  v_caller := authz_current_nrp();
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  v_is_self := (p_nrp = v_caller);

  -- Path 1: Self-delete (GDPR Art.17) - no extra permission needed
  IF v_is_self THEN
    UPDATE hr_payroll SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_performance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_attendance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_leave SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_overtime SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_skills SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_benefits SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_learning SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_requests SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_safety SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    UPDATE hr_engagement SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES ('GDPR_SELF_DELETE', 'Self-delete: NRP ' || p_nrp || ' anonymized per GDPR Art.17', NOW());
    RETURN jsonb_build_object('ok', true, 'msg', 'Data Anda telah dianonimkan sesuai GDPR');
  END IF;

  -- Path 2: Admin/Owner delete - requires permission
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  IF NOT v_is_owner AND NOT authz_has_permission('employee.deactivate') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Tidak ada hak menghapus data');
  END IF;

  UPDATE hr_payroll SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_performance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_attendance SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_leave SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_overtime SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_skills SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_benefits SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_learning SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_requests SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_safety SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  UPDATE hr_engagement SET nrp = 'DELETED_' || nrp WHERE nrp = p_nrp;
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('GDPR_ADMIN_DELETE', 'Admin delete: NRP ' || p_nrp || ' by ' || v_caller, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Data telah dianonimkan');
END;
$function$;

-- ─── download_payslip(text,text) ───
CREATE OR REPLACE FUNCTION public.download_payslip(p_nrp text, p_periode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_pay RECORD; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; SELECT * INTO v_pay FROM hr_payroll WHERE nrp=p_nrp AND periode=p_periode; IF NOT FOUND THEN RETURN jsonb_build_object('ok', false, 'msg', 'Payroll tidak ditemukan'); END IF; RETURN jsonb_build_object('ok', true, 'nrp', v_pay.nrp, 'periode', v_pay.periode, 'base_salary', v_pay.base_salary, 'allowance', v_pay.allowance, 'overtime_pay', v_pay.overtime_pay, 'deduction', v_pay.deduction, 'net_salary', v_pay.net_salary); END; $function$;

-- ─── download_tax_form(text,integer) ───
CREATE OR REPLACE FUNCTION public.download_tax_form(p_nrp text, p_year integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ DECLARE v_caller TEXT; v_total NUMERIC; BEGIN v_caller := authz_current_nrp(); IF v_caller IS NULL OR (p_nrp != v_caller AND NOT authz_check_admin('employee.view_all')) THEN RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak'); END IF; SELECT COALESCE(SUM(net_salary),0) INTO v_total FROM hr_payroll WHERE nrp=p_nrp AND periode LIKE p_year || '-%'; RETURN jsonb_build_object('ok', true, 'nrp', p_nrp, 'year', p_year, 'total_income', v_total, 'form_type', '1721-A1'); END; $function$;

-- ─── encrypt_existing_pii() ───
CREATE OR REPLACE FUNCTION public.encrypt_existing_pii()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_count INT := 0;
BEGIN
  UPDATE employees_master SET
    nik_encrypted = encrypt_pii(nik),
    alamat_encrypted = encrypt_pii(alamat),
    no_hp_encrypted = encrypt_pii(no_hp)
  WHERE nik_encrypted IS NULL
    AND (nik IS NOT NULL OR alamat IS NOT NULL OR no_hp IS NOT NULL);
  GET DIAGNOSTICS v_count = ROW_COUNT;
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ENCRYPT_PII', 'Encrypted ' || v_count || ' employee records', NOW());
  RETURN jsonb_build_object('ok', true, 'encrypted', v_count);
END;
$function$;

-- ─── generate_narrative(text,text) ───
CREATE OR REPLACE FUNCTION public.generate_narrative(p_tab text, p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp TEXT; v_nama TEXT; v_kpi NUMERIC; v_absence NUMERIC; v_result JSONB;
BEGIN
  IF p_nrp IS NULL THEN
    SELECT nrp INTO v_nrp FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;
  ELSE v_nrp := p_nrp; END IF;
  SELECT nama INTO v_nama FROM employees_master WHERE nrp = v_nrp;
  SELECT kpi_score INTO v_kpi FROM hr_performance WHERE nrp = v_nrp ORDER BY period DESC LIMIT 1;
  SELECT COALESCE(ROUND(SUM(CASE WHEN status != 'Hadir' THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0)*100,1),0)
  INTO v_absence FROM hr_attendance WHERE nrp = v_nrp AND date >= (NOW()-INTERVAL '30 days')::date;
  v_result := jsonb_build_object(
    'nrp', v_nrp,
    'nama', COALESCE(v_nama, 'Unknown'),
    'tab', p_tab,
    'sapaan', 'Halo ' || COALESCE(v_nama, 'Karyawan') || ',',
    'analisis', CASE
      WHEN p_tab = 'kpi' THEN 'Skor KPI Anda ' || COALESCE(v_kpi::TEXT, '-')
      WHEN p_tab = 'attendance' THEN 'Ketidakhadiran 30 hari: ' || v_absence || '%'
      ELSE 'Data sedang dianalisis.' END,
    'action_plan', CASE
      WHEN p_tab = 'kpi' AND v_kpi < 60 THEN ('["Fokus kehadiran","Selesaikan training"]')::jsonb
      ELSE '[]'::jsonb END,
    'outcome', 'Perbaikan bertahap meningkatkan skor 5-10 poin dalam 1 bulan.'
  );
  RETURN v_result;
END;
$function$;

-- ─── get_ai_tasks() ───
CREATE OR REPLACE FUNCTION public.get_ai_tasks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'agent',agent_name,'type',task_type,'title',title,'status',status,'priority',priority)),'[]'::jsonb))
FROM (SELECT * FROM hr_ai_tasks ORDER BY created_at DESC LIMIT 20) hr_ai_tasks); END; $function$;

-- ─── get_anomaly_details() ───
CREATE OR REPLACE FUNCTION public.get_anomaly_details()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'type',task_type,'title',title,'priority',priority,'status',status,'details',details_json,'created_at',created_at)
  ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM hr_ai_tasks ORDER BY created_at DESC LIMIT 20) hr_ai_tasks); END;
$function$;

-- ─── get_compensation_intelligence(text) ───
CREATE OR REPLACE FUNCTION public.get_compensation_intelligence(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v RECORD; v_avg NUMERIC;
BEGIN
  SELECT net_salary INTO v FROM hr_payroll WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 1;
  SELECT AVG(net_salary) INTO v_avg FROM hr_payroll WHERE periode=(SELECT MAX(periode) FROM hr_payroll);
  RETURN jsonb_build_object('ok',true,'my_salary',COALESCE(v,0),'avg_salary',COALESCE(v_avg,0),
    'percentile',CASE WHEN v_avg>0 THEN ROUND(v/v_avg*100,1) ELSE 0 END);
END; $function$;

-- ─── get_conversation_stats() ───
CREATE OR REPLACE FUNCTION public.get_conversation_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
  result JSONB;
BEGIN
  SELECT jsonb_build_object(
    'total_conversations', COUNT(*),
    'total_tokens', COALESCE(SUM(tokens_used), 0),
    'avg_tokens_per_query', COALESCE(ROUND(AVG(tokens_used)), 0),
    'context_breakdown', (
      SELECT jsonb_object_agg(context, cnt)
      FROM (
        SELECT context, COUNT(*) as cnt
        FROM ai_conversations
        GROUP BY context
      ) sub
    ),
    'feedback_summary', jsonb_build_object(
      'good', COUNT(*) FILTER (WHERE feedback = 1),
      'neutral', COUNT(*) FILTER (WHERE feedback = 0),
      'bad', COUNT(*) FILTER (WHERE feedback = -1)
    )
  ) INTO result
  FROM ai_conversations;
  
  RETURN result;
END;
$function$;

-- ─── get_disciplinary_records() ───
CREATE OR REPLACE FUNCTION public.get_disciplinary_records()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',d.nrp,'nama',e.nama,'sp_level',d.sp_level,'reason',d.reason,'issued_date',d.issued_date)),'[]'::jsonb))
FROM disciplinary_records d LEFT JOIN employees_master e ON e.nrp=d.nrp ORDER BY d.issued_date DESC); END; $function$;

-- ─── get_employee_pii(text) ───
CREATE OR REPLACE FUNCTION public.get_employee_pii(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_emp RECORD;
  v_is_admin BOOLEAN;
BEGIN
  v_caller := authz_current_nrp();
  v_is_admin := authz_check_admin('employee.view_all');

  -- Workers can only see own PII (masked)
  IF p_nrp != v_caller AND NOT v_is_admin THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  SELECT * INTO v_emp FROM employees_master WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Employee tidak ditemukan');
  END IF;

  IF v_is_admin THEN
    -- Admin sees decrypted
    RETURN jsonb_build_object('ok', true,
      'nrp', v_emp.nrp,
      'nik', decrypt_pii(v_emp.nik_encrypted),
      'alamat', decrypt_pii(v_emp.alamat_encrypted),
      'no_hp', decrypt_pii(v_emp.no_hp_encrypted));
  ELSE
    -- Worker sees masked
    RETURN jsonb_build_object('ok', true,
      'nrp', v_emp.nrp,
      'nik', mask_pii(decrypt_pii(v_emp.nik_encrypted)),
      'alamat', mask_pii(decrypt_pii(v_emp.alamat_encrypted)),
      'no_hp', mask_pii(decrypt_pii(v_emp.no_hp_encrypted)));
  END IF;
END;
$function$;

-- ─── get_flight_risk_details() ───
CREATE OR REPLACE FUNCTION public.get_flight_risk_details()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,'posisi',e.posisi,
    'kpi_score',COALESCE(p.kpi_score,0),'telat_count',COALESCE(t.telat_count,0),
    'sp_count',COALESCE(s.sp_count,0),'risk_score',ROUND(COALESCE(p.kpi_score,100)*0.3 + COALESCE(t.telat_count,0)*10*0.4 + COALESCE(s.sp_count,0)*15*0.3,0))
    ORDER BY COALESCE(p.kpi_score,100) ASC),'[]'::jsonb))
  FROM employees_master e
  LEFT JOIN hr_performance p ON p.nrp=e.nrp AND p.period=(SELECT MAX(period) FROM hr_performance)
  LEFT JOIN (SELECT nrp,COUNT(*) as telat_count FROM hr_attendance WHERE status_hadir='Telat' AND date>=date_trunc('month',NOW()) GROUP BY nrp) t ON t.nrp=e.nrp
  LEFT JOIN (SELECT nrp,COUNT(*) as sp_count FROM hr_relations WHERE type='SP' GROUP BY nrp) s ON s.nrp=e.nrp
  WHERE COALESCE(p.kpi_score,100)<70 OR COALESCE(t.telat_count,0)>5); END;
$function$;

-- ─── get_salary_adjustments() ───
CREATE OR REPLACE FUNCTION public.get_salary_adjustments()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',s.nrp,'nama',e.nama,'current',s.current_salary,'recommended',s.recommended_salary,'pct',s.increase_pct,'status',s.status)),'[]'::jsonb))
FROM salary_adjustments s LEFT JOIN employees_master e ON e.nrp=s.nrp); END; $function$;

-- ─── get_worker_medical(text) ───
CREATE OR REPLACE FUNCTION public.get_worker_medical(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', TRUE, 'data', '[]'::jsonb);
END;
$function$;

-- ─── grant_consent(text,text,boolean) ───
CREATE OR REPLACE FUNCTION public.grant_consent(p_nrp text, p_type text, p_given boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF p_nrp != v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Hanya bisa ubah consent sendiri');
  END IF;
  INSERT INTO user_consents (nrp, consent_type, consent_given, created_at)
  VALUES (p_nrp, p_type, p_given, NOW())
  ON CONFLICT (nrp, consent_type) DO UPDATE SET
    consent_given = EXCLUDED.consent_given,
    revoked_at = CASE WHEN NOT EXCLUDED.consent_given THEN NOW() ELSE NULL END,
    created_at = NOW();
  INSERT INTO audit_log (action, result, message, created_at)
  VALUES ('CONSENT_' || CASE WHEN p_given THEN 'GRANT' ELSE 'REVOKE' END,
    'INFO', jsonb_build_object('nrp', p_nrp, 'type', p_type, 'given', p_given)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Consent updated');
END;
$function$;

-- ─── match_documents(vector,integer,text) ───
CREATE OR REPLACE FUNCTION public.match_documents(query_embedding vector, match_count integer DEFAULT 5, filter_context text DEFAULT NULL::text)
 RETURNS TABLE(id uuid, title text, content text, context text, similarity double precision, metadata jsonb)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_bu TEXT;
  v_role_level INT;
BEGIN
  SELECT nrp, business_unit_id, role_level INTO v_caller, v_bu, v_role_level
  FROM employees_master WHERE auth_id = auth.uid() LIMIT 1;

  IF v_role_level >= 4 OR EXISTS (
    SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = true
  ) THEN
    RETURN QUERY
    SELECT d.id, d.title, LEFT(d.content, 500)::text AS content, d.context,
      1 - (d.embedding <=> query_embedding) AS similarity, d.metadata
    FROM ai_documents d
    WHERE (filter_context IS NULL OR d.context = filter_context)
      AND d.embedding IS NOT NULL
    ORDER BY d.embedding <=> query_embedding
    LIMIT match_count;
    RETURN;
  END IF;

  RETURN QUERY
  SELECT d.id, d.title, LEFT(d.content, 500)::text AS content, d.context,
    1 - (d.embedding <=> query_embedding) AS similarity, d.metadata
  FROM ai_documents d
  WHERE (filter_context IS NULL OR d.context = filter_context)
    AND d.embedding IS NOT NULL
    AND (
      (d.metadata->>'bu') IS NULL
      OR d.metadata->>'bu' = v_bu
      OR v_bu IS NULL
    )
  ORDER BY d.embedding <=> query_embedding
  LIMIT match_count;
END;
$function$;

-- ─── mfa_check_status(text) ───
CREATE OR REPLACE FUNCTION public.mfa_check_status(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_factor RECORD;
BEGIN
  SELECT id, enabled, verified_at, label
  INTO v_factor
  FROM mfa_factors
  WHERE nrp = p_nrp AND enabled = true
  LIMIT 1;
  
  IF FOUND THEN
    RETURN jsonb_build_object(
      'ok', true,
      'mfa_enabled', true,
      'factor_id', v_factor.id,
      'label', v_factor.label,
      'verified_at', v_factor.verified_at
    );
  ELSE
    RETURN jsonb_build_object('ok', true, 'mfa_enabled', false);
  END IF;
END;
$function$;

-- ─── mfa_disable(text,text) ───
CREATE OR REPLACE FUNCTION public.mfa_disable(p_nrp text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_verify JSONB;
BEGIN
  -- Must verify TOTP before disabling
  v_verify := mfa_verify_login(p_nrp, p_code);
  
  IF NOT (v_verify->>'ok')::boolean THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Kode TOTP salah. Tidak bisa disable MFA.');
  END IF;
  
  UPDATE mfa_factors SET enabled = false, updated_at = NOW() WHERE nrp = p_nrp AND enabled = true;
  
  RETURN jsonb_build_object('ok', true, 'msg', 'MFA berhasil dinonaktifkan.');
END;
$function$;

-- ─── mfa_enroll(text,text) ───
CREATE OR REPLACE FUNCTION public.mfa_enroll(p_nrp text, p_label text DEFAULT 'insightWOS'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_secret TEXT;
  v_secret_b32 TEXT;
  v_factor_id TEXT;
  v_otpauth_url TEXT;
BEGIN
  -- Check if already enrolled
  IF EXISTS (SELECT 1 FROM mfa_factors WHERE nrp = p_nrp AND enabled = true) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'MFA sudah aktif. Disable dulu sebelum enroll ulang.');
  END IF;
  
  -- Generate 20-byte random secret
  v_secret := encode(gen_random_bytes(20), 'hex');
  
  -- Convert hex to base32 for TOTP
  -- PostgreSQL doesn't have native base32, so we store hex and convert in frontend
  v_secret_b32 := upper(replace(
    encode(decode(v_secret, 'hex'), 'base64'),
    '=', ''
  ));
  
  -- Create factor record
  v_factor_id := encode(gen_random_bytes(8), 'hex');
  
  INSERT INTO mfa_factors (id, nrp, secret, issuer, label, enabled)
  VALUES (v_factor_id, p_nrp, v_secret, 'insightWOS', p_label, false);
  
  -- Build otpauth URL for QR code generation
  v_otpauth_url := 'otpauth://totp/insightWOS:' || p_nrp || '?secret=' || v_secret_b32 || '&issuer=insightWOS&algorithm=SHA1&digits=6&period=30';
  
  RETURN jsonb_build_object(
    'ok', true,
    'factor_id', v_factor_id,
    'secret', v_secret_b32,
    'otpauth_url', v_otpauth_url,
    'msg', 'Scan QR code dengan authenticator app, lalu verifikasi kode TOTP'
  );
END;
$function$;

-- ─── mfa_verify_and_activate(text,text,text) ───
CREATE OR REPLACE FUNCTION public.mfa_verify_and_activate(p_nrp text, p_factor_id text, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_factor RECORD;
  v_current_time BIGINT;
  v_counter BIGINT;
  v_computed TEXT;
  v_match BOOLEAN := false;
  i INT;
BEGIN
  -- Get factor
  SELECT * INTO v_factor
  FROM mfa_factors
  WHERE id = p_factor_id AND nrp = p_nrp AND enabled = false;
  
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'MFA factor tidak ditemukan atau sudah aktif.');
  END IF;
  
  -- TOTP verification: check current time window and ±1 window
  v_current_time := EXTRACT(EPOCH FROM NOW())::BIGINT;
  
  FOR i IN -1..1 LOOP
    v_counter := (v_current_time / 30) + i;
    
    -- Compute HMAC-SHA1
    v_computed := LOWER(encode(
      hmac(
        E'\x' || LPAD(TO_HEX(v_counter), 16, '0'),
        decode(v_factor.secret, 'hex'),
        'sha1'
      ),
      'hex'
    ));
    
    -- Dynamic truncation (RFC 4226)
    DECLARE
      v_offset INT;
      v_binary INT;
      v_otp TEXT;
    BEGIN
      v_offset := ('x' || RIGHT(v_computed, 1))::bit(8)::int + 1;
      v_binary := (
        ('x' || SUBSTRING(v_computed FROM v_offset * 2 + 1 FOR 8))::bit(32)::bigint
        % 1000000
      )::int;
      v_otp := LPAD(v_binary::TEXT, 6, '0');
      
      IF v_otp = p_code THEN
        v_match := true;
        EXIT;
      END IF;
    END;
  END LOOP;
  
  IF NOT v_match THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Kode TOTP salah. Coba lagi.');
  END IF;
  
  -- Activate MFA
  UPDATE mfa_factors
  SET enabled = true, verified_at = NOW(), updated_at = NOW()
  WHERE id = p_factor_id;
  
  RETURN jsonb_build_object(
    'ok', true,
    'msg', 'MFA berhasil diaktifkan! Gunakan authenticator app untuk login.',
    'enabled', true
  );
END;
$function$;

-- ─── owner_create_changelog(text,text,text,jsonb) ───
CREATE OR REPLACE FUNCTION public.owner_create_changelog(p_version text, p_title text, p_description text DEFAULT NULL::text, p_changes jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_id TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.'); END IF;
  v_id := 'CL' || LPAD((SELECT COALESCE(MAX(SUBSTRING(id FROM 3)::INT), 0) + 1 FROM system_changelog WHERE id ~ '^CL[0-9]+$')::TEXT, 4, '0');
  INSERT INTO system_changelog (id, version, title, description, changes) VALUES (v_id, p_version, TRIM(p_title), p_description, p_changes);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Changelog created: ' || v_id, 'id', v_id);
END;
$function$;

-- ─── owner_delete_admin_role(integer) ───
CREATE OR REPLACE FUNCTION public.owner_delete_admin_role(p_role_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_code TEXT;
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT role_code INTO v_code FROM admin_roles WHERE id = p_role_id;
  UPDATE admin_roles SET is_active = FALSE WHERE id = p_role_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'DELETE_ADMIN_ROLE', 'admin_role', v_code, '{}'::JSONB);
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin role deactivated.');
END;
$function$;

-- ─── owner_override_context(text,text,text) ───
CREATE OR REPLACE FUNCTION public.owner_override_context(p_admin_action text, p_module text, p_record_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Not authenticated.');
  END IF;
  IF NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  -- Log the override
  PERFORM log_owner_override(p_admin_action, p_module, p_record_id, jsonb_build_object(
    'admin_context', TRUE,
    'original_action', p_admin_action,
    'module', p_module,
    'record_id', p_record_id
  ));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Override logged.');
END;
$function$;

-- ─── owner_update_employee(text,text,text,text,text,text,text,text,integer) ───
CREATE OR REPLACE FUNCTION public.owner_update_employee(p_nrp text, p_nama text DEFAULT NULL::text, p_email text DEFAULT NULL::text, p_divisi text DEFAULT NULL::text, p_posisi text DEFAULT NULL::text, p_bu_id text DEFAULT NULL::text, p_status_kerja text DEFAULT NULL::text, p_role text DEFAULT NULL::text, p_role_level integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_old JSONB;
BEGIN
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
  END IF;
  SELECT row_to_json(em) INTO v_old FROM employees_master em WHERE nrp = p_nrp;
  IF v_old IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Employee tidak ditemukan.');
  END IF;
  UPDATE employees_master SET
    nama = COALESCE(p_nama, nama),
    email = COALESCE(p_email, email),
    divisi = COALESCE(p_divisi, divisi),
    posisi = COALESCE(p_posisi, posisi),
    business_unit_id = COALESCE(p_bu_id, business_unit_id),
    status_kerja = COALESCE(p_status_kerja, status_kerja),
    role_level = COALESCE(p_role_level, role_level),
    updated_at = NOW()
  WHERE nrp = p_nrp;
  IF p_role IS NOT NULL THEN
    INSERT INTO user_roles (nrp, role, role_level) VALUES (p_nrp, p_role, COALESCE(p_role_level, 1))
    ON CONFLICT (nrp) DO UPDATE SET role = p_role, role_level = COALESCE(p_role_level, user_roles.role_level);
  END IF;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, old_value, new_value)
  VALUES ('OWNER001', 'UPDATE_EMPLOYEE', 'employee', p_nrp, v_old,
    jsonb_build_object('nama', p_nama, 'divisi', p_divisi, 'posisi', p_posisi, 'bu_id', p_bu_id, 'role', p_role));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Employee updated: ' || p_nrp);
END;
$function$;

-- ─── run_monthly_intelligence() ───
CREATE OR REPLACE FUNCTION public.run_monthly_intelligence()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ot NUMERIC; v_gap INT;
BEGIN
  SELECT COALESCE(SUM(overtime_pay)/NULLIF(SUM(production_volume),0),0) INTO v_ot
  FROM hr_payroll p LEFT JOIN hr_production pr ON pr.nrp=p.nrp AND pr.period=p.periode
  WHERE p.periode=to_char(NOW()-INTERVAL '1 month','YYYY-MM');
  SELECT COUNT(*) INTO v_gap FROM employees_master em WHERE em.is_active=false AND em.resign_date>(NOW()-INTERVAL '3 month')::date;
  INSERT INTO audit_log (action,detail,timestamp) VALUES ('MONTHLY_INTEL','OT/ton: '||v_ot||', gaps: '||v_gap,NOW());
  RETURN jsonb_build_object('ok',true,'ot_cost_per_ton',v_ot,'talent_gap',v_gap);
END;
$function$;

-- ─── run_workforce_simulation(integer,numeric,text) ───
CREATE OR REPLACE FUNCTION public.run_workforce_simulation(p_years integer DEFAULT 3, p_pct numeric DEFAULT 10, p_division text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_total INT; v_affected INT; v_pkwt INT; v_critical INT;
BEGIN
  SELECT COUNT(*) INTO v_total FROM employees_master WHERE is_active = true;
  SELECT COUNT(*) INTO v_pkwt FROM employees_master WHERE is_active = true AND employment_type = 'PKWT';
  v_affected := ROUND(v_total * p_pct / 100 * p_years / 10);
  v_critical := GREATEST(0, v_affected - v_pkwt);
  INSERT INTO audit_log (action,detail,timestamp) VALUES (
    'SIMULATION', jsonb_build_object(
    'years', p_years, 'pct', p_pct,
    'headcount', v_total, 'affected', v_affected,
    'pkwt', v_pkwt, 'critical', v_critical
  )::text, NOW());
  RETURN jsonb_build_object(
    'ok', true,
    'headcount', v_total,
    'affected', v_affected,
    'pkwt', v_pkwt,
    'critical_positions', v_critical,
    'operational_risk', CASE WHEN v_critical > 5 THEN 'HIGH' WHEN v_critical > 2 THEN 'MEDIUM' ELSE 'LOW' END
  );
END;
$function$;

-- ─── tier_msg_(text,text) ───
CREATE OR REPLACE FUNCTION public.tier_msg_(p_feature text, p_min_tier text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN 'Fitur "' || p_feature || '" memerlukan paket ' || p_min_tier || ' atau level lebih tinggi.'; END;
$function$;

-- ─── update_ai_task_status(text,text) ───
CREATE OR REPLACE FUNCTION public.update_ai_task_status(p_id text, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN UPDATE hr_ai_tasks SET status=p_status WHERE id=p_id;
IF FOUND THEN RETURN jsonb_build_object('ok',true,'msg','Status diperbarui.'); END IF;
RETURN jsonb_build_object('ok',false,'msg','Tidak ditemukan.'); END; $function$;

-- GRANT asli (proacl sebelum apply):
--   admin_get_payroll_secure(text): {postgres=X/postgres,service_role=X/postgres}
--   admin_get_whistleblower(): {postgres=X/postgres,service_role=X/postgres}
--   admin_reset_mfa(text): {postgres=X/postgres,service_role=X/postgres}
--   ai_detect_anomalies(): {postgres=X/postgres,service_role=X/postgres}
--   ai_flight_risk(text): {postgres=X/postgres,service_role=X/postgres}
--   ai_summarize_employee(text): {postgres=X/postgres,service_role=X/postgres}
--   apply_data_retention(): {postgres=X/postgres,service_role=X/postgres}
--   ask_copilot(text,text): {postgres=X/postgres,service_role=X/postgres}
--   authz_get_scope(): {postgres=X/postgres,service_role=X/postgres}
--   authz_has_role(text): {postgres=X/postgres,service_role=X/postgres}
--   check_access_(text,integer,text): {postgres=X/postgres,service_role=X/postgres}
--   check_action_permission(text,text): {postgres=X/postgres,service_role=X/postgres}
--   check_mfa_status(text): {postgres=X/postgres,service_role=X/postgres}
--   delete_my_data(text): {postgres=X/postgres,service_role=X/postgres}
--   download_payslip(text,text): {postgres=X/postgres,service_role=X/postgres}
--   download_tax_form(text,integer): {postgres=X/postgres,service_role=X/postgres}
--   encrypt_existing_pii(): {postgres=X/postgres,service_role=X/postgres}
--   generate_narrative(text,text): {postgres=X/postgres,service_role=X/postgres}
--   get_ai_tasks(): {postgres=X/postgres,service_role=X/postgres}
--   get_anomaly_details(): {postgres=X/postgres,service_role=X/postgres}
--   get_compensation_intelligence(text): {postgres=X/postgres,service_role=X/postgres}
--   get_conversation_stats(): {postgres=X/postgres,service_role=X/postgres}
--   get_disciplinary_records(): {postgres=X/postgres,service_role=X/postgres}
--   get_employee_pii(text): {postgres=X/postgres,service_role=X/postgres}
--   get_flight_risk_details(): {postgres=X/postgres,service_role=X/postgres}
--   get_salary_adjustments(): {postgres=X/postgres,service_role=X/postgres}
--   get_worker_medical(text): {postgres=X/postgres,service_role=X/postgres}
--   grant_consent(text,text,boolean): {postgres=X/postgres,service_role=X/postgres}
--   match_documents(vector,integer,text): {postgres=X/postgres,service_role=X/postgres}
--   mfa_check_status(text): {postgres=X/postgres,service_role=X/postgres}
--   mfa_disable(text,text): {postgres=X/postgres,service_role=X/postgres}
--   mfa_enroll(text,text): {postgres=X/postgres,service_role=X/postgres}
--   mfa_verify_and_activate(text,text,text): {postgres=X/postgres,service_role=X/postgres}
--   owner_create_changelog(text,text,text,jsonb): {postgres=X/postgres,service_role=X/postgres}
--   owner_delete_admin_role(integer): {postgres=X/postgres,service_role=X/postgres}
--   owner_override_context(text,text,text): {postgres=X/postgres,service_role=X/postgres}
--   owner_update_employee(text,text,text,text,text,text,text,text,integer): {postgres=X/postgres,service_role=X/postgres}
--   run_monthly_intelligence(): {postgres=X/postgres,service_role=X/postgres}
--   run_workforce_simulation(integer,numeric,text): {postgres=X/postgres,service_role=X/postgres}
--   tier_msg_(text,text): {postgres=X/postgres,service_role=X/postgres}
--   update_ai_task_status(text,text): {postgres=X/postgres,service_role=X/postgres}
REVOKE ALL ON FUNCTION admin_get_payroll_secure(text), admin_get_whistleblower(), admin_reset_mfa(text), ai_detect_anomalies(), ai_flight_risk(text), ai_summarize_employee(text), apply_data_retention(), ask_copilot(text,text), authz_get_scope(), authz_has_role(text), check_access_(text,integer,text), check_action_permission(text,text), check_mfa_status(text), delete_my_data(text), download_payslip(text,text), download_tax_form(text,integer), encrypt_existing_pii(), generate_narrative(text,text), get_ai_tasks(), get_anomaly_details(), get_compensation_intelligence(text), get_conversation_stats(), get_disciplinary_records(), get_employee_pii(text), get_flight_risk_details(), get_salary_adjustments(), get_worker_medical(text), grant_consent(text,text,boolean), match_documents(vector,integer,text), mfa_check_status(text), mfa_disable(text,text), mfa_enroll(text,text), mfa_verify_and_activate(text,text,text), owner_create_changelog(text,text,text,jsonb), owner_delete_admin_role(integer), owner_override_context(text,text,text), owner_update_employee(text,text,text,text,text,text,text,text,integer), run_monthly_intelligence(), run_workforce_simulation(integer,numeric,text), tier_msg_(text,text), update_ai_task_status(text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION admin_get_payroll_secure(text) TO service_role;
GRANT EXECUTE ON FUNCTION admin_get_whistleblower() TO service_role;
GRANT EXECUTE ON FUNCTION admin_reset_mfa(text) TO service_role;
GRANT EXECUTE ON FUNCTION ai_detect_anomalies() TO service_role;
GRANT EXECUTE ON FUNCTION ai_flight_risk(text) TO service_role;
GRANT EXECUTE ON FUNCTION ai_summarize_employee(text) TO service_role;
GRANT EXECUTE ON FUNCTION apply_data_retention() TO service_role;
GRANT EXECUTE ON FUNCTION ask_copilot(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION authz_get_scope() TO service_role;
GRANT EXECUTE ON FUNCTION authz_has_role(text) TO service_role;
GRANT EXECUTE ON FUNCTION check_access_(text,integer,text) TO service_role;
GRANT EXECUTE ON FUNCTION check_action_permission(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION check_mfa_status(text) TO service_role;
GRANT EXECUTE ON FUNCTION delete_my_data(text) TO service_role;
GRANT EXECUTE ON FUNCTION download_payslip(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION download_tax_form(text,integer) TO service_role;
GRANT EXECUTE ON FUNCTION encrypt_existing_pii() TO service_role;
GRANT EXECUTE ON FUNCTION generate_narrative(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION get_ai_tasks() TO service_role;
GRANT EXECUTE ON FUNCTION get_anomaly_details() TO service_role;
GRANT EXECUTE ON FUNCTION get_compensation_intelligence(text) TO service_role;
GRANT EXECUTE ON FUNCTION get_conversation_stats() TO service_role;
GRANT EXECUTE ON FUNCTION get_disciplinary_records() TO service_role;
GRANT EXECUTE ON FUNCTION get_employee_pii(text) TO service_role;
GRANT EXECUTE ON FUNCTION get_flight_risk_details() TO service_role;
GRANT EXECUTE ON FUNCTION get_salary_adjustments() TO service_role;
GRANT EXECUTE ON FUNCTION get_worker_medical(text) TO service_role;
GRANT EXECUTE ON FUNCTION grant_consent(text,text,boolean) TO service_role;
GRANT EXECUTE ON FUNCTION match_documents(vector,integer,text) TO service_role;
GRANT EXECUTE ON FUNCTION mfa_check_status(text) TO service_role;
GRANT EXECUTE ON FUNCTION mfa_disable(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION mfa_enroll(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION mfa_verify_and_activate(text,text,text) TO service_role;
GRANT EXECUTE ON FUNCTION owner_create_changelog(text,text,text,jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION owner_delete_admin_role(integer) TO service_role;
GRANT EXECUTE ON FUNCTION owner_override_context(text,text,text) TO service_role;
GRANT EXECUTE ON FUNCTION owner_update_employee(text,text,text,text,text,text,text,text,integer) TO service_role;
GRANT EXECUTE ON FUNCTION run_monthly_intelligence() TO service_role;
GRANT EXECUTE ON FUNCTION run_workforce_simulation(integer,numeric,text) TO service_role;
GRANT EXECUTE ON FUNCTION tier_msg_(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION update_ai_task_status(text,text) TO service_role;

