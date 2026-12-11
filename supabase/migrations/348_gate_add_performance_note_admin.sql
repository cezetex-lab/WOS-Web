-- 348: gate add_performance_note to admin/owner (P2-F14-BQ / C-P1-03).
-- Decision 2026-12-11: a worker must not write HR performance notes.
-- Before: any authenticated caller could insert a note with any p_nrp/p_author
-- (proven impersonation in bq-probe-worker2.log). Permission performance.review
-- is the same one used by the admin performance page.
CREATE OR REPLACE FUNCTION public.add_performance_note(p_nrp text, p_author text, p_type text, p_content text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF NOT (authz_is_owner() OR authz_check_admin('performance.review')) THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Akses ditolak.');
  END IF;
  INSERT INTO performance_notes(nrp, author_nrp, note_type, content)
  VALUES (p_nrp, p_author, p_type, p_content);
  RETURN jsonb_build_object('ok', true, 'msg', 'Catatan ditambahkan.');
END;
$function$;
