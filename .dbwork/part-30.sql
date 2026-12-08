DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_csat' AND c.conname = 'support_csat_conversation_id_fkey') THEN
    ALTER TABLE public.support_csat ADD CONSTRAINT "support_csat_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES public.support_conversations ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_messages' AND c.conname = 'support_messages_author_profile_id_fkey') THEN
    ALTER TABLE public.support_messages ADD CONSTRAINT "support_messages_author_profile_id_fkey" FOREIGN KEY ("author_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_messages' AND c.conname = 'support_messages_conversation_id_fkey') THEN
    ALTER TABLE public.support_messages ADD CONSTRAINT "support_messages_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES public.support_conversations ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_notes' AND c.conname = 'support_notes_author_profile_id_fkey') THEN
    ALTER TABLE public.support_notes ADD CONSTRAINT "support_notes_author_profile_id_fkey" FOREIGN KEY ("author_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_notes' AND c.conname = 'support_notes_conversation_id_fkey') THEN
    ALTER TABLE public.support_notes ADD CONSTRAINT "support_notes_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES public.support_conversations ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_notes' AND c.conname = 'support_notes_customer_id_fkey') THEN
    ALTER TABLE public.support_notes ADD CONSTRAINT "support_notes_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES public.support_customers ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_notes' AND c.conname = 'support_notes_ticket_id_fkey') THEN
    ALTER TABLE public.support_notes ADD CONSTRAINT "support_notes_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES public.support_tickets ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_ticket_events' AND c.conname = 'support_ticket_events_actor_profile_id_fkey') THEN
    ALTER TABLE public.support_ticket_events ADD CONSTRAINT "support_ticket_events_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_ticket_events' AND c.conname = 'support_ticket_events_ticket_id_fkey') THEN
    ALTER TABLE public.support_ticket_events ADD CONSTRAINT "support_ticket_events_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES public.support_tickets ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_tickets' AND c.conname = 'support_tickets_assignee_profile_id_fkey') THEN
    ALTER TABLE public.support_tickets ADD CONSTRAINT "support_tickets_assignee_profile_id_fkey" FOREIGN KEY ("assignee_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_tickets' AND c.conname = 'support_tickets_conversation_id_fkey') THEN
    ALTER TABLE public.support_tickets ADD CONSTRAINT "support_tickets_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES public.support_conversations ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_tickets' AND c.conname = 'support_tickets_created_by_profile_id_fkey') THEN
    ALTER TABLE public.support_tickets ADD CONSTRAINT "support_tickets_created_by_profile_id_fkey" FOREIGN KEY ("created_by_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_tickets' AND c.conname = 'support_tickets_customer_id_fkey') THEN
    ALTER TABLE public.support_tickets ADD CONSTRAINT "support_tickets_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES public.support_customers ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'sync_events' AND c.conname = 'sync_events_agent_id_fkey') THEN
    ALTER TABLE public.sync_events ADD CONSTRAINT "sync_events_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'sync_events' AND c.conname = 'sync_events_device_id_fkey') THEN
    ALTER TABLE public.sync_events ADD CONSTRAINT "sync_events_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES public.agent_devices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'system_alerts' AND c.conname = 'system_alerts_acknowledged_by_fkey') THEN
    ALTER TABLE public.system_alerts ADD CONSTRAINT "system_alerts_acknowledged_by_fkey" FOREIGN KEY ("acknowledged_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_admins' AND c.conname = 'team_support_admins_profile_id_fkey') THEN
    ALTER TABLE public.team_support_admins ADD CONSTRAINT "team_support_admins_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_replies' AND c.conname = 'team_support_replies_author_profile_id_fkey') THEN
    ALTER TABLE public.team_support_replies ADD CONSTRAINT "team_support_replies_author_profile_id_fkey" FOREIGN KEY ("author_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_replies' AND c.conname = 'team_support_replies_ticket_id_fkey') THEN
    ALTER TABLE public.team_support_replies ADD CONSTRAINT "team_support_replies_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES public.team_support_tickets ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_tickets' AND c.conname = 'team_support_tickets_agent_profile_id_fkey') THEN
    ALTER TABLE public.team_support_tickets ADD CONSTRAINT "team_support_tickets_agent_profile_id_fkey" FOREIGN KEY ("agent_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'team_support_tickets' AND c.conname = 'team_support_tickets_assigned_profile_id_fkey') THEN
    ALTER TABLE public.team_support_tickets ADD CONSTRAINT "team_support_tickets_assigned_profile_id_fkey" FOREIGN KEY ("assigned_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'version_data_ledger' AND c.conname = 'version_data_ledger_device_id_fkey') THEN
    ALTER TABLE public.version_data_ledger ADD CONSTRAINT "version_data_ledger_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES public.agent_devices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'website_enquiries' AND c.conname = 'website_enquiries_lead_id_fkey') THEN
    ALTER TABLE public.website_enquiries ADD CONSTRAINT "website_enquiries_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'website_visit_requests' AND c.conname = 'website_visit_requests_lead_id_fkey') THEN
    ALTER TABLE public.website_visit_requests ADD CONSTRAINT "website_visit_requests_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'website_visit_requests' AND c.conname = 'website_visit_requests_site_visit_id_fkey') THEN
    ALTER TABLE public.website_visit_requests ADD CONSTRAINT "website_visit_requests_site_visit_id_fkey" FOREIGN KEY ("site_visit_id") REFERENCES public.site_visits ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
