-- ============================================================
-- 300_guard_admin_change_password.sql
-- ============================================================
-- Description: C-P1-03 A batch 8 (System) — tambah admin guard ke
--              admin_change_password() yang sebelumnya tanpa guard
--              (hanya cek password lama). Konsisten dengan halaman Settings:
--              admin_pusat + owner bypass.
--              Fungsi lain batch ini (admin_get_feature_flags,
--              admin_set_feature_flag, admin_reset_worker_password)
--              sudah punya guard — tidak diubah.
-- Dependencies: 263 (authz_is_owner, authz_current_nrp).
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_change_password(p_old_password text, p_new_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_stored TEXT;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  -- Check settings table first, fallback to hardcoded
  SELECT value INTO v_stored FROM settings WHERE key = 'admin_password';
  IF v_stored IS NULL THEN v_stored := 'Admin123'; END IF;

  -- Cek password lama
  IF p_old_password != v_stored THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password lama salah');
  END IF;

  -- Validasi password baru
  IF length(p_new_password) < 8 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Password baru minimal 8 karakter');
  END IF;

  -- Update di settings (simpan sebagai plain untuk admin)
  INSERT INTO settings (key, value) VALUES ('admin_password', p_new_password)
  ON CONFLICT (key) DO UPDATE SET value = p_new_password;

  -- Log
  INSERT INTO audit_log (actor, action, detail) VALUES ('admin', 'CHANGE_PASSWORD', 'Admin changed password');

  RETURN jsonb_build_object('ok', true, 'msg', 'Password berhasil diubah. Gunakan password baru untuk login selanjutnya.');
END;
$function$;

REVOKE ALL ON FUNCTION public.admin_change_password(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_change_password(text, text) TO authenticated, service_role;

SELECT 1 AS migration_300_ok;