ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "ai_needs_human" boolean DEFAULT false;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "attachments" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "author_kind" text NOT NULL;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "author_label" text DEFAULT '';
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "author_profile_id" uuid;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "conversation_id" uuid NOT NULL;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.support_messages ALTER COLUMN "ai_citations" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_messages ALTER COLUMN "attachments" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_messages ALTER COLUMN "author_kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_messages ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_messages ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_notes (
  "author_label" text DEFAULT '',
  "author_profile_id" uuid,
  "body" text NOT NULL,
  "conversation_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "customer_id" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "ticket_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_notes ADD COLUMN IF NOT EXISTS "author_label" text DEFAULT '';
ALTER TABLE public.support_notes ADD COLUMN IF NOT EXISTS "author_profile_id" uuid;
ALTER TABLE public.support_notes ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.support_notes ADD COLUMN IF NOT EXISTS "conversation_id" uuid;
ALTER TABLE public.support_notes ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_notes ADD COLUMN IF NOT EXISTS "customer_id" uuid;
ALTER TABLE public.support_notes ADD COLUMN IF NOT EXISTS "ticket_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.support_notes ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_notes ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_settings (
  "data" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_settings ADD COLUMN IF NOT EXISTS "data" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.support_settings ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.support_settings ALTER COLUMN "data" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_settings ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_ticket_events (
  "actor_kind" text DEFAULT '',
  "actor_label" text DEFAULT '',
  "actor_profile_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "detail" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "ticket_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_ticket_events ADD COLUMN IF NOT EXISTS "actor_kind" text DEFAULT '';
ALTER TABLE public.support_ticket_events ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.support_ticket_events ADD COLUMN IF NOT EXISTS "actor_profile_id" uuid;
ALTER TABLE public.support_ticket_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_ticket_events ADD COLUMN IF NOT EXISTS "detail" text DEFAULT '';
ALTER TABLE public.support_ticket_events ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.support_ticket_events ADD COLUMN IF NOT EXISTS "ticket_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.support_ticket_events ALTER COLUMN "actor_kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_ticket_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_ticket_events ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_tickets (
  "assignee_profile_id" uuid,
  "category" text DEFAULT '',
  "conversation_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "created_by_kind" text DEFAULT '',
  "created_by_profile_id" uuid,
  "customer_id" uuid NOT NULL,
  "description" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "priority" text DEFAULT '',
  "ref" text DEFAULT '',
  "resolved_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "tags" text[] DEFAULT '{}'::text[],
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "assignee_profile_id" uuid;
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "category" text DEFAULT '';
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "conversation_id" uuid;
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "created_by_kind" text DEFAULT '';
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "created_by_profile_id" uuid;
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "customer_id" uuid NOT NULL;
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "description" text DEFAULT '';
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "priority" text DEFAULT '';
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "ref" text DEFAULT '';
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "resolved_at" timestamptz DEFAULT now();
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "tags" text[] DEFAULT '{}'::text[];
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
ALTER TABLE public.support_tickets ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "created_by_kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "priority" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "ref" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "tags" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_tickets ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.sync_events (
  "agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "device_id" uuid,
  "entity_id" uuid,
  "entity_type" text NOT NULL,
  "error_message" text DEFAULT '',
  "event_type" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "idempotency_key" text DEFAULT '',
  "payload" jsonb DEFAULT '{}'::jsonb,
  "processed_at" timestamptz DEFAULT now(),
  "retry_count" integer DEFAULT 0,
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "device_id" uuid;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "entity_id" uuid;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "entity_type" text NOT NULL;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "event_type" text NOT NULL;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "idempotency_key" text DEFAULT '';
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "payload" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "processed_at" timestamptz DEFAULT now();
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "retry_count" integer DEFAULT 0;
ALTER TABLE public.sync_events ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.sync_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sync_events ALTER COLUMN "entity_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sync_events ALTER COLUMN "event_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sync_events ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sync_events ALTER COLUMN "retry_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.sync_events ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.system_alerts (
  "acknowledged_at" timestamptz DEFAULT now(),
  "acknowledged_by" uuid,
  "action" text DEFAULT '',
  "code" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "detail" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "resolved_at" timestamptz DEFAULT now(),
  "severity" text DEFAULT '',
  "title" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "acknowledged_at" timestamptz DEFAULT now();
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "acknowledged_by" uuid;
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "action" text DEFAULT '';
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "code" text NOT NULL;
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "detail" text DEFAULT '';
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "resolved_at" timestamptz DEFAULT now();
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "severity" text DEFAULT '';
ALTER TABLE public.system_alerts ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.system_alerts ALTER COLUMN "code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_alerts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_alerts ALTER COLUMN "severity" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_alerts ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.system_maintenance (
  "approval_reason" text DEFAULT '',
  "approved_by" uuid,
  "base_cents" numeric DEFAULT 0,
  "billing_period" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "currency" text DEFAULT '',
  "due_date" date NOT NULL,
  "fee_bdt" numeric DEFAULT 0,
  "fee_usd" numeric DEFAULT 0,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "invoice_approved_at" timestamptz DEFAULT now(),
  "invoice_approved_by" uuid,
  "invoice_issued_at" timestamptz DEFAULT now(),
  "lock_at" timestamptz NOT NULL,
  "lock_status" text DEFAULT '',
  "locked_logged_at" timestamptz DEFAULT now(),
  "payment_ref" text DEFAULT '',
  "payment_rejected_at" timestamptz DEFAULT now(),
  "payment_rejected_reason" text DEFAULT '',
  "payment_status" public.maintenance_payment_status DEFAULT 'pending'::public.maintenance_payment_status,
  "payment_verified_at" timestamptz DEFAULT now(),
  "payment_verified_by" uuid,
  "plan_code" text DEFAULT '',
  "review_status" text DEFAULT '',
  "reviewed_at" timestamptz DEFAULT now(),
  "reviewed_by" uuid,
  "total_cents" numeric DEFAULT 0,
  "unlock_expires_at" timestamptz DEFAULT now(),
  "unlock_started_at" timestamptz DEFAULT now(),
  "unlock_status" public.maintenance_unlock_status DEFAULT 'none'::public.maintenance_unlock_status,
  "updated_at" timestamptz DEFAULT now(),
  "vat_cents" numeric DEFAULT 0,
  "vat_rate_bps" numeric DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "approval_reason" text DEFAULT '';
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "approved_by" uuid;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "base_cents" numeric DEFAULT 0;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "billing_period" text NOT NULL;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "currency" text DEFAULT '';
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "due_date" date NOT NULL;
