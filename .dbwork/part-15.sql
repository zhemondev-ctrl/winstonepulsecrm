DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.objection_answers (
  "answer" text NOT NULL,
  "approved_at" timestamptz DEFAULT now(),
  "approved_by" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "objection" text NOT NULL,
  "objection_key" text NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.objection_answers ADD COLUMN IF NOT EXISTS "answer" text NOT NULL;
ALTER TABLE public.objection_answers ADD COLUMN IF NOT EXISTS "approved_at" timestamptz DEFAULT now();
ALTER TABLE public.objection_answers ADD COLUMN IF NOT EXISTS "approved_by" uuid;
ALTER TABLE public.objection_answers ADD COLUMN IF NOT EXISTS "objection" text NOT NULL;
ALTER TABLE public.objection_answers ADD COLUMN IF NOT EXISTS "objection_key" text NOT NULL;
ALTER TABLE public.objection_answers ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.objection_answers ALTER COLUMN "answer" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.objection_answers ALTER COLUMN "approved_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.objection_answers ALTER COLUMN "objection" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.objection_answers ALTER COLUMN "objection_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.objection_answers ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.os_event_receipts (
  "api_version" text DEFAULT '',
  "attempts" integer DEFAULT 0,
  "booking_id" uuid,
  "event_id" uuid NOT NULL,
  "event_type" text NOT NULL,
  "idempotency_key" text NOT NULL,
  "lead_id" uuid,
  "outcome" text DEFAULT '',
  "payload_sha256" text NOT NULL,
  "processed_at" timestamptz DEFAULT now(),
  "received_at" timestamptz DEFAULT now(),
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "api_version" text DEFAULT '';
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "attempts" integer DEFAULT 0;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "booking_id" uuid;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "event_id" uuid NOT NULL;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "event_type" text NOT NULL;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "idempotency_key" text NOT NULL;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "outcome" text DEFAULT '';
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "payload_sha256" text NOT NULL;
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "processed_at" timestamptz DEFAULT now();
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "received_at" timestamptz DEFAULT now();
ALTER TABLE public.os_event_receipts ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.os_event_receipts ALTER COLUMN "attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.os_event_receipts ALTER COLUMN "event_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.os_event_receipts ALTER COLUMN "idempotency_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.os_event_receipts ALTER COLUMN "payload_sha256" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.os_event_receipts ALTER COLUMN "received_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.os_event_receipts ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.payment_vouchers (
  "base_cents" numeric NOT NULL,
  "billing_period" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "currency" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payment_ref" text NOT NULL,
  "plan_code" text DEFAULT '',
  "total_cents" numeric NOT NULL,
  "vat_cents" numeric NOT NULL,
  "verified_at" timestamptz DEFAULT now(),
  "verified_by" uuid NOT NULL,
  "voucher_no" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "base_cents" numeric NOT NULL;
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "billing_period" text NOT NULL;
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "currency" text DEFAULT '';
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "payment_ref" text NOT NULL;
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "plan_code" text DEFAULT '';
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "total_cents" numeric NOT NULL;
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "vat_cents" numeric NOT NULL;
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "verified_at" timestamptz DEFAULT now();
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "verified_by" uuid NOT NULL;
ALTER TABLE public.payment_vouchers ADD COLUMN IF NOT EXISTS "voucher_no" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "base_cents" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "billing_period" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "currency" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "payment_ref" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "plan_code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "total_cents" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "vat_cents" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "verified_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.payment_vouchers ALTER COLUMN "voucher_no" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.phone_outcome_receipts (
  "agent_id" uuid NOT NULL,
  "call_uid" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "outcome" text NOT NULL,
  "result" jsonb NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.phone_outcome_receipts ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.phone_outcome_receipts ADD COLUMN IF NOT EXISTS "call_uid" text NOT NULL;
ALTER TABLE public.phone_outcome_receipts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.phone_outcome_receipts ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.phone_outcome_receipts ADD COLUMN IF NOT EXISTS "outcome" text NOT NULL;
ALTER TABLE public.phone_outcome_receipts ADD COLUMN IF NOT EXISTS "result" jsonb NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.phone_outcome_receipts ALTER COLUMN "call_uid" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.phone_outcome_receipts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.phone_outcome_receipts ALTER COLUMN "outcome" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.phone_outcome_receipts ALTER COLUMN "result" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.phone_test_reports (
  "app_version" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "failed_count" integer DEFAULT 0,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "issue" text DEFAULT '',
  "phone_model" text NOT NULL,
  "profile_id" uuid NOT NULL,
  "results" jsonb NOT NULL,
  "sent_to_it" boolean DEFAULT false
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "app_version" text DEFAULT '';
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "failed_count" integer DEFAULT 0;
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "issue" text DEFAULT '';
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "phone_model" text NOT NULL;
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "profile_id" uuid NOT NULL;
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "results" jsonb NOT NULL;
ALTER TABLE public.phone_test_reports ADD COLUMN IF NOT EXISTS "sent_to_it" boolean DEFAULT false;
DO $guard$ BEGIN ALTER TABLE public.phone_test_reports ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.phone_test_reports ALTER COLUMN "failed_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.phone_test_reports ALTER COLUMN "phone_model" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.phone_test_reports ALTER COLUMN "results" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.phone_test_reports ALTER COLUMN "sent_to_it" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.pin_auth_attempt_state (
  "blocked_until" text DEFAULT '',
  "failures" numeric DEFAULT 0,
  "lease_id" uuid,
  "lease_until" text DEFAULT '',
  "subject_hash" text NOT NULL,
  "surface" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.pin_auth_attempt_state ADD COLUMN IF NOT EXISTS "blocked_until" text DEFAULT '';
ALTER TABLE public.pin_auth_attempt_state ADD COLUMN IF NOT EXISTS "failures" numeric DEFAULT 0;
ALTER TABLE public.pin_auth_attempt_state ADD COLUMN IF NOT EXISTS "lease_id" uuid;
ALTER TABLE public.pin_auth_attempt_state ADD COLUMN IF NOT EXISTS "lease_until" text DEFAULT '';
ALTER TABLE public.pin_auth_attempt_state ADD COLUMN IF NOT EXISTS "subject_hash" text NOT NULL;
ALTER TABLE public.pin_auth_attempt_state ADD COLUMN IF NOT EXISTS "surface" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.pin_auth_attempt_state ALTER COLUMN "failures" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pin_auth_attempt_state ALTER COLUMN "subject_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pin_auth_attempt_state ALTER COLUMN "surface" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.pin_rotations (
  "actor_label" text DEFAULT '',
  "actor_profile_id" uuid,
  "hint" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "note" text DEFAULT '',
  "reason" text DEFAULT '',
  "rotated_at" timestamptz DEFAULT now(),
  "surface" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.pin_rotations ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.pin_rotations ADD COLUMN IF NOT EXISTS "actor_profile_id" uuid;
ALTER TABLE public.pin_rotations ADD COLUMN IF NOT EXISTS "hint" text NOT NULL;
ALTER TABLE public.pin_rotations ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.pin_rotations ADD COLUMN IF NOT EXISTS "reason" text DEFAULT '';
ALTER TABLE public.pin_rotations ADD COLUMN IF NOT EXISTS "rotated_at" timestamptz DEFAULT now();
ALTER TABLE public.pin_rotations ADD COLUMN IF NOT EXISTS "surface" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.pin_rotations ALTER COLUMN "hint" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pin_rotations ALTER COLUMN "rotated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pin_rotations ALTER COLUMN "surface" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.pin_vault (
  "created_at" timestamptz DEFAULT now(),
  "hint" text NOT NULL,
  "note" text DEFAULT '',
  "secret_cipher" text NOT NULL,
  "surface" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "updated_by_label" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.pin_vault ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.pin_vault ADD COLUMN IF NOT EXISTS "hint" text NOT NULL;
ALTER TABLE public.pin_vault ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.pin_vault ADD COLUMN IF NOT EXISTS "secret_cipher" text NOT NULL;
ALTER TABLE public.pin_vault ADD COLUMN IF NOT EXISTS "surface" text NOT NULL;
ALTER TABLE public.pin_vault ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.pin_vault ADD COLUMN IF NOT EXISTS "updated_by_label" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.pin_vault ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
