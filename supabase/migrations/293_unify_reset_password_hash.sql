-- ============================================================
-- 293_unify_reset_password_hash.sql
-- ============================================================
-- Description: C-P1-01 — satukan skema hash password: reset_password()
--              kini memakai bcrypt (crypt + gen_salt('bf')) dan salt=NULL,
--              konsisten dengan change_password() & admin_reset_worker_password().
--              Min length 6 -> 8. Token OTP (sha256) tetap (itu hash token,
--              bukan password).
-- Dependencies: 171/283.
-- ============================================================

CREATE OR REPLACE FUNCTION public.reset_password(p_nrp text, p_token text, p_new_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_otp RECORD;
BEGIN
  IF p_new_password IS NULL OR LENGTH(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password minimal 8 karakter');
  END IF;

  SELECT * INTO v_otp FROM otp_store
  WHERE nrp = p_nrp AND code_hash = encode(digest(p_token, 'sha256'), 'hex') AND NOT used AND expiry > NOW();
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Token tidak valid atau sudah kadaluarsa');
  END IF;

  UPDATE otp_store SET used = true WHERE nrp = p_nrp AND code_hash = v_otp.code_hash;

  -- bcrypt (konsisten dengan change_password / admin_reset_worker_password)
  UPDATE worker_passwords SET password_hash = crypt(p_new_password, gen_salt('bf')),
    salt = NULL, attempts = 0, blocked_until = NULL, reset_required = FALSE
  WHERE nrp = p_nrp;

  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = p_nrp AND expires_at > NOW();
  DELETE FROM active_sessions WHERE nrp = p_nrp;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('PASSWORD_RESET_COMPLETE', 'SUCCESS', 'Password reset for NRP ' || p_nrp, NOW());

  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil direset. Silakan login dengan password baru.');
END;
$function$;

REVOKE ALL ON FUNCTION public.reset_password(text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.reset_password(text, text, text) TO authenticated, service_role;

SELECT 1 AS migration_293_ok;