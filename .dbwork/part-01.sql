
DO $guard$ BEGIN CREATE TYPE public.agent_presence AS ENUM ('on_call','idle','offline'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.app_role AS ENUM ('admin','team_leader','agent'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.call_direction AS ENUM ('outgoing','incoming_callback'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.call_sentiment AS ENUM ('positive','neutral','negative','critical'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.lead_pipeline_stage AS ENUM ('enquiry','proposal','offer','booking','close'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.lead_status AS ENUM ('pending','contacted','follow_up','closed'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.maintenance_payment_status AS ENUM ('unpaid','pending','verified'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.maintenance_unlock_status AS ENUM ('none','requested','approved','denied','expired'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.message_type AS ENUM ('text','voice_note','image','document'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.sender_type AS ENUM ('agent','customer'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE TYPE public.sync_status AS ENUM ('uploaded','verified','failed'); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;

DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_accountability_reviews (
  "agent_id" uuid NOT NULL,
  "approval_note" text DEFAULT '',
  "assigned_count" integer DEFAULT 0,
  "business_date" date NOT NULL,
  "completed_count" integer DEFAULT 0,
  "created_at" timestamptz DEFAULT now(),
  "eligible_count" integer DEFAULT 0,
  "evidence" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "missed_reports" numeric DEFAULT 0,
  "overdue_followups" numeric DEFAULT 0,
  "pending_count" integer DEFAULT 0,
  "pending_percent" integer DEFAULT 0,
  "review_history" jsonb DEFAULT '{}'::jsonb,
  "reviewed_at" timestamptz DEFAULT now(),
  "reviewed_by" uuid,
  "status" text DEFAULT '',
  "trigger_reason" text NOT NULL,
  "unlock_for_date" date NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "approval_note" text DEFAULT '';
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "assigned_count" integer DEFAULT 0;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "business_date" date NOT NULL;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "completed_count" integer DEFAULT 0;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "eligible_count" integer DEFAULT 0;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "evidence" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "missed_reports" numeric DEFAULT 0;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "overdue_followups" numeric DEFAULT 0;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "pending_count" integer DEFAULT 0;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "pending_percent" integer DEFAULT 0;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "review_history" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "reviewed_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "reviewed_by" uuid;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "trigger_reason" text NOT NULL;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "unlock_for_date" date NOT NULL;
ALTER TABLE public.agent_accountability_reviews ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "assigned_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "completed_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "eligible_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "evidence" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "missed_reports" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "overdue_followups" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "pending_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "pending_percent" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "review_history" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "trigger_reason" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_briefing_acknowledgements (
  "acknowledged_at" timestamptz DEFAULT now(),
  "agent_id" uuid NOT NULL,
  "business_date" date NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "policy_version" text NOT NULL,
  "source" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_briefing_acknowledgements ADD COLUMN IF NOT EXISTS "acknowledged_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_briefing_acknowledgements ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_briefing_acknowledgements ADD COLUMN IF NOT EXISTS "business_date" date NOT NULL;
ALTER TABLE public.agent_briefing_acknowledgements ADD COLUMN IF NOT EXISTS "policy_version" text NOT NULL;
ALTER TABLE public.agent_briefing_acknowledgements ADD COLUMN IF NOT EXISTS "source" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_briefing_acknowledgements ALTER COLUMN "acknowledged_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_briefing_acknowledgements ALTER COLUMN "policy_version" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_briefing_acknowledgements ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_contribution_reviews (
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "note" text DEFAULT '',
  "report_id" uuid NOT NULL,
  "reviewer" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_contribution_reviews ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_contribution_reviews ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.agent_contribution_reviews ADD COLUMN IF NOT EXISTS "report_id" uuid NOT NULL;
ALTER TABLE public.agent_contribution_reviews ADD COLUMN IF NOT EXISTS "reviewer" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_contribution_reviews ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_contribution_reviews ALTER COLUMN "reviewer" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_daily_contributions (
  "agent_id" uuid NOT NULL,
  "business_date" date NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "source" text DEFAULT '',
  "summary" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_daily_contributions ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_daily_contributions ADD COLUMN IF NOT EXISTS "business_date" date NOT NULL;
ALTER TABLE public.agent_daily_contributions ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_daily_contributions ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.agent_daily_contributions ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.agent_daily_contributions ADD COLUMN IF NOT EXISTS "summary" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_contributions ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_contributions ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_contributions ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_contributions ALTER COLUMN "summary" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_daily_target_history (
  "actor_label" text DEFAULT '',
  "actor_profile_id" uuid,
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "effective_day" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "target" numeric NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_daily_target_history ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.agent_daily_target_history ADD COLUMN IF NOT EXISTS "actor_profile_id" uuid;
ALTER TABLE public.agent_daily_target_history ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.agent_daily_target_history ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_daily_target_history ADD COLUMN IF NOT EXISTS "effective_day" text NOT NULL;
ALTER TABLE public.agent_daily_target_history ADD COLUMN IF NOT EXISTS "target" numeric NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_target_history ALTER COLUMN "actor_label" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_target_history ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_target_history ALTER COLUMN "effective_day" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_daily_target_history ALTER COLUMN "target" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_demerit_cancellations (
  "cancelled_by" uuid,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "reason" text NOT NULL,
  "review_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_demerit_cancellations ADD COLUMN IF NOT EXISTS "cancelled_by" uuid;
ALTER TABLE public.agent_demerit_cancellations ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.agent_demerit_cancellations ADD COLUMN IF NOT EXISTS "reason" text NOT NULL;
ALTER TABLE public.agent_demerit_cancellations ADD COLUMN IF NOT EXISTS "review_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.agent_demerit_cancellations ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.agent_demerit_cancellations ALTER COLUMN "reason" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_devices (
  "android_version" text DEFAULT '',
  "app_version" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "device_label" text DEFAULT '',
  "device_uid" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "last_seen_at" timestamptz DEFAULT now(),
  "manufacturer" text DEFAULT '',
  "mic_permission" text DEFAULT '',
  "model" text DEFAULT '',
  "phone_number" text DEFAULT '',
  "platform" text DEFAULT '',
  "profile_id" uuid NOT NULL,
  "readiness_reported_at" timestamptz DEFAULT now(),
  "recording_capable" boolean DEFAULT false,
  "recording_checked_at" timestamptz DEFAULT now(),
  "recording_consent" text DEFAULT '',
  "recording_consent_version" integer DEFAULT 0,
  "recording_mode" text DEFAULT '',
  "recording_note" text DEFAULT '',
  "recording_tested" boolean DEFAULT false,
  "revoked_at" timestamptz DEFAULT now(),
  "sim_verified_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "token_hash" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.agent_devices ADD COLUMN IF NOT EXISTS "android_version" text DEFAULT '';
