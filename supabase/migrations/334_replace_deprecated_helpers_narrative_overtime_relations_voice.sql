-- Replace deprecated _get_caller_nrp / _is_admin_or_owner_caller with authz helpers
-- in worker-scoped RPCs: narrative, overtime, relations, submit_voice.

CREATE OR REPLACE FUNCTION public.get_worker_narrative(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
  v_emp RECORD; v_kpi RECORD; v_att RECORD; v_leave RECORD; v_narrative TEXT;
  v_sapaan TEXT; v_analisis TEXT; v_action TEXT; v_outcome TEXT; v_penutup TEXT;
  v_kpi_score INT; v_kpi_target INT; v_gap INT;
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  SELECT * INTO v_emp FROM employees_master WHERE nrp=p_nrp;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok',false,'msg','Pekerja tidak ditemukan'); END IF;
  SELECT * INTO v_kpi FROM hr_performance WHERE nrp=p_nrp ORDER BY periode DESC LIMIT 1;
  SELECT COUNT(*) FILTER(WHERE status_hadir='Hadir') as hadir,COUNT(*) as total,
    COUNT(*) FILTER(WHERE status_hadir='Telat') as telat INTO v_att
  FROM hr_attendance WHERE nrp=p_nrp AND date>=date_trunc('month',NOW()) AND date<date_trunc('month',NOW())+INTERVAL '1 month';
  SELECT * INTO v_leave FROM hr_leave WHERE nrp=p_nrp ORDER BY tahun DESC LIMIT 1;

  v_kpi_score := COALESCE(v_kpi.kpi_score, 70)::INT;
  v_kpi_target := 85;
  v_gap := v_kpi_target - v_kpi_score;

  v_sapaan := 'Halo ' || v_emp.nama || ', performa Anda pada periode ' || COALESCE(v_kpi.periode,'-') || ' telah kami evaluasi dengan semangat membangun.';

  IF v_gap > 0 THEN
    v_analisis := 'Skor KPI Anda saat ini ' || v_kpi_score || ' dari target ' || v_kpi_target || '. ';
    IF COALESCE(v_att.telat, 0) > 3 THEN
      v_analisis := v_analisis || 'Penurunan terutama disebabkan oleh keterlambatan sebanyak ' || v_att.telat || ' kali dalam sebulan terakhir. ';
    END IF;
    IF COALESCE(v_att.hadir, 0) < COALESCE(v_att.total, 0) * 0.9 THEN
      v_analisis := v_analisis || 'Tingkat kehadiran ' || ROUND(COALESCE(v_att.hadir,0)::NUMERIC/NULLIF(COALESCE(v_att.total,1),0)*100) || '% perlu ditingkatkan. ';
    END IF;
  ELSE
    v_analisis := 'Skor KPI Anda ' || v_kpi_score || ' sudah sesuai target. Pertahankan performa positif ini! ';
  END IF;

  IF v_gap > 0 THEN
    v_action := '1. Datang 15 menit lebih awal untuk menghindari keterlambatan. ';
    v_action := v_action || '2. Gunakan fitur Digital Leave Request di WOS jika berhalangan hadir. ';
    v_action := v_action || '3. Evaluasi mandiri setiap Jumat sore dengan mengecek dashboard kehadiran.';
  ELSE
    v_action := '1. Pertahankan konsistensi kehadiran tepat waktu. ';
    v_action := v_action || '2. Ikuti training lanjutan untuk meningkatkan skill. ';
    v_action := v_action || '3. Bantu rekan tim yang membutuhkan bimbingan.';
  END IF;

  IF v_gap > 0 THEN
    v_outcome := 'Jika konsisten selama 1 bulan, skor KPI dipastikan naik ke ' || v_kpi_target || '+. Peluang bonus dan promosi akan terbuka.';
  ELSE
    v_outcome := 'Dengan performa ini, Anda berpeluang menjadi High Performer dan mendapatkan reward tahunan.';
  END IF;

  v_penutup := 'Tim HRD siap mendukung. Silakan jadwalkan sesi coaching jika perlu.';

  RETURN jsonb_build_object('ok',true,
    'nrp',p_nrp,'nama',v_emp.nama,'period',COALESCE(v_kpi.periode,'-'),
    'kpi_score',v_kpi_score,'kpi_target',v_kpi_target,'gap',v_gap,
    'sapaan',v_sapaan,'analisis',v_analisis,'action_plan',v_action,'outcome',v_outcome,'penutup',v_penutup,
    'data_source_mode',CASE WHEN v_kpi_score > 0 THEN 'live' ELSE 'dummy' END);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_overtime(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
BEGIN
  IF NOT v_is_admin AND p_nrp != v_caller THEN RETURN jsonb_build_object('ok',false,'msg','Akses ditolak.'); END IF;
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(row_to_json(t)),'[]'::jsonb)) FROM (SELECT * FROM hr_overtime WHERE nrp = p_nrp ORDER BY updated_at DESC LIMIT 20) t);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_relations(p_nrp text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
    jsonb_build_object('type',type,'related_nrp',related_nrp,'notes',notes)),'[]'::jsonb))
  FROM hr_relations WHERE nrp=p_nrp);
END;
$function$;

CREATE OR REPLACE FUNCTION public.submit_voice(p_type text, p_nrp text, p_title text, p_details text, p_anonymous boolean DEFAULT true)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := authz_current_nrp();
  v_is_admin BOOLEAN := (authz_check_admin('employee.view_all') OR authz_is_owner());
BEGIN
  IF NOT v_is_admin AND p_nrp != v_caller THEN RETURN jsonb_build_object('ok',false,'msg','Akses ditolak.'); END IF;
  INSERT INTO hr_voice (id,type,nrp,title,description,status) VALUES ('V'||encode(gen_random_bytes(4),'hex'),p_type,p_nrp,p_title,p_details,'SUBMITTED');
  RETURN jsonb_build_object('ok',true,'msg','Ide berhasil dikirim.');
END;
$function$;
