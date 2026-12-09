-- ============================================================
-- 286_fix_generic_audit_trigger_jsonb_nrp.sql
-- ============================================================
-- Description: Fix generic audit trigger so tables without an `nrp` column
--              (e.g. hr_surveys, hr_engagement) no longer fail at runtime.
-- Bug: `v_nrp := COALESCE(NEW.nrp, OLD.nrp, 'SYSTEM')` assumes every
--      audited table has an `nrp` column. For tables that do not, PostgreSQL
--      raises "record has no field nrp" on any INSERT/UPDATE/DELETE, which
--      blocks all writes (C-P2-09: 0 functions can insert hr_surveys).
-- Fix: read nrp via to_jsonb(NEW/OLD)->>'nrp', which returns NULL safely
--      when the field is absent, then fall back to 'SYSTEM'.
-- Dependencies: none (CREATE OR REPLACE function).
-- ============================================================

CREATE OR REPLACE FUNCTION public._generic_audit_trigger_fixed()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_action TEXT;
  v_nrp TEXT;
  v_old JSONB;
  v_new JSONB;
  v_actor TEXT;
BEGIN
  v_action := TG_OP || ' ' || TG_TABLE_NAME;
  -- Safe nrp extraction: tables without an nrp column yield NULL, then 'SYSTEM'.
  v_nrp := COALESCE(to_jsonb(NEW)->>'nrp', to_jsonb(OLD)->>'nrp', 'SYSTEM');
  -- P1-13-01: actor yang sebenarnya melakukan perubahan.
  v_actor := COALESCE(public.authz_current_nrp(), 'SYSTEM');

  IF TG_OP = 'INSERT' THEN
    v_new := to_jsonb(NEW);
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_actor, v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'data', v_new)::text, NOW());
  ELSIF TG_OP = 'UPDATE' THEN
    v_old := to_jsonb(OLD);
    v_new := to_jsonb(NEW);
    IF v_old IS DISTINCT FROM v_new THEN
      INSERT INTO audit_log (actor, action, detail, timestamp)
      VALUES (v_actor, v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'old', v_old, 'new', v_new)::text, NOW());
    END IF;
  ELSIF TG_OP = 'DELETE' THEN
    v_old := to_jsonb(OLD);
    INSERT INTO audit_log (actor, action, detail, timestamp)
    VALUES (v_actor, v_action, jsonb_build_object('nrp', v_nrp, 'table', TG_TABLE_NAME, 'data', v_old)::text, NOW());
  END IF;

  IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END;
$function$;

-- Verification: function exists.
SELECT 1 AS migration_286_ok;