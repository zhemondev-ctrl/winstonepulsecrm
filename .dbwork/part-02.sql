DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.hq_whatsapp_report_sends (
  "counts" jsonb DEFAULT '{}'::jsonb,
  "created_at" timestamptz DEFAULT now(),
  "dedupe_key" text NOT NULL,
  "delivered_at" timestamptz DEFAULT now(),
  "error_detail" text DEFAULT '',
  "failed_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "pdf_path" text DEFAULT '',
  "provider_message_id" uuid,
  "read_at" timestamptz DEFAULT now(),
  "recipient" text NOT NULL,
  "sent_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "template" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "with_pdf" boolean DEFAULT false,
  "work_date" date NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.it_officer_onboarding (
  "approved_at" timestamptz DEFAULT now(),
  "approved_by" uuid,
  "email" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "invited_at" timestamptz DEFAULT now(),
  "invited_by" uuid NOT NULL,
  "name" text NOT NULL,
  "password_set_at" timestamptz DEFAULT now(),
  "profile_id" uuid,
  "role_assigned_at" timestamptz DEFAULT now(),
  "role_assigned_by" uuid,
  "status" text DEFAULT '',
  "user_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_bant_scores (
  "authority" numeric DEFAULT 0,
  "budget" numeric DEFAULT 0,
  "confidence" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid,
  "evidence" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "model" text NOT NULL,
  "need" numeric DEFAULT 0,
  "timeline" numeric DEFAULT 0,
  "total" numeric NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_consent_events (
  "action" text NOT NULL,
  "actor" text DEFAULT '',
  "actor_label" text DEFAULT '',
  "consent_text" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "phone" text NOT NULL,
  "purpose" text NOT NULL,
  "source" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_daily_assignment_ledger (
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid NOT NULL,
  "work_date" date NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_phone_keys (
  "canonical_phone" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_phone_legacy_aliases (
  "canonical_phone" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.meeting_approval_events (
  "action" text NOT NULL,
  "actor" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "details" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "item_id" uuid,
  "note" text DEFAULT '',
  "request_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.meeting_approval_items (
  "created_at" timestamptz DEFAULT now(),
  "decided_at" timestamptz DEFAULT now(),
  "decided_by" uuid,
  "decision" text DEFAULT '',
  "decision_comment" text DEFAULT '',
  "detail" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "implementation_note" text DEFAULT '',
  "implementation_status" text DEFAULT '',
  "implemented_at" timestamptz DEFAULT now(),
  "implemented_by" uuid,
  "md_decision_date" date,
  "position" numeric NOT NULL,
  "request_id" uuid NOT NULL,
  "title" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.meeting_approval_requests (
  "attendees" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid,
  "final_note" text DEFAULT '',
  "final_signer" text DEFAULT '',
  "finalized_at" timestamptz DEFAULT now(),
  "first_opened_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "meeting_date" date NOT NULL,
  "status" text DEFAULT '',
  "summary" text DEFAULT '',
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "withdrawn_at" timestamptz DEFAULT now(),
  "withdrawn_reason" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.messenger_messages (
  "body" text DEFAULT '',
  "body_ciphertext" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "delivery_status" text DEFAULT '',
  "direction" text NOT NULL,
  "error_code" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "mid" text DEFAULT '',
  "sent_by" uuid,
  "thread_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.messenger_outbox (
  "attempts" integer DEFAULT 0,
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid,
  "last_error" text DEFAULT '',
  "next_retry_at" timestamptz DEFAULT now(),
  "request_id" uuid NOT NULL,
  "sent_mid" text DEFAULT '',
  "thread_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.messenger_sync_decisions (
  "action" text NOT NULL,
  "actor" text DEFAULT '',
  "actor_label" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "missing_tracks" text[] DEFAULT '{}'::text[],
  "reason" text NOT NULL,
  "verified_tracks" text[] DEFAULT '{}'::text[]
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.messenger_thread_events (
  "action" text NOT NULL,
  "actor" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "detail" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "thread_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.messenger_threads (
  "assigned_agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "last_inbound_at" timestamptz DEFAULT now(),
  "last_message_at" timestamptz DEFAULT now(),
  "lead_id" uuid,
  "page_id" uuid NOT NULL,
  "psid" text NOT NULL,
  "status" text DEFAULT '',
  "unread_count" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.messenger_webhook_receipts (
  "event_key" text NOT NULL,
  "payload_sha256" text NOT NULL,
  "processed_at" timestamptz DEFAULT now(),
  "received_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.meta_page_connections (
  "connected_at" timestamptz DEFAULT now(),
  "connected_by" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "last_validated_at" timestamptz DEFAULT now(),
  "page_id" uuid NOT NULL,
  "page_name" text DEFAULT '',
  "scopes" text[] DEFAULT '{}'::text[],
  "status" text DEFAULT '',
  "token_ciphertext" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.meta_verification_records (
  "actor" text DEFAULT '',
  "actor_label" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "note" text NOT NULL,
  "outcome" text NOT NULL,
  "track" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.n8n_event_receipts (
  "created_at" timestamptz DEFAULT now(),
  "event_key" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payload_sha256" text NOT NULL,
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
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
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.privileged_account_allowlist (
  "account_kind" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "email" text NOT NULL,
  "provisioned_at" timestamptz DEFAULT now(),
  "provisioned_user_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.project_catalog (
  "amenities" text[] DEFAULT '{}'::text[],
  "created_at" timestamptz DEFAULT now(),
  "down_payment" text DEFAULT '',
  "extra_charges" text DEFAULT '',
  "facing" text[] DEFAULT '{}'::text[],
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "image_url" text DEFAULT '',
  "installment_plan" text DEFAULT '',
  "location" text DEFAULT '',
  "name" text NOT NULL,
  "notes" text DEFAULT '',
  "parking_charge" text DEFAULT '',
  "price_max" numeric DEFAULT 0,
  "price_min" numeric DEFAULT 0,
  "price_per_sqft" numeric DEFAULT 0,
  "status" text DEFAULT '',
  "total_price" text DEFAULT '',
  "unit_sizes" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "updated_by" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.project_discussion_notes (
  "agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "note" text NOT NULL,
  "party" text NOT NULL,
  "project_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
