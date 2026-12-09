-- ============================================================
-- 296_guard_asset_checkout_checkin.sql
-- ============================================================
-- Description: C-P1-03 A batch 2 (Assets) — tambah admin guard ke
--              checkout_asset() dan checkin_asset() yang sebelumnya tanpa guard.
--              Konsisten dengan AssetManagement page: admin_pusat + admin_operasional
--              + owner bypass.
-- Dependencies: 263 (authz_is_owner, authz_current_nrp).
-- ============================================================

CREATE OR REPLACE FUNCTION public.checkout_asset(p_asset_id text, p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  UPDATE assets SET status='ASSIGNED', assigned_to=p_nrp WHERE id=p_asset_id AND status='AVAILABLE';
  IF NOT FOUND THEN RETURN jsonb_build_object('ok',false,'msg','Aset tidak tersedia.'); END IF;
  INSERT INTO asset_assignments(asset_id,nrp,checkout_date,condition_out) VALUES(p_asset_id,p_nrp,CURRENT_DATE,'GOOD');
  RETURN jsonb_build_object('ok',true,'msg','Aset di-checkout.');
END; $function$;

CREATE OR REPLACE FUNCTION public.checkin_asset(p_asset_id text, p_condition text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  UPDATE assets SET status='AVAILABLE', assigned_to=NULL WHERE id=p_asset_id;
  UPDATE asset_assignments SET checkin_date=CURRENT_DATE, condition_in=p_condition
    WHERE ctid IN (SELECT ctid FROM asset_assignments WHERE asset_id=p_asset_id AND checkin_date IS NULL ORDER BY checkout_date DESC LIMIT 1);
  RETURN jsonb_build_object('ok',true,'msg','Aset di-checkin.');
END; $function$;

REVOKE ALL ON FUNCTION public.checkout_asset(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.checkout_asset(text, text) TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.checkin_asset(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.checkin_asset(text, text) TO authenticated, service_role;

SELECT 1 AS migration_296_ok;