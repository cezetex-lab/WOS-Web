-- ============================================================
-- 289_escape_like_underscore.sql
-- ============================================================
-- Description: Escape underscore wildcard di LIKE literal untuk 4 fungsi
--              (admin_set_employee_role, owner_assign_admin_user,
--               owner_get_admin_accounts, rls_auto_enable) agar pola role
--              'admin_%' tidak juga cocok dengan 'adminX...' (C-P2-05).
-- Dependencies: 268 (role matrix), 261 (role_codes).
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;

  IF NOT authz_check_admin('employee.update') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Hanya Admin Pusat yang bisa mengatur role');
  END IF;

  IF p_target_nrp IS NULL OR p_target_nrp = '' THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'NRP target tidak valid');
  END IF;

  IF p_role NOT IN ('admin_pusat','admin_hrd','admin_finance','admin_produksi','manager','worker') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Role tidak valid');
  END IF;

  UPDATE user_roles SET role = p_role, scope_divisi = COALESCE(p_scope_divisi, scope_divisi) WHERE nrp = p_target_nrp;
  IF NOT FOUND THEN
    INSERT INTO user_roles (nrp, role_level, role, scope_divisi)
    VALUES (p_target_nrp, CASE WHEN p_role LIKE 'admin\_%' THEN 4 WHEN p_role = 'manager' THEN 3 ELSE 1 END, p_role, p_scope_divisi);
  END IF;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'SET_ROLE', 'Set ' || p_target_nrp || ' -> ' || p_role, NOW());
  RETURN jsonb_build_object('ok', TRUE, 'msg', 'Role berhasil diupdate');
END;
$function$;

CREATE OR REPLACE FUNCTION public.owner_assign_admin_user(p_nrp text, p_role_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_exists BOOLEAN;
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Owner only.');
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

CREATE OR REPLACE FUNCTION public.owner_get_admin_accounts()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context();
BEGIN
  IF v_ctx IS NULL OR NOT check_owner_identity() THEN
    RETURN '[]'::JSONB;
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

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg\_toast%' AND cmd.schema_name NOT LIKE 'pg\_temp%' THEN
      BEGIN
        EXECUTE format('alter table if exists %s enable row level security', cmd.object_identity);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$;

SELECT 1 AS migration_289_ok;