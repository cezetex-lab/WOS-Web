-- ============================================================
-- Rollback 377 — membatalkan seed hr_org dan role ceo (P1-F14-J).
-- Jalankan lewat wrapper: node supabase/scripts/apply-migration.mjs 377_rollback.sql --apply
-- (salin dulu ke supabase/migrations bila wrapper mencari di folder itu).
-- ============================================================

-- 1. Kembalikan NRP001 ke role transisi admin_pusat.
DELETE FROM public.user_role_assignments
WHERE nrp = 'NRP001' AND role_code = 'ceo';

INSERT INTO public.user_role_assignments
  (nrp, role_code, scope_type, scope_bu_id, is_primary, assigned_by)
VALUES
  ('NRP001', 'admin_pusat', 'ENTERPRISE', 'BU04', FALSE, 'migration:262')
ON CONFLICT (nrp, role_code, scope_type, scope_bu_id) DO UPDATE
  SET is_primary  = FALSE,
      assigned_by = 'migration:262';

UPDATE public.user_roles
SET role = 'admin_pusat', role_level = 5
WHERE nrp = 'NRP001';

DELETE FROM public.role_permission_sets WHERE role_code = 'ceo';
DELETE FROM public.admin_roles WHERE role_code = 'ceo';
SELECT setval('public.admin_roles_id_seq', GREATEST((SELECT MAX(id) FROM public.admin_roles), 1), true);
DELETE FROM public.role_codes WHERE code = 'ceo';

-- 2. Hapus seed hr_org (pre-377: 0 baris).
DELETE FROM public.hr_org
WHERE nrp IN (
  'NRP001','NRP100','NRP101','NRP102','NRP103','NRP104','NRP105','NRP106',
  'NRP002','NRP010','NRP003','NRP004','NRP005','NRP006','NRP007','NRP008','NRP009'
);

-- 3. Kembalikan gate fungsi DB (hapus penerimaan ceo).
DO $mig$
DECLARE
  r record;
  v_def text;
  v_new text;
BEGIN
  FOR r IN
    SELECT p.oid, p.prosrc
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public' AND p.prokind = 'f'
      AND (p.prosrc LIKE '%''ceo''%')
  LOOP
    v_def := pg_get_functiondef(r.oid);
    v_new := v_def;

    v_new := replace(v_new,
      $q$(ura.role_code LIKE 'admin\_%' OR ura.role_code = 'ceo')$q$,
      $q$ura.role_code LIKE 'admin\_%'$q$);
    v_new := replace(v_new,
      $q$(a.role_code LIKE 'admin\_%' OR a.role_code = 'ceo')$q$,
      $q$a.role_code LIKE 'admin\_%'$q$);
    v_new := replace(v_new,
      $q$(ur.role LIKE 'admin\_%' OR ur.role = 'ceo')$q$,
      $q$ur.role LIKE 'admin\_%'$q$);
    v_new := replace(v_new,
      $q$(role_code LIKE 'admin\_%' OR role_code = 'ceo')$q$,
      $q$role_code LIKE 'admin\_%'$q$);

    v_new := replace(v_new,
      $q$role_code IN ('ceo', 'admin_pusat'$q$,
      $q$role_code IN ('admin_pusat'$q$);
    v_new := replace(v_new,
      $q$role_code IN ('admin_pusat', 'ceo')$q$,
      $q$role_code = 'admin_pusat'$q$);
    v_new := replace(v_new,
      $q$v_role NOT IN ('admin_pusat', 'ceo')$q$,
      $q$v_role != 'admin_pusat'$q$);

    v_new := replace(v_new,
      $q$'admin_finance','ceo','admin_operasional'$q$,
      $q$'admin_finance','admin_produksi','admin_operasional'$q$);
    v_new := replace(v_new,
      $q$WHEN p_role IN ('owner','director','ceo') THEN 5$q$,
      $q$WHEN p_role IN ('owner','director') THEN 5$q$);
    v_new := replace(v_new,
      $q$WHEN p_role_code = 'ceo' THEN 5 WHEN p_role_code LIKE 'admin\_%' THEN 3$q$,
      $q$WHEN p_role_code LIKE 'admin\_%' THEN 3$q$);
    v_new := replace(v_new,
      $q$AND COALESCE(v_assign_role, v_role.role) NOT LIKE 'admin\_%' AND COALESCE(v_assign_role, v_role.role) <> 'ceo')) THEN$q$,
      $q$AND COALESCE(v_assign_role, v_role.role) NOT LIKE 'admin\_%')) THEN$q$);

    IF v_new <> v_def THEN
      EXECUTE v_new;
    END IF;
  END LOOP;
END
$mig$;

-- 4. Kembalikan policy auth_testing_override tanpa ceo.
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
        AND ar.role_code = ANY (ARRAY['admin_pusat'::text, 'owner'::text])
    )
  );

SELECT 1 AS migration_377_rollback_ok;
