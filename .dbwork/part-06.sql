ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "device_reported_duration_seconds" integer DEFAULT 0;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "duration_seconds" integer DEFAULT 0;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "duration_source" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "duration_synced_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "duration_verified_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "duration_verified_by" uuid;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "evaluation_answers" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "evaluation_model" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "evaluation_score" integer DEFAULT 0;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "follow_up_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "follow_up_priority" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "grade" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "interest" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "next_action" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "next_best_action" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "no_follow_up_note" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "no_follow_up_reason" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "phone_number" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "reason" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "recording_id" uuid;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "requirement" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "smart_reasons" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "submitted_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "summary" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "temperature" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "call_ended_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "channel" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "connected" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "connection_verified" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "duration_seconds" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_reports ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.consent_records (
  "channel" text DEFAULT '',
  "consent_type" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "granted" boolean DEFAULT false,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "note" text DEFAULT '',
  "phone_number" text NOT NULL,
  "recorded_by" uuid,
  "source" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "channel" text DEFAULT '';
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "consent_type" text DEFAULT '';
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "granted" boolean DEFAULT false;
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "phone_number" text NOT NULL;
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "recorded_by" uuid;
ALTER TABLE public.consent_records ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.consent_records ALTER COLUMN "channel" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.consent_records ALTER COLUMN "consent_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.consent_records ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.consent_records ALTER COLUMN "granted" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.consent_records ALTER COLUMN "phone_number" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.consent_records ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.credential_incidents (
  "actor" text DEFAULT '',
  "actor_label" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "note" text NOT NULL,
  "service" text NOT NULL,
  "status" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.credential_incidents ADD COLUMN IF NOT EXISTS "actor" text DEFAULT '';
ALTER TABLE public.credential_incidents ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.credential_incidents ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.credential_incidents ADD COLUMN IF NOT EXISTS "note" text NOT NULL;
ALTER TABLE public.credential_incidents ADD COLUMN IF NOT EXISTS "service" text NOT NULL;
ALTER TABLE public.credential_incidents ADD COLUMN IF NOT EXISTS "status" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.credential_incidents ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.credential_incidents ALTER COLUMN "note" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.credential_incidents ALTER COLUMN "service" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.credential_incidents ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.crm_activities (
  "actor_user_id" uuid,
  "agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "detail" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "lead_id" uuid,
  "occurred_at" timestamptz DEFAULT now(),
  "summary" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "actor_user_id" uuid;
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "detail" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "occurred_at" timestamptz DEFAULT now();
ALTER TABLE public.crm_activities ADD COLUMN IF NOT EXISTS "summary" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.crm_activities ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_activities ALTER COLUMN "detail" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_activities ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_activities ALTER COLUMN "occurred_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_activities ALTER COLUMN "summary" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.crm_backup_runs (
  "backup_date" date NOT NULL,
  "checksum" text DEFAULT '',
  "counts" jsonb DEFAULT '{}'::jsonb,
  "created_at" timestamptz DEFAULT now(),
  "error" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "size_bytes" numeric DEFAULT 0,
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.crm_backup_runs ADD COLUMN IF NOT EXISTS "backup_date" date NOT NULL;
ALTER TABLE public.crm_backup_runs ADD COLUMN IF NOT EXISTS "checksum" text DEFAULT '';
ALTER TABLE public.crm_backup_runs ADD COLUMN IF NOT EXISTS "counts" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.crm_backup_runs ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.crm_backup_runs ADD COLUMN IF NOT EXISTS "error" text DEFAULT '';
ALTER TABLE public.crm_backup_runs ADD COLUMN IF NOT EXISTS "size_bytes" numeric DEFAULT 0;
ALTER TABLE public.crm_backup_runs ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.crm_backup_runs ALTER COLUMN "counts" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_backup_runs ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_backup_runs ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.crm_backup_secret (
  "id" numeric NOT NULL DEFAULT gen_random_uuid(),
  "token" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.crm_backup_secret ADD COLUMN IF NOT EXISTS "token" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.crm_backup_secret ALTER COLUMN "token" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.crm_usage_events (
  "amount_basis" text NOT NULL,
  "cost_amount" numeric DEFAULT 0,
  "cost_currency" text DEFAULT '',
  "credits" numeric DEFAULT 0,
  "event_type" text NOT NULL,
  "evidence" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "model" text DEFAULT '',
  "month_bucket" text DEFAULT '',
  "occurred_at" timestamptz NOT NULL,
  "operation" text NOT NULL,
  "quantity" integer DEFAULT 0,
  "quantity_unit" text DEFAULT '',
  "recorded_at" timestamptz DEFAULT now(),
  "source" text NOT NULL,
  "source_event_id" uuid NOT NULL,
  "usage_class" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "amount_basis" text NOT NULL;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "cost_amount" numeric DEFAULT 0;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "cost_currency" text DEFAULT '';
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "credits" numeric DEFAULT 0;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "event_type" text NOT NULL;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "evidence" text NOT NULL;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "model" text DEFAULT '';
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "month_bucket" text DEFAULT '';
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "occurred_at" timestamptz NOT NULL;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "operation" text NOT NULL;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "quantity" integer DEFAULT 0;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "quantity_unit" text DEFAULT '';
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "recorded_at" timestamptz DEFAULT now();
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "source" text NOT NULL;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "source_event_id" uuid NOT NULL;
ALTER TABLE public.crm_usage_events ADD COLUMN IF NOT EXISTS "usage_class" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "amount_basis" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "event_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "evidence" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "month_bucket" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "occurred_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "operation" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "recorded_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
