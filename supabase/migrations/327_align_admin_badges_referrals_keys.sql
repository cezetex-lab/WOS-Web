-- Align admin badges/referrals RPC output keys with frontend column keys.

CREATE OR REPLACE FUNCTION public.admin_get_badges()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', b.id, 'nrp', b.nrp, 'nama', b.nama,
      'badge_name', b.badge_name, 'badge_type', b.badge_type,
      'points', b.points, 'awarded_at', b.awarded_date)
    ORDER BY b.awarded_date DESC), '[]'::jsonb))
  FROM (
    SELECT b.id, b.nrp, e.nama, b.badge_name, b.badge_type, b.points, b.awarded_date
    FROM badges b
    LEFT JOIN employees_master e ON e.nrp = b.nrp
    ORDER BY b.awarded_date DESC
    LIMIT 50
  ) b);
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_get_referrals()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', r.id, 'referrant_nrp', r.referrer_nrp, 'referrer_name', r.nama,
      'candidate_name', r.candidate_name, 'candidate_email', r.candidate_email,
      'position', r.position, 'status', r.status, 'bonus_paid', r.bonus_paid)
    ORDER BY r.created_at DESC), '[]'::jsonb))
  FROM (
    SELECT r.id, r.referrer_nrp, e.nama, r.candidate_name, r.candidate_email,
           r.position, r.status, r.bonus_paid, r.created_at
    FROM referrals r
    LEFT JOIN employees_master e ON e.nrp = r.referrer_nrp
    ORDER BY r.created_at DESC
    LIMIT 30
  ) r);
END;
$function$;