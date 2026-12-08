DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'sync_events' AND c.conname = 'sync_events_device_id_fkey') THEN
    ALTER TABLE public.sync_events ADD CONSTRAINT "sync_events_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES public.agent_devices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'system_alerts' AND c.conname = 'system_alerts_acknowledged_by_fkey') THEN
    ALTER TABLE public.system_alerts ADD CONSTRAINT "system_alerts_acknowledged_by_fkey" FOREIGN KEY ("acknowledged_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_admins' AND c.conname = 'team_support_admins_profile_id_fkey') THEN
    ALTER TABLE public.team_support_admins ADD CONSTRAINT "team_support_admins_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_replies' AND c.conname = 'team_support_replies_author_profile_id_fkey') THEN
    ALTER TABLE public.team_support_replies ADD CONSTRAINT "team_support_replies_author_profile_id_fkey" FOREIGN KEY ("author_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_replies' AND c.conname = 'team_support_replies_ticket_id_fkey') THEN
    ALTER TABLE public.team_support_replies ADD CONSTRAINT "team_support_replies_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES public.team_support_tickets ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_tickets' AND c.conname = 'team_support_tickets_agent_profile_id_fkey') THEN
    ALTER TABLE public.team_support_tickets ADD CONSTRAINT "team_support_tickets_agent_profile_id_fkey" FOREIGN KEY ("agent_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_tickets' AND c.conname = 'team_support_tickets_assigned_profile_id_fkey') THEN
    ALTER TABLE public.team_support_tickets ADD CONSTRAINT "team_support_tickets_assigned_profile_id_fkey" FOREIGN KEY ("assigned_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'version_data_ledger' AND c.conname = 'version_data_ledger_device_id_fkey') THEN
    ALTER TABLE public.version_data_ledger ADD CONSTRAINT "version_data_ledger_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES public.agent_devices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'website_enquiries' AND c.conname = 'website_enquiries_lead_id_fkey') THEN
    ALTER TABLE public.website_enquiries ADD CONSTRAINT "website_enquiries_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'website_visit_requests' AND c.conname = 'website_visit_requests_lead_id_fkey') THEN
    ALTER TABLE public.website_visit_requests ADD CONSTRAINT "website_visit_requests_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'website_visit_requests' AND c.conname = 'website_visit_requests_site_visit_id_fkey') THEN
    ALTER TABLE public.website_visit_requests ADD CONSTRAINT "website_visit_requests_site_visit_id_fkey" FOREIGN KEY ("site_visit_id") REFERENCES public.site_visits ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'whatsapp_interactions' AND c.conname = 'whatsapp_interactions_agent_id_fkey') THEN
    ALTER TABLE public.whatsapp_interactions ADD CONSTRAINT "whatsapp_interactions_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'whatsapp_interactions' AND c.conname = 'whatsapp_interactions_lead_id_fkey') THEN
    ALTER TABLE public.whatsapp_interactions ADD CONSTRAINT "whatsapp_interactions_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL;
END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_contribution_reviews TO anon, authenticated;
GRANT ALL ON public.agent_contribution_reviews TO service_role;
ALTER TABLE public.agent_contribution_reviews ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_contribution_reviews team access" ON public.agent_contribution_reviews FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_daily_contributions TO anon, authenticated;
GRANT ALL ON public.agent_daily_contributions TO service_role;
ALTER TABLE public.agent_daily_contributions ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_daily_contributions team access" ON public.agent_daily_contributions FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_daily_target_history TO anon, authenticated;
GRANT ALL ON public.agent_daily_target_history TO service_role;
ALTER TABLE public.agent_daily_target_history ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_daily_target_history team access" ON public.agent_daily_target_history FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_demerit_cancellations TO anon, authenticated;
GRANT ALL ON public.agent_demerit_cancellations TO service_role;
ALTER TABLE public.agent_demerit_cancellations ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_demerit_cancellations team access" ON public.agent_demerit_cancellations FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_lead_drafts TO anon, authenticated;
GRANT ALL ON public.agent_lead_drafts TO service_role;
ALTER TABLE public.agent_lead_drafts ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_lead_drafts team access" ON public.agent_lead_drafts FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_lead_receipts TO anon, authenticated;
GRANT ALL ON public.agent_lead_receipts TO service_role;
ALTER TABLE public.agent_lead_receipts ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_lead_receipts team access" ON public.agent_lead_receipts FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_lead_submission_requests TO anon, authenticated;
GRANT ALL ON public.agent_lead_submission_requests TO service_role;
ALTER TABLE public.agent_lead_submission_requests ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_lead_submission_requests team access" ON public.agent_lead_submission_requests FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_whatsapp_alerts TO anon, authenticated;
GRANT ALL ON public.agent_whatsapp_alerts TO service_role;
ALTER TABLE public.agent_whatsapp_alerts ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_whatsapp_alerts team access" ON public.agent_whatsapp_alerts FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.agent_whatsapp_optins TO anon, authenticated;
GRANT ALL ON public.agent_whatsapp_optins TO service_role;
ALTER TABLE public.agent_whatsapp_optins ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "agent_whatsapp_optins team access" ON public.agent_whatsapp_optins FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.ai_summary_cache TO anon, authenticated;
GRANT ALL ON public.ai_summary_cache TO service_role;
ALTER TABLE public.ai_summary_cache ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "ai_summary_cache team access" ON public.ai_summary_cache FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.arena_battles TO anon, authenticated;
GRANT ALL ON public.arena_battles TO service_role;
ALTER TABLE public.arena_battles ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "arena_battles team access" ON public.arena_battles FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.arena_models TO anon, authenticated;
GRANT ALL ON public.arena_models TO service_role;
ALTER TABLE public.arena_models ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "arena_models team access" ON public.arena_models FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.arena_ratings TO anon, authenticated;
GRANT ALL ON public.arena_ratings TO service_role;
ALTER TABLE public.arena_ratings ENABLE ROW LEVEL SECURITY;
DO $guard$ BEGIN CREATE POLICY "arena_ratings team access" ON public.arena_ratings FOR ALL TO anon, authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.arena_votes TO anon, authenticated;
GRANT ALL ON public.arena_votes TO service_role;
ALTER TABLE public.arena_votes ENABLE ROW LEVEL SECURITY;
