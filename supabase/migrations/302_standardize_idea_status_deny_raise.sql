-- ============================================================
-- 302_standardize_idea_status_deny_raise.sql
-- ============================================================
-- Description: C-P1-03 (standardize deny) — ubah jalur penolakan
--              admin_update_idea_status dari RETURN jsonb {ok:false}
--              menjadi RAISE EXCEPTION 42501, konsisten dengan RPC lain.
--              Jalur sukses dan penolakan non-auth (status invalid, ide
--              tidak ditemukan) tidak berubah.
-- Dependencies: 263.
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_update_idea_status(p_idea_id text, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_status IS NULL OR UPPER(p_status) NOT IN ('SUBMITTED','REVIEW','APPROVED','IMPLEMENTED','REWARDED','REJECTED') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Status tidak valid');
  END IF;

  UPDATE hr_voice SET status = UPPER(p_status) WHERE id = p_idea_id;
  IF FOUND THEN
    INSERT INTO audit_log (action, detail, timestamp)
    VALUES ('UPDATE_IDEA_STATUS', jsonb_build_object('id', p_idea_id, 'status', p_status, 'by', v_caller)::text, NOW());
    RETURN jsonb_build_object('ok', true, 'msg', 'Status ide diperbarui');
  END IF;
  RETURN jsonb_build_object('ok', false, 'msg', 'Ide tidak ditemukan');
END;
$function$;

REVOKE ALL ON FUNCTION public.admin_update_idea_status(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_update_idea_status(text, text) TO authenticated, service_role;

SELECT 1 AS migration_302_ok;