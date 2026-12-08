DO $guard$ BEGIN ALTER TABLE public.security_scan_reports ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_scan_reports ALTER COLUMN "scanned_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_scan_reports ALTER COLUMN "scanner" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.security_scan_reports ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.self_lead_attribution (
  "collector_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "evidence" text NOT NULL,
  "lead_id" uuid NOT NULL,
  "receipt_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.self_lead_attribution ADD COLUMN IF NOT EXISTS "collector_id" uuid NOT NULL;
ALTER TABLE public.self_lead_attribution ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.self_lead_attribution ADD COLUMN IF NOT EXISTS "evidence" text NOT NULL;
ALTER TABLE public.self_lead_attribution ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.self_lead_attribution ADD COLUMN IF NOT EXISTS "receipt_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.self_lead_attribution ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.self_lead_attribution ALTER COLUMN "evidence" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.service_bill_review_attempts ADD COLUMN IF NOT EXISTS "actor_email" text DEFAULT '';
ALTER TABLE public.service_bill_review_attempts ADD COLUMN IF NOT EXISTS "actor_user_id" uuid;
ALTER TABLE public.service_bill_review_attempts ADD COLUMN IF NOT EXISTS "attempted_at" timestamptz DEFAULT now();
ALTER TABLE public.service_bill_review_attempts ADD COLUMN IF NOT EXISTS "ip_hash" text NOT NULL;
ALTER TABLE public.service_bill_review_attempts ADD COLUMN IF NOT EXISTS "reason_code" text NOT NULL;
ALTER TABLE public.service_bill_review_attempts ADD COLUMN IF NOT EXISTS "success" boolean NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.service_bill_review_attempts ALTER COLUMN "attempted_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_bill_review_attempts ALTER COLUMN "ip_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_bill_review_attempts ALTER COLUMN "reason_code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_bill_review_attempts ALTER COLUMN "success" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.service_invoices (
  "amount_bdt" numeric DEFAULT 0,
  "architect_share_bdt" numeric DEFAULT 0,
  "created_at" timestamptz DEFAULT now(),
  "due_at" timestamptz NOT NULL,
  "grace_until" text NOT NULL,
  "note" text DEFAULT '',
  "paid_at" timestamptz DEFAULT now(),
  "payment_method" text DEFAULT '',
  "payment_ref" text DEFAULT '',
  "payout_at" timestamptz DEFAULT now(),
  "payout_ref" text DEFAULT '',
  "payout_status" text DEFAULT '',
  "period" text NOT NULL,
  "service_active_until" text DEFAULT '',
  "split_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "system_share_bdt" numeric DEFAULT 0,
  "updated_at" timestamptz DEFAULT now(),
  "verified_at" timestamptz DEFAULT now(),
  "verified_by" uuid,
  "verified_by_label" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "amount_bdt" numeric DEFAULT 0;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "architect_share_bdt" numeric DEFAULT 0;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "due_at" timestamptz NOT NULL;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "grace_until" text NOT NULL;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "paid_at" timestamptz DEFAULT now();
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "payment_method" text DEFAULT '';
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "payment_ref" text DEFAULT '';
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "payout_at" timestamptz DEFAULT now();
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "payout_ref" text DEFAULT '';
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "payout_status" text DEFAULT '';
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "period" text NOT NULL;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "service_active_until" text DEFAULT '';
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "split_at" timestamptz DEFAULT now();
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "system_share_bdt" numeric DEFAULT 0;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "verified_at" timestamptz DEFAULT now();
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "verified_by" uuid;
ALTER TABLE public.service_invoices ADD COLUMN IF NOT EXISTS "verified_by_label" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "amount_bdt" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "architect_share_bdt" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "due_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "grace_until" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "payout_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "period" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "system_share_bdt" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.service_invoices ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "current_value" text DEFAULT '';
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "decided_at" timestamptz DEFAULT now();
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "decided_by" uuid;
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "fingerprint" text NOT NULL;
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "proposed" jsonb NOT NULL;
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "result_note" text DEFAULT '';
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "sheet_date" date NOT NULL;
ALTER TABLE public.sheet_change_proposals ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.sheet_change_proposals ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_change_proposals ALTER COLUMN "fingerprint" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_change_proposals ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_change_proposals ALTER COLUMN "proposed" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_change_proposals ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.sheet_lead_intake_receipts (
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid,
  "outcome" text NOT NULL,
  "row_hash" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.sheet_lead_intake_receipts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.sheet_lead_intake_receipts ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.sheet_lead_intake_receipts ADD COLUMN IF NOT EXISTS "outcome" text NOT NULL;
ALTER TABLE public.sheet_lead_intake_receipts ADD COLUMN IF NOT EXISTS "row_hash" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.sheet_lead_intake_receipts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_lead_intake_receipts ALTER COLUMN "outcome" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_lead_intake_receipts ALTER COLUMN "row_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.sheet_lead_intake_runs ADD COLUMN IF NOT EXISTS "finished_at" timestamptz DEFAULT now();
ALTER TABLE public.sheet_lead_intake_runs ADD COLUMN IF NOT EXISTS "result" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.sheet_lead_intake_runs ADD COLUMN IF NOT EXISTS "slot" text NOT NULL;
ALTER TABLE public.sheet_lead_intake_runs ADD COLUMN IF NOT EXISTS "started_at" timestamptz DEFAULT now();
ALTER TABLE public.sheet_lead_intake_runs ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.sheet_lead_intake_runs ALTER COLUMN "slot" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_lead_intake_runs ALTER COLUMN "started_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_lead_intake_runs ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.sheet_sync_events (
  "attempt" integer DEFAULT 0,
  "created_at" timestamptz DEFAULT now(),
  "duration_ms" integer DEFAULT 0,
  "error_text" text DEFAULT '',
  "http_status" numeric DEFAULT 0,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "operation" text DEFAULT '',
  "outcome" text NOT NULL,
  "retry_wait_ms" integer DEFAULT 0,
  "surface" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "attempt" integer DEFAULT 0;
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "duration_ms" integer DEFAULT 0;
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "error_text" text DEFAULT '';
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "http_status" numeric DEFAULT 0;
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "operation" text DEFAULT '';
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "outcome" text NOT NULL;
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "retry_wait_ms" integer DEFAULT 0;
ALTER TABLE public.sheet_sync_events ADD COLUMN IF NOT EXISTS "surface" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.sheet_sync_events ALTER COLUMN "attempt" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_sync_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_sync_events ALTER COLUMN "operation" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_sync_events ALTER COLUMN "outcome" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sheet_sync_events ALTER COLUMN "surface" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
