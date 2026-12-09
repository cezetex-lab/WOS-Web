-- ============================================================
-- 299_standardize_hr_deny_raise.sql
-- ============================================================
-- Description: C-P1-03 (standardize deny) — ubah jalur penolakan
--              admin_approve_request, admin_reject_request, admin_get_payroll
--              dari RETURN jsonb {ok:false} menjadi RAISE EXCEPTION 42501,
--              konsisten dengan RPC lain. Jalur sukses tidak berubah.
-- Dependencies: 263.
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_approve_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('request.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  UPDATE hr_requests SET status='Approved', note=COALESCE(p_note,'Disetujui admin'),
    approver_nrp = v_caller
  WHERE id=p_id AND status ILIKE 'pending%';
  IF FOUND THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_caller, 'REQUEST_APPROVE', p_id, NOW());
    RETURN jsonb_build_object('ok',TRUE,'msg','Request disetujui.');
  END IF;
  RETURN jsonb_build_object('ok',FALSE,'msg','Tidak ditemukan atau sudah diproses.');
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_reject_request(p_id text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL OR NOT authz_check_admin('request.approve') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  UPDATE hr_requests SET status='Rejected', note=COALESCE(p_note,'Ditolak admin'),
    approver_nrp = v_caller
  WHERE id=p_id AND status ILIKE 'pending%';
  IF FOUND THEN
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_caller, 'REQUEST_REJECT', p_id, NOW());
    RETURN jsonb_build_object('ok',TRUE,'msg','Request ditolak.');
  END IF;
  RETURN jsonb_build_object('ok',FALSE,'msg','Tidak ditemukan atau sudah diproses.');
END;
$function$;

CREATE OR REPLACE FUNCTION public.admin_get_payroll(p_period text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_role TEXT;
BEGIN
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) THEN
    v_role := 'admin_pusat';
  ELSE
    SELECT ura.role_code INTO v_role
    FROM user_role_assignments ura
    WHERE ura.nrp = authz_current_nrp()
      AND ura.role_code IN ('admin_pusat', 'admin_hrd', 'admin_finance')
    LIMIT 1;
  END IF;
  IF v_role IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN COALESCE(
    (SELECT jsonb_build_object('ok', true, 'data', jsonb_agg(
       jsonb_build_object(
         'nrp', t.nrp, 'periode', t.periode,
         'nama', c.nama, 'divisi', c.divisi,
         'status_kerja', c.status_kerja, 'jenis', c.status_kerja,
         'base_salary', t.base_salary, 'allowance', t.allowance,
         'deduction', t.deduction, 'overtime_pay', t.overtime_pay,
         'net_salary', t.net_salary, 'gross_salary', t.gross_salary,
         'pph21_ter', t.pph21_ter, 'thr_amount', t.thr_amount,
         'nama_bank', e.nama_bank, 'no_rekening', e.no_rekening,
         'nama_rekening', e.nama_rekening,
         'lokasi_penempatan', c.lokasi_penempatan,
         'created_at', t.created_at
       ) ORDER BY t.periode DESC, t.nrp))
    FROM hr_payroll t
    LEFT JOIN employees_core c ON c.nrp = t.nrp
    LEFT JOIN employees_extended e ON e.nrp = t.nrp
    WHERE p_period IS NULL OR t.periode = p_period),
    jsonb_build_object('ok', true, 'data', '[]'::jsonb)
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.admin_approve_request(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_approve_request(text, text) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_reject_request(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_reject_request(text, text) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_payroll(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_get_payroll(text) TO authenticated, service_role;

SELECT 1 AS migration_299_ok;