-- ============================================================
-- 307_worker_facility_requests_rpc.sql
-- ============================================================
-- Description: C-P1-03 (follow-up) — tambah RPC worker-side
--              get_my_facility_requests() yang mengembalikan daftar
--              request fasilitas/aset milik user saat ini (nrp dari
--              authz_current_nrp()). Admin tetap memakai
--              admin_get_facility_requests() (raise 42501 untuk non-admin).
-- Dependencies: 263.
-- ============================================================

CREATE OR REPLACE FUNCTION public.get_my_facility_requests()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_nrp TEXT := authz_current_nrp();
BEGIN
  IF v_nrp IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;
  RETURN (
    SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
      jsonb_build_object('id',sub.id,'nrp',sub.nrp,'type',sub.type,'status',sub.status,'note',sub.note,'created_at',sub.created_at)
      ORDER BY sub.created_at DESC),'[]'::jsonb))
    FROM (
      SELECT id, nrp, type, status, note, created_at
      FROM hr_requests
      WHERE nrp = v_nrp
        AND (type ILIKE '%facility%' OR type ILIKE '%aset%')
      ORDER BY created_at DESC
      LIMIT 30
    ) sub);
END;
$function$;

REVOKE ALL ON FUNCTION public.get_my_facility_requests() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_my_facility_requests() TO authenticated, service_role;

SELECT 1 AS migration_307_ok;