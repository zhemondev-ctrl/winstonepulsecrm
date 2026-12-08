DO $guard$ BEGIN ALTER TABLE public.lead_distribution_runs ALTER COLUMN "moved" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_distribution_runs ALTER COLUMN "per_agent" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_distribution_runs ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_distribution_runs ALTER COLUMN "trigger" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_distribution_runs ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_events (
  "agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "detail" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "lead_id" uuid,
  "recording_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_events ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.lead_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_events ADD COLUMN IF NOT EXISTS "detail" text DEFAULT '';
ALTER TABLE public.lead_events ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.lead_events ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.lead_events ADD COLUMN IF NOT EXISTS "recording_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.lead_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_events ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_extra_grants (
  "agent_profile_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "granted_by" uuid,
  "granted_by_label" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "quantity" integer NOT NULL,
  "reason" text DEFAULT '',
  "request_id" uuid,
  "source" text DEFAULT '',
  "work_date" date NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "agent_profile_id" uuid NOT NULL;
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "granted_by" uuid;
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "granted_by_label" text DEFAULT '';
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "quantity" integer NOT NULL;
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "reason" text DEFAULT '';
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "request_id" uuid;
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.lead_extra_grants ADD COLUMN IF NOT EXISTS "work_date" date NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_extra_grants ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_extra_grants ALTER COLUMN "quantity" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_extra_grants ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_neglect_notices (
  "agent_id" uuid NOT NULL,
  "assigned_at" timestamptz NOT NULL,
  "business_date" date NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "notice_day" numeric NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_neglect_notices ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.lead_neglect_notices ADD COLUMN IF NOT EXISTS "assigned_at" timestamptz NOT NULL;
ALTER TABLE public.lead_neglect_notices ADD COLUMN IF NOT EXISTS "business_date" date NOT NULL;
ALTER TABLE public.lead_neglect_notices ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_neglect_notices ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_neglect_notices ADD COLUMN IF NOT EXISTS "notice_day" numeric NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_neglect_notices ALTER COLUMN "assigned_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_neglect_notices ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_neglect_notices ALTER COLUMN "notice_day" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_neglect_recalls (
  "agent_id" uuid NOT NULL,
  "assigned_at" timestamptz NOT NULL,
  "business_date" date NOT NULL,
  "evidence" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "reason" text NOT NULL,
  "recalled_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_neglect_recalls ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.lead_neglect_recalls ADD COLUMN IF NOT EXISTS "assigned_at" timestamptz NOT NULL;
ALTER TABLE public.lead_neglect_recalls ADD COLUMN IF NOT EXISTS "business_date" date NOT NULL;
ALTER TABLE public.lead_neglect_recalls ADD COLUMN IF NOT EXISTS "evidence" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.lead_neglect_recalls ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_neglect_recalls ADD COLUMN IF NOT EXISTS "reason" text NOT NULL;
ALTER TABLE public.lead_neglect_recalls ADD COLUMN IF NOT EXISTS "recalled_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.lead_neglect_recalls ALTER COLUMN "assigned_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_neglect_recalls ALTER COLUMN "evidence" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_neglect_recalls ALTER COLUMN "reason" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_neglect_recalls ALTER COLUMN "recalled_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_personal_notes (
  "author_label" text DEFAULT '',
  "author_profile_id" uuid,
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "deleted_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_personal_notes ADD COLUMN IF NOT EXISTS "author_label" text DEFAULT '';
ALTER TABLE public.lead_personal_notes ADD COLUMN IF NOT EXISTS "author_profile_id" uuid;
ALTER TABLE public.lead_personal_notes ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.lead_personal_notes ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_personal_notes ADD COLUMN IF NOT EXISTS "deleted_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_personal_notes ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_personal_notes ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.lead_personal_notes ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_personal_notes ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_personal_notes ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_phone_keys (
  "canonical_phone" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_phone_keys ADD COLUMN IF NOT EXISTS "canonical_phone" text NOT NULL;
ALTER TABLE public.lead_phone_keys ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_phone_keys ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_phone_keys ALTER COLUMN "canonical_phone" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_phone_keys ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_phone_legacy_aliases (
  "canonical_phone" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_phone_legacy_aliases ADD COLUMN IF NOT EXISTS "canonical_phone" text NOT NULL;
ALTER TABLE public.lead_phone_legacy_aliases ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_phone_legacy_aliases ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_phone_legacy_aliases ALTER COLUMN "canonical_phone" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_phone_legacy_aliases ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_state_changes (
  "changed_at" timestamptz DEFAULT now(),
  "changed_by" uuid,
  "correlation_id" uuid,
  "field" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "new_value" text DEFAULT '',
  "old_value" text DEFAULT '',
  "source" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "changed_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "changed_by" uuid;
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "correlation_id" uuid;
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "field" text NOT NULL;
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "new_value" text DEFAULT '';
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "old_value" text DEFAULT '';
ALTER TABLE public.lead_state_changes ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.lead_state_changes ALTER COLUMN "changed_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_state_changes ALTER COLUMN "field" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_state_changes ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_year_archives (
  "archive_year" integer NOT NULL,
  "archived_at" timestamptz DEFAULT now(),
  "archived_by" uuid,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_count" integer DEFAULT 0,
  "note" text DEFAULT '',
  "report_count" integer DEFAULT 0,
  "storage_location" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "archive_year" integer NOT NULL;
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "archived_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "archived_by" uuid;
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "lead_count" integer DEFAULT 0;
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "report_count" integer DEFAULT 0;
ALTER TABLE public.lead_year_archives ADD COLUMN IF NOT EXISTS "storage_location" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_year_archives ALTER COLUMN "archive_year" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_year_archives ALTER COLUMN "archived_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_year_archives ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_year_archives ALTER COLUMN "lead_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_year_archives ALTER COLUMN "report_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_year_archives ALTER COLUMN "storage_location" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
