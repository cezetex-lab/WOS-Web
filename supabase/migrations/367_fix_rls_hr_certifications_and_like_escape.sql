-- 367_fix_rls_hr_certifications_and_like_escape.sql
-- Perbaikan tiga temuan guard unit test (CI run 3b95434/5517f06):
--   [1] hr_certifications tanpa RLS  -> aktifkan RLS + policy deny eksplisit (pola migrasi 356/358).
--   [2] 7 fungsi memakai LIKE 'admin_%' dengan underscore tidak di-escape -> 'admin\_%'.
--   [3] policy SELECT di settings = `deny_select_all` (USING false) dari P1-TABLE-AUDIT, jadi
--       bukan kebocoran; guard-nya yang perlu dibedakan (lihat tests/unit/db-password-reset-channel.test.ts).
--
-- Bukti live sebelum perubahan (.agents/logs/guard-findings-probe.log, like-findings-probe.log):
--   hr_certifications: relrowsecurity=false, 0 policy, 0 baris, grant hanya postgres;
--     pembaca satu-satunya `get_worker_certifications(text)` SECURITY DEFINER (owner bypass RLS).
--   LIKE: get_anomaly_sentinel(), admin_set_employee_role(text,text,text), admin_get_estate_blocks(),
--     admin_get_facility_requests(), admin_get_surveys(), get_auto_healing_actions(),
--     get_industry_admin_stats(text) — masing-masing 1 literal `admin_%`.
--
-- RLS di-enable TANPA FORCE: `get_worker_certifications` berjalan sebagai owner tabel dan tetap
-- harus bisa membaca. Role authenticated/anon tidak punya grant, jadi tidak terekspos PostgREST.

ALTER TABLE public.hr_certifications ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS deny_select_all ON public.hr_certifications;
CREATE POLICY deny_select_all ON public.hr_certifications FOR SELECT USING (false);

DO $$
DECLARE
  r record;
  def text;
  n_hits int;
  fixed int := 0;
  old_lit text := 'LIKE ''admin_%''';
  new_lit text := 'LIKE ''admin\_%''';
BEGIN
  FOR r IN
    SELECT p.oid, p.oid::regprocedure::text AS sig
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE n.nspname = 'public'
       AND p.proname IN ('get_anomaly_sentinel', 'admin_set_employee_role', 'admin_get_estate_blocks',
                         'admin_get_facility_requests', 'admin_get_surveys', 'get_auto_healing_actions',
                         'get_industry_admin_stats')
     ORDER BY 2
  LOOP
    def := pg_get_functiondef(r.oid);
    n_hits := (length(def) - length(replace(def, old_lit, ''))) / length(old_lit);
    IF n_hits = 0 THEN
      RAISE NOTICE 'skip % (sudah escaped)', r.sig;
      CONTINUE;
    END IF;
    IF n_hits <> 1 THEN
      RAISE EXCEPTION 'ekspektasi 1 literal LIKE di %, ditemukan %', r.sig, n_hits;
    END IF;
    EXECUTE replace(def, old_lit, new_lit);
    fixed := fixed + 1;
    RAISE NOTICE 'escaped %', r.sig;
  END LOOP;
  RAISE NOTICE 'fungsi di-escape: %', fixed;
END $$;
