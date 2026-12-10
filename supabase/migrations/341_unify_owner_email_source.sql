-- 341: P2-F14-AQ — get_owner_email reads from system_owner_identity (single source of truth).
CREATE OR REPLACE FUNCTION get_owner_email()
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_email TEXT;
BEGIN
  SELECT owner_email INTO v_email
  FROM system_owner_identity
  WHERE is_active = TRUE
  ORDER BY created_at DESC
  LIMIT 1;

  IF v_email IS NULL OR btrim(v_email) = '' THEN
    RETURN NULL;
  END IF;

  RETURN btrim(v_email);
END;
$function$;
