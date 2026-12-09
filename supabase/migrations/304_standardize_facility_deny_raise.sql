-- ============================================================
-- 304_standardize_facility_deny_raise.sql
-- ============================================================
-- Description: C-P1-03 (standardize deny) — ubah jalur penolakan
--              admin_approve_facility_request dan admin_reject_facility_request
--              dari RETURN jsonb {ok:false} menjadi RAISE EXCEPTION 42501,
--              konsisten dengan admin_approve_request/admin_reject_request
--              (migrasi 299). Jalur sukses dan penolakan non-auth tidak berubah.
-- Dependencies: 263.
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_approve_facility_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('facility.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE facility_requests SET status = 'Approved'
  WHERE id = p_id AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows = 0 THEN
    UPDATE hr_requests
    SET status = 'Approved', note = COALESCE(p_note, 'Disetujui admin'),
        approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
    WHERE id = p_id AND status ILIKE 'pending%'
      AND (type ILIKE '%facility%' OR type ILIKE '%aset%');
    GET DIAGNOSTICS v_rows = ROW_COUNT;
  END IF;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'FACILITY_APPROVE', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Facility request disetujui.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan facility request.');
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_reject_facility_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_rows INT := 0;
BEGIN
  IF NOT authz_check_admin('facility.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_id IS NULL OR p_id = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'ID tidak valid.');
  END IF;
  UPDATE facility_requests SET status = 'Rejected'
  WHERE id = p_id AND status ILIKE 'pending%';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows = 0 THEN
    UPDATE hr_requests
    SET status = 'Rejected', note = COALESCE(p_note, 'Ditolak admin'),
        approver_nrp = COALESCE(authz_current_nrp(), approver_nrp)
    WHERE id = p_id AND status ILIKE 'pending%'
      AND (type ILIKE '%facility%' OR type ILIKE '%aset%');
    GET DIAGNOSTICS v_rows = ROW_COUNT;
  END IF;
  IF v_rows > 0 THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (COALESCE(authz_current_nrp(), 'admin'), 'FACILITY_REJECT', p_id, NOW());
    RETURN jsonb_build_object('ok', TRUE, 'msg', 'Facility request ditolak.');
  END IF;
  RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tidak ditemukan / sudah diproses / bukan facility request.');
END;
$function$;

REVOKE ALL ON FUNCTION public.admin_approve_facility_request(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_approve_facility_request(text, text) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_facility_request(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_reject_facility_request(text, text) TO authenticated, service_role;

SELECT 1 AS migration_304_ok;