DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'doc_pages' AND c.conname = 'doc_pages_updated_by_fkey') THEN
    ALTER TABLE public.doc_pages ADD CONSTRAINT "doc_pages_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'drive_agent_folders' AND c.conname = 'drive_agent_folders_profile_id_fkey') THEN
    ALTER TABLE public.drive_agent_folders ADD CONSTRAINT "drive_agent_folders_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'executive_vip_recovery_reviews' AND c.conname = 'executive_vip_recovery_reviews_lead_id_fkey') THEN
    ALTER TABLE public.executive_vip_recovery_reviews ADD CONSTRAINT "executive_vip_recovery_reviews_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'follow_up_events' AND c.conname = 'follow_up_events_agent_id_fkey') THEN
    ALTER TABLE public.follow_up_events ADD CONSTRAINT "follow_up_events_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'follow_up_events' AND c.conname = 'follow_up_events_lead_id_fkey') THEN
    ALTER TABLE public.follow_up_events ADD CONSTRAINT "follow_up_events_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'follow_up_events' AND c.conname = 'follow_up_events_parent_follow_up_id_fkey') THEN
    ALTER TABLE public.follow_up_events ADD CONSTRAINT "follow_up_events_parent_follow_up_id_fkey" FOREIGN KEY ("parent_follow_up_id") REFERENCES public.follow_up_events ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'follow_up_events' AND c.conname = 'follow_up_events_recording_id_fkey') THEN
    ALTER TABLE public.follow_up_events ADD CONSTRAINT "follow_up_events_recording_id_fkey" FOREIGN KEY ("recording_id") REFERENCES public.call_recordings ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'follow_up_events' AND c.conname = 'follow_up_events_report_id_fkey') THEN
    ALTER TABLE public.follow_up_events ADD CONSTRAINT "follow_up_events_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES public.call_reports ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'inventory_requirements' AND c.conname = 'inventory_requirements_created_by_fkey') THEN
    ALTER TABLE public.inventory_requirements ADD CONSTRAINT "inventory_requirements_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'it_notice_recipients' AND c.conname = 'it_notice_recipients_notice_id_fkey') THEN
    ALTER TABLE public.it_notice_recipients ADD CONSTRAINT "it_notice_recipients_notice_id_fkey" FOREIGN KEY ("notice_id") REFERENCES public.it_notices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'it_notice_recipients' AND c.conname = 'it_notice_recipients_profile_id_fkey') THEN
    ALTER TABLE public.it_notice_recipients ADD CONSTRAINT "it_notice_recipients_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'it_notice_replies' AND c.conname = 'it_notice_replies_notice_id_fkey') THEN
    ALTER TABLE public.it_notice_replies ADD CONSTRAINT "it_notice_replies_notice_id_fkey" FOREIGN KEY ("notice_id") REFERENCES public.it_notices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'it_notice_replies' AND c.conname = 'it_notice_replies_profile_id_fkey') THEN
    ALTER TABLE public.it_notice_replies ADD CONSTRAINT "it_notice_replies_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'it_notices' AND c.conname = 'it_notices_author_profile_id_fkey') THEN
    ALTER TABLE public.it_notices ADD CONSTRAINT "it_notices_author_profile_id_fkey" FOREIGN KEY ("author_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'it_officer_onboarding' AND c.conname = 'it_officer_onboarding_profile_id_fkey') THEN
    ALTER TABLE public.it_officer_onboarding ADD CONSTRAINT "it_officer_onboarding_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_assignments' AND c.conname = 'lead_assignments_changed_by_fkey') THEN
    ALTER TABLE public.lead_assignments ADD CONSTRAINT "lead_assignments_changed_by_fkey" FOREIGN KEY ("changed_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_assignments' AND c.conname = 'lead_assignments_from_agent_id_fkey') THEN
    ALTER TABLE public.lead_assignments ADD CONSTRAINT "lead_assignments_from_agent_id_fkey" FOREIGN KEY ("from_agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_assignments' AND c.conname = 'lead_assignments_lead_id_fkey') THEN
    ALTER TABLE public.lead_assignments ADD CONSTRAINT "lead_assignments_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_assignments' AND c.conname = 'lead_assignments_to_agent_id_fkey') THEN
    ALTER TABLE public.lead_assignments ADD CONSTRAINT "lead_assignments_to_agent_id_fkey" FOREIGN KEY ("to_agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_classifications' AND c.conname = 'lead_classifications_agent_id_fkey') THEN
    ALTER TABLE public.lead_classifications ADD CONSTRAINT "lead_classifications_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_classifications' AND c.conname = 'lead_classifications_lead_id_fkey') THEN
    ALTER TABLE public.lead_classifications ADD CONSTRAINT "lead_classifications_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_classifications' AND c.conname = 'lead_classifications_report_id_fkey') THEN
    ALTER TABLE public.lead_classifications ADD CONSTRAINT "lead_classifications_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES public.call_reports ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_distribution_runs' AND c.conname = 'lead_distribution_runs_actor_profile_id_fkey') THEN
    ALTER TABLE public.lead_distribution_runs ADD CONSTRAINT "lead_distribution_runs_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_events' AND c.conname = 'lead_events_agent_id_fkey') THEN
    ALTER TABLE public.lead_events ADD CONSTRAINT "lead_events_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_events' AND c.conname = 'lead_events_lead_id_fkey') THEN
    ALTER TABLE public.lead_events ADD CONSTRAINT "lead_events_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'lead_extra_grants' AND c.conname = 'lead_extra_grants_agent_profile_id_fkey') THEN
    ALTER TABLE public.lead_extra_grants ADD CONSTRAINT "lead_extra_grants_agent_profile_id_fkey" FOREIGN KEY ("agent_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
