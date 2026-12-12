-- Rollback 374 — pre-image byte-exact dari DB live SEBELUM apply.
-- Jalankan lewat wrapper: npm run db:migrate -- rollback/374_rollback.sql
-- 8 fungsi lisensi/billing yang di-DROP migrasi 374.

-- ─── public.activate_license(text) ───
CREATE OR REPLACE FUNCTION public.activate_license(p_license_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_lic RECORD;
  v_hash TEXT;
BEGIN
  IF p_license_key IS NULL OR LENGTH(p_license_key) < 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'License key tidak valid');
  END IF;

  v_hash := encode(digest(TRIM(p_license_key), 'sha256'), 'hex');
  SELECT * INTO v_lic FROM company_licenses
  WHERE license_key_hash = v_hash AND status = 'ACTIVE' AND is_active = true;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'License tidak ditemukan / tidak aktif');
  END IF;

  UPDATE company_licenses SET activated_at = COALESCE(activated_at, NOW()), last_verified_at = NOW()
  WHERE id = v_lic.id;

  UPDATE business_units SET tier = v_lic.tier WHERE id = v_lic.business_unit_id;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('LICENSE_ACTIVATED',
          jsonb_build_object('business_unit_id', v_lic.business_unit_id, 'tier', v_lic.tier)::text,
          NOW());

  RETURN jsonb_build_object('ok', true, 'business_unit_id', v_lic.business_unit_id, 'tier', v_lic.tier);
END;
$function$;

-- ─── public.generate_license(text,integer,text) ───
CREATE OR REPLACE FUNCTION public.generate_license(p_business_unit_id text, p_tier integer, p_licensee_name text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB;
  v_bu RECORD;
  v_hex TEXT;
  v_key TEXT;
  v_tail TEXT;
BEGIN
  v_ctx := get_current_user_context();
  IF v_ctx IS NULL OR NOT (v_ctx->>'is_owner')::BOOLEAN THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Owner access required');
  END IF;
  IF p_business_unit_id IS NULL OR p_tier IS NULL OR p_tier < 0 OR p_tier > 4 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  SELECT * INTO v_bu FROM business_units WHERE id = p_business_unit_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Business unit tidak ditemukan');
  END IF;

  -- Format: IWOS-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX (32 hex)
  v_hex := UPPER(encode(gen_random_bytes(16), 'hex'));
  v_key := 'IWOS-'
    || SUBSTR(v_hex, 1, 4) || '-' || SUBSTR(v_hex, 5, 4) || '-' || SUBSTR(v_hex, 9, 4) || '-' || SUBSTR(v_hex, 13, 4) || '-'
    || SUBSTR(v_hex, 17, 4) || '-' || SUBSTR(v_hex, 21, 4) || '-' || SUBSTR(v_hex, 25, 4) || '-' || SUBSTR(v_hex, 29, 4);
  v_tail := RIGHT(v_key, 4);

  INSERT INTO company_licenses (business_unit_id, tier, licensee_name, license_key_hash, license_key_tail, meta, created_by)
  VALUES (p_business_unit_id, p_tier, p_licensee_name,
          encode(digest(v_key, 'sha256'), 'hex'),
          v_tail,
          jsonb_build_object('unit_code', v_bu.unit_code, 'unit_name', v_bu.unit_name),
          v_ctx->>'nrp');

  -- Lisensi baru = tier subscription business unit
  UPDATE business_units SET tier = p_tier WHERE id = p_business_unit_id;

  INSERT INTO audit_log (action, detail, timestamp)
  VALUES ('LICENSE_GENERATED',
          jsonb_build_object('business_unit_id', p_business_unit_id, 'tier', p_tier, 'tail', v_tail)::text,
          NOW());

  RETURN jsonb_build_object('ok', true, 'business_unit_id', p_business_unit_id, 'tier', p_tier,
                            'license_key', v_key);
END;
$function$;

-- ─── public.validate_license(text) ───
CREATE OR REPLACE FUNCTION public.validate_license(p_business_unit_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_lic RECORD;
  v_tier INT;
BEGIN
  IF p_business_unit_id IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  SELECT * INTO v_lic FROM company_licenses
  WHERE business_unit_id = p_business_unit_id AND status = 'ACTIVE' AND is_active = true
  ORDER BY created_at DESC LIMIT 1;

  SELECT tier INTO v_tier FROM business_units WHERE id = p_business_unit_id;

  IF v_lic.id IS NOT NULL THEN
    UPDATE company_licenses SET last_verified_at = NOW() WHERE id = v_lic.id;
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'business_unit_id', p_business_unit_id,
    'licensed', (v_lic.id IS NOT NULL),
    'license_tier', v_lic.tier,
    'bu_tier', v_tier,
    'tail', v_lic.license_key_tail,
    'activated_at', v_lic.activated_at
  );
END;
$function$;

-- ─── public.billing_module_enabled(text,text) ───
CREATE OR REPLACE FUNCTION public.billing_module_enabled(p_module_code text, p_bu_id text DEFAULT NULL::text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_bu TEXT := COALESCE(p_bu_id, authz_get_bu());
BEGIN
  -- Owner bypasses
  IF EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) THEN
    RETURN TRUE;
  END IF;

  -- Check bu_subscription
  RETURN EXISTS (
    SELECT 1 FROM bu_subscription
    WHERE bu_id = v_bu AND p_module_code = ANY(enabled_modules)
  );
END;
$function$;

-- ─── public.check_module_entitlement(text,text) ───
CREATE OR REPLACE FUNCTION public.check_module_entitlement(p_module_code text, p_business_unit_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_bu TEXT;
  v_tier INT := 0;
  v_md RECORD;
  v_enabled BOOLEAN := true;
BEGIN
  IF p_module_code IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Parameter tidak valid');
  END IF;

  v_bu := COALESCE(p_business_unit_id, authz_get_bu());
  IF v_bu IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Business unit tidak dapat ditentukan');
  END IF;

  SELECT tier INTO v_tier FROM business_units WHERE id = v_bu;
  v_tier := COALESCE(v_tier, 0);

  SELECT * INTO v_md FROM module_definitions WHERE module_code = p_module_code;
  IF NOT FOUND THEN
    -- Modul legacy/tidak terdaftar: tidak dibatasi (biar tidak memutus modul lama)
    RETURN jsonb_build_object('ok', true, 'module_code', p_module_code,
                              'business_unit_id', v_bu, 'tier', v_tier,
                              'allowed', true, 'registered', false);
  END IF;

  SELECT is_enabled INTO v_enabled FROM business_unit_modules
  WHERE business_unit_id = v_bu AND module_code = p_module_code;

  IF v_enabled IS NULL THEN
    -- Tanpa baris business_unit_modules: modul non-industri dianggap aktif
    v_enabled := NOT COALESCE(v_md.is_industry_module, false);
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'module_code', p_module_code,
    'business_unit_id', v_bu,
    'tier', v_tier,
    'minimum_tier_required', v_md.minimum_tier_required,
    'is_enabled', v_enabled,
    'allowed', (v_tier >= COALESCE(v_md.minimum_tier_required, 0) AND v_enabled),
    'registered', true
  );
END;
$function$;

-- ─── public.get_bu_tier(text) ───
CREATE OR REPLACE FUNCTION public.get_bu_tier(p_business_unit_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_bu TEXT;
  v_tier INT;
BEGIN
  v_bu := COALESCE(p_business_unit_id, authz_get_bu());
  IF v_bu IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'business_unit_id', NULL, 'tier', NULL);
  END IF;
  SELECT tier INTO v_tier FROM business_units WHERE id = v_bu;
  RETURN jsonb_build_object('ok', true, 'business_unit_id', v_bu, 'tier', v_tier);
END;
$function$;

-- ─── public.get_corporate_licenses() ───
CREATE OR REPLACE FUNCTION public.get_corporate_licenses()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('name',license_name,'number',license_number,'issuer',issuer,'expiry',expiry_date,'status',status)),'[]'::jsonb))
FROM corporate_licenses ORDER BY expiry_date ASC); END; $function$;

-- ─── public.get_tier_pricing() ───
CREATE OR REPLACE FUNCTION public.get_tier_pricing()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_ctx JSONB;
  v_rows JSONB;
BEGIN
  -- Owner / admin bisa lihat semua (termasuk non-active); selainnya hanya active.
  v_ctx := get_current_user_context();
  IF v_ctx IS NOT NULL AND (v_ctx->>'is_owner')::BOOLEAN THEN
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'tier', tier, 'nama', nama, 'harga_idr', harga_idr, 'target_karyawan', target_karyawan,
      'industry_modules', industry_modules, 'support', support, 'update_policy', update_policy,
      'fitur', fitur, 'is_active', is_active) ORDER BY tier), '[]'::jsonb)
    INTO v_rows FROM tier_pricing;
  ELSE
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'tier', tier, 'nama', nama, 'harga_idr', harga_idr, 'target_karyawan', target_karyawan,
      'industry_modules', industry_modules, 'support', support, 'update_policy', update_policy,
      'fitur', fitur) ORDER BY tier), '[]'::jsonb)
    INTO v_rows FROM tier_pricing WHERE is_active = true;
  END IF;

  RETURN jsonb_build_object('ok', true, 'data', v_rows);
END;
$function$;

-- GRANT asli (proacl sebelum apply):
--   public.activate_license(text): {postgres=X/postgres,service_role=X/postgres}
--   public.generate_license(text,integer,text): {postgres=X/postgres,service_role=X/postgres}
--   public.validate_license(text): {postgres=X/postgres,service_role=X/postgres}
--   public.billing_module_enabled(text,text): {postgres=X/postgres,service_role=X/postgres}
--   public.check_module_entitlement(text,text): {postgres=X/postgres,service_role=X/postgres}
--   public.get_bu_tier(text): {postgres=X/postgres,service_role=X/postgres}
--   public.get_corporate_licenses(): {postgres=X/postgres,service_role=X/postgres}
--   public.get_tier_pricing(): {postgres=X/postgres,service_role=X/postgres}
-- Semua 8: postgres + service_role. Tidak ada grant authenticated/anon.
REVOKE ALL ON FUNCTION public.activate_license(text), public.generate_license(text,integer,text), public.validate_license(text), public.billing_module_enabled(text,text), public.check_module_entitlement(text,text), public.get_bu_tier(text), public.get_corporate_licenses(), public.get_tier_pricing() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.activate_license(text) TO service_role;
GRANT EXECUTE ON FUNCTION public.generate_license(text,integer,text) TO service_role;
GRANT EXECUTE ON FUNCTION public.validate_license(text) TO service_role;
GRANT EXECUTE ON FUNCTION public.billing_module_enabled(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION public.check_module_entitlement(text,text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_bu_tier(text) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_corporate_licenses() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_tier_pricing() TO service_role;
