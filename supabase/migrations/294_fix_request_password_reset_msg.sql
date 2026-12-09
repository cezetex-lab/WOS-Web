-- ============================================================
-- 294_fix_request_password_reset_msg.sql
-- ============================================================
-- Description: C-P1-01 — perbaiki pesan palsu "link reset akan dikirim ke
--              email" pada request_password_reset(). Email tidak pernah
--              dikirim (kanal email belum ada). Pesan kini jujur.
-- Dependencies: 171.
-- ============================================================

CREATE OR REPLACE FUNCTION public.request_password_reset(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_emp RECORD;
  v_token TEXT;
  v_expiry TIMESTAMPTZ;
BEGIN
  -- Find employee (don't reveal if NRP exists)
  SELECT nrp, nama, email INTO v_emp FROM employees_master WHERE nrp = p_nrp;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', true, 'msg', 'Jika NRP terdaftar, token reset telah dibuat.');
  END IF;

  -- Generate reset token (valid 1 hour)
  v_token := encode(gen_random_bytes(32), 'hex');
  v_expiry := NOW() + INTERVAL '1 hour';

  -- Store hash in otp_store
  INSERT INTO otp_store (nrp, code_hash, expiry, used)
  VALUES (p_nrp, encode(digest(v_token, 'sha256'), 'hex'), v_expiry, false)
  ON CONFLICT (nrp) DO UPDATE SET
    code_hash = EXCLUDED.code_hash,
    expiry = EXCLUDED.expiry,
    used = false;

  -- Audit log (token NOT included)
  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('PASSWORD_RESET_REQUEST', 'Reset requested for NRP ' || p_nrp, NOW());

  -- SECURITY: Token is NOT returned in response.
  -- Email kanal belum tersedia; token harus diserahkan via kanal aman lain (admin).
  RETURN jsonb_build_object('ok', true,
    'msg', 'Token reset password telah dibuat. Hubungi admin untuk token.');
END;
$function$;

REVOKE ALL ON FUNCTION public.request_password_reset(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.request_password_reset(text) TO authenticated, service_role;

SELECT 1 AS migration_294_ok;