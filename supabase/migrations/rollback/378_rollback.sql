-- Rollback 378 — kembalikan stub get_worker_benefits/admin_export_sheet dan hapus create_simper_request.
DROP FUNCTION IF EXISTS public.create_simper_request(text, text);

CREATE OR REPLACE FUNCTION public.get_worker_benefits(p_nrp text)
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

CREATE OR REPLACE FUNCTION public.admin_export_sheet(p_sheet text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('export.payroll') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'RPC executed with role check.');
END;
$function$;

SELECT 1 AS migration_378_rollback_ok;
