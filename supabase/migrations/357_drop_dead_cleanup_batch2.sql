-- 357_drop_dead_cleanup_batch2.sql
-- P3-F14-BZ batch 2: drop 3 fungsi cleanup dead-code (0 rujukan, 7 sumber).
DROP FUNCTION IF EXISTS public.cleanup_api_rate_limits();
DROP FUNCTION IF EXISTS public.cleanup_ai_rate_limits();
DROP FUNCTION IF EXISTS public.cleanup_circuit_breakers();
