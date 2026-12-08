ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "date_key" text NOT NULL;
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "doc_id" uuid;
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "drive_file_id" uuid;
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "drive_file_name" text DEFAULT '';
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "drive_file_url" text DEFAULT '';
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "drive_folder_id" uuid;
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.recording_doc_backups ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.recording_doc_backups ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recording_doc_backups ALTER COLUMN "date_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recording_doc_backups ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recording_doc_backups ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.recording_drive_backups (
  "bytes" numeric DEFAULT 0,
  "call_recording_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "drive_file_id" uuid,
  "drive_file_name" text DEFAULT '',
  "drive_file_url" text DEFAULT '',
  "drive_folder_id" uuid,
  "error_message" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "mime_type" text DEFAULT '',
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "bytes" numeric DEFAULT 0;
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "call_recording_id" uuid;
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "drive_file_id" uuid;
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "drive_file_name" text DEFAULT '';
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "drive_file_url" text DEFAULT '';
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "drive_folder_id" uuid;
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "mime_type" text DEFAULT '';
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.recording_drive_backups ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.recording_drive_backups ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recording_drive_backups ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.recording_drive_backups ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.runtime_error_issues (
  "fingerprint" text NOT NULL,
  "first_seen" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "last_seen" text DEFAULT '',
  "message" text NOT NULL,
  "occurrences" numeric DEFAULT 0,
  "reopened_count" integer DEFAULT 0,
  "resolution_note" text DEFAULT '',
  "resolved_at" timestamptz DEFAULT now(),
  "resolved_by" uuid,
  "routes" text[] DEFAULT '{}'::text[],
  "source" text DEFAULT '',
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "fingerprint" text NOT NULL;
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "first_seen" text DEFAULT '';
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "last_seen" text DEFAULT '';
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "message" text NOT NULL;
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "occurrences" numeric DEFAULT 0;
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "reopened_count" integer DEFAULT 0;
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "resolution_note" text DEFAULT '';
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "resolved_at" timestamptz DEFAULT now();
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "resolved_by" uuid;
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "routes" text[] DEFAULT '{}'::text[];
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.runtime_error_issues ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "fingerprint" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "first_seen" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "last_seen" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "message" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "occurrences" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "reopened_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "routes" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_issues ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.runtime_error_occurrences (
  "browser" text DEFAULT '',
  "detail" text DEFAULT '',
  "id" text NOT NULL DEFAULT gen_random_uuid(),
  "issue_id" uuid NOT NULL,
  "occurred_at" timestamptz DEFAULT now(),
  "recovery_outcome" text DEFAULT '',
  "route" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.runtime_error_occurrences ADD COLUMN IF NOT EXISTS "browser" text DEFAULT '';
ALTER TABLE public.runtime_error_occurrences ADD COLUMN IF NOT EXISTS "detail" text DEFAULT '';
ALTER TABLE public.runtime_error_occurrences ADD COLUMN IF NOT EXISTS "issue_id" uuid NOT NULL;
ALTER TABLE public.runtime_error_occurrences ADD COLUMN IF NOT EXISTS "occurred_at" timestamptz DEFAULT now();
ALTER TABLE public.runtime_error_occurrences ADD COLUMN IF NOT EXISTS "recovery_outcome" text DEFAULT '';
ALTER TABLE public.runtime_error_occurrences ADD COLUMN IF NOT EXISTS "route" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_occurrences ALTER COLUMN "occurred_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.runtime_error_occurrences ALTER COLUMN "route" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.sales_drafts (
  "agent_id" uuid NOT NULL,
  "ai_output" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "edited_at" timestamptz DEFAULT now(),
  "edited_output" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "injection_flagged" boolean DEFAULT false,
  "lead_id" uuid,
  "model" text NOT NULL,
  "workflow" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "ai_output" text NOT NULL;
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "edited_at" timestamptz DEFAULT now();
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "edited_output" text DEFAULT '';
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "injection_flagged" boolean DEFAULT false;
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "model" text NOT NULL;
ALTER TABLE public.sales_drafts ADD COLUMN IF NOT EXISTS "workflow" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.sales_drafts ALTER COLUMN "ai_output" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sales_drafts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sales_drafts ALTER COLUMN "injection_flagged" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sales_drafts ALTER COLUMN "model" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sales_drafts ALTER COLUMN "workflow" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.score_formula_versions (
  "approved_by" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "definition" jsonb DEFAULT '{}'::jsonb,
  "effective_from" text NOT NULL,
  "formula" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.score_formula_versions ADD COLUMN IF NOT EXISTS "approved_by" uuid NOT NULL;
ALTER TABLE public.score_formula_versions ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.score_formula_versions ADD COLUMN IF NOT EXISTS "definition" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.score_formula_versions ADD COLUMN IF NOT EXISTS "effective_from" text NOT NULL;
ALTER TABLE public.score_formula_versions ADD COLUMN IF NOT EXISTS "formula" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.score_formula_versions ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.score_formula_versions ALTER COLUMN "definition" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.score_formula_versions ALTER COLUMN "effective_from" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.score_formula_versions ALTER COLUMN "formula" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.security_findings (
  "created_at" timestamptz DEFAULT now(),
  "entered_by" uuid NOT NULL,
  "finding_key" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "is_new" boolean DEFAULT false,
  "level" text NOT NULL,
  "report_id" uuid NOT NULL,
  "status" text DEFAULT '',
  "title" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "entered_by" uuid NOT NULL;
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "finding_key" text NOT NULL;
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "is_new" boolean DEFAULT false;
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "level" text NOT NULL;
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "report_id" uuid NOT NULL;
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.security_findings ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.security_findings ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_findings ALTER COLUMN "finding_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_findings ALTER COLUMN "is_new" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_findings ALTER COLUMN "level" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_findings ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_findings ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.security_scan_reports (
  "created_at" timestamptz DEFAULT now(),
  "entered_by" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "notes" text DEFAULT '',
  "scanned_at" timestamptz NOT NULL,
  "scanner" text NOT NULL,
  "status" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.security_scan_reports ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.security_scan_reports ADD COLUMN IF NOT EXISTS "entered_by" uuid NOT NULL;
ALTER TABLE public.security_scan_reports ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.security_scan_reports ADD COLUMN IF NOT EXISTS "scanned_at" timestamptz NOT NULL;
ALTER TABLE public.security_scan_reports ADD COLUMN IF NOT EXISTS "scanner" text NOT NULL;
ALTER TABLE public.security_scan_reports ADD COLUMN IF NOT EXISTS "status" text NOT NULL;
