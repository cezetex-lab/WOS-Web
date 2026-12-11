-- ============================================================================
-- 349 — P3-F14-BV: pindahkan LIMIT ke subquery pada 49 fungsi jsonb_agg
--
-- Pola lama: SELECT jsonb_build_object(..., jsonb_agg(...)) FROM sumber ... LIMIT n
--   LIMIT diterapkan pada HASIL agregat (selalu 1 baris) → tidak pernah memotong
--   data; payload bisa tumbuh tanpa batas. Pola baru (sama dengan migrasi 282):
--   FROM (SELECT ... FROM sumber [JOIN] [WHERE] [ORDER BY] LIMIT n) <alias>
--   sehingga LIMIT benar-benar membatasi baris yang diagregasi.
--
-- Scope: 49 fungsi non-admin + admin_get_learning. Dikecualikan karena SUDAH BENAR:
--   admin_get_payroll, admin_get_role_matrix (LIMIT 1 pada scalar subquery).
-- Return shape, signature, SECURITY DEFINER, SET search_path, dan ACL TIDAK berubah
--   (CREATE OR REPLACE mempertahankan oid + ACL). Gate authz di body tidak disentuh.
--
-- Pre-image byte-exact ada di .agents/logs/bv-preimage.json (gitignored).
-- Rollback: supabase/migrations/rollback/349_rollback.sql
-- P4: tanpa BEGIN/COMMIT — wrapper apply-migration.mjs memegang transaksi.
-- ============================================================================

-- ─── export_attendance (join) — LIMIT 1000 → subquery ───
CREATE OR REPLACE FUNCTION public.export_attendance(p_periode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,
  'headers','NRP;Nama;Tanggal;Status;Shift;Telat(mnt)',
  'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',a.nrp,'nama',a.nama,'date',a.date,
      'status_hadir',a.status_hadir,'shift',a.shift,'menit_terlambat',a.menit_terlambat) 
    ORDER BY a.nrp,a.date),'[]'::jsonb))
FROM (SELECT a.nrp, a.date, a.status_hadir, a.shift, a.menit_terlambat, e.nama
      FROM hr_attendance a LEFT JOIN employees_master e ON e.nrp=a.nrp
      WHERE (p_periode IS NULL OR TO_CHAR(a.date,'YYYY-MM')=p_periode)
      ORDER BY a.nrp, a.date LIMIT 1000) a); END;
$function$
;

-- ─── get_ai_tasks — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_ai_tasks()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'agent',agent_name,'type',task_type,'title',title,'status',status,'priority',priority)),'[]'::jsonb))
FROM (SELECT * FROM hr_ai_tasks ORDER BY created_at DESC LIMIT 20) hr_ai_tasks); END; $function$
;

-- ─── get_announcements — LIMIT 10 → subquery ───
CREATE OR REPLACE FUNCTION public.get_announcements()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'title',title,'message',message,'priority',priority,'target_audience',target_audience) ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM announcements ORDER BY created_at DESC LIMIT 10) announcements); END; $function$
;

-- ─── get_anomaly_details — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_anomaly_details()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'type',task_type,'title',title,'priority',priority,'status',status,'details',details_json,'created_at',created_at)
  ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM hr_ai_tasks ORDER BY created_at DESC LIMIT 20) hr_ai_tasks); END;
$function$
;

-- ─── get_audit_chain — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.get_audit_chain()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'actor',actor,'action',action,'log_hash',log_hash,'created_at',created_at) ORDER BY id DESC),'[]'::jsonb))
FROM (SELECT * FROM audit_chain ORDER BY id DESC LIMIT 50) audit_chain); END; $function$
;

-- ─── get_auto_healing_actions — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_auto_healing_actions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code LIKE 'admin_%') OR authz_is_owner()) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',id,'agent',agent_name,'type',task_type,'title',title,'status',status,'details',details_json)
      ORDER BY created_at DESC),'[]'::jsonb))
    FROM (SELECT * FROM hr_ai_tasks WHERE task_type IN ('AUTO_COACHING','AUTO_ENROLL','AUTO_REJECT') ORDER BY created_at DESC LIMIT 20) hr_ai_tasks);
END;
$function$
;

-- ─── get_badges_leaderboard (join) — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_badges_leaderboard()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',b.nrp,'nama',b.nama,'total_points',b.total_points) ORDER BY b.total_points DESC),'[]'::jsonb))
FROM (SELECT b.nrp, b.total_points, e.nama
      FROM (SELECT nrp,SUM(points) as total_points FROM badges GROUP BY nrp) b
      LEFT JOIN employees_master e ON e.nrp=b.nrp
      ORDER BY b.total_points DESC LIMIT 20) b); END; $function$
;

-- ─── get_benefit_catalog — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_benefit_catalog()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan'); END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('kode', kode_benefit, 'jenis', jenis_benefit, 'kategori', kategori, 'nilai_default', default_nilai)
    ORDER BY kode_benefit), '[]'::jsonb))
  FROM (SELECT * FROM hr_benefit_catalog ORDER BY kode_benefit LIMIT 20) hr_benefit_catalog);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_coaching_catalog — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_coaching_catalog()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan'); END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('code', type_code, 'type', coaching_type, 'topic', default_topic, 'duration', duration_minutes)
    ORDER BY type_code), '[]'::jsonb))
  FROM (SELECT * FROM hr_coaching_catalog ORDER BY type_code LIMIT 20) hr_coaching_catalog);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_compliance_catalog — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_compliance_catalog()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan'); END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('kode', kode_kategori, 'kategori', kategori, 'sub', sub_kategori)
    ORDER BY kode_kategori), '[]'::jsonb))
  FROM (SELECT * FROM hr_compliance_catalog ORDER BY kode_kategori LIMIT 20) hr_compliance_catalog);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_continuous_perf_team (join) — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_continuous_perf_team(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN p_nrp ELSE authz_current_nrp() END;
BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',p.nrp,'nama',p.nama,'periode',p.periode,'kpi_score',p.kpi_score)
    ORDER BY p.periode DESC),'[]'::jsonb))
  FROM (SELECT p.nrp, p.periode, p.kpi_score, e.nama
      FROM hr_performance p JOIN hr_org o ON o.nrp=p.nrp AND o.atasan_nrp=v_eff
      LEFT JOIN employees_master e ON e.nrp=p.nrp
      WHERE p.periode IS NOT NULL
      ORDER BY p.periode DESC LIMIT 20) p); END;
$function$
;

-- ─── get_document_types — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_document_types()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan'); END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('type', type, 'sub_type', sub_type) ORDER BY type), '[]'::jsonb))
  FROM (SELECT * FROM hr_document_types ORDER BY type LIMIT 20) hr_document_types);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_early_warning — LIMIT 10 → subquery ───
CREATE OR REPLACE FUNCTION public.get_early_warning()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'nrp',nrp,'category',category,'title',title,'message',message,'is_read',is_read,'created_at',created_at)
  ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM hr_notifications WHERE is_read=false ORDER BY created_at DESC LIMIT 10) hr_notifications); END;
$function$
;

-- ─── get_employee_documents — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_employee_documents(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('type',type,'sub_type',sub_type)),'[]'::jsonb))
FROM (SELECT * FROM hr_document_types LIMIT 20) hr_document_types); END; $function$
;

-- ─── get_equipment_util — LIMIT 30 → subquery ───
CREATE OR REPLACE FUNCTION public.get_equipment_util(p_machine text, p_from date, p_to date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('date',date,'machine_id',machine_id,'availability_pct',availability_pct,'fuel_liters',fuel_liters) ORDER BY date DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_equipment_util WHERE (p_machine IS NULL OR machine_id=p_machine) AND (p_from IS NULL OR date>=p_from) AND (p_to IS NULL OR date<=p_to) ORDER BY date DESC LIMIT 30) hr_equipment_util); END;
$function$
;

-- ─── get_exit_clearance — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_exit_clearance(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', ec.id, 'nrp', ec.nrp,
        'resign_date', ec.resign_date, 'last_work_date', ec.last_work_date,
        'status', ec.clearance_status, 'created_at', ec.created_at
      ) ORDER BY ec.id
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_exit_clearance ec
    WHERE (v_is_admin AND v_eff IS NULL) OR ec.nrp = v_eff ORDER BY ec.id LIMIT 20) ec
  );
END;
$function$
;

-- ─── get_flight_risk_list (join) — LIMIT 10 → subquery ───
CREATE OR REPLACE FUNCTION public.get_flight_risk_list()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
 BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,
      'kpi_score',e.kpi_score,'telat_count',e.telat_count)
    ORDER BY e.kpi_score ASC),'[]'::jsonb))
  FROM (SELECT em.nrp, em.nama, em.divisi,
      COALESCE(p.kpi_score,0) AS kpi_score,
      COALESCE(t.telat_count,0) AS telat_count
    FROM employees_master em
    LEFT JOIN hr_performance p ON p.nrp=em.nrp AND p.periode=(SELECT MAX(periode) FROM hr_performance)
    LEFT JOIN (SELECT nrp,COUNT(*) as telat_count FROM hr_attendance
      WHERE status_hadir='Telat' AND date>=date_trunc('month',NOW()) GROUP BY nrp) t ON t.nrp=em.nrp
    WHERE COALESCE(p.kpi_score,100)<70 OR COALESCE(t.telat_count,0)>5
    ORDER BY COALESCE(p.kpi_score,0) ASC LIMIT 10) e); END;$function$
;

-- ─── get_incentives — LIMIT 50 → subquery ───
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
    FROM (SELECT * FROM incentives i
    WHERE i.nrp = p_nrp ORDER BY i.created_at DESC LIMIT 50) i
  );
END;
$function$
;

-- ─── get_kpi_calc_log — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.get_kpi_calc_log()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'nrp',nrp,'periode',periode,'indicator',indicator,'realisasi',realisasi,'target',target,'final_score',final_score) ORDER BY created_at DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_kpi_calc_log ORDER BY created_at DESC LIMIT 50) hr_kpi_calc_log); END; $function$
;

-- ─── get_kpi_calc_log_all — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.get_kpi_calc_log_all()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',nrp,'periode',periode,'indicator',indicator,'realisasi',realisasi,'target',target,'final_score',final_score) ORDER BY created_at DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_kpi_calc_log ORDER BY created_at DESC LIMIT 50) hr_kpi_calc_log); END;
$function$
;

-- ─── get_learning_recommendations — LIMIT 5 → subquery ───
CREATE OR REPLACE FUNCTION public.get_learning_recommendations(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('title',title,'category',category)),'[]'::jsonb))
  FROM (SELECT * FROM hr_training_catalog WHERE priority='HIGH' LIMIT 5) hr_training_catalog); END; $function$
;

-- ─── get_legal_documents — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_legal_documents()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'type',doc_type,'title',title,'status',status)),'[]'::jsonb))
FROM (SELECT * FROM legal_documents ORDER BY created_at DESC LIMIT 20) legal_documents); END; $function$
;

-- ─── get_medical_checkup — LIMIT 10 → subquery ───
CREATE OR REPLACE FUNCTION public.get_medical_checkup(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT; v_can_view_all BOOLEAN;
BEGIN
  v_can_view_all := COALESCE(
    EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE)
    OR authz_check_admin('employee.view_all'), FALSE);
  v_caller := authz_current_nrp();

  IF v_caller IS NULL AND NOT v_can_view_all THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak');
  END IF;
  IF NOT v_can_view_all THEN
    p_nrp := v_caller;
  END IF;

  RETURN (
    SELECT jsonb_build_object('ok', TRUE, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('nrp', nrp, 'checkup_date', checkup_date, 'result', result,
                         'expiry_date', expiry_date) ORDER BY checkup_date DESC), '[]'::jsonb))
    FROM (SELECT * FROM hr_medical_checkup WHERE p_nrp IS NULL OR nrp = p_nrp ORDER BY checkup_date DESC LIMIT 10) hr_medical_checkup);
END; $function$
;

-- ─── get_my_continuous_performance — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_my_continuous_performance(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('author',author_nrp,'type',note_type,'content',content,'created_at',created_at) ORDER BY created_at DESC),'[]'::jsonb))
FROM (SELECT * FROM performance_notes WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 20) performance_notes); END; $function$
;

-- ─── get_my_training_requests — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_my_training_requests(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'type',type,'title',title,'status',status,'start_date',start_date) ORDER BY created_at DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_learning WHERE nrp=p_nrp ORDER BY created_at DESC LIMIT 20) hr_learning); END; $function$
;

-- ─── get_near_miss_data — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_near_miss_data(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'nrp',nrp,'incident_date',incident_date,'description',description,'severity',severity)),'[]'::jsonb))
  FROM (SELECT * FROM hr_safety WHERE near_miss=true AND (p_nrp IS NULL OR nrp=p_nrp) ORDER BY incident_date DESC LIMIT 20) hr_safety); END;
$function$
;

-- ─── get_overtime_data — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.get_overtime_data(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', r.id, 'nrp', r.nrp, 'type', r.type, 'status', r.status,
        'note', r.note, 'created_at', r.created_at
      ) ORDER BY r.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_requests r
    WHERE (r.type ILIKE '%overtime%' OR r.type ILIKE '%lembur%')
      AND ((v_is_admin AND v_eff IS NULL) OR r.nrp = v_eff) ORDER BY r.created_at DESC LIMIT 50) r
  );
END;
$function$
;

-- ─── get_overtime_data — LIMIT 30 → subquery ───
CREATE OR REPLACE FUNCTION public.get_overtime_data(p_nrp text, p_from date, p_to date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('nrp',nrp,'date',date,'hours',hours,'reason',reason,'status',status) ORDER BY date DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_overtime
  WHERE ((v_is_admin AND v_eff IS NULL) OR nrp = v_eff)
    AND (p_from IS NULL OR date >= p_from)
    AND (p_to IS NULL OR date <= p_to) ORDER BY date DESC LIMIT 30) hr_overtime); END;
$function$
;

-- ─── get_people_search — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_people_search(p_query text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan');
  END IF;
  IF p_query IS NULL OR LENGTH(p_query) < 2 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Query minimal 2 karakter');
  END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('nrp', nrp, 'nama', nama, 'divisi', divisi, 'posisi', posisi)), '[]'::jsonb))
  FROM (SELECT * FROM employees_master WHERE nama ILIKE '%' || p_query || '%' OR nrp ILIKE '%' || p_query || '%' LIMIT 20) employees_master);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_performance_notes — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.get_performance_notes(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN p_nrp ELSE authz_current_nrp() END;
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', n.id,
        'nrp', n.nrp,
        'author', n.author_nrp,
        'type', n.note_type,
        'content', n.content,
        'created_at', n.created_at
      ) ORDER BY n.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT * FROM performance_notes n
    WHERE n.nrp = v_eff OR n.author_nrp = v_eff ORDER BY n.created_at DESC LIMIT 50) n
  );
END;
$function$
;

-- ─── get_plantation_harvest — LIMIT 30 → subquery ───
CREATE OR REPLACE FUNCTION public.get_plantation_harvest(p_nrp text, p_from date, p_to date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('date',date,'block_area',block_area,'tbs_kg',tbs_kg,'quality',quality) ORDER BY date DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_plantation_harvest WHERE (p_nrp IS NULL OR nrp=p_nrp) AND (p_from IS NULL OR date>=p_from) AND (p_to IS NULL OR date<=p_to) ORDER BY date DESC LIMIT 30) hr_plantation_harvest); END;
$function$
;

-- ─── get_production_output — LIMIT 30 → subquery ───
CREATE OR REPLACE FUNCTION public.get_production_output(p_nrp text, p_from date, p_to date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$ BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('date',date,'volume',volume,'uom',uom,'shift',shift) ORDER BY date DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_production_daily WHERE (p_nrp IS NULL OR nrp=p_nrp) AND (p_from IS NULL OR date>=p_from) AND (p_to IS NULL OR date<=p_to) ORDER BY date DESC LIMIT 30) hr_production_daily); END;
$function$
;

-- ─── get_realtime_alerts — LIMIT 10 → subquery ───
CREATE OR REPLACE FUNCTION public.get_realtime_alerts()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'type',task_type,'title',title,'priority',priority,'status',status,'created_at',created_at)),'[]'::jsonb))
FROM (SELECT * FROM hr_ai_tasks WHERE priority='HIGH' AND status='ACTIVE' ORDER BY created_at DESC LIMIT 10) hr_ai_tasks); END; $function$
;

-- ─── get_realtime_notifications — LIMIT 10 → subquery ───
CREATE OR REPLACE FUNCTION public.get_realtime_notifications(p_nrp text, p_since timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'category',category,'title',title,'message',message,'created_at',created_at) ORDER BY created_at DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_notifications WHERE nrp=p_nrp AND created_at > COALESCE(p_since, NOW() - INTERVAL '1 hour') ORDER BY created_at DESC LIMIT 10) hr_notifications); END;
$function$
;

-- ─── get_skills_intelligence — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.get_skills_intelligence(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', s.id, 'nrp', s.nrp, 'skill', s.skill_name, 'level', s.level,
        'target_level', s.target_level, 'gap', CASE WHEN s.target_level > s.level THEN s.target_level - s.level ELSE 0 END
      ) ORDER BY s.id
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_skills s
    WHERE (p_nrp IS NULL OR s.nrp = p_nrp) ORDER BY s.id LIMIT 50) s
  );
END;
$function$
;

-- ─── get_talent_marketplace — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_talent_marketplace()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan'); END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('type', type, 'judul', judul, 'status', status, 'priority', priority)
    ORDER BY created_at DESC), '[]'::jsonb))
  FROM (SELECT * FROM hr_talent_catalog WHERE status = 'ACTIVE' ORDER BY created_at DESC LIMIT 20) hr_talent_catalog);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_training_catalog — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.get_training_catalog()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN RETURN jsonb_build_object('ok', false, 'msg', 'Autentikasi diperlukan'); END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', id, 'title', title, 'category', category, 'provider', provider, 'duration_hours', duration_hours)
    ORDER BY title), '[]'::jsonb))
  FROM (SELECT * FROM hr_training_catalog ORDER BY title LIMIT 50) hr_training_catalog);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_travel_requests — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_travel_requests(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('id',id,'destination',destination,'purpose',purpose,'start_date',start_date,'end_date',end_date,'status',status,'per_diem',per_diem)),'[]'::jsonb))
FROM (SELECT * FROM travel_requests WHERE p_nrp IS NULL OR nrp=p_nrp ORDER BY created_at DESC LIMIT 20) travel_requests); END; $function$
;

-- ─── get_turnover_prediction (join) — LIMIT 10 → subquery ───
CREATE OR REPLACE FUNCTION public.get_turnover_prediction()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',e.nrp,'nama',e.nama,'divisi',e.divisi,
    'risk_score',GREATEST(100-COALESCE(e.kpi_score,50)-COALESCE(e.days_present,25)*2,0),
    'factors',jsonb_build_array(CASE WHEN COALESCE(e.kpi_score,100)<70 THEN 'KPI rendah' ELSE 'OK' END,
      CASE WHEN COALESCE(e.days_present,25)<20 THEN 'Absensi rendah' ELSE 'OK' END))
  ORDER BY GREATEST(100-COALESCE(e.kpi_score,50)-COALESCE(e.days_present,25)*2,0) DESC),'[]'::jsonb))
FROM (SELECT em.nrp, em.nama, em.divisi, p.kpi_score, t.days_present
  FROM employees_master em
  LEFT JOIN hr_performance p ON p.nrp=em.nrp AND p.periode=(SELECT MAX(periode) FROM hr_performance)
  LEFT JOIN (SELECT nrp,COUNT(*) as days_present FROM hr_attendance WHERE status_hadir='Hadir' AND date>=date_trunc('month',NOW()) GROUP BY nrp) t ON t.nrp=em.nrp
  WHERE em.status_kerja='Aktif'
  ORDER BY GREATEST(100-COALESCE(p.kpi_score,50)-COALESCE(t.days_present,25)*2,0) DESC LIMIT 10) e); END;$function$
;

-- ─── get_worker_kpi — LIMIT 12 → subquery ───
CREATE OR REPLACE FUNCTION public.get_worker_kpi(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN p_nrp ELSE authz_current_nrp() END;
BEGIN RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('periode',periode,'kpi_score',kpi_score,'feedback',feedback_json)
    ORDER BY created_at DESC),'[]'::jsonb))
  FROM (SELECT * FROM hr_performance WHERE nrp=v_eff ORDER BY created_at DESC LIMIT 12) hr_performance); END;
$function$
;

-- ─── get_worker_learning — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_worker_learning(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT; v_is_owner BOOLEAN;
BEGIN
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 OR LENGTH(p_nrp) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  v_caller := authz_current_nrp();
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND p_nrp != v_caller AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', id, 'type', type, 'title', title, 'status', status, 'start_date', start_date, 'end_date', end_date)
    ORDER BY created_at DESC), '[]'::jsonb))
  FROM (SELECT * FROM hr_learning WHERE nrp = p_nrp ORDER BY created_at DESC LIMIT 20) hr_learning);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_worker_notifications — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_worker_notifications(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT; v_is_owner BOOLEAN;
BEGIN
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 OR LENGTH(p_nrp) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  v_caller := authz_current_nrp();
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND p_nrp != v_caller AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('id', id, 'category', category, 'title', title, 'message', message, 'read_flag', is_read, 'created_at', created_at)
    ORDER BY created_at DESC), '[]'::jsonb))
  FROM (SELECT * FROM hr_notifications WHERE nrp = p_nrp ORDER BY created_at DESC LIMIT 20) hr_notifications);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_worker_payroll — LIMIT 12 → subquery ───
CREATE OR REPLACE FUNCTION public.get_worker_payroll(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT; v_is_owner BOOLEAN;
BEGIN
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 OR LENGTH(p_nrp) > 20 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Format NRP tidak valid');
  END IF;
  v_caller := authz_current_nrp();
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND p_nrp != v_caller AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;
  RETURN (SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
    jsonb_build_object('periode', periode, 'base_salary', base_salary, 'allowance', allowance,
    'deduction', deduction, 'overtime_pay', overtime_pay, 'net_salary', net_salary, 'created_at', created_at)
    ORDER BY created_at DESC), '[]'::jsonb))
  FROM (SELECT * FROM hr_payroll WHERE nrp = p_nrp ORDER BY created_at DESC LIMIT 12) hr_payroll);
EXCEPTION WHEN OTHERS THEN
  RETURN jsonb_build_object('ok', false, 'msg', 'Terjadi kesalahan sistem');
END;
$function$
;

-- ─── get_worker_payroll_secure — LIMIT 12 → subquery ───
CREATE OR REPLACE FUNCTION public.get_worker_payroll_secure(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT;
  v_is_admin BOOLEAN;
BEGIN
  v_caller := authz_current_nrp();
  IF v_caller IS NULL THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Unauthorized');
  END IF;
  v_is_admin := authz_check_admin('payroll.view_all');
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;
  RETURN COALESCE((
    SELECT jsonb_build_object('ok', true, 'data', jsonb_agg(
      jsonb_build_object(
        'periode', periode,
        'base_salary', base_salary,
        'allowance', allowance,
        'deduction', deduction,
        'overtime_pay', overtime_pay,
        'net_salary', net_salary
      ) ORDER BY periode DESC))
    FROM (SELECT * FROM hr_payroll WHERE nrp = p_nrp ORDER BY periode DESC LIMIT 12) hr_payroll
  ), jsonb_build_object('ok', true, 'data', '[]'::jsonb));
END;
$function$
;

-- ─── get_worker_tasks — LIMIT 20 → subquery ───
CREATE OR REPLACE FUNCTION public.get_worker_tasks(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN authz_check_admin('employee.view_all') THEN NULLIF(TRIM(p_nrp), '') ELSE authz_current_nrp() END;
BEGIN
  IF NOT v_is_admin AND v_eff IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
  SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('id',id,'title',title,'status',status,'due_date',due_date)
    ORDER BY due_date),'[]'::jsonb))
  FROM (SELECT * FROM hr_tasks
  WHERE (v_is_admin AND v_eff IS NULL) OR assignee_nrp = v_eff ORDER BY due_date LIMIT 20) hr_tasks); END;
$function$
;

-- ─── list_ideas — LIMIT 50 → subquery ───
CREATE OR REPLACE FUNCTION public.list_ideas()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', v.id, 'nrp', v.nrp, 'title', v.title, 'description', v.description,
        'votes', v.votes, 'status', v.status, 'created_at', v.created_at
      ) ORDER BY v.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT * FROM hr_voice v ORDER BY v.created_at DESC LIMIT 50) v
  );
END;
$function$
;

-- ─── admin_get_learning (join) — LIMIT 200 → subquery ───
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
      'nama', COALESCE(hl.nama, hl.nrp),
      'program', hl.title,
      'category', hl.type,
      'progress', hl.score,
      'status', hl.status
    ) ORDER BY hl.created_at DESC
  ), '[]'::jsonb))
  FROM (SELECT hl.nrp, hl.title, hl.type, hl.score, hl.status, hl.created_at, em.nama
      FROM hr_learning hl LEFT JOIN employees_master em ON em.nrp = hl.nrp
      ORDER BY hl.created_at DESC LIMIT 200) hl);
END;
$function$
;

-- ─── get_worker_requests (join) — LIMIT 100 → subquery ───
CREATE OR REPLACE FUNCTION public.get_worker_requests(p_nrp text, p_type text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT;
BEGIN
  v_caller := authz_current_nrp();
  IF p_nrp IS NULL OR LENGTH(p_nrp) < 3 THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'NRP tidak valid');
  END IF;
  IF p_nrp <> v_caller AND NOT COALESCE(authz_check_admin('employee.view_all'), FALSE) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak');
  END IF;

  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object(
        'id', r.id,
        'nrp', r.nrp,
        'nama', COALESCE(r.nama, r.nrp),
        'divisi', r.divisi,
        'type', r.type,
        'sub_type', r.sub_type,
        'status', r.status,
        'details_json', r.details_json,
        'note', r.note,
        'created_at', r.created_at
      ) ORDER BY r.created_at DESC
    ), '[]'::jsonb))
    FROM (SELECT r.id, r.nrp, r.type, r.sub_type, r.status, r.details_json, r.note, r.created_at, e.nama, e.divisi
      FROM hr_requests r LEFT JOIN employees_master e ON e.nrp = r.nrp
      WHERE r.nrp = p_nrp
        AND (p_type IS NULL OR p_type = '' OR r.type = p_type)
      ORDER BY r.created_at DESC LIMIT 100) r
  );
END;
$function$
;
