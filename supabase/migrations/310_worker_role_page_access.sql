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
-- ============================================================

-- Fix sequence drift (role_page_access_id_seq stuck after DB restore).
SELECT setval('role_page_access_id_seq', GREATEST((SELECT max(id) FROM public.role_page_access), 1));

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

SELECT 1 AS migration_310_ok;