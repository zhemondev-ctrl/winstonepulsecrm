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
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "battles" numeric DEFAULT 0;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "both_bad" numeric DEFAULT 0;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "category" text DEFAULT '';
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "ci_lower" numeric NOT NULL;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "ci_upper" numeric NOT NULL;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "computed_at" timestamptz DEFAULT now();
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "elo" numeric NOT NULL;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "losses" numeric DEFAULT 0;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "model_id" uuid NOT NULL;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "style_share" numeric DEFAULT 0;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "ties" numeric DEFAULT 0;
ALTER TABLE public.arena_ratings ADD COLUMN IF NOT EXISTS "wins" numeric DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "battles" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "both_bad" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "ci_lower" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "ci_upper" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "computed_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "elo" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "losses" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "style_share" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "ties" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_ratings ALTER COLUMN "wins" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.arena_votes (
  "battle_id" uuid NOT NULL,
  "read_seconds" integer DEFAULT 0,
  "voted_at" timestamptz DEFAULT now(),
  "winner" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.arena_votes ADD COLUMN IF NOT EXISTS "battle_id" uuid NOT NULL;
ALTER TABLE public.arena_votes ADD COLUMN IF NOT EXISTS "read_seconds" integer DEFAULT 0;
ALTER TABLE public.arena_votes ADD COLUMN IF NOT EXISTS "voted_at" timestamptz DEFAULT now();
ALTER TABLE public.arena_votes ADD COLUMN IF NOT EXISTS "winner" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.arena_votes ALTER COLUMN "voted_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_votes ALTER COLUMN "winner" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "audit_commit" text NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "audit_date" date NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "captured_at" timestamptz DEFAULT now();
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "captured_by" uuid NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "doc_version" text NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "evidence" text NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "finding_key" text NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "item_no" text NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "result" text NOT NULL;
ALTER TABLE public.audit_findings ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "audit_commit" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "captured_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "doc_version" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "evidence" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "finding_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "item_no" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "result" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_findings ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.audit_logs (
  "action" text NOT NULL,
  "actor_label" text DEFAULT '',
  "actor_profile_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "entity_id" uuid,
  "entity_type" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "metadata" jsonb DEFAULT '{}'::jsonb
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.audit_logs ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.audit_logs ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.audit_logs ADD COLUMN IF NOT EXISTS "actor_profile_id" uuid;
ALTER TABLE public.audit_logs ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.audit_logs ADD COLUMN IF NOT EXISTS "entity_id" uuid;
ALTER TABLE public.audit_logs ADD COLUMN IF NOT EXISTS "entity_type" text NOT NULL;
ALTER TABLE public.audit_logs ADD COLUMN IF NOT EXISTS "metadata" jsonb DEFAULT '{}'::jsonb;
DO $guard$ BEGIN ALTER TABLE public.audit_logs ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_logs ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_logs ALTER COLUMN "entity_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_logs ALTER COLUMN "metadata" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.audit_remediation_events ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.audit_remediation_events ADD COLUMN IF NOT EXISTS "actor_name" text NOT NULL;
ALTER TABLE public.audit_remediation_events ADD COLUMN IF NOT EXISTS "actor_scope" text NOT NULL;
ALTER TABLE public.audit_remediation_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.audit_remediation_events ADD COLUMN IF NOT EXISTS "finding_key" text NOT NULL;
ALTER TABLE public.audit_remediation_events ADD COLUMN IF NOT EXISTS "note" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.audit_remediation_events ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_remediation_events ALTER COLUMN "actor_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_remediation_events ALTER COLUMN "actor_scope" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_remediation_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_remediation_events ALTER COLUMN "finding_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.audit_remediation_events ALTER COLUMN "note" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.bookings (
  "agent_id" uuid,
  "amount_usd" numeric DEFAULT 0,
  "approval_status" text DEFAULT '',
  "area" text DEFAULT '',
  "booked_at" timestamptz DEFAULT now(),
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "notes" text DEFAULT '',
  "project" text DEFAULT '',
  "review_note" text DEFAULT '',
  "reviewed_at" timestamptz DEFAULT now(),
  "reviewed_by" uuid,
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "updated_by" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "amount_usd" numeric DEFAULT 0;
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "approval_status" text DEFAULT '';
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "area" text DEFAULT '';
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "booked_at" timestamptz DEFAULT now();
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "project" text DEFAULT '';
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "review_note" text DEFAULT '';
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "reviewed_at" timestamptz DEFAULT now();
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "reviewed_by" uuid;
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS "updated_by" uuid;
DO $guard$ BEGIN ALTER TABLE public.bookings ALTER COLUMN "approval_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.bookings ALTER COLUMN "booked_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.bookings ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.bookings ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.bookings ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.bulk_extra_batches ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.bulk_extra_batches ADD COLUMN IF NOT EXISTS "finished_at" timestamptz DEFAULT now();
ALTER TABLE public.bulk_extra_batches ADD COLUMN IF NOT EXISTS "quantity" integer NOT NULL;
ALTER TABLE public.bulk_extra_batches ADD COLUMN IF NOT EXISTS "request_id" uuid NOT NULL;
ALTER TABLE public.bulk_extra_batches ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.bulk_extra_batches ADD COLUMN IF NOT EXISTS "work_date" date NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.bulk_extra_batches ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.bulk_extra_batches ALTER COLUMN "quantity" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.bulk_extra_batches ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.call_processing_jobs (
  "attempts" integer DEFAULT 0,
  "completed_at" timestamptz DEFAULT now(),
  "created_at" timestamptz DEFAULT now(),
  "error_message" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "job_type" text NOT NULL,
  "provider" text DEFAULT '',
  "recording_id" uuid NOT NULL,
  "started_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
