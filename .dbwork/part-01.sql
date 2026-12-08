DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_contribution_reviews (
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "note" text DEFAULT '',
  "report_id" uuid NOT NULL,
  "reviewer" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_demerit_cancellations (
  "cancelled_by" uuid,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "reason" text NOT NULL,
  "review_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.agent_lead_submission_requests (
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "payload_hash" text NOT NULL,
  "request_key" text NOT NULL,
  "result" jsonb NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.arena_battles (
  "category" text DEFAULT '',
  "completed_at" timestamptz DEFAULT now(),
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "latency_left_ms" integer DEFAULT 0,
  "latency_right_ms" integer DEFAULT 0,
  "left_model_id" uuid NOT NULL,
  "prompt" text NOT NULL,
  "response_left" text DEFAULT '',
  "response_right" text DEFAULT '',
  "right_model_id" uuid NOT NULL,
  "session_hash" text NOT NULL,
  "status" text DEFAULT '',
  "style_left" numeric DEFAULT 0,
  "style_right" numeric DEFAULT 0,
  "turnstile_ok" boolean DEFAULT false,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.arena_models (
  "created_at" timestamptz DEFAULT now(),
  "display_name" text NOT NULL,
  "endpoint_model_id" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "is_active" boolean DEFAULT false,
  "provider" text NOT NULL,
  "weight" numeric DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.arena_ratings (
  "battles" numeric DEFAULT 0,
  "both_bad" numeric DEFAULT 0,
  "category" text DEFAULT '',
  "ci_lower" numeric NOT NULL,
  "ci_upper" numeric NOT NULL,
  "computed_at" timestamptz DEFAULT now(),
  "elo" numeric NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "losses" numeric DEFAULT 0,
  "model_id" uuid NOT NULL,
  "style_share" numeric DEFAULT 0,
  "ties" numeric DEFAULT 0,
  "wins" numeric DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.arena_votes (
  "battle_id" uuid NOT NULL,
  "read_seconds" integer DEFAULT 0,
  "voted_at" timestamptz DEFAULT now(),
  "winner" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.audit_findings (
  "audit_commit" text NOT NULL,
  "audit_date" date NOT NULL,
  "captured_at" timestamptz DEFAULT now(),
  "captured_by" uuid NOT NULL,
  "doc_version" text NOT NULL,
  "evidence" text NOT NULL,
  "finding_key" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "item_no" text NOT NULL,
  "result" text NOT NULL,
  "title" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.audit_remediation_events (
  "action" text NOT NULL,
  "actor_name" text NOT NULL,
  "actor_scope" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "finding_key" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "note" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.bulk_extra_batches (
  "created_at" timestamptz DEFAULT now(),
  "finished_at" timestamptz DEFAULT now(),
  "quantity" integer NOT NULL,
  "request_id" uuid NOT NULL,
  "status" text DEFAULT '',
  "work_date" date NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.crm_backup_secret (
  "id" numeric NOT NULL DEFAULT gen_random_uuid(),
  "token" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.drive_recording_imports (
  "agent_id" uuid,
  "call_recording_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "drive_file_id" uuid NOT NULL,
  "drive_link" text DEFAULT '',
  "file_created_at" timestamptz DEFAULT now(),
  "file_name" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "linked_by" uuid,
  "match_method" text DEFAULT '',
  "mime_type" text DEFAULT '',
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.email_event_receipts (
  "event_key" text NOT NULL,
  "event_type" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "mailbox" text DEFAULT '',
  "payload_hash" text NOT NULL,
  "provider" text DEFAULT '',
  "received_at" timestamptz DEFAULT now(),
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.executive_vip_recovery_reviews (
  "action" text NOT NULL,
  "actor_id" uuid,
  "actor_name" text NOT NULL,
  "cohort_key" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "decision" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "note" text NOT NULL,
  "request_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
