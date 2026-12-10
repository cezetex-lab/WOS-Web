-- Fix get_worker_certifications: ORDER BY must be inside jsonb_agg, not after FROM.
CREATE OR REPLACE FUNCTION public.get_worker_certifications(p_nrp text)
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
      'id', c.id, 'nrp', c.nrp, 'cert_name', c.cert_name,
      'issuer', c.issuer, 'issue_date', c.issue_date,
      'expiry_date', c.expiry_date, 'status', c.status
    ) ORDER BY c.issue_date DESC), '[]'::jsonb)
    FROM hr_certifications c
    WHERE c.nrp = p_nrp
  );
END;
$function$;
