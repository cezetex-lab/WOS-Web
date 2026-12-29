-- ============================================================
-- 380_admin_update_emergency_contact.sql
-- ============================================================
-- Description:
--   - RPC admin_update_emergency_contact(p_code, p_contact): admin
--     mengisi/mengosongkan kontak darurat internal perusahaan pada
--     emergency_procedures.contact. Nilai kosong menjadi NULL; tidak ada
--     nomor contoh/karangan yang di-seed.
--   - Gate: authz_check_admin('employee.view_all') (sama dengan policy RLS
--     rls_emergency_procedures_write). Worker dan tanpa JWT ditolak 42501.
-- Rollback: supabase/migrations/rollback/380_rollback.sql
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_update_emergency_contact(p_code text, p_contact text)
 RETURNS jsonb
 LANGUAGE plpgsql
 VOLATILE
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_code text := NULLIF(btrim(COALESCE(p_code, '')), '');
  v_contact text := NULLIF(btrim(COALESCE(p_contact, '')), '');
  v_row public.emergency_procedures%ROWTYPE;
BEGIN
  IF NOT public.authz_check_admin('employee.view_all') THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  IF v_code IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Kode prosedur wajib diisi.');
  END IF;

  UPDATE public.emergency_procedures
     SET contact = v_contact
   WHERE code = v_code
   RETURNING * INTO v_row;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Prosedur darurat tidak ditemukan.');
  END IF;

  RETURN jsonb_build_object(
    'ok', TRUE,
    'code', v_row.code,
    'contact', v_row.contact
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.admin_update_emergency_contact(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_update_emergency_contact(text, text) TO postgres, authenticated, service_role;

SELECT 1 AS migration_380_ok;
