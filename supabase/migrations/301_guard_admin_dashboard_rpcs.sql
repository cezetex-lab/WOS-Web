-- ============================================================
-- 301_guard_admin_dashboard_rpcs.sql
-- ============================================================
-- Description: C-P1-03 A batch 10 (Admin Dashboards) — tambah admin guard
--              (is_admin_or_owner) ke get_auto_healing_actions dan
--              get_anomaly_sentinel yang sebelumnya tanpa guard.
--              get_dashboard_stats dibiarkan auth-only (dipakai semua user,
--              bukan admin-only). admin_get_pending_requests sudah guarded.
-- Dependencies: 263 (is_admin_or_owner).
-- ============================================================

CREATE OR REPLACE FUNCTION public.get_auto_healing_actions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT is_admin_or_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',id,'agent',agent_name,'type',task_type,'title',title,'status',status,'details',details_json)
      ORDER BY created_at DESC),'[]'::jsonb))
    FROM hr_ai_tasks WHERE task_type IN ('AUTO_COACHING','AUTO_ENROLL','AUTO_REJECT') LIMIT 20);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_anomaly_sentinel()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT is_admin_or_owner() THEN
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
$function$;

REVOKE ALL ON FUNCTION public.get_auto_healing_actions() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_auto_healing_actions() TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_anomaly_sentinel() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_anomaly_sentinel() TO authenticated, service_role;

SELECT 1 AS migration_301_ok;