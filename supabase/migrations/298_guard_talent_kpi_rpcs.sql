-- ============================================================
-- 298_guard_talent_kpi_rpcs.sql
-- ============================================================
-- Description: C-P1-03 A batch 5 (Talent & Performance) — tambah admin guard
--              ke admin_get_kpi_by_division() dan admin_get_kpi_overview()
--              yang sebelumnya tanpa guard. Konsisten dengan halaman Kpi:
--              admin_pusat + admin_hrd + admin_finance + admin_operasional
--              + owner bypass.
--              Fungsi lain batch ini (admin_get_badges, admin_get_kpi_trend,
--              admin_get_low_performers, admin_get_okr, admin_get_top_performers)
--              sudah punya guard — tidak diubah.
-- Dependencies: 263 (authz_is_owner, authz_current_nrp).
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_get_kpi_by_division()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (
    SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.avg_kpi DESC), '[]'::jsonb)
    FROM (
      SELECT
        COALESCE(e.divisi, 'Unknown') AS divisi,
        COALESCE(e.business_unit, 'HQ') AS business_unit,
        COUNT(DISTINCT e.nrp) AS headcount,
        ROUND(COALESCE(AVG(p.kpi_score), 0), 1) AS avg_kpi,
        COUNT(DISTINCT CASE WHEN p.kpi_score >= 80 THEN e.nrp END) AS high_performers,
        COUNT(DISTINCT CASE WHEN p.kpi_score < 60 THEN e.nrp END) AS low_performers
      FROM employees_master e
      LEFT JOIN hr_performance p ON p.nrp = e.nrp
      WHERE e.status_kerja = 'Aktif'
      GROUP BY e.divisi, e.business_unit
      ORDER BY AVG(p.kpi_score) DESC NULLS LAST
    ) sub
  );
END; $function$;

CREATE OR REPLACE FUNCTION public.admin_get_kpi_overview()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd','admin_finance','admin_operasional')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'total_employees', (SELECT COUNT(*) FROM employees_master WHERE status_kerja = 'Aktif'),
    'avg_kpi', COALESCE((SELECT ROUND(AVG(kpi_score), 1) FROM hr_performance), 0),
    'high_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 80),
    'low_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score < 60),
    'medium_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 60 AND kpi_score < 80),
    'total_records', (SELECT COUNT(*) FROM hr_performance),
    'latest_period', COALESCE((SELECT periode FROM hr_performance ORDER BY created_at DESC LIMIT 1), '-')
  );
END; $function$;

REVOKE ALL ON FUNCTION public.admin_get_kpi_by_division() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_by_division() TO authenticated, service_role;
REVOKE ALL ON FUNCTION public.admin_get_kpi_overview() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_get_kpi_overview() TO authenticated, service_role;

SELECT 1 AS migration_298_ok;