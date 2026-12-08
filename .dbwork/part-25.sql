DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.whatsapp_interactions (
  "agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "delivered_at" timestamptz DEFAULT now(),
  "duration_seconds" integer DEFAULT 0,
  "error_detail" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "media_url" text DEFAULT '',
  "message_content" text DEFAULT '',
  "message_type" public.message_type DEFAULT 'text'::public.message_type,
  "provider" text DEFAULT '',
  "provider_message_id" uuid,
  "read_at" timestamptz DEFAULT now(),
  "sender_type" public.sender_type NOT NULL,
  "status" text DEFAULT '',
  "status_updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "delivered_at" timestamptz DEFAULT now();
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "duration_seconds" integer DEFAULT 0;
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "error_detail" text DEFAULT '';
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "media_url" text DEFAULT '';
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "message_content" text DEFAULT '';
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "message_type" public.message_type DEFAULT 'text'::public.message_type;
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "provider" text DEFAULT '';
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "provider_message_id" uuid;
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "read_at" timestamptz DEFAULT now();
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "sender_type" public.sender_type NOT NULL;
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.whatsapp_interactions ADD COLUMN IF NOT EXISTS "status_updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "message_type" SET DEFAULT 'text'::public.message_type; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "provider" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "sender_type" SET DEFAULT 'agent'::public.sender_type; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_interactions ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.whatsapp_webhook_events (
  "attempts" integer DEFAULT 0,
  "delivery_id" uuid NOT NULL,
  "event" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "next_attempt_at" timestamptz DEFAULT now(),
  "payload" jsonb NOT NULL,
  "processed_at" timestamptz DEFAULT now(),
  "processing_error" text DEFAULT '',
  "received_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "attempts" integer DEFAULT 0;
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "delivery_id" uuid NOT NULL;
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "event" text NOT NULL;
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "next_attempt_at" timestamptz DEFAULT now();
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "payload" jsonb NOT NULL;
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "processed_at" timestamptz DEFAULT now();
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "processing_error" text DEFAULT '';
ALTER TABLE public.whatsapp_webhook_events ADD COLUMN IF NOT EXISTS "received_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "event" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "next_attempt_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.whatsapp_webhook_events ALTER COLUMN "received_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.workspace_role_grants (
  "grant_reason" text NOT NULL,
  "granted_at" timestamptz DEFAULT now(),
  "role" text NOT NULL,
  "user_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "grant_reason" text NOT NULL;
ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "granted_at" timestamptz DEFAULT now();
ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "role" text NOT NULL;
ALTER TABLE public.workspace_role_grants ADD COLUMN IF NOT EXISTS "user_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "grant_reason" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "granted_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.workspace_role_grants ALTER COLUMN "role" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;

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
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_daily_target_history' AND c.conname = 'agent_daily_target_history_actor_profile_id_fkey') THEN
    ALTER TABLE public.agent_daily_target_history ADD CONSTRAINT "agent_daily_target_history_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_daily_target_history' AND c.conname = 'agent_daily_target_history_agent_id_fkey') THEN
    ALTER TABLE public.agent_daily_target_history ADD CONSTRAINT "agent_daily_target_history_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_demerit_cancellations' AND c.conname = 'agent_demerit_cancellations_review_id_fkey') THEN
    ALTER TABLE public.agent_demerit_cancellations ADD CONSTRAINT "agent_demerit_cancellations_review_id_fkey" FOREIGN KEY ("review_id") REFERENCES public.agent_accountability_reviews ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_devices' AND c.conname = 'agent_devices_profile_id_fkey') THEN
    ALTER TABLE public.agent_devices ADD CONSTRAINT "agent_devices_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_drafts' AND c.conname = 'agent_lead_drafts_agent_id_fkey') THEN
    ALTER TABLE public.agent_lead_drafts ADD CONSTRAINT "agent_lead_drafts_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_receipts' AND c.conname = 'agent_lead_receipts_agent_id_fkey') THEN
    ALTER TABLE public.agent_lead_receipts ADD CONSTRAINT "agent_lead_receipts_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_receipts' AND c.conname = 'agent_lead_receipts_lead_id_fkey') THEN
    ALTER TABLE public.agent_lead_receipts ADD CONSTRAINT "agent_lead_receipts_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_lead_submission_requests' AND c.conname = 'agent_lead_submission_requests_agent_id_fkey') THEN
    ALTER TABLE public.agent_lead_submission_requests ADD CONSTRAINT "agent_lead_submission_requests_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_whatsapp_alerts' AND c.conname = 'agent_whatsapp_alerts_agent_id_fkey') THEN
    ALTER TABLE public.agent_whatsapp_alerts ADD CONSTRAINT "agent_whatsapp_alerts_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'agent_whatsapp_optins' AND c.conname = 'agent_whatsapp_optins_agent_id_fkey') THEN
    ALTER TABLE public.agent_whatsapp_optins ADD CONSTRAINT "agent_whatsapp_optins_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
