-- Fix RPC column mismatches found during admin audit.

-- 1. get_incentives: align with incentives table columns.
CREATE OR REPLACE FUNCTION public.get_incentives(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', i.id,
        'nrp', i.nrp,
        'period', i.period,
        'type', i.status,
        'amount', i.final_amount,
        'detail', 'Base: ' || COALESCE(i.base_amount,0) || ' | KPI factor: ' || COALESCE(i.kpi_factor,0) || ' | Team factor: ' || COALESCE(i.team_factor,0),
        'created_at', i.created_at
      ) ORDER BY i.created_at DESC
    ), '[]'::jsonb))
    FROM incentives i
    WHERE i.nrp = p_nrp
    LIMIT 50
  );
END;
$function$;

-- 2. get_workforce_planning: employment_type -> status_kerja_internal.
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
    'pkwt_count', (SELECT COUNT(*) FROM employees_master WHERE is_active=true AND status_kerja_internal='PKWT'),
    'avg_kpi', (SELECT COALESCE(AVG(kpi_score),0) FROM hr_performance WHERE period=to_char(NOW(), 'YYYY-MM')),
    'division_breakdown', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'division', division, 'count', cnt)), '[]'::jsonb)
      FROM (SELECT division, COUNT(*) AS cnt FROM employees_master WHERE is_active=true GROUP BY division ORDER BY cnt DESC) sub
    )
  );
END;
$function$;

-- 3. get_turnover_prediction: p.period -> p.periode.
CREATE OR REPLACE FUNCTION public.get_turnover_prediction()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,
    'risk_score',GREATEST(100-COALESCE(p.kpi_score,50)-COALESCE(t.days_present,25)*2,0),
    'factors',jsonb_build_array(CASE WHEN COALESCE(p.kpi_score,100)<70 THEN 'KPI rendah' ELSE 'OK' END,
      CASE WHEN COALESCE(t.days_present,25)<20 THEN 'Absensi rendah' ELSE 'OK' END))
  ORDER BY GREATEST(100-COALESCE(p.kpi_score,50)-COALESCE(t.days_present,25)*2,0) DESC),'[]'::jsonb))
FROM employees_master e
LEFT JOIN hr_performance p ON p.nrp=e.nrp AND p.periode=(SELECT MAX(periode) FROM hr_performance)
LEFT JOIN (SELECT nrp,COUNT(*) as days_present FROM hr_attendance WHERE status_hadir='Hadir' AND date>=date_trunc('month',NOW()) GROUP BY nrp) t ON t.nrp=e.nrp
WHERE e.status_kerja='Aktif' LIMIT 10); END; $function$;

-- 4. admin_get_learning: list all learning records for admin.
CREATE OR REPLACE FUNCTION public.admin_get_learning()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code IN ('admin_pusat','admin_hrd')) AND NOT authz_is_owner() THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object(
      'nrp', hl.nrp,
      'nama', COALESCE(em.nama, hl.nrp),
      'program', hl.title,
      'category', hl.type,
      'progress', hl.score,
      'status', hl.status
    ) ORDER BY hl.created_at DESC
  ), '[]'::jsonb))
  FROM hr_learning hl
  LEFT JOIN employees_master em ON em.nrp = hl.nrp
  LIMIT 200);
END;
$function$;