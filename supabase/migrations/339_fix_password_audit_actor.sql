-- 339: P1-F05-02 — fill actor in audit_log for reset_password & change_password.
CREATE OR REPLACE FUNCTION reset_password(p_nrp text, p_token text, p_new_password text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_otp RECORD;
  v_caller text;
BEGIN
  v_caller := COALESCE(authz_current_nrp(), 'SYSTEM');
  IF p_new_password IS NULL OR LENGTH(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password minimal 8 karakter');
  END IF;

  SELECT * INTO v_otp FROM otp_store
  WHERE nrp = p_nrp AND code_hash = encode(digest(p_token, 'sha256'), 'hex') AND NOT used AND expiry > NOW();
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Token tidak valid atau sudah kadaluarsa');
  END IF;

  UPDATE otp_store SET used = true WHERE nrp = p_nrp AND code_hash = v_otp.code_hash;

  UPDATE worker_passwords SET password_hash = crypt(p_new_password, gen_salt('bf')),
    salt = NULL, attempts = 0, blocked_until = NULL, reset_required = FALSE
  WHERE nrp = p_nrp;

  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = p_nrp AND expires_at > NOW();
  DELETE FROM active_sessions WHERE nrp = p_nrp;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'PASSWORD_RESET_COMPLETE', 'Password reset for NRP ' || p_nrp, NOW());

  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil direset. Silakan login dengan password baru.');
END;
$function$;

CREATE OR REPLACE FUNCTION change_password(p_nrp text, p_old_password text, p_new_password text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_pwd RECORD; v_valid BOOLEAN := FALSE;
  v_caller text;
BEGIN
  v_caller := COALESCE(authz_current_nrp(), p_nrp);
  IF p_new_password IS NULL OR LENGTH(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password baru minimal 8 karakter');
  END IF;
  SELECT * INTO v_pwd FROM worker_passwords WHERE nrp = p_nrp AND is_active = true;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akun tidak ditemukan');
  END IF;
  IF v_pwd.password_hash LIKE '$2%' THEN
    v_valid := (crypt(p_old_password, v_pwd.password_hash) = v_pwd.password_hash);
  ELSE
    v_valid := (encode(digest(p_old_password || COALESCE(v_pwd.salt, ''), 'sha256'), 'hex') = v_pwd.password_hash);
  END IF;
  IF NOT v_valid THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password lama salah');
  END IF;
  UPDATE worker_passwords
  SET password_hash = crypt(p_new_password, gen_salt('bf')),
      salt = NULL, reset_required = FALSE, attempts = 0, blocked_until = NULL
  WHERE nrp = p_nrp;
  UPDATE session_tokens SET expires_at = NOW() WHERE nrp = p_nrp AND expires_at > NOW();
  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'PASSWORD_CHANGED', jsonb_build_object('nrp', p_nrp)::text, NOW());
  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil diubah');
END;
$function$;
