DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_medium" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_source" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "amenities" SET DEFAULT '{}'::text[]; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "customer_name" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "outcome" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "phone" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "content" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "url" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "word_count" SET DEFAULT 0; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "customer_name" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "decided_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "decided_by" uuid; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "hub_request_id" uuid NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "lead_id" uuid; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "notes" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "phone" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "preferred_date" date; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "preferred_time" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "project" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "site_visit_id" uuid; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "status" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "visitors" numeric DEFAULT 0; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "phone" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "message_type" SET DEFAULT 'text'::public.message_type; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "provider" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "sender_type" SET DEFAULT 'agent'::public.sender_type; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "attempts" integer DEFAULT 0; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "delivery_id" uuid NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "event" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "next_attempt_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "payload" jsonb NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "processed_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "processing_error" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "received_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "attempts" SET DEFAULT 0; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "event" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "grant_reason" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "granted_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "role" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "user_id" uuid NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "grant_reason" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "role" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_accountability_reviews' AND c.conname = 'agent_accountability_reviews_agent_id_fkey') THEN
    ALTER TABLE public.agent_accountability_reviews ADD CONSTRAINT "agent_accountability_reviews_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_briefing_acknowledgements' AND c.conname = 'agent_briefing_acknowledgements_agent_id_fkey') THEN
    ALTER TABLE public.agent_briefing_acknowledgements ADD CONSTRAINT "agent_briefing_acknowledgements_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_contribution_reviews' AND c.conname = 'agent_contribution_reviews_report_id_fkey') THEN
    ALTER TABLE public.agent_contribution_reviews ADD CONSTRAINT "agent_contribution_reviews_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES public.agent_daily_contributions ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_daily_contributions' AND c.conname = 'agent_daily_contributions_agent_id_fkey') THEN
    ALTER TABLE public.agent_daily_contributions ADD CONSTRAINT "agent_daily_contributions_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_daily_target_history' AND c.conname = 'agent_daily_target_history_actor_profile_id_fkey') THEN
    ALTER TABLE public.agent_daily_target_history ADD CONSTRAINT "agent_daily_target_history_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_daily_target_history' AND c.conname = 'agent_daily_target_history_agent_id_fkey') THEN
    ALTER TABLE public.agent_daily_target_history ADD CONSTRAINT "agent_daily_target_history_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_demerit_cancellations' AND c.conname = 'agent_demerit_cancellations_review_id_fkey') THEN
    ALTER TABLE public.agent_demerit_cancellations ADD CONSTRAINT "agent_demerit_cancellations_review_id_fkey" FOREIGN KEY ("review_id") REFERENCES public.agent_accountability_reviews ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_devices' AND c.conname = 'agent_devices_profile_id_fkey') THEN
    ALTER TABLE public.agent_devices ADD CONSTRAINT "agent_devices_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_drafts' AND c.conname = 'agent_lead_drafts_agent_id_fkey') THEN
    ALTER TABLE public.agent_lead_drafts ADD CONSTRAINT "agent_lead_drafts_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_receipts' AND c.conname = 'agent_lead_receipts_agent_id_fkey') THEN
    ALTER TABLE public.agent_lead_receipts ADD CONSTRAINT "agent_lead_receipts_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_receipts' AND c.conname = 'agent_lead_receipts_lead_id_fkey') THEN
    ALTER TABLE public.agent_lead_receipts ADD CONSTRAINT "agent_lead_receipts_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_submission_requests' AND c.conname = 'agent_lead_submission_requests_agent_id_fkey') THEN
    ALTER TABLE public.agent_lead_submission_requests ADD CONSTRAINT "agent_lead_submission_requests_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_whatsapp_alerts' AND c.conname = 'agent_whatsapp_alerts_agent_id_fkey') THEN
    ALTER TABLE public.agent_whatsapp_alerts ADD CONSTRAINT "agent_whatsapp_alerts_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN others THEN NULL;
END $guard$;
