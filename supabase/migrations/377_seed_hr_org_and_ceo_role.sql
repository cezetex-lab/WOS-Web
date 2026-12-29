-- ============================================================
-- 377_seed_hr_org_and_ceo_role.sql
-- ============================================================
-- Description:
--   1. Isi public.hr_org (sebelumnya 0 baris) dengan hierarki 17 karyawan:
--        NRP001 (CEO) root
--        NRP100 (Admin Pusat) -> NRP001
--        NRP101..106 (Admin HRD/Finance/Operasional/Mining/Mill/Estate) -> NRP100
--        NRP002, NRP010 (HRD) -> NRP101
--        NRP003..005 (MINING) -> NRP104
--        NRP006, NRP007 (ESTATE) -> NRP106
--        NRP008, NRP009 (MILL) -> NRP105
--      Idempoten: ON CONFLICT (nrp) DO UPDATE.
--   2. P1-F14-J: rename role NRP001 dari admin_pusat ke ceo (role_level tetap 5).
--      - role_codes: insert ceo (is_active=true)
--      - admin_roles: insert ceo (global, permissions ["*"], can_manage_users=true)
--      - role_permission_sets: salin 4 set milik admin_pusat ke ceo
--      - user_roles NRP001: role='ceo' (role_level=5)
--      - user_role_assignments NRP001: hapus baris transisi admin_pusat (262),
--        insert ceo/ENTERPRISE/BU04/is_primary=TRUE
--      - gate fungsi DB yang memeriksa literal 'admin_pusat' atau LIKE 'admin\_%'
--        ditambah 'ceo'; signature/attributes/ACL dipertahankan (CREATE OR REPLACE
--        lewat pg_get_functiondef dengan penggantian teks terbatas)
--      - policy auth_testing_override: tambah ceo
-- Dependencies: 261 (role_codes), 262 (assignment transisi), 336/337 (gate admin),
--               376 (migrasi terakhir).
-- Rollback: supabase/migrations/rollback/377_rollback.sql
-- ============================================================

-- ---------------------------------------------------------------------------
-- 1. Seed hierarki organisasi
-- ---------------------------------------------------------------------------
INSERT INTO public.hr_org (nrp, atasan_nrp, status, effective_from, effective_to)
VALUES
  ('NRP001', NULL,     'ACTIVE', CURRENT_DATE, NULL),
  ('NRP100', 'NRP001', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP101', 'NRP100', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP102', 'NRP100', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP103', 'NRP100', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP104', 'NRP100', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP105', 'NRP100', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP106', 'NRP100', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP002', 'NRP101', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP010', 'NRP101', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP003', 'NRP104', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP004', 'NRP104', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP005', 'NRP104', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP006', 'NRP106', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP007', 'NRP106', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP008', 'NRP105', 'ACTIVE', CURRENT_DATE, NULL),
  ('NRP009', 'NRP105', 'ACTIVE', CURRENT_DATE, NULL)
ON CONFLICT (nrp) DO UPDATE
  SET atasan_nrp     = EXCLUDED.atasan_nrp,
      status         = EXCLUDED.status,
      effective_from = COALESCE(public.hr_org.effective_from, EXCLUDED.effective_from),
      effective_to   = NULL,
      updated_at     = CURRENT_TIMESTAMP;

-- ---------------------------------------------------------------------------
-- 2. Role ceo (P1-F14-J)
-- ---------------------------------------------------------------------------
INSERT INTO public.role_codes (code, is_active, catatan)
VALUES ('ceo', true, 'P1-F14-J: role definitif NRP001 (CEO), setara admin_pusat untuk gate admin')
ON CONFLICT (code) DO UPDATE
  SET is_active = EXCLUDED.is_active,
      catatan   = EXCLUDED.catatan;

INSERT INTO public.admin_roles
  (id, role_code, role_name, scope_type, scope_id, permissions, can_manage_users, can_manage_modules, is_active, created_by)
SELECT COALESCE(MAX(id), 0) + 1,
       'ceo', 'CEO', 'global', NULL, '["*"]'::jsonb, true, false, true, 'migration:377'
FROM public.admin_roles
ON CONFLICT (role_code) DO UPDATE
  SET role_name          = EXCLUDED.role_name,
      scope_type         = EXCLUDED.scope_type,
      scope_id           = EXCLUDED.scope_id,
      permissions        = EXCLUDED.permissions,
      can_manage_users   = EXCLUDED.can_manage_users,
      can_manage_modules = EXCLUDED.can_manage_modules,
      is_active          = EXCLUDED.is_active;

-- Sequence admin_roles_id_seq live tertinggal di 1 padahal max(id)=7; sinkronkan
-- agar insert berikutnya tidak menabrak PK.
SELECT setval('public.admin_roles_id_seq', GREATEST((SELECT MAX(id) FROM public.admin_roles), 1), true);

INSERT INTO public.role_permission_sets (role_code, permission_set)
SELECT 'ceo', permission_set
FROM public.role_permission_sets
WHERE role_code = 'admin_pusat'
ON CONFLICT (role_code, permission_set) DO NOTHING;

-- Assignment transisi 262 (admin_pusat) diganti assignment definitif ceo.
DELETE FROM public.user_role_assignments
WHERE nrp = 'NRP001' AND role_code = 'admin_pusat';

INSERT INTO public.user_role_assignments
  (nrp, role_code, scope_type, scope_bu_id, is_primary, assigned_by)
VALUES
  ('NRP001', 'ceo', 'ENTERPRISE', 'BU04', TRUE, 'migration:377')
ON CONFLICT (nrp, role_code, scope_type, scope_bu_id) DO UPDATE
  SET is_primary  = TRUE,
      assigned_by = EXCLUDED.assigned_by;

UPDATE public.user_roles
SET role = 'ceo', role_level = 5
WHERE nrp = 'NRP001';

-- ---------------------------------------------------------------------------
-- 3. Gate fungsi DB: terima ceo selain admin_pusat / admin_*.
--    Memakai pg_get_functiondef + replace terbatas; atribut fungsi (language,
--    volatility, security definer, search_path) dan ACL/owner tidak berubah.
-- ---------------------------------------------------------------------------
DO $mig$
DECLARE
  r record;
  v_def text;
  v_new text;
  v_count int := 0;
BEGIN
  FOR r IN
    SELECT p.oid, p.proname, p.prosrc
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public' AND p.prokind = 'f'
      AND (p.prosrc LIKE '%''admin_pusat''%'
           OR p.prosrc LIKE '%role LIKE%'
           OR p.prosrc LIKE '%role_code LIKE%'
           OR p.prosrc LIKE '%NOT LIKE%')
  LOOP
    v_def := pg_get_functiondef(r.oid);
    v_new := v_def;

    IF position($q$'ceo'$q$ IN v_new) = 0 THEN
      IF r.proname = 'is_admin_or_owner' THEN
        v_new := replace(v_new,
          $q$ura.role_code LIKE 'admin\_%'$q$,
          $q$(ura.role_code LIKE 'admin\_%' OR ura.role_code = 'ceo')$q$);
      ELSIF r.proname = 'generate_admin_otp' THEN
        v_new := replace(v_new,
          $q$a.role_code LIKE 'admin\_%'$q$,
          $q$(a.role_code LIKE 'admin\_%' OR a.role_code = 'ceo')$q$);
        v_new := replace(v_new,
          $q$ur.role LIKE 'admin\_%'$q$,
          $q$(ur.role LIKE 'admin\_%' OR ur.role = 'ceo')$q$);
      ELSIF r.proname = 'owner_get_admin_accounts' THEN
        v_new := replace(v_new,
          $q$ur.role LIKE 'admin\_%'$q$,
          $q$(ur.role LIKE 'admin\_%' OR ur.role = 'ceo')$q$);
      ELSIF r.proname NOT IN ('admin_set_employee_role', 'owner_assign_admin_user') THEN
        v_new := replace(v_new,
          $q$role_code LIKE 'admin\_%'$q$,
          $q$(role_code LIKE 'admin\_%' OR role_code = 'ceo')$q$);
      END IF;

      -- Daftar peran: tambahkan ceo di depan admin_pusat.
      v_new := replace(v_new,
        $q$role_code IN ('admin_pusat'$q$,
        $q$role_code IN ('ceo', 'admin_pusat'$q$);
      -- Peran tunggal: jadikan IN.
      v_new := replace(v_new,
        $q$role_code = 'admin_pusat'$q$,
        $q$role_code IN ('admin_pusat', 'ceo')$q$);
      -- get_industry_admin_stats: v_role != 'admin_pusat'.
      v_new := replace(v_new,
        $q$v_role != 'admin_pusat'$q$,
        $q$v_role NOT IN ('admin_pusat', 'ceo')$q$);
    END IF;

    -- admin_set_employee_role: whitelist ceo, buang admin_produksi mati, level 5.
    IF r.proname = 'admin_set_employee_role' THEN
      v_new := replace(v_new,
        $q$'admin_produksi','admin_operasional'$q$,
        $q$'ceo','admin_operasional'$q$);
      v_new := replace(v_new,
        $q$WHEN p_role IN ('owner','director') THEN 5$q$,
        $q$WHEN p_role IN ('owner','director','ceo') THEN 5$q$);
    END IF;

    -- owner_assign_admin_user: ceo level 5.
    IF r.proname = 'owner_assign_admin_user'
       AND position($q$WHEN p_role_code = 'ceo' THEN 5$q$ IN v_new) = 0 THEN
      v_new := replace(v_new,
        $q$WHEN p_role_code LIKE 'admin\_%' THEN 3$q$,
        $q$WHEN p_role_code = 'ceo' THEN 5 WHEN p_role_code LIKE 'admin\_%' THEN 3$q$);
    END IF;

    -- verify_admin_otp_core: terima ceo pada cek role admin.
    IF r.proname = 'verify_admin_otp_core'
       AND position($q$AND COALESCE(v_assign_role, v_role.role) <> 'ceo'$q$ IN v_new) = 0 THEN
      v_new := replace(v_new,
        $q$AND COALESCE(v_assign_role, v_role.role) NOT LIKE 'admin\_%')) THEN$q$,
        $q$AND COALESCE(v_assign_role, v_role.role) NOT LIKE 'admin\_%' AND COALESCE(v_assign_role, v_role.role) <> 'ceo')) THEN$q$);
    END IF;

    IF v_new <> v_def THEN
      EXECUTE v_new;
      v_count := v_count + 1;
    END IF;
  END LOOP;

  IF EXISTS (
    SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public' AND p.prokind = 'f'
      AND p.prosrc LIKE '%''admin_pusat''%'
      AND p.prosrc NOT LIKE '%''ceo''%'
  ) THEN
    RAISE EXCEPTION '377: masih ada fungsi dengan literal admin_pusat tanpa ceo';
  END IF;

  RAISE NOTICE '377: % fungsi DB diperbarui untuk menerima ceo', v_count;
END
$mig$;

-- ---------------------------------------------------------------------------
-- 4. Policy auth_testing_override: tambahkan ceo.
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS owner_only_testing_override ON public.auth_testing_override;
CREATE POLICY owner_only_testing_override ON public.auth_testing_override
  FOR ALL
  TO public
  USING (
    auth.uid() IS NOT NULL
    AND EXISTS (
      SELECT 1
      FROM admin_roles ar
      JOIN user_role_assignments ura ON ura.role_code = ar.role_code
      WHERE ura.nrp = (SELECT nrp FROM employees_core WHERE auth_id = auth.uid())
        AND ar.role_code = ANY (ARRAY['admin_pusat'::text, 'ceo'::text, 'owner'::text])
    )
  );

SELECT 1 AS migration_377_ok;
