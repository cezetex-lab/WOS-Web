-- ============================================================
-- 310_worker_role_page_access.sql
-- ============================================================
-- Description: Tambah baris role_page_access untuk role 'worker' agar
--              get_enabled_modules() (migrasi 308) hanya mengembalikan
--              modul /worker/* untuk pekerja. Sebelumnya worker tidak
--              punya baris → fallback "izinkan semua" → modul admin/
--              dashboard/owner ikut muncul di daftar enabled (meski
--              RoleGuard memblokir entry, route DynamicRoutes tetap
--              merender halaman admin yang tidak memanggil useAdminAuth).
-- Dependencies: 308.
--
-- SUPERSEDED (2026-12-11): tabel role_page_access DROP di migrasi 346 dan
-- filter role di get_enabled_modules dicabut di 347. Migrasi ini tetap
-- dipertahankan agar replay chain lama tidak putus, tetapi menjadi NO-OP
-- bila tabelnya sudah tidak ada (urutan apply di live: 346/347 lebih dulu).
-- ============================================================

DO $guard$
BEGIN
  IF to_regclass('public.role_page_access') IS NULL THEN
    RAISE NOTICE '310: role_page_access tidak ada (superseded oleh 346) — no-op.';
    RETURN;
  END IF;

  -- Fix sequence drift (role_page_access_id_seq stuck after DB restore).
  IF to_regclass('public.role_page_access_id_seq') IS NOT NULL THEN
    EXECUTE 'SELECT setval(''role_page_access_id_seq'', GREATEST((SELECT COALESCE(max(id), 1) FROM public.role_page_access), 1))';
  END IF;

  INSERT INTO public.role_page_access (role_code, page_pattern, can_access, can_action)
  VALUES
    ('worker', '/worker/*', true, true),
    ('worker', '/worker',   true, true)
  ON CONFLICT DO NOTHING;

  -- Catch-all deny untuk area yang tidak boleh diakses pekerja (defense-in-depth;
  -- filter 308 hanya mengizinkan bila ada baris can_access=true yang cocok).
  INSERT INTO public.role_page_access (role_code, page_pattern, can_access, can_action)
  VALUES
    ('worker', '/admin/*',     false, false),
    ('worker', '/dashboard/*', false, false),
    ('worker', '/owner/*',     false, false)
  ON CONFLICT DO NOTHING;

  RAISE NOTICE '310: baris role_page_access worker dipastikan ada.';
END
$guard$;

SELECT 1 AS migration_310_ok;
