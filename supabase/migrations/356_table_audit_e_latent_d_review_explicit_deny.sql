-- 356_table_audit_e_latent_d_review_explicit_deny.sql
-- P1-TABLE-AUDIT: buat default-deny menjadi eksplisit (USING false) untuk
-- E_LATENT (admin_roles, system_owner_identity) dan D_REVIEW (push_subscriptions,
-- role_codes). Pola sama dengan migrasi 353 (B bucket).

-- admin_roles (RLS sudah on + force, 0 policy)
CREATE POLICY deny_select_all ON public.admin_roles FOR SELECT USING (false);

-- system_owner_identity (RLS sudah on + force, 0 policy)
CREATE POLICY deny_select_all ON public.system_owner_identity FOR SELECT USING (false);

-- push_subscriptions (RLS on, 1 INSERT policy) — tambah deny SELECT
CREATE POLICY deny_select_all ON public.push_subscriptions FOR SELECT USING (false);

-- role_codes (RLS off) — aktifkan RLS lalu deny SELECT
ALTER TABLE public.role_codes ENABLE ROW LEVEL SECURITY;
CREATE POLICY deny_select_all ON public.role_codes FOR SELECT USING (false);
