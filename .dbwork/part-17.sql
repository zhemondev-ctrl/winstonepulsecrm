ALTER TABLE public.project_discussion_notes ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.project_discussion_notes ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.project_discussion_notes ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.project_discussion_notes ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.project_discussion_notes ADD COLUMN IF NOT EXISTS "note" text NOT NULL;
ALTER TABLE public.project_discussion_notes ADD COLUMN IF NOT EXISTS "party" text NOT NULL;
ALTER TABLE public.project_discussion_notes ADD COLUMN IF NOT EXISTS "project_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.project_discussion_notes ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_discussion_notes ALTER COLUMN "note" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_discussion_notes ALTER COLUMN "party" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.project_sales_updates (
  "agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "interest" text NOT NULL,
  "lead_id" uuid NOT NULL,
  "note" text DEFAULT '',
  "offered_price" numeric DEFAULT 0,
  "project_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "interest" text NOT NULL;
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "offered_price" numeric DEFAULT 0;
ALTER TABLE public.project_sales_updates ADD COLUMN IF NOT EXISTS "project_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.project_sales_updates ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_sales_updates ALTER COLUMN "interest" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.project_units (
  "bathrooms" numeric DEFAULT 0,
  "bedrooms" numeric DEFAULT 0,
  "code" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "floor" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "price_bdt" numeric DEFAULT 0,
  "project_id" uuid NOT NULL,
  "project_name" text NOT NULL,
  "size_katha" numeric DEFAULT 0,
  "size_sqft" numeric DEFAULT 0,
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "updated_by" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "bathrooms" numeric DEFAULT 0;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "bedrooms" numeric DEFAULT 0;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "code" text NOT NULL;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "floor" text DEFAULT '';
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "price_bdt" numeric DEFAULT 0;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "project_id" uuid NOT NULL;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "project_name" text NOT NULL;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "size_katha" numeric DEFAULT 0;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "size_sqft" numeric DEFAULT 0;
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.project_units ADD COLUMN IF NOT EXISTS "updated_by" uuid;
DO $guard$ BEGIN ALTER TABLE public.project_units ALTER COLUMN "code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_units ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_units ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_units ALTER COLUMN "project_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_units ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_units ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.push_deliveries (
  "created_at" timestamptz DEFAULT now(),
  "delivered" integer DEFAULT 0,
  "entity_id" uuid,
  "error_message" text DEFAULT '',
  "event_key" text NOT NULL,
  "failed" integer DEFAULT 0,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "provider" text DEFAULT '',
  "recipients" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "delivered" integer DEFAULT 0;
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "entity_id" uuid;
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "event_key" text NOT NULL;
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "failed" integer DEFAULT 0;
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "provider" text DEFAULT '';
ALTER TABLE public.push_deliveries ADD COLUMN IF NOT EXISTS "recipients" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.push_deliveries ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_deliveries ALTER COLUMN "delivered" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_deliveries ALTER COLUMN "event_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_deliveries ALTER COLUMN "failed" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_deliveries ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_deliveries ALTER COLUMN "recipients" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.push_tokens (
  "created_at" timestamptz DEFAULT now(),
  "device_id" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "label" text DEFAULT '',
  "last_seen_at" timestamptz DEFAULT now(),
  "platform" text DEFAULT '',
  "profile_id" uuid NOT NULL,
  "revoked_at" timestamptz DEFAULT now(),
  "token" text NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "device_id" uuid;
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "label" text DEFAULT '';
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "last_seen_at" timestamptz DEFAULT now();
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "platform" text DEFAULT '';
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "profile_id" uuid NOT NULL;
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "revoked_at" timestamptz DEFAULT now();
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "token" text NOT NULL;
ALTER TABLE public.push_tokens ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.push_tokens ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_tokens ALTER COLUMN "last_seen_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_tokens ALTER COLUMN "platform" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_tokens ALTER COLUMN "token" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.push_tokens ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.record_audit_log (
  "action" text NOT NULL,
  "actor_id" uuid,
  "at" text DEFAULT '',
  "changes" jsonb DEFAULT '{}'::jsonb,
  "id" text NOT NULL DEFAULT gen_random_uuid(),
  "record_id" uuid NOT NULL,
  "table_name" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.record_audit_log ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.record_audit_log ADD COLUMN IF NOT EXISTS "actor_id" uuid;
ALTER TABLE public.record_audit_log ADD COLUMN IF NOT EXISTS "at" text DEFAULT '';
ALTER TABLE public.record_audit_log ADD COLUMN IF NOT EXISTS "changes" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.record_audit_log ADD COLUMN IF NOT EXISTS "record_id" uuid NOT NULL;
ALTER TABLE public.record_audit_log ADD COLUMN IF NOT EXISTS "table_name" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.record_audit_log ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.record_audit_log ALTER COLUMN "at" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.record_audit_log ALTER COLUMN "changes" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.record_audit_log ALTER COLUMN "table_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.recorder_insights (
  "action_items" jsonb DEFAULT '{}'::jsonb,
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "duration_seconds" integer DEFAULT 0,
  "error_message" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "mime_type" text DEFAULT '',
  "recording_id" uuid,
  "source" text NOT NULL,
  "status" text DEFAULT '',
  "storage_path" text DEFAULT '',
  "summary" text DEFAULT '',
  "takeaways" jsonb DEFAULT '{}'::jsonb,
  "title" text DEFAULT '',
  "transcript" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "action_items" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "duration_seconds" integer DEFAULT 0;
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "mime_type" text DEFAULT '';
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "recording_id" uuid;
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "source" text NOT NULL;
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "storage_path" text DEFAULT '';
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "summary" text DEFAULT '';
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "takeaways" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "title" text DEFAULT '';
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "transcript" text DEFAULT '';
ALTER TABLE public.recorder_insights ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.recorder_insights ALTER COLUMN "action_items" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recorder_insights ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recorder_insights ALTER COLUMN "duration_seconds" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recorder_insights ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recorder_insights ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recorder_insights ALTER COLUMN "takeaways" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recorder_insights ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.recording_doc_backups (
  "created_at" timestamptz DEFAULT now(),
  "date_key" text NOT NULL,
  "doc_id" uuid,
  "drive_file_id" uuid,
  "drive_file_name" text DEFAULT '',
  "drive_file_url" text DEFAULT '',
  "drive_folder_id" uuid,
  "error_message" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
