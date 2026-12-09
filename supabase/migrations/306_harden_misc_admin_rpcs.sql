-- ============================================================
-- 306_harden_misc_admin_rpcs.sql
-- ============================================================
-- Description: C-P1-03 (misc families) — tambah guard + standarisasi
--              jalur penolakan menjadi RAISE EXCEPTION 42501 untuk:
--              - Webhooks (create/delete/toggle) yang sebelumnya tanpa guard
--              - verify_admin_otp (wrapper) hybrid guard (hanya blokir
--                sesi terautentikasi non-admin; login step anonim tetap jalan)
--              - audit_log, export_sheet, generate_admin_otp (soft -> 42501)
--              - owner_* admin role RPCs (soft -> 42501)
-- Dependencies: 263, 305.
-- ============================================================

-- 1. admin_create_webhook (was unguarded)
CREATE OR REPLACE FUNCTION public.admin_create_webhook(p_name text, p_url text, p_events text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_id BIGINT;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  INSERT INTO webhook_configs(name, url, events) VALUES(p_name, p_url, p_events) RETURNING id INTO v_id;
  RETURN jsonb_build_object('ok', true, 'id', v_id);
END;
$function$;

-- 2. admin_delete_webhook (was unguarded)
CREATE OR REPLACE FUNCTION public.admin_delete_webhook(p_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  DELETE FROM webhook_configs WHERE id = p_id;
  RETURN jsonb_build_object('ok', true);
END;
$function$;

-- 3. admin_toggle_webhook (was unguarded)
CREATE OR REPLACE FUNCTION public.admin_toggle_webhook(p_id bigint, p_active boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak. Hanya admin_pusat.' USING ERRCODE = '42501';
  END IF;
  UPDATE webhook_configs SET active = p_active WHERE id = p_id;
  RETURN jsonb_build_object('ok', true);
END;
$function$;

-- 4. verify_admin_otp (wrapper) — hybrid guard
CREATE OR REPLACE FUNCTION public.verify_admin_otp(p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  IF auth.uid() IS NOT NULL AND NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin\_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF to_regprocedure('public.verify_admin_otp_core(text)') IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Implementasi verify_admin_otp tidak tersedia');
  END IF;
  RETURN public.verify_admin_otp_core(p_code);
END;
$function$;

-- 5. admin_get_audit_log (soft -> 42501)
CREATE OR REPLACE FUNCTION public.admin_get_audit_log()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT authz_check_admin('audit.view') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'RPC executed with role check.');
END;
$function$;

-- 6. admin_export_sheet (soft -> 42501)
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

-- 7. generate_admin_otp (soft -> 42501)
CREATE OR REPLACE FUNCTION public.generate_admin_otp()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_uid UUID := auth.uid();
  v_nrp TEXT;
  v_code TEXT;
  v_is_admin BOOLEAN := FALSE;
  v_att RECORD;
BEGIN
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Autentikasi diperlukan.');
  END IF;

  -- Identitas: owner (system_owner_identity) atau employee dengan role admin
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = v_uid AND is_active = TRUE) THEN
    v_nrp := 'OWNER001';
    v_is_admin := TRUE;
  ELSE
    SELECT nrp INTO v_nrp FROM employees_master WHERE auth_id = v_uid LIMIT 1;
    IF v_nrp IS NOT NULL THEN
      SELECT CASE
               WHEN EXISTS (SELECT 1 FROM user_role_assignments a WHERE a.nrp = v_nrp) THEN
                 EXISTS (SELECT 1 FROM user_role_assignments a
                          WHERE a.nrp = v_nrp AND a.role_code LIKE 'admin\_%')
               ELSE
                 EXISTS (SELECT 1 FROM user_roles ur
                          WHERE ur.nrp = v_nrp AND (ur.role = 'owner' OR ur.role LIKE 'admin\_%'))
             END
        INTO v_is_admin;
    END IF;
  END IF;

  IF NOT v_is_admin THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Rate limit: maks 3 request / 10 menit per identitas
  SELECT * INTO v_att FROM otp_attempts WHERE nrp = v_nrp;
  IF v_att.request_count IS NOT NULL AND v_att.request_window_start > NOW() - INTERVAL '10 minutes'
     AND v_att.request_count >= 3 THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Terlalu banyak request OTP. Coba lagi nanti.');
  END IF;
  IF v_att.request_window_start IS NULL OR v_att.request_window_start <= NOW() - INTERVAL '10 minutes' THEN
    INSERT INTO otp_attempts (nrp, request_count, request_window_start)
    VALUES (v_nrp, 1, NOW())
    ON CONFLICT (nrp) DO UPDATE SET request_count = 1, request_window_start = NOW();
  ELSE
    UPDATE otp_attempts SET request_count = request_count + 1 WHERE nrp = v_nrp;
  END IF;

  v_code := LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');
  INSERT INTO otp_store (nrp, code_hash, expiry, used)
  VALUES (v_nrp, encode(digest(v_code, 'sha256'), 'hex'), NOW() + INTERVAL '5 minutes', FALSE)
  ON CONFLICT (nrp) DO UPDATE SET
    code_hash = EXCLUDED.code_hash, expiry = EXCLUDED.expiry, used = FALSE;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('ADMIN_OTP_GEN', 'Admin OTP generated for ' || v_nrp, NOW());
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'OTP dibuat dan dikirim ke email admin. Berlaku 5 menit.');
END;
$function$;

-- 8. owner_assign_admin_user (soft -> 42501)
CREATE OR REPLACE FUNCTION public.owner_assign_admin_user(p_nrp text, p_role_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_exists BOOLEAN;
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  SELECT EXISTS(SELECT 1 FROM admin_roles WHERE role_code = p_role_code AND is_active = TRUE) INTO v_exists;
  IF NOT v_exists THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Role not found or inactive.');
  END IF;
  INSERT INTO user_roles (nrp, role, role_level)
  SELECT p_nrp, p_role_code, CASE
    WHEN p_role_code LIKE 'admin\_%' THEN 3
    ELSE 3
  END
  ON CONFLICT (nrp) DO UPDATE SET role = p_role_code, role_level = EXCLUDED.role_level;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'ASSIGN_ADMIN_USER', 'user', p_nrp, jsonb_build_object('role_code', p_role_code));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin user assigned.');
END;
$function$;

-- 9. owner_create_admin_role (soft -> 42501)
CREATE OR REPLACE FUNCTION public.owner_create_admin_role(p_role_code text, p_role_name text, p_scope_type text, p_scope_id text, p_permissions jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF p_role_code IS NULL OR p_role_name IS NULL OR p_scope_type IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Missing required fields.');
  END IF;
  INSERT INTO admin_roles (role_code, role_name, scope_type, scope_id, permissions, created_by)
  VALUES (p_role_code, p_role_name, p_scope_type, p_scope_id, COALESCE(p_permissions, '[]'::JSONB), (v_ctx->>'nrp'));
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'CREATE_ADMIN_ROLE', 'admin_role', p_role_code, jsonb_build_object('role_name', p_role_name, 'scope_type', p_scope_type, 'scope_id', p_scope_id));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin role created.');
END;
$function$;

-- 10. owner_get_admin_accounts (soft -> 42501)
CREATE OR REPLACE FUNCTION public.owner_get_admin_accounts()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'nrp', ur.nrp,
      'role', ur.role,
      'role_level', ur.role_level,
      'nama', em.nama,
      'email', em.email
    )), '[]'::JSONB)
    FROM user_roles ur
    LEFT JOIN employees_master em ON em.nrp = ur.nrp
    WHERE ur.role LIKE 'admin\_%'
    ORDER BY ur.role
  );
END;
$function$;

-- 11. owner_get_admin_roles (soft -> 42501)
CREATE OR REPLACE FUNCTION public.owner_get_admin_roles()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', ar.id,
      'role_code', ar.role_code,
      'role_name', ar.role_name,
      'scope_type', ar.scope_type,
      'scope_id', ar.scope_id,
      'permissions', ar.permissions,
      'can_manage_users', ar.can_manage_users,
      'can_manage_modules', ar.can_manage_modules,
      'is_active', ar.is_active,
      'created_at', ar.created_at,
      'created_by', ar.created_by
    ) ORDER BY ar.role_code), '[]'::JSONB)
    FROM admin_roles ar
  );
END;
$function$;

-- 12. owner_update_admin_role (soft -> 42501)
CREATE OR REPLACE FUNCTION public.owner_update_admin_role(p_role_id integer, p_role_name text, p_permissions jsonb, p_is_active boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  UPDATE admin_roles SET
    role_name = COALESCE(p_role_name, role_name),
    permissions = COALESCE(p_permissions, permissions),
    is_active = COALESCE(p_is_active, is_active)
  WHERE id = p_role_id;
  INSERT INTO audit_log_owner (owner_nrp, action, target_type, target_id, new_value)
  VALUES ((v_ctx->>'nrp'), 'UPDATE_ADMIN_ROLE', 'admin_role', p_role_id::TEXT, jsonb_build_object('role_name', p_role_name, 'is_active', p_is_active));
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Admin role updated.');
END;
$function$;

REVOKE ALL ON FUNCTION public.admin_create_webhook(text, text, text[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_create_webhook(text, text, text[]) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_delete_webhook(bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_delete_webhook(bigint) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_toggle_webhook(bigint, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_toggle_webhook(bigint, boolean) TO authenticated, service_role;

SELECT 1 AS migration_306_ok;