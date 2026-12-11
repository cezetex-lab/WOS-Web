-- 353_table_audit_b_bucket_explicit_deny.sql
-- P1-TABLE-AUDIT: B_DEFINER_ONLY (tabel yang masih ada) -> policy SELECT eksplisit USING (false).
-- C_DEAD (6 tabel) di-drop (0 baris, 0 referensi).
-- survey_responses sudah tidak ada (P3-F14-BY) -> dilewati.

DO $$ BEGIN
  IF to_regclass('public.admin_division_access') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='admin_division_access' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.admin_division_access FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.announcements') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='announcements' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.announcements FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.approval_config') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='approval_config' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.approval_config FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.asset_assignments') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='asset_assignments' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.asset_assignments FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.audit_chain') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='audit_chain' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.audit_chain FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.audit_log_owner') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='audit_log_owner' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.audit_log_owner FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.badges') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='badges' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.badges FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.branding') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='branding' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.branding FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.budget_allocation') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='budget_allocation' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.budget_allocation FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.business_unit_modules') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='business_unit_modules' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.business_unit_modules FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.business_units') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='business_units' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.business_units FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.certifications') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='certifications' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.certifications FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.config_categories') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='config_categories' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.config_categories FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.corporate_licenses') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='corporate_licenses' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.corporate_licenses FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.data_retention_rules') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='data_retention_rules' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.data_retention_rules FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.disciplinary_records') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='disciplinary_records' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.disciplinary_records FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.employee_mutations') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='employee_mutations' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.employee_mutations FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.exit_interviews') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='exit_interviews' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.exit_interviews FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.facility_requests') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='facility_requests' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.facility_requests FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.final_settlements') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='final_settlements' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.final_settlements FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.forum_posts') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='forum_posts' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.forum_posts FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.forum_replies') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='forum_replies' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.forum_replies FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.headcount_plans') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='headcount_plans' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.headcount_plans FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.hr_production') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='hr_production' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.hr_production FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.hr_safety_incidents') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='hr_safety_incidents' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.hr_safety_incidents FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.integrations') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='integrations' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.integrations FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.legal_documents') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='legal_documents' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.legal_documents FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.login_attempts') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='login_attempts' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.login_attempts FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.module_definitions') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='module_definitions' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.module_definitions FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.notification_config') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='notification_config' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.notification_config FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.notifications') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='notifications' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.notifications FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.onboarding_tasks') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='onboarding_tasks' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.onboarding_tasks FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.performance_notes') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='performance_notes' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.performance_notes FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.rate_limits') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='rate_limits' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.rate_limits FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.referrals') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='referrals' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.referrals FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.reimbursements') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='reimbursements' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.reimbursements FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.reviews_360') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='reviews_360' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.reviews_360 FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.salary_adjustments') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='salary_adjustments' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.salary_adjustments FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.schema_migrations') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='schema_migrations' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.schema_migrations FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.screening_results') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='screening_results' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.screening_results FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.settings') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='settings' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.settings FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.shift_swaps') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='shift_swaps' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.shift_swaps FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.simulations') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='simulations' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.simulations FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.sites') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='sites' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.sites FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.support_tickets') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='support_tickets' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.support_tickets FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.survey_responses') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='survey_responses' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.survey_responses FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.system_announcements') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='system_announcements' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.system_announcements FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.system_changelog') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='system_changelog' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.system_changelog FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.travel_requests') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='travel_requests' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.travel_requests FOR SELECT USING (false)';
  END IF;
END $$;
DO $$ BEGIN
  IF to_regclass('public.user_consents') IS NULL THEN RETURN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='user_consents' AND policyname='deny_select_all') THEN
    EXECUTE 'CREATE POLICY deny_select_all ON public.user_consents FOR SELECT USING (false)';
  END IF;
END $$;

-- C_DEAD drop (0 baris, 0 referensi FK eksternal):
DROP TABLE IF EXISTS public.approval_instances CASCADE;
DROP TABLE IF EXISTS public.idx_nrp CASCADE;
DROP TABLE IF EXISTS public.security_audit_log CASCADE;
DROP TABLE IF EXISTS public.system_bootstrap CASCADE;
DROP TABLE IF EXISTS public.team_budgets CASCADE;
DROP TABLE IF EXISTS public.ticket_comments CASCADE;
