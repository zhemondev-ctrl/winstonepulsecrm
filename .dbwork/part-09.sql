DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.follow_up_events (
  "agent_id" uuid,
  "category" text NOT NULL,
  "completed_at" timestamptz DEFAULT now(),
  "correlation_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "customer_name" text DEFAULT '',
  "customer_response" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "idempotency_key" text DEFAULT '',
  "lead_id" uuid NOT NULL,
  "next_action" text DEFAULT '',
  "note" text DEFAULT '',
  "notified_at" timestamptz DEFAULT now(),
  "outcome" text DEFAULT '',
  "parent_follow_up_id" uuid,
  "phone_number" text DEFAULT '',
  "previous_call_id" uuid,
  "priority" text DEFAULT '',
  "reason_code" text DEFAULT '',
  "recording_id" uuid,
  "reminder_minutes" integer DEFAULT 0,
  "report_id" uuid,
  "reschedule_count" integer DEFAULT 0,
  "scheduled_at" timestamptz NOT NULL,
  "status" text DEFAULT '',
  "transition_actor" text DEFAULT '',
  "transition_key" text DEFAULT '',
  "transition_reason" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "category" text NOT NULL;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "completed_at" timestamptz DEFAULT now();
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "correlation_id" uuid;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "customer_name" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "customer_response" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "idempotency_key" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "next_action" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "notified_at" timestamptz DEFAULT now();
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "outcome" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "parent_follow_up_id" uuid;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "phone_number" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "previous_call_id" uuid;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "priority" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "reason_code" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "recording_id" uuid;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "reminder_minutes" integer DEFAULT 0;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "report_id" uuid;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "reschedule_count" integer DEFAULT 0;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "scheduled_at" timestamptz NOT NULL;
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "transition_actor" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "transition_key" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "transition_reason" text DEFAULT '';
ALTER TABLE public.follow_up_events ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "priority" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "reminder_minutes" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "reschedule_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "scheduled_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_events ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "counts" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "dedupe_key" text NOT NULL;
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "delivered_at" timestamptz DEFAULT now();
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "error_detail" text DEFAULT '';
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "failed_at" timestamptz DEFAULT now();
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "pdf_path" text DEFAULT '';
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "provider_message_id" uuid;
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "read_at" timestamptz DEFAULT now();
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "recipient" text NOT NULL;
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "sent_at" timestamptz DEFAULT now();
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "template" text NOT NULL;
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "with_pdf" boolean DEFAULT false;
ALTER TABLE public.hq_whatsapp_report_sends ADD COLUMN IF NOT EXISTS "work_date" date NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "counts" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "dedupe_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "recipient" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "template" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.hq_whatsapp_report_sends ALTER COLUMN "with_pdf" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.inventory_requirements (
  "active" boolean DEFAULT false,
  "available_units" integer DEFAULT 0,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "label" text NOT NULL,
  "location" text DEFAULT '',
  "sort_order" integer DEFAULT 0,
  "total_units" integer DEFAULT 0,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "active" boolean DEFAULT false;
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "available_units" integer DEFAULT 0;
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "created_by" uuid;
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "label" text NOT NULL;
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "location" text DEFAULT '';
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "sort_order" integer DEFAULT 0;
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "total_units" integer DEFAULT 0;
ALTER TABLE public.inventory_requirements ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.inventory_requirements ALTER COLUMN "active" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.inventory_requirements ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.inventory_requirements ALTER COLUMN "label" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.inventory_requirements ALTER COLUMN "sort_order" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.inventory_requirements ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.it_notice_recipients (
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "notice_id" uuid NOT NULL,
  "profile_id" uuid NOT NULL,
  "read_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.it_notice_recipients ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.it_notice_recipients ADD COLUMN IF NOT EXISTS "notice_id" uuid NOT NULL;
ALTER TABLE public.it_notice_recipients ADD COLUMN IF NOT EXISTS "profile_id" uuid NOT NULL;
ALTER TABLE public.it_notice_recipients ADD COLUMN IF NOT EXISTS "read_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.it_notice_recipients ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.it_notice_replies (
  "author_label" text NOT NULL,
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "notice_id" uuid NOT NULL,
  "profile_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.it_notice_replies ADD COLUMN IF NOT EXISTS "author_label" text NOT NULL;
ALTER TABLE public.it_notice_replies ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.it_notice_replies ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.it_notice_replies ADD COLUMN IF NOT EXISTS "notice_id" uuid NOT NULL;
ALTER TABLE public.it_notice_replies ADD COLUMN IF NOT EXISTS "profile_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.it_notice_replies ALTER COLUMN "author_label" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_notice_replies ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_notice_replies ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.it_notices (
  "audience_role" public.app_role DEFAULT 'admin'::public.app_role,
  "audience_type" text DEFAULT '',
  "author_label" text DEFAULT '',
  "author_profile_id" uuid,
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "expires_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "published_at" timestamptz DEFAULT now(),
  "request_id" uuid,
  "severity" text DEFAULT '',
  "title" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "audience_role" public.app_role DEFAULT 'admin'::public.app_role;
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "audience_type" text DEFAULT '';
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "author_label" text DEFAULT '';
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "author_profile_id" uuid;
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "expires_at" timestamptz DEFAULT now();
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "published_at" timestamptz DEFAULT now();
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "request_id" uuid;
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "severity" text DEFAULT '';
ALTER TABLE public.it_notices ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.it_notices ALTER COLUMN "audience_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_notices ALTER COLUMN "author_label" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_notices ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
