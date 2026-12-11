-- 358_drop_cleanup_circuit_breakers_fix_force_role_codes.sql
-- Fix: cleanup_circuit_breakers memiliki parameter p_older_than_hours (batch 2
-- gagal drop karena signature tidak cocok). Drop dengan signature yang benar.
DROP FUNCTION IF EXISTS public.cleanup_circuit_breakers(integer);

-- P1-TABLE-AUDIT: force RLS pada role_codes (konsisten dengan tabel lain;
-- sebelumnya RLS off → now on + force + deny policy dari migrasi 356).
ALTER TABLE public.role_codes FORCE ROW LEVEL SECURITY;
