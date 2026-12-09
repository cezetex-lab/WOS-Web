-- ============================================================
-- 292_drop_survey_jalur_b.sql
-- ============================================================
-- Description: C-P3-03 Opsi A — hapus jalur B respons survei
--              (tabel survey_responses + fungsi submit_survey_response
--              + get_enps_score). Jalur A (hr_survey_responses) tetap.
--              Kedua tabel 0 baris, UI hanya pakai jalur A.
-- Dependencies: 283.
-- ============================================================

DROP FUNCTION IF EXISTS public.submit_survey_response(text, text, integer, text) CASCADE;
DROP FUNCTION IF EXISTS public.get_enps_score() CASCADE;
DROP TABLE IF EXISTS public.survey_responses CASCADE;

SELECT 1 AS migration_292_ok;