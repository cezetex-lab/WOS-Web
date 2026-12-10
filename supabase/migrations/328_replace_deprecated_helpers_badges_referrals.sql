-- Replace deprecated _get_caller_nrp / _is_admin_or_owner_caller with authz helpers
-- in badges and referrals worker-scoped RPCs.

CREATE OR REPLACE FUNCTION public.get_worker_badges(p_nrp text)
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
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', b.id, 'nrp', b.nrp, 'badge_name', b.badge_name,
      'badge_type', b.badge_type, 'points', b.points,
      'awarded_at', b.awarded_date
    ) ORDER BY b.awarded_date DESC), '[]'::jsonb)
    FROM badges b
    WHERE b.nrp = p_nrp
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_referrals(p_nrp text)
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
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', r.id, 'referrant_nrp', r.referrer_nrp,
      'candidate_name', r.candidate_name, 'position', r.position,
      'status', r.status, 'created_at', r.created_at
    ) ORDER BY r.created_at DESC), '[]'::jsonb)
    FROM referrals r
    WHERE r.referrer_nrp = p_nrp
  );
END;
$function$;