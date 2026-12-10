-- 315: align admin_get_kpi_overview field names with frontend (Kpi.tsx)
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
    'avg_score', COALESCE((SELECT ROUND(AVG(kpi_score), 1) FROM hr_performance), 0),
    'high_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 80),
    'low_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score < 60),
    'medium_performers', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 60 AND kpi_score < 80),
    'excellent_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 90),
    'good_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 75 AND kpi_score < 90),
    'improve_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score >= 60 AND kpi_score < 75),
    'risk_count', (SELECT COUNT(*) FROM hr_performance WHERE kpi_score < 60),
    'total_records', (SELECT COUNT(*) FROM hr_performance),
    'total_evaluated', (SELECT COUNT(DISTINCT nrp) FROM hr_performance),
    'latest_period', COALESCE((SELECT periode FROM hr_performance ORDER BY created_at DESC LIMIT 1), '-')
  );
END; $function$;