-- ============================================================
-- 303_harden_industry_soft_guards.sql
-- ============================================================
-- Description: C-P1-03 (harden soft guards) — ubah 2 RPC Industry
--              dari soft-guard (filtered read / empty result) menjadi
--              hard deny 42501 untuk non-admin:
--                * admin_get_facility_requests: admin-only, tanpa filter nrp.
--                * get_industry_admin_stats: deny path (v_ctx NULL / non-admin)
--                  menjadi RAISE 42501 (bukan RETURN '{}').
--              Tambah guard is_admin_or_owner() di awal.
-- Dependencies: 263 (is_admin_or_owner).
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_get_facility_requests()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT is_admin_or_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',sub.id,'nrp',sub.nrp,'type',sub.type,'status',sub.status,'note',sub.note,'created_at',sub.created_at)
      ORDER BY sub.created_at DESC),'[]'::jsonb))
    FROM (
      SELECT id, nrp, type, status, note, created_at
      FROM hr_requests
      WHERE (type ILIKE '%facility%' OR type ILIKE '%aset%')
      ORDER BY created_at DESC
      LIMIT 30
    ) sub);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_industry_admin_stats(p_industry text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_ctx JSONB := get_current_user_context(); v_role TEXT; v_scope TEXT; v_result JSONB;
BEGIN
  IF NOT is_admin_or_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF v_ctx IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  v_role := v_ctx->>'role';

  -- Verify user has industry admin role
  SELECT scope_id INTO v_scope FROM admin_roles WHERE role_code = v_role AND scope_type = 'industry' AND is_active = TRUE;
  IF v_scope IS NULL AND v_role != 'admin_pusat' AND NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Return industry-specific stats based on type
  IF p_industry = 'mining' THEN
    RETURN jsonb_build_object(
      'industry', 'mining',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%')),
      'equipment', (SELECT COUNT(*) FROM mining_equipment WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%')),
      'safety_incidents', (SELECT COUNT(*) FROM mining_safety WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mining%'))
    );
  ELSIF p_industry = 'mill' THEN
    RETURN jsonb_build_object(
      'industry', 'mill',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%')),
      'boilers', (SELECT COUNT(*) FROM mill_boiler WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%')),
      'maintenance', (SELECT COUNT(*) FROM mill_maintenance WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%mill%'))
    );
  ELSIF p_industry = 'estate' THEN
    RETURN jsonb_build_object(
      'industry', 'estate',
      'workers', (SELECT COUNT(*) FROM employees_master WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%')),
      'blocks', (SELECT COUNT(*) FROM estate_blocks WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%')),
      'harvest', (SELECT COUNT(*) FROM estate_harvest WHERE business_unit_id IN (SELECT id FROM business_units WHERE unit_code ILIKE '%estate%'))
    );
  END IF;

  RETURN '{}'::JSONB;
END;
$function$;

REVOKE ALL ON FUNCTION public.admin_get_facility_requests() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_get_facility_requests() TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.get_industry_admin_stats(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_industry_admin_stats(text) TO authenticated, service_role;

SELECT 1 AS migration_303_ok;