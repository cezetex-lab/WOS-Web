-- ============================================================
-- 378_complete_export_benefits_simper.sql
-- ============================================================
-- Description (tahap 2 fitur/tombol belum berfungsi):
--   1. get_worker_benefits(p_nrp): baca hr_benefits (sebelumnya stub '[]').
--   2. admin_export_sheet(p_sheet): hasilkan CSV nyata untuk 9 sheet
--      (employees, payroll, attendance, performance, overtime, leave,
--       training, assets, audit_log); gate menerima export.payroll (finance_ops),
--      payroll.export (admin_pusat/ceo), atau export_financial.
--   3. create_simper_request(p_zone,p_purpose): RPC baru kirim permohonan SIMPER
--      (insert simper_data atas nama authz_current_nrp(), valid 7 hari).
-- Rollback: supabase/migrations/rollback/378_rollback.sql
-- ============================================================

-- ---------------------------------------------------------------------------
-- 1. get_worker_benefits — data nyata dari hr_benefits
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_worker_benefits(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_is_owner BOOLEAN;
  v_data JSONB;
BEGIN
  SELECT EXISTS (SELECT 1 FROM system_owner_identity WHERE auth_id = auth.uid() AND is_active = TRUE) INTO v_is_owner;
  IF NOT v_is_owner AND NOT authz_in_scope(p_nrp) THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak.');
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object(
           'id', b.id, 'nrp', b.nrp, 'jenis_benefit', b.jenis_benefit,
           'nilai', b.nilai, 'berlaku_mulai', b.berlaku_mulai,
           'berlaku_sampai', b.berlaku_sampai
         ) ORDER BY b.jenis_benefit, b.id), '[]'::jsonb)
    INTO v_data
    FROM hr_benefits b
   WHERE b.nrp = p_nrp
     AND (b.berlaku_mulai IS NULL OR b.berlaku_mulai <= CURRENT_DATE)
     AND (b.berlaku_sampai IS NULL OR b.berlaku_sampai >= CURRENT_DATE);

  RETURN jsonb_build_object('ok', TRUE, 'data', v_data);
END;
$function$;

-- ---------------------------------------------------------------------------
-- 2. admin_export_sheet — CSV nyata
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.admin_export_sheet(p_sheet text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_rows text;
  v_csv text;
BEGIN
  IF NOT (
    authz_check_admin('export.payroll')
    OR authz_check_admin('payroll.export')
    OR authz_check_admin('export_financial')
  ) THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  IF p_sheet = 'employees' THEN
    SELECT string_agg(concat_ws(',',
      '"' || replace(replace(COALESCE(t.nrp,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.nama,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.email,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.divisi,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.business_unit_id,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.posisi,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.status_kerja,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.tanggal_masuk::text,'')
    ), E'\n' ORDER BY t.nrp) INTO v_rows
    FROM employees_master t;
    v_csv := 'nrp,nama,email,divisi,business_unit_id,posisi,status_kerja,tanggal_masuk' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'payroll' THEN
    SELECT string_agg(concat_ws(',',
      '"' || replace(replace(COALESCE(t.nrp,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.periode,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.base_salary::text,''), COALESCE(t.allowance::text,''),
      COALESCE(t.deduction::text,''), COALESCE(t.overtime_pay::text,''),
      COALESCE(t.gross_salary::text,''), COALESCE(t.net_salary::text,''),
      COALESCE(t.pph21_ter::text,''), COALESCE(t.thr_amount::text,'')
    ), E'\n' ORDER BY t.periode DESC, t.nrp) INTO v_rows
    FROM hr_payroll t;
    v_csv := 'nrp,periode,base_salary,allowance,deduction,overtime_pay,gross_salary,net_salary,pph21_ter,thr_amount' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'attendance' THEN
    SELECT string_agg(concat_ws(',',
      '"' || replace(replace(COALESCE(t.nrp,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.date::text,''),
      '"' || replace(replace(COALESCE(t.status_hadir,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.jam_masuk::text,''), COALESCE(t.jam_keluar::text,''),
      COALESCE(t.menit_terlambat::text,''), COALESCE(t.menit_lembur::text,''),
      '"' || replace(replace(COALESCE(t.shift,''), '"','""'), E'\n',' ') || '"'
    ), E'\n' ORDER BY t.date DESC, t.nrp) INTO v_rows
    FROM hr_attendance t;
    v_csv := 'nrp,date,status_hadir,jam_masuk,jam_keluar,menit_terlambat,menit_lembur,shift' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'performance' THEN
    SELECT string_agg(concat_ws(',',
      '"' || replace(replace(COALESCE(t.nrp,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.periode,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.kpi_score::text,''),
      '"' || replace(replace(COALESCE(t.feedback_json,''), '"','""'), E'\n',' ') || '"'
    ), E'\n' ORDER BY t.periode DESC, t.nrp) INTO v_rows
    FROM hr_performance t;
    v_csv := 'nrp,periode,kpi_score,feedback_json' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'overtime' THEN
    SELECT string_agg(concat_ws(',',
      '"' || replace(replace(COALESCE(t.id,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.nrp,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.date::text,''), COALESCE(t.hours::text,''),
      '"' || replace(replace(COALESCE(t.reason,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.status,''), '"','""'), E'\n',' ') || '"'
    ), E'\n' ORDER BY t.date DESC, t.nrp) INTO v_rows
    FROM hr_overtime t;
    v_csv := 'id,nrp,date,hours,reason,status' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'leave' THEN
    SELECT string_agg(concat_ws(',',
      '"' || replace(replace(COALESCE(t.nrp,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.tahun::text,''), COALESCE(t.kuota_cuti::text,''),
      COALESCE(t.cuti_terpakai::text,''), COALESCE(t.annual_quota::text,''),
      COALESCE(t.annual_used::text,'')
    ), E'\n' ORDER BY t.tahun DESC, t.nrp) INTO v_rows
    FROM hr_leave t;
    v_csv := 'nrp,tahun,kuota_cuti,cuti_terpakai,annual_quota,annual_used' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'training' THEN
    SELECT string_agg(concat_ws(',',
      COALESCE(t.id::text,''),
      '"' || replace(replace(COALESCE(t.nrp,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.type,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.title,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.status,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.training_code,''), '"','""'), E'\n',' ') || '"',
      COALESCE(t.start_date::text,''), COALESCE(t.end_date::text,''),
      COALESCE(t.score::text,'')
    ), E'\n' ORDER BY t.start_date DESC NULLS LAST, t.id) INTO v_rows
    FROM hr_learning t;
    v_csv := 'id,nrp,type,title,status,training_code,start_date,end_date,score' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'assets' THEN
    SELECT string_agg(concat_ws(',',
      '"' || replace(replace(COALESCE(t.id,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.asset_name,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.category,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.serial_number,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.location,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.status,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.assigned_to,''), '"','""'), E'\n',' ') || '"'
    ), E'\n' ORDER BY t.id) INTO v_rows
    FROM assets t;
    v_csv := 'id,asset_name,category,serial_number,location,status,assigned_to' || E'\n' || COALESCE(v_rows,'');

  ELSIF p_sheet = 'audit_log' THEN
    SELECT string_agg(concat_ws(',',
      COALESCE(t.id::text,''),
      COALESCE(t.timestamp::text,''),
      '"' || replace(replace(COALESCE(t.actor,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.action,''), '"','""'), E'\n',' ') || '"',
      '"' || replace(replace(COALESCE(t.detail,''), '"','""'), E'\n',' ') || '"'
    ), E'\n' ORDER BY t.timestamp DESC, t.id DESC) INTO v_rows
    FROM (SELECT id, timestamp, actor, action, detail FROM audit_log ORDER BY timestamp DESC, id DESC LIMIT 2000) t;
    v_csv := 'id,timestamp,actor,action,detail' || E'\n' || COALESCE(v_rows,'');

  ELSE
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Sheet tidak dikenal: ' || COALESCE(p_sheet, '(null)'));
  END IF;

  RETURN jsonb_build_object(
    'ok', TRUE,
    'sheet', p_sheet,
    'rows', CASE WHEN v_rows IS NULL OR v_rows = '' THEN 0 ELSE array_length(string_to_array(v_rows, E'\n'), 1) END,
    'csv', v_csv
  );
END;
$function$;

-- ---------------------------------------------------------------------------
-- 3. create_simper_request — RPC baru permohonan SIMPER
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_simper_request(p_zone text, p_purpose text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp text := authz_current_nrp();
  v_zone text := upper(btrim(COALESCE(p_zone, '')));
  v_purpose text := btrim(COALESCE(p_purpose, ''));
  v_id text;
  v_row simper_data%ROWTYPE;
BEGIN
  IF v_nrp IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  IF v_zone NOT IN ('PIT-1','PIT-2','PIT-3','CRUSHER','HAUL ROAD','WORKSHOP','OFFICE') THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Zona tidak valid.');
  END IF;
  IF length(v_purpose) < 3 OR length(v_purpose) > 500 THEN
    RETURN jsonb_build_object('ok', FALSE, 'msg', 'Tujuan wajib diisi (3-500 karakter).');
  END IF;

  v_id := 'SIMPER-' || to_char(CURRENT_DATE, 'YYYYMMDD') || '-' ||
          upper(substr(md5(random()::text || clock_timestamp()::text || v_nrp), 1, 6));

  INSERT INTO simper_data (id, nrp, zone, purpose, status, valid_until, issued_by, business_unit_id)
  VALUES (v_id, v_nrp, v_zone, v_purpose, 'ACTIVE', CURRENT_DATE + 7, 'Self-Service',
          (SELECT business_unit_id FROM employees_master WHERE nrp = v_nrp LIMIT 1))
  RETURNING * INTO v_row;

  RETURN jsonb_build_object(
    'ok', TRUE,
    'msg', 'Permohonan SIMPER berhasil dikirim.',
    'data', jsonb_build_object(
      'id', v_row.id, 'nrp', v_row.nrp, 'zone', v_row.zone,
      'purpose', v_row.purpose, 'status', v_row.status,
      'valid_until', v_row.valid_until, 'issued_by', v_row.issued_by
    )
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.create_simper_request(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_simper_request(text, text) TO postgres, authenticated, service_role;

SELECT 1 AS migration_378_ok;
