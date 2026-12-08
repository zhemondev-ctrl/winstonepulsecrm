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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.record_audit_log (
  "action" text NOT NULL,
  "actor_id" uuid,
  "at" text DEFAULT '',
  "changes" jsonb DEFAULT '{}'::jsonb,
  "id" text NOT NULL,
  "record_id" uuid NOT NULL,
  "table_name" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.runtime_error_occurrences (
  "browser" text DEFAULT '',
  "detail" text DEFAULT '',
  "id" text NOT NULL,
  "issue_id" uuid NOT NULL,
  "occurred_at" timestamptz DEFAULT now(),
  "recovery_outcome" text DEFAULT '',
  "route" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.self_lead_attribution (
  "collector_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "evidence" text NOT NULL,
  "lead_id" uuid NOT NULL,
  "receipt_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.service_bill_review_attempts (
  "actor_email" text DEFAULT '',
  "actor_user_id" uuid,
  "attempted_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "ip_hash" text NOT NULL,
  "reason_code" text NOT NULL,
  "success" boolean NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.sheet_change_proposals (
  "created_at" timestamptz DEFAULT now(),
  "current_value" text DEFAULT '',
  "decided_at" timestamptz DEFAULT now(),
  "decided_by" uuid,
  "fingerprint" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "lead_id" uuid,
  "proposed" jsonb NOT NULL,
  "result_note" text DEFAULT '',
  "sheet_date" date NOT NULL,
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.sheet_lead_intake_receipts (
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid,
  "outcome" text NOT NULL,
  "row_hash" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.sheet_lead_intake_runs (
  "finished_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "result" jsonb DEFAULT '{}'::jsonb,
  "slot" text NOT NULL,
  "started_at" timestamptz DEFAULT now(),
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.social_activity_logs (
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "lead_id" uuid,
  "link" text DEFAULT '',
  "note" text DEFAULT '',
  "page_id" uuid,
  "reply_count" integer DEFAULT 0,
  "voided_at" timestamptz DEFAULT now(),
  "voided_by" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.social_pages (
  "active" boolean DEFAULT false,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text DEFAULT '',
  "name" text NOT NULL,
  "url" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.social_reply_templates (
  "active" boolean DEFAULT false,
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.system_settings (
  "key" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "value" jsonb NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.unit_inventory_backups (
  "checksum" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid,
  "filename" text NOT NULL,
  "format_version" integer NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payload" jsonb NOT NULL,
  "reason" text NOT NULL,
  "record_count" integer NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.website_enquiries (
  "amenities" text[] DEFAULT '{}'::text[],
  "budget_max_bdt" numeric DEFAULT 0,
  "budget_min_bdt" numeric DEFAULT 0,
  "created_at" timestamptz DEFAULT now(),
  "customer_name" text NOT NULL,
  "facing" text DEFAULT '',
  "hub_request_id" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "message" text DEFAULT '',
  "outcome" text NOT NULL,
  "page_url" text DEFAULT '',
  "phone" text NOT NULL,
  "project" text DEFAULT '',
  "property_type" text DEFAULT '',
  "utm_campaign" text DEFAULT '',
  "utm_medium" text DEFAULT '',
  "utm_source" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.website_visit_requests (
  "created_at" timestamptz DEFAULT now(),
  "customer_name" text DEFAULT '',
  "decided_at" timestamptz DEFAULT now(),
  "decided_by" uuid,
  "hub_request_id" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "notes" text DEFAULT '',
  "phone" text NOT NULL,
  "preferred_date" date,
  "preferred_time" text DEFAULT '',
  "project" text DEFAULT '',
  "site_visit_id" uuid,
  "status" text DEFAULT '',
  "visitors" numeric DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.workspace_role_grants (
  "grant_reason" text NOT NULL,
  "granted_at" timestamptz DEFAULT now(),
  "role" text NOT NULL,
  "user_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN ALTER TABLE public.agent_accountability_reviews ALTER COLUMN "assigned_count" SET DEFAULT 0; EXCEPTION WHEN others THEN NULL; END $guard$;
