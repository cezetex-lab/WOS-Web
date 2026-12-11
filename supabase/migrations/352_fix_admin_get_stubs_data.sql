-- 352_fix_admin_get_stubs_data.sql
-- P3-F14-BA: 4 RPC admin_get_* berstub tanpa data → implementasi data.
-- admin_get_audit_log  : audit_log (LIMIT 100)
-- admin_get_feature_flags : feature_flags (read)
-- admin_set_feature_flag  : persist toggle (param diselaraskan ke p_flag)
-- admin_get_pending       : hr_requests status Pending
-- admin_get_summary      : agregat untuk ai-copilot (service_role diizinkan)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='feature_flags_name_key') THEN
    ALTER TABLE public.feature_flags ADD CONSTRAINT feature_flags_name_key UNIQUE (name);
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.admin_get_audit_log()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('audit.view') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object(
        'id', a.id, 'created_at', a.timestamp, 'actor', a.actor,
        'action', a.action, 'detail', COALESCE(a.detail, a.message)
      ) AS sub
      FROM audit_log a
      ORDER BY a.timestamp DESC
      LIMIT 100
    ) sub
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_get_feature_flags()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('audit.view') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object(
        'id', f.name, 'flag', f.name, 'key', f.name, 'name', f.name,
        'enabled', f.enabled, 'description', f.description
      ) AS sub
      FROM feature_flags f
      ORDER BY f.name
    ) sub
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_set_feature_flag(p_name text, p_enabled boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('audit.view') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  INSERT INTO feature_flags (name, enabled, updated_at)
  VALUES (p_name, p_enabled, now())
  ON CONFLICT (name) DO UPDATE SET enabled = EXCLUDED.enabled, updated_at = now();
  RETURN jsonb_build_object('ok', true, 'msg', 'OK');
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_get_pending()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('leave.approve') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(sub), '[]'::jsonb))
    FROM (
      SELECT jsonb_build_object('id', r.id, 'nrp', r.nrp, 'nama', e.nama, 'type', r.type, 'status', r.status, 'note', r.note, 'created_at', r.created_at) AS sub
      FROM hr_requests r LEFT JOIN employees_master e ON e.nrp = r.nrp
      WHERE r.status = 'Pending'
      ORDER BY r.created_at DESC
      LIMIT 50
    ) sub
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_get_summary()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_total int; v_mining int; v_estate int; v_mill int; v_hq int;
  v_high int; v_low int; v_pending int;
BEGIN
  IF auth.uid() IS NOT NULL AND NOT authz_check_admin('employee.view_all') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  SELECT count(*) INTO v_total FROM employees_master;
  SELECT count(*) INTO v_mining FROM employees_master WHERE business_unit = 'MINING';
  SELECT count(*) INTO v_estate FROM employees_master WHERE business_unit = 'ESTATE';
  SELECT count(*) INTO v_mill FROM employees_master WHERE business_unit = 'MILL';
  SELECT count(*) INTO v_hq FROM employees_master WHERE business_unit = 'HQ';
  SELECT count(*) INTO v_high FROM hr_performance WHERE kpi_score >= 80;
  SELECT count(*) INTO v_low FROM hr_performance WHERE kpi_score < 60;
  SELECT count(*) INTO v_pending FROM hr_requests WHERE status = 'Pending';
  RETURN jsonb_build_object('ok', true, 'total_employees', v_total, 'mining_count', v_mining, 'estate_count', v_estate, 'mill_count', v_mill, 'hq_count', v_hq, 'high_performers', v_high, 'low_performers', v_low, 'pending_requests', v_pending);
END;
$function$;
