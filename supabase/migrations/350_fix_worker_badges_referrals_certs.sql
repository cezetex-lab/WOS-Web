-- ============================================================================
-- 350 — perbaiki 3 RPC worker yang gagal saat dipanggil (temuan verify:rpc-keys
-- setelah 309/312 diterapkan ulang):
--   * get_worker_badges        → tabel hr_badges tidak ada; tabel nyata: badges
--   * get_worker_referrals     → tabel hr_referrals tidak ada; tabel nyata: referrals
--                                (kolom referrer_nrp, key output tetap referrant_nrp
--                                 karena kontrak UI + rpc-expected-keys.json)
--   * get_worker_certifications→ ORDER BY di luar jsonb_agg → 42803; dipindah ke
--                                dalam agregat (pola ORDER BY ... di jsonb_agg)
-- Signature, gate authz (_get_caller_nrp / _is_admin_or_owner_caller), dan bentuk
-- output TIDAK berubah. Hanya nama tabel/kolom + posisi ORDER BY.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_worker_badges(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT := _get_caller_nrp(); v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', b.id, 'nrp', b.nrp, 'badge_name', b.badge_name,
      'badge_type', b.badge_type, 'points', b.points,
      'awarded_at', b.awarded_date
    ) ORDER BY b.awarded_date DESC), '[]'::jsonb)
    FROM badges b
    WHERE b.nrp = p_nrp
  );
END;
$function$;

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
    ) ORDER BY c.issue_date DESC), '[]'::jsonb)
    FROM hr_certifications c
    WHERE c.nrp = p_nrp
  );
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_worker_referrals(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE v_caller TEXT := _get_caller_nrp(); v_is_admin BOOLEAN := _is_admin_or_owner_caller();
BEGIN
  IF NOT v_is_admin AND p_nrp <> v_caller THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  RETURN (
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', r.id, 'referrant_nrp', r.referrer_nrp,
      'candidate_name', r.candidate_name, 'position', r.position,
      'status', r.status, 'created_at', r.created_at
    ) ORDER BY r.created_at DESC), '[]'::jsonb)
    FROM referrals r
    WHERE r.referrer_nrp = p_nrp
  );
END;
$function$;
