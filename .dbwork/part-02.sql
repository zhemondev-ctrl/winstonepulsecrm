ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "app_version" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "device_label" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "device_uid" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "last_seen_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "manufacturer" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "mic_permission" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "model" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "phone_number" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "platform" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "profile_id" uuid NOT NULL;
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "readiness_reported_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "recording_capable" boolean DEFAULT false;
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "recording_checked_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "recording_consent" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "recording_consent_version" integer DEFAULT 0;
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "recording_mode" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "recording_note" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "recording_tested" boolean DEFAULT false;
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "revoked_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "sim_verified_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "token_hash" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_devices ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_devices ALTER COLUMN "last_seen_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_devices ALTER COLUMN "platform" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_devices ALTER COLUMN "recording_tested" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_devices ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_devices ALTER COLUMN "token_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_lead_drafts (
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "fields" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "revision" numeric DEFAULT 0,
  "submitted_at" timestamptz DEFAULT now(),
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_lead_drafts ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_lead_drafts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_lead_drafts ADD COLUMN IF NOT EXISTS "fields" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.agent_lead_drafts ADD COLUMN IF NOT EXISTS "revision" numeric DEFAULT 0;
ALTER TABLE public.agent_lead_drafts ADD COLUMN IF NOT EXISTS "submitted_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_lead_drafts ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.agent_lead_drafts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_drafts ALTER COLUMN "fields" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_drafts ALTER COLUMN "revision" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_drafts ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_lead_receipts (
  "accepted_at" timestamptz DEFAULT now(),
  "agent_id" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "request_key" text NOT NULL,
  "row_index" integer NOT NULL,
  "work_day" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_lead_receipts ADD COLUMN IF NOT EXISTS "accepted_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_lead_receipts ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_lead_receipts ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.agent_lead_receipts ADD COLUMN IF NOT EXISTS "request_key" text NOT NULL;
ALTER TABLE public.agent_lead_receipts ADD COLUMN IF NOT EXISTS "row_index" integer NOT NULL;
ALTER TABLE public.agent_lead_receipts ADD COLUMN IF NOT EXISTS "work_day" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.agent_lead_receipts ALTER COLUMN "accepted_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_receipts ALTER COLUMN "request_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_receipts ALTER COLUMN "row_index" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_receipts ALTER COLUMN "work_day" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_lead_submission_requests (
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "payload_hash" text NOT NULL,
  "request_key" text NOT NULL,
  "result" jsonb NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_lead_submission_requests ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_lead_submission_requests ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_lead_submission_requests ADD COLUMN IF NOT EXISTS "payload_hash" text NOT NULL;
ALTER TABLE public.agent_lead_submission_requests ADD COLUMN IF NOT EXISTS "request_key" text NOT NULL;
ALTER TABLE public.agent_lead_submission_requests ADD COLUMN IF NOT EXISTS "result" jsonb NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_submission_requests ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_submission_requests ALTER COLUMN "payload_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_submission_requests ALTER COLUMN "request_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_lead_submission_requests ALTER COLUMN "result" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_whatsapp_alerts (
  "agent_id" uuid NOT NULL,
  "counts" jsonb DEFAULT '{}'::jsonb,
  "created_at" timestamptz DEFAULT now(),
  "dedupe_key" text NOT NULL,
  "delivered_at" timestamptz DEFAULT now(),
  "error_detail" text DEFAULT '',
  "failed_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "provider_message_id" uuid,
  "read_at" timestamptz DEFAULT now(),
  "sent_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "template" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "work_date" date NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "counts" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "dedupe_key" text NOT NULL;
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "delivered_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "error_detail" text DEFAULT '';
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "failed_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "provider_message_id" uuid;
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "read_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "sent_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "template" text NOT NULL;
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_alerts ADD COLUMN IF NOT EXISTS "work_date" date NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_alerts ALTER COLUMN "counts" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_alerts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_alerts ALTER COLUMN "dedupe_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_alerts ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_alerts ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_alerts ALTER COLUMN "template" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_alerts ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_whatsapp_optins (
  "agent_id" uuid NOT NULL,
  "opt_out_source" text DEFAULT '',
  "opted_in" boolean DEFAULT false,
  "opted_in_at" timestamptz DEFAULT now(),
  "opted_out_at" timestamptz DEFAULT now(),
  "updated_at" timestamptz DEFAULT now(),
  "whatsapp_number" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_whatsapp_optins ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_whatsapp_optins ADD COLUMN IF NOT EXISTS "opt_out_source" text DEFAULT '';
ALTER TABLE public.agent_whatsapp_optins ADD COLUMN IF NOT EXISTS "opted_in" boolean DEFAULT false;
ALTER TABLE public.agent_whatsapp_optins ADD COLUMN IF NOT EXISTS "opted_in_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_optins ADD COLUMN IF NOT EXISTS "opted_out_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_optins ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_whatsapp_optins ADD COLUMN IF NOT EXISTS "whatsapp_number" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_optins ALTER COLUMN "opted_in" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_optins ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_whatsapp_optins ALTER COLUMN "whatsapp_number" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.ai_summary_cache (
  "content_hash" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "model" text NOT NULL,
  "summary" jsonb NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.ai_summary_cache ADD COLUMN IF NOT EXISTS "content_hash" text NOT NULL;
ALTER TABLE public.ai_summary_cache ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.ai_summary_cache ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.ai_summary_cache ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.ai_summary_cache ADD COLUMN IF NOT EXISTS "model" text NOT NULL;
ALTER TABLE public.ai_summary_cache ADD COLUMN IF NOT EXISTS "summary" jsonb NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.ai_summary_cache ALTER COLUMN "content_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_summary_cache ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_summary_cache ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_summary_cache ALTER COLUMN "model" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_summary_cache ALTER COLUMN "summary" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.ai_usage_events (
  "actor_profile_id" uuid,
  "category" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "detail" text DEFAULT '',
  "est_credits" numeric NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "model" text DEFAULT '',
  "units" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.ai_usage_events ADD COLUMN IF NOT EXISTS "actor_profile_id" uuid;
