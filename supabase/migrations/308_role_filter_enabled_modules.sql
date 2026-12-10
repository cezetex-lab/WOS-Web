-- ============================================================
-- 308_role_filter_enabled_modules.sql
-- ============================================================
-- Description: Wire get_enabled_modules() to role_page_access matrix
--              (docs/forensic/FIX14-ROLE-LEVEL-TOTAL.md §5b.3) so each
--              login sees only its own menus/routes. Roles without rows in
--              role_page_access (worker/manager/supervisor/owner) keep the
--              previous behaviour (no role filter).
-- Dependencies: 307, 263.
-- ============================================================

CREATE OR REPLACE FUNCTION public.get_enabled_modules(p_area text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB := get_current_user_context();
  v_bu_tier INT := 0;
  v_result JSONB;
  v_role TEXT;
BEGIN
  IF v_ctx IS NULL THEN RETURN '[]'::JSONB; END IF;

  v_role := v_ctx->>'role';

  -- Owner: akses semua modul aktif (optional filter by area)
  IF (v_ctx->>'is_owner')::BOOLEAN THEN
    SELECT jsonb_agg(jsonb_build_object(
      'module_code', module_code, 'module_name', module_name,
      'module_group', module_group, 'menu_icon', menu_icon,
      'menu_order', menu_order, 'is_industry_module', is_industry_module,
      'route_path', route_path, 'route_component', route_component,
      'route_group', route_group))
    INTO v_result
    FROM module_definitions
    WHERE is_active = TRUE
      AND (p_area IS NULL OR route_group = p_area);
    RETURN COALESCE(v_result, '[]'::JSONB);
  END IF;

  -- Non-owner: filter by role_level + business unit tier
  SELECT tier INTO v_bu_tier FROM business_units
  WHERE id = (v_ctx->>'business_unit_id')::TEXT;
  IF NOT FOUND THEN v_bu_tier := 0; END IF;

  SELECT jsonb_agg(jsonb_build_object(
    'module_code', md.module_code, 'module_name', md.module_name,
    'module_group', md.module_group, 'menu_icon', md.menu_icon,
    'menu_order', md.menu_order, 'is_industry_module', md.is_industry_module,
    'route_path', md.route_path, 'route_component', md.route_component,
    'route_group', md.route_group))
  INTO v_result
  FROM module_definitions md
  LEFT JOIN business_unit_modules bum
    ON bum.module_code = md.module_code
   AND bum.business_unit_id = (v_ctx->>'business_unit_id')::TEXT
  WHERE md.is_active = TRUE
    AND (p_area IS NULL OR md.route_group = p_area)
    AND (v_ctx->>'role_level')::INT >= 1
    AND ((md.is_industry_module = TRUE AND bum.is_enabled = TRUE)
      OR (md.is_industry_module = FALSE AND v_bu_tier >= md.minimum_tier_required))
    -- Role-based menu filter (role_page_access matrix). Roles without rows
    -- (worker/manager/supervisor) keep previous behaviour (no filter).
    AND (
      NOT EXISTS (SELECT 1 FROM role_page_access WHERE role_code = v_role)
      OR EXISTS (
        SELECT 1 FROM role_page_access rpa
        WHERE rpa.role_code = v_role
          AND rpa.can_access = TRUE
          AND (
            rpa.page_pattern = md.route_path
            OR (rpa.page_pattern LIKE '%/*'
                AND md.route_path LIKE REPLACE(rpa.page_pattern, '*', '%'))
          )
      )
    );
  RETURN COALESCE(v_result, '[]'::JSONB);
END;
$function$;

SELECT 1 AS migration_308_ok;