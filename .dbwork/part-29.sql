DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'project_discussion_notes' AND c.conname = 'project_discussion_notes_project_id_fkey') THEN
    ALTER TABLE public.project_discussion_notes ADD CONSTRAINT "project_discussion_notes_project_id_fkey" FOREIGN KEY ("project_id") REFERENCES public.project_catalog ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'project_sales_updates' AND c.conname = 'project_sales_updates_lead_id_fkey') THEN
    ALTER TABLE public.project_sales_updates ADD CONSTRAINT "project_sales_updates_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'project_sales_updates' AND c.conname = 'project_sales_updates_project_id_fkey') THEN
    ALTER TABLE public.project_sales_updates ADD CONSTRAINT "project_sales_updates_project_id_fkey" FOREIGN KEY ("project_id") REFERENCES public.project_catalog ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'project_units' AND c.conname = 'project_units_project_id_fkey') THEN
    ALTER TABLE public.project_units ADD CONSTRAINT "project_units_project_id_fkey" FOREIGN KEY ("project_id") REFERENCES public.project_catalog ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'push_tokens' AND c.conname = 'push_tokens_device_id_fkey') THEN
    ALTER TABLE public.push_tokens ADD CONSTRAINT "push_tokens_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES public.agent_devices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'push_tokens' AND c.conname = 'push_tokens_profile_id_fkey') THEN
    ALTER TABLE public.push_tokens ADD CONSTRAINT "push_tokens_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'recorder_insights' AND c.conname = 'recorder_insights_agent_id_fkey') THEN
    ALTER TABLE public.recorder_insights ADD CONSTRAINT "recorder_insights_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'recorder_insights' AND c.conname = 'recorder_insights_recording_id_fkey') THEN
    ALTER TABLE public.recorder_insights ADD CONSTRAINT "recorder_insights_recording_id_fkey" FOREIGN KEY ("recording_id") REFERENCES public.call_recordings ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'recording_drive_backups' AND c.conname = 'recording_drive_backups_call_recording_id_fkey') THEN
    ALTER TABLE public.recording_drive_backups ADD CONSTRAINT "recording_drive_backups_call_recording_id_fkey" FOREIGN KEY ("call_recording_id") REFERENCES public.call_recordings ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'runtime_error_occurrences' AND c.conname = 'runtime_error_occurrences_issue_id_fkey') THEN
    ALTER TABLE public.runtime_error_occurrences ADD CONSTRAINT "runtime_error_occurrences_issue_id_fkey" FOREIGN KEY ("issue_id") REFERENCES public.runtime_error_issues ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'security_findings' AND c.conname = 'security_findings_report_id_fkey') THEN
    ALTER TABLE public.security_findings ADD CONSTRAINT "security_findings_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES public.security_scan_reports ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'self_lead_attribution' AND c.conname = 'self_lead_attribution_collector_id_fkey') THEN
    ALTER TABLE public.self_lead_attribution ADD CONSTRAINT "self_lead_attribution_collector_id_fkey" FOREIGN KEY ("collector_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'self_lead_attribution' AND c.conname = 'self_lead_attribution_lead_id_fkey') THEN
    ALTER TABLE public.self_lead_attribution ADD CONSTRAINT "self_lead_attribution_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'self_lead_attribution' AND c.conname = 'self_lead_attribution_receipt_id_fkey') THEN
    ALTER TABLE public.self_lead_attribution ADD CONSTRAINT "self_lead_attribution_receipt_id_fkey" FOREIGN KEY ("receipt_id") REFERENCES public.agent_lead_receipts ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'service_invoices' AND c.conname = 'service_invoices_verified_by_fkey') THEN
    ALTER TABLE public.service_invoices ADD CONSTRAINT "service_invoices_verified_by_fkey" FOREIGN KEY ("verified_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'sheet_lead_intake_receipts' AND c.conname = 'sheet_lead_intake_receipts_lead_id_fkey') THEN
    ALTER TABLE public.sheet_lead_intake_receipts ADD CONSTRAINT "sheet_lead_intake_receipts_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'site_visits' AND c.conname = 'site_visits_agent_id_fkey') THEN
    ALTER TABLE public.site_visits ADD CONSTRAINT "site_visits_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'site_visits' AND c.conname = 'site_visits_lead_id_fkey') THEN
    ALTER TABLE public.site_visits ADD CONSTRAINT "site_visits_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'social_activity_logs' AND c.conname = 'social_activity_logs_agent_id_fkey') THEN
    ALTER TABLE public.social_activity_logs ADD CONSTRAINT "social_activity_logs_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'social_activity_logs' AND c.conname = 'social_activity_logs_lead_id_fkey') THEN
    ALTER TABLE public.social_activity_logs ADD CONSTRAINT "social_activity_logs_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'social_activity_logs' AND c.conname = 'social_activity_logs_page_id_fkey') THEN
    ALTER TABLE public.social_activity_logs ADD CONSTRAINT "social_activity_logs_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES public.social_pages ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_articles' AND c.conname = 'support_articles_author_profile_id_fkey') THEN
    ALTER TABLE public.support_articles ADD CONSTRAINT "support_articles_author_profile_id_fkey" FOREIGN KEY ("author_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_articles' AND c.conname = 'support_articles_category_id_fkey') THEN
    ALTER TABLE public.support_articles ADD CONSTRAINT "support_articles_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES public.support_article_categories ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_conversations' AND c.conname = 'support_conversations_assignee_profile_id_fkey') THEN
    ALTER TABLE public.support_conversations ADD CONSTRAINT "support_conversations_assignee_profile_id_fkey" FOREIGN KEY ("assignee_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'support_conversations' AND c.conname = 'support_conversations_customer_id_fkey') THEN
    ALTER TABLE public.support_conversations ADD CONSTRAINT "support_conversations_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES public.support_customers ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
