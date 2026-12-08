DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "event_type" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "provider" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "signature_valid" SET DEFAULT false; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "amenities" text[] DEFAULT '{}'::text[]; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "budget_max_bdt" numeric DEFAULT 0; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "budget_min_bdt" numeric DEFAULT 0; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "customer_name" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "facing" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "hub_request_id" uuid NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "lead_id" uuid; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "message" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "outcome" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "page_url" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "phone" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "project" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "property_type" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_campaign" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_medium" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_source" text DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "amenities" SET DEFAULT '{}'::text[]; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "customer_name" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "outcome" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "phone" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "content" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "fetched_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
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
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "phone" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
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
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "next_attempt_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "received_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "grant_reason" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "granted_at" timestamptz DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "role" text NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "user_id" uuid NOT NULL; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "grant_reason" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "granted_at" SET DEFAULT now(); EXCEPTION WHEN others THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "role" SET DEFAULT ''; EXCEPTION WHEN others THEN NULL; END $guard$;

DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_accountability_reviews' AND c.conname = 'agent_accountability_reviews_agent_id_fkey') THEN
    ALTER TABLE public.agent_accountability_reviews ADD CONSTRAINT "agent_accountability_reviews_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_briefing_acknowledgements' AND c.conname = 'agent_briefing_acknowledgements_agent_id_fkey') THEN
    ALTER TABLE public.agent_briefing_acknowledgements ADD CONSTRAINT "agent_briefing_acknowledgements_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_contribution_reviews' AND c.conname = 'agent_contribution_reviews_report_id_fkey') THEN
    ALTER TABLE public.agent_contribution_reviews ADD CONSTRAINT "agent_contribution_reviews_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES public.agent_daily_contributions ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_daily_contributions' AND c.conname = 'agent_daily_contributions_agent_id_fkey') THEN
    ALTER TABLE public.agent_daily_contributions ADD CONSTRAINT "agent_daily_contributions_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
