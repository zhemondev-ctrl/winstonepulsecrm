DO $guard$ BEGIN ALTER TABLE public.crm_usage_events ALTER COLUMN "usage_class" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.custom_reports (
  "assigned_to" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "status" text DEFAULT '',
  "target_metrics" text NOT NULL,
  "target_range" text DEFAULT '',
  "title" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.custom_reports ADD COLUMN IF NOT EXISTS "assigned_to" text DEFAULT '';
ALTER TABLE public.custom_reports ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.custom_reports ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.custom_reports ADD COLUMN IF NOT EXISTS "target_metrics" text NOT NULL;
ALTER TABLE public.custom_reports ADD COLUMN IF NOT EXISTS "target_range" text DEFAULT '';
ALTER TABLE public.custom_reports ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.custom_reports ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.custom_reports ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.custom_reports ALTER COLUMN "target_metrics" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.custom_reports ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.db_performance_snapshots (
  "captured_at" timestamptz DEFAULT now(),
  "db_size_bytes" numeric NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "top_queries" jsonb DEFAULT '{}'::jsonb,
  "total_calls" numeric NOT NULL,
  "total_exec_ms" integer NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.db_performance_snapshots ADD COLUMN IF NOT EXISTS "captured_at" timestamptz DEFAULT now();
ALTER TABLE public.db_performance_snapshots ADD COLUMN IF NOT EXISTS "db_size_bytes" numeric NOT NULL;
ALTER TABLE public.db_performance_snapshots ADD COLUMN IF NOT EXISTS "top_queries" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.db_performance_snapshots ADD COLUMN IF NOT EXISTS "total_calls" numeric NOT NULL;
ALTER TABLE public.db_performance_snapshots ADD COLUMN IF NOT EXISTS "total_exec_ms" integer NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.db_performance_snapshots ALTER COLUMN "captured_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.db_performance_snapshots ALTER COLUMN "db_size_bytes" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.db_performance_snapshots ALTER COLUMN "top_queries" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.db_performance_snapshots ALTER COLUMN "total_calls" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.db_performance_snapshots ALTER COLUMN "total_exec_ms" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.device_call_tests (
  "android_version" text NOT NULL,
  "app_version" text DEFAULT '',
  "call_detected" text NOT NULL,
  "call_type" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "network" text NOT NULL,
  "notes" text DEFAULT '',
  "perm_call_log" text NOT NULL,
  "perm_microphone" text NOT NULL,
  "perm_notifications" text NOT NULL,
  "perm_phone" text NOT NULL,
  "phone_model" text NOT NULL,
  "profile_id" uuid NOT NULL,
  "recording" text NOT NULL,
  "summary" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "android_version" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "app_version" text DEFAULT '';
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "call_detected" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "call_type" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "network" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "perm_call_log" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "perm_microphone" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "perm_notifications" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "perm_phone" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "phone_model" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "profile_id" uuid NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "recording" text NOT NULL;
ALTER TABLE public.device_call_tests ADD COLUMN IF NOT EXISTS "summary" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "android_version" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "call_detected" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "call_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "network" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "perm_call_log" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "perm_microphone" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "perm_notifications" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "perm_phone" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "phone_model" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "recording" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.device_call_tests ALTER COLUMN "summary" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.distribution_forecast_snapshots (
  "blocked" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "per_agent" jsonb DEFAULT '{}'::jsonb,
  "taken_at" timestamptz DEFAULT now(),
  "target_day" text NOT NULL,
  "would_assign" numeric DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.distribution_forecast_snapshots ADD COLUMN IF NOT EXISTS "blocked" text DEFAULT '';
ALTER TABLE public.distribution_forecast_snapshots ADD COLUMN IF NOT EXISTS "per_agent" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.distribution_forecast_snapshots ADD COLUMN IF NOT EXISTS "taken_at" timestamptz DEFAULT now();
ALTER TABLE public.distribution_forecast_snapshots ADD COLUMN IF NOT EXISTS "target_day" text NOT NULL;
ALTER TABLE public.distribution_forecast_snapshots ADD COLUMN IF NOT EXISTS "would_assign" numeric DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.distribution_forecast_snapshots ALTER COLUMN "blocked" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_forecast_snapshots ALTER COLUMN "per_agent" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_forecast_snapshots ALTER COLUMN "taken_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_forecast_snapshots ALTER COLUMN "target_day" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_forecast_snapshots ALTER COLUMN "would_assign" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.distribution_preview_views (
  "blocked" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "mode" text NOT NULL,
  "target_day" text NOT NULL,
  "viewed_at" timestamptz DEFAULT now(),
  "weekday" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.distribution_preview_views ADD COLUMN IF NOT EXISTS "blocked" text NOT NULL;
ALTER TABLE public.distribution_preview_views ADD COLUMN IF NOT EXISTS "mode" text NOT NULL;
ALTER TABLE public.distribution_preview_views ADD COLUMN IF NOT EXISTS "target_day" text NOT NULL;
ALTER TABLE public.distribution_preview_views ADD COLUMN IF NOT EXISTS "viewed_at" timestamptz DEFAULT now();
ALTER TABLE public.distribution_preview_views ADD COLUMN IF NOT EXISTS "weekday" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.distribution_preview_views ALTER COLUMN "blocked" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_preview_views ALTER COLUMN "mode" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_preview_views ALTER COLUMN "target_day" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_preview_views ALTER COLUMN "viewed_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.distribution_preview_views ALTER COLUMN "weekday" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.do_not_contact (
  "added_by" uuid,
  "channel" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "phone_number" text NOT NULL,
  "reason" text DEFAULT '',
  "source" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.do_not_contact ADD COLUMN IF NOT EXISTS "added_by" uuid;
ALTER TABLE public.do_not_contact ADD COLUMN IF NOT EXISTS "channel" text DEFAULT '';
ALTER TABLE public.do_not_contact ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.do_not_contact ADD COLUMN IF NOT EXISTS "phone_number" text NOT NULL;
ALTER TABLE public.do_not_contact ADD COLUMN IF NOT EXISTS "reason" text DEFAULT '';
ALTER TABLE public.do_not_contact ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.do_not_contact ALTER COLUMN "channel" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.do_not_contact ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.do_not_contact ALTER COLUMN "phone_number" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.do_not_contact ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.doc_pages (
  "body_markdown" text DEFAULT '',
  "category" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "published_at" timestamptz DEFAULT now(),
  "slug" text NOT NULL,
  "sort_order" integer DEFAULT 0,
  "source" text DEFAULT '',
  "status" text DEFAULT '',
  "summary" text DEFAULT '',
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "updated_by" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "body_markdown" text DEFAULT '';
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "category" text DEFAULT '';
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "published_at" timestamptz DEFAULT now();
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "slug" text NOT NULL;
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "sort_order" integer DEFAULT 0;
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "summary" text DEFAULT '';
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.doc_pages ADD COLUMN IF NOT EXISTS "updated_by" uuid;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "body_markdown" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "slug" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "sort_order" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
