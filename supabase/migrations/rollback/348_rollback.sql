-- Rollback 348: restore pre-348 add_performance_note (no gate).
CREATE OR REPLACE FUNCTION public.add_performance_note(p_nrp text, p_author text, p_type text, p_content text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN INSERT INTO performance_notes(nrp,author_nrp,note_type,content) VALUES(p_nrp,p_author,p_type,p_content);
RETURN jsonb_build_object('ok',true,'msg','Catatan ditambahkan.'); END; $function$;
