-- ============================================================
-- 295_guard_get_workforce_planning.sql
-- ============================================================
-- Description: C-P1-03 A batch 1 (Planning) — tambah admin guard ke
--              get_workforce_planning() yang sebelumnya tanpa guard.
--              Konsisten dengan admin_get_budget/admin_get_referrals:
--              admin_pusat + owner bypass.
-- Dependencies: 263 (authz_is_owner, authz_current_nrp).
-- ============================================================

CREATE OR REPLACE FUNCTION public.get_workforce_planning()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'total_active', (SELECT COUNT(*) FROM employees_master WHERE is_active=true),
    'pkwt_count', (SELECT COUNT(*) FROM employees_master WHERE is_active=true AND employment_type='PKWT'),
    'avg_kpi', (SELECT COALESCE(AVG(kpi_score),0) FROM hr_performance WHERE period=to_char(NOW(), 'YYYY-MM')),
    'division_breakdown', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'division', division, 'count', cnt)), '[]'::jsonb)
      FROM (SELECT division, COUNT(*) AS cnt FROM employees_master WHERE is_active=true GROUP BY division ORDER BY cnt DESC) sub
    )
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.get_workforce_planning() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_workforce_planning() TO authenticated, service_role;

SELECT 1 AS migration_295_ok;