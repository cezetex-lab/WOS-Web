-- 314: fix get_worker_overtime ORDER BY column (created_at -> updated_at)
CREATE OR REPLACE FUNCTION public.get_worker_overtime(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT := _get_caller_nrp(); v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp != v_caller THEN RETURN jsonb_build_object('ok',false,'msg','Akses ditolak.'); END IF;
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb)) FROM (SELECT * FROM hr_overtime WHERE nrp = p_nrp ORDER BY updated_at DESC LIMIT 20) t);
END; $function$;