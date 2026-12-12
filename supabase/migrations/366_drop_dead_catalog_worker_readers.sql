-- 366_drop_dead_catalog_worker_readers.sql
-- P3-F14-BZ batch 10: drop 23 dead-code catalog + worker reader functions.
-- Nama: get_badges_leaderboard, get_coaching_catalog, get_document_types, get_emergency_procedures,
--   get_legal_documents, get_penalty_matrix, get_training_catalog, get_vacancy_list,
--   get_benefit_catalog, get_compliance_catalog, get_approval_config, get_worker_capability,
--   get_worker_career, get_worker_exit, get_worker_notifications, get_worker_relations,
--   get_worker_skills, get_employee_custom_fields, get_employee_documents, get_employee_mutations,
--   get_capability_gap, get_competency_matrix, get_people_search.
-- Verifikasi ulang 2026-12-12 (7 sumber): src/ 0 dari 160 berkas · edge 0 dari 10 berkas ·
--   cron 0 · pg_views 0 · pg_matviews 0 · pg_policy 0 · pg_trigger 0 · prosrc fungsi lain 0 ·
--   pg_depend 0. Semua auth_exec=false dan anon_exec=false (tidak bisa dipanggil authenticated).
-- Bukti: .agents/logs/p3-bz-batch10-probe.log
--
-- Catatan: 6 nama juga terdaftar di daftar statis `workerScopedExtras`
--   (scripts/verify-rpc-keys.mjs) yang memeriksa keberadaan fungsi di pg_proc.
--   Keenam nama itu dihapus dari daftar tersebut di commit yang sama, supaya gate
--   verify:rpc-keys tidak melaporkan MISSING FUNCTIONS untuk fungsi yang sengaja di-DROP.
DROP FUNCTION IF EXISTS public.get_approval_config(text);
DROP FUNCTION IF EXISTS public.get_badges_leaderboard();
DROP FUNCTION IF EXISTS public.get_benefit_catalog();
DROP FUNCTION IF EXISTS public.get_capability_gap(text);
DROP FUNCTION IF EXISTS public.get_coaching_catalog();
DROP FUNCTION IF EXISTS public.get_competency_matrix();
DROP FUNCTION IF EXISTS public.get_compliance_catalog();
DROP FUNCTION IF EXISTS public.get_document_types();
DROP FUNCTION IF EXISTS public.get_emergency_procedures();
DROP FUNCTION IF EXISTS public.get_employee_custom_fields(text);
DROP FUNCTION IF EXISTS public.get_employee_documents(text);
DROP FUNCTION IF EXISTS public.get_employee_mutations(text);
DROP FUNCTION IF EXISTS public.get_legal_documents();
DROP FUNCTION IF EXISTS public.get_penalty_matrix();
DROP FUNCTION IF EXISTS public.get_people_search(text);
DROP FUNCTION IF EXISTS public.get_training_catalog();
DROP FUNCTION IF EXISTS public.get_vacancy_list();
DROP FUNCTION IF EXISTS public.get_worker_capability(text);
DROP FUNCTION IF EXISTS public.get_worker_career(text);
DROP FUNCTION IF EXISTS public.get_worker_exit(text);
DROP FUNCTION IF EXISTS public.get_worker_notifications(text);
DROP FUNCTION IF EXISTS public.get_worker_relations(text);
DROP FUNCTION IF EXISTS public.get_worker_skills(text);
