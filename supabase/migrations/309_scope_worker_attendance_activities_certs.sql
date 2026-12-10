-- ============================================================
-- 309_scope_worker_attendance_activities_certs.sql
-- ============================================================
-- Description: Tutup kebocoran data worker: get_worker_attendance,
--              get_worker_activities, get_worker_certifications menerima
--              p_nrp dari client tanpa validasi caller. Sekarang di-scope
--              ke authz_current_nrp() (pola migrasi 284), admin/owner
--              tetap boleh query NRP lain.
-- Dependencies: 284.
-- ============================================================

-- 1) get_worker_attendance (sebelumnya SQL, p_nrp NULL → semua baris)
CREATE OR REPLACE FUNCTION public.get_worker_attendance(p_nrp text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := _get_caller_nrp();
  v_is_admin BOOLEAN := _is_admin_or_owner_caller();
  v_target TEXT;
BEGIN
  IF NOT v_is_admin THEN
    -- Pekerja hanya boleh melihat miliknya sendiri (abaikan p_nrp).
    IF p_nrp IS NOT NULL AND p_nrp <> v_caller THEN
      RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
    END IF;
    v_target := v_caller;
  ELSE
    -- Admin/owner: p_nrp NULL → semua baris (untuk analytics/overview).
    v_target := p_nrp; -- NULL berarti semua
  END IF;
  IF NOT v_is_admin AND v_target IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(sub.* ORDER BY sub.date DESC), '[]'::jsonb)
    FROM (
      SELECT a.nrp, e.nama, e.divisi, a.date, a.status_hadir, a.jam_masuk,
             a.menit_terlambat, a.jam_keluar, a.shift, a.menit_lembur
      FROM hr_attendance a
      JOIN employees_master e ON e.nrp = a.nrp
      WHERE (v_target IS NULL OR a.nrp = v_target)
      ORDER BY a.date DESC
      LIMIT 100
    ) sub
  );
END;
$function$;

-- 2) get_worker_activities
CREATE OR REPLACE FUNCTION public.get_worker_activities(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := _get_caller_nrp();
  v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  IF NOT v_is_admin AND p_nrp IS NULL THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok', true, 'data', COALESCE(jsonb_agg(
      jsonb_build_object('timestamp', timestamp, 'action', action, 'detail', detail)
      ORDER BY timestamp DESC), '[]'::jsonb))
    FROM (SELECT timestamp, action, detail FROM audit_log WHERE actor = p_nrp ORDER BY timestamp DESC LIMIT 20) t
  );
END;
$function$;

-- 3) get_worker_certifications
CREATE OR REPLACE FUNCTION public.get_worker_certifications(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_caller TEXT := _get_caller_nrp();
  v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', c.id, 'nrp', c.nrp, 'cert_name', c.cert_name,
      'issuer', c.issuer, 'issue_date', c.issue_date,
      'expiry_date', c.expiry_date, 'status', c.status
    )), '[]'::jsonb)
    FROM hr_certifications c
    WHERE c.nrp = p_nrp
    ORDER BY c.issue_date DESC
  );
END;
$function$;

SELECT 1 AS migration_309_ok;