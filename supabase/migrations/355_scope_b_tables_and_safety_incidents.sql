-- 355_scope_b_tables_and_safety_incidents.sql
-- P2-F14-BQ B (scope-by-NRP): tutup kebocoran direct-PostgREST pada 3 tabel
-- yang sebelumnya USING (true), dan scope get_safety_incidents agar worker
-- tidak bisa membaca insiden user lain dengan p_nrp NULL.
--
-- 1) fatigue_data, simper_data, safety_incidents: RLS SELECT dibatasi ke
--    pemilik (nrp/reporter_nrp) atau admin (employee.view_all), mengikuti
--    pola harvest_records/transport_dispatch (migrasi 282).
-- 2) get_safety_incidents: p_nrp diabaikan untuk non-admin; worker hanya
--    melihat insiden miliknya.

-- fatigue_data
DROP POLICY IF EXISTS all_service ON public.fatigue_data;
DROP POLICY IF EXISTS select_auth ON public.fatigue_data;
CREATE POLICY rls_fatigue_data_select ON public.fatigue_data
  FOR SELECT USING (nrp = authz_current_nrp() OR authz_check_admin('employee.view_all'));
CREATE POLICY rls_fatigue_data_write ON public.fatigue_data
  FOR ALL USING (authz_check_admin('employee.view_all'))
  WITH CHECK (authz_check_admin('employee.view_all'));

-- simper_data
DROP POLICY IF EXISTS all_service ON public.simper_data;
DROP POLICY IF EXISTS select_auth ON public.simper_data;
CREATE POLICY rls_simper_data_select ON public.simper_data
  FOR SELECT USING (nrp = authz_current_nrp() OR authz_check_admin('employee.view_all'));
CREATE POLICY rls_simper_data_write ON public.simper_data
  FOR ALL USING (authz_check_admin('employee.view_all'))
  WITH CHECK (authz_check_admin('employee.view_all'));

-- safety_incidents
DROP POLICY IF EXISTS all_service ON public.safety_incidents;
DROP POLICY IF EXISTS select_auth ON public.safety_incidents;
CREATE POLICY rls_safety_incidents_select ON public.safety_incidents
  FOR SELECT USING (reporter_nrp = authz_current_nrp() OR authz_check_admin('employee.view_all'));
CREATE POLICY rls_safety_incidents_write ON public.safety_incidents
  FOR ALL USING (authz_check_admin('employee.view_all'))
  WITH CHECK (authz_check_admin('employee.view_all'));

-- get_safety_incidents: scope by caller
CREATE OR REPLACE FUNCTION public.get_safety_incidents(p_nrp text DEFAULT NULL::text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
BEGIN
  RETURN jsonb_build_object('ok', true, 'data', COALESCE((
    SELECT jsonb_agg(sub)
    FROM (
      SELECT jsonb_build_object(
        'id', si.id, 'date', si.incident_date, 'zone', si.zone,
        'type', si.incident_type, 'severity', si.severity,
        'description', si.description, 'reporter', si.reporter_nrp,
        'status', si.status, 'action_taken', si.action_taken
      ) as sub
      FROM safety_incidents si
      WHERE (CASE WHEN v_is_admin THEN (p_nrp IS NULL OR si.reporter_nrp = p_nrp)
                  ELSE si.reporter_nrp = v_nrp END)
      ORDER BY si.incident_date DESC
    ) t
  ), '[]'::jsonb));
END;
$function$;
