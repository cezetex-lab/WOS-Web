-- 338: implement admin_set_role (was stub) and fix admin_set_employee_role mapping + whitelist.
-- P2-F14-E: admin_set_role now updates user_roles (role, scope, plan) instead of returning ok only.
-- P2-F14-F: mapping level uses peta level 1-5; whitelist adds supervisor/admin_operasional/admin_mining/admin_mill/admin_estate.

CREATE OR REPLACE FUNCTION admin_set_role(p_nrp text, p_level int, p_scope text, p_plan text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_caller text;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  IF NOT authz_check_admin('employee.update') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Hanya Admin Pusat yang bisa mengatur role.');
  END IF;
  IF p_nrp IS NULL OR p_nrp = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP target tidak valid.');
  END IF;

  UPDATE user_roles
  SET role_level = COALESCE(p_level, role_level),
      scope_divisi = COALESCE(p_scope, scope_divisi),
      plan = COALESCE(p_plan, plan)
  WHERE nrp = p_nrp;

  IF NOT FOUND THEN
    INSERT INTO user_roles (nrp, role_level, role, scope_divisi, plan)
    VALUES (p_nrp, COALESCE(p_level, 1), 'worker', p_scope, COALESCE(p_plan, 'FREE'));
  END IF;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'SET_ROLE', 'Set ' || p_nrp || ' level=' || COALESCE(p_level::text,'?') || ' scope=' || COALESCE(p_scope,'?') || ' plan=' || COALESCE(p_plan,'?'), NOW());

  RETURN jsonb_build_object('ok', true, 'msg', 'Role berhasil diupdate.');
END;
$function$;

CREATE OR REPLACE FUNCTION admin_set_employee_role(p_target_nrp text, p_role text, p_scope_divisi text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_caller text;
  v_level int;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  IF NOT authz_check_admin('employee.update') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Hanya Admin Pusat yang bisa mengatur role.');
  END IF;
  IF p_target_nrp IS NULL OR p_target_nrp = '' THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP target tidak valid.');
  END IF;
  IF p_role NOT IN ('owner','director','admin_pusat','admin_hrd','admin_finance','admin_produksi','admin_operasional','admin_mining','admin_mill','admin_estate','manager','supervisor','worker') THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Role tidak valid.');
  END IF;

  v_level := CASE
    WHEN p_role IN ('owner','director') THEN 5
    WHEN p_role LIKE 'admin_%' THEN 4
    WHEN p_role = 'manager' THEN 3
    WHEN p_role = 'supervisor' THEN 2
    ELSE 1
  END;

  UPDATE user_roles
  SET role = p_role,
      role_level = v_level,
      scope_divisi = COALESCE(p_scope_divisi, scope_divisi)
  WHERE nrp = p_target_nrp;

  IF NOT FOUND THEN
    INSERT INTO user_roles (nrp, role, role_level, scope_divisi)
    VALUES (p_target_nrp, p_role, v_level, p_scope_divisi);
  END IF;

  INSERT INTO audit_log (actor, action, detail, timestamp)
  VALUES (v_caller, 'SET_EMPLOYEE_ROLE', 'Set ' || p_target_nrp || ' -> ' || p_role, NOW());

  RETURN jsonb_build_object('ok', true, 'msg', 'Role berhasil diupdate.');
END;
$function$;

GRANT EXECUTE ON FUNCTION admin_set_role(text,int,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION admin_set_employee_role(text,text,text) TO authenticated;
