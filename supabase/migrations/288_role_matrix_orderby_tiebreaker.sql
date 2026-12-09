-- ============================================================
-- 288_role_matrix_orderby_tiebreaker.sql
-- ============================================================
-- Description: Tambah tie-breaker deterministik pada ORDER BY di
--              admin_get_role_matrix() (P3-F14-Z / C-P2-10 bagian DB).
--              Sebelumnya: ORDER BY ur.role_level DESC (tie level-3 bergantung heap).
--              Sesudah:    ORDER BY ur.role_level DESC, ur.nrp ASC.
-- Dependencies: 268 (admin_get_role_matrix hybrid).
-- ============================================================

CREATE OR REPLACE FUNCTION public.admin_get_role_matrix()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN IF NOT EXISTS (SELECT 1 FROM user_role_assignments WHERE nrp = authz_current_nrp() AND role_code = 'admin_pusat') AND NOT authz_is_owner() THEN RETURN jsonb_build_object('ok', FALSE, 'msg', 'Akses ditolak. Hanya admin_pusat.'); END IF; RETURN (SELECT jsonb_build_object('ok',true,'data',COALESCE(jsonb_agg(
  jsonb_build_object('nrp',ur.nrp,'nama',e.nama,'level',ur.role_level,'scope',ur.scope_divisi,'plan',COALESCE(ur.plan,'FREE'),'role_code',COALESCE((SELECT a.role_code FROM user_role_assignments a WHERE a.nrp = ur.nrp ORDER BY a.is_primary DESC NULLS LAST, a.role_code ASC LIMIT 1), ur.role)) ORDER BY ur.role_level DESC, ur.nrp ASC),'[]'::jsonb))
FROM user_roles ur LEFT JOIN employees_master e ON e.nrp=ur.nrp); END; $function$;

SELECT 1 AS migration_288_ok;