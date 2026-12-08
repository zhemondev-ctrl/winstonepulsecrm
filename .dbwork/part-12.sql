DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.leads (
  "address" text DEFAULT '',
  "area" text DEFAULT '',
  "assigned_agent_id" uuid,
  "assigned_to" text DEFAULT '',
  "assignment_source" text DEFAULT '',
  "buyer_profile" jsonb DEFAULT '{}'::jsonb,
  "call_attempts" integer DEFAULT 0,
  "call_count" integer DEFAULT 0,
  "carried_from_date" date,
  "classification_note" text DEFAULT '',
  "classified_at" timestamptz DEFAULT now(),
  "classified_by" uuid,
  "company" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "grade" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "is_verified" boolean DEFAULT false,
  "last_call_at" timestamptz DEFAULT now(),
  "name" text NOT NULL,
  "notes" text DEFAULT '',
  "outcome_category" text DEFAULT '',
  "phone_number" text NOT NULL,
  "pipeline_stage" public.lead_pipeline_stage DEFAULT 'enquiry'::public.lead_pipeline_stage,
  "reference_by" uuid,
  "retry_after" text DEFAULT '',
  "serial_no" text DEFAULT '',
  "source" text DEFAULT '',
  "status" public.lead_status DEFAULT 'pending'::public.lead_status,
  "temperature" text DEFAULT '',
  "unanswered_attempts" integer DEFAULT 0,
  "updated_at" timestamptz DEFAULT now(),
  "work_date" date,
  "work_state" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "address" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "area" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "assigned_agent_id" uuid;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "assigned_to" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "assignment_source" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "buyer_profile" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "call_attempts" integer DEFAULT 0;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "call_count" integer DEFAULT 0;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "carried_from_date" date;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "classification_note" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "classified_at" timestamptz DEFAULT now();
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "classified_by" uuid;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "company" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "grade" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "is_verified" boolean DEFAULT false;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "last_call_at" timestamptz DEFAULT now();
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "name" text NOT NULL;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "outcome_category" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "phone_number" text NOT NULL;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "pipeline_stage" public.lead_pipeline_stage DEFAULT 'enquiry'::public.lead_pipeline_stage;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "reference_by" uuid;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "retry_after" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "serial_no" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "status" public.lead_status DEFAULT 'pending'::public.lead_status;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "temperature" text DEFAULT '';
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "unanswered_attempts" integer DEFAULT 0;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "work_date" date;
ALTER TABLE public.leads ADD COLUMN IF NOT EXISTS "work_state" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "buyer_profile" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "call_attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "is_verified" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "phone_number" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "pipeline_stage" SET DEFAULT 'enquiry'::public.lead_pipeline_stage; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "status" SET DEFAULT 'pending'::public.lead_status; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "unanswered_attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.leads ALTER COLUMN "work_state" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.maintenance_audit (
  "action" text NOT NULL,
  "actor" text NOT NULL,
  "actor_role" text NOT NULL,
  "at" text DEFAULT '',
  "billing_period" text DEFAULT '',
  "duration_minutes" integer DEFAULT 0,
  "expires_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "metadata" jsonb DEFAULT '{}'::jsonb,
  "new_state" text DEFAULT '',
  "previous_state" text DEFAULT '',
  "reason" text DEFAULT '',
  "request_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "actor" text NOT NULL;
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "actor_role" text NOT NULL;
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "at" text DEFAULT '';
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "billing_period" text DEFAULT '';
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "duration_minutes" integer DEFAULT 0;
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "expires_at" timestamptz DEFAULT now();
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "metadata" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "new_state" text DEFAULT '';
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "previous_state" text DEFAULT '';
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "reason" text DEFAULT '';
ALTER TABLE public.maintenance_audit ADD COLUMN IF NOT EXISTS "request_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.maintenance_audit ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_audit ALTER COLUMN "actor" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_audit ALTER COLUMN "actor_role" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_audit ALTER COLUMN "at" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_audit ALTER COLUMN "metadata" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.maintenance_unlock_requests (
  "billing_period" text NOT NULL,
  "decided_at" timestamptz DEFAULT now(),
  "decided_by" uuid,
  "decision_reason" text DEFAULT '',
  "duration_minutes" integer DEFAULT 0,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payment_status_at_request" public.maintenance_payment_status NOT NULL,
  "payment_verified_at_request" text DEFAULT '',
  "plan_code" text DEFAULT '',
  "reason" text DEFAULT '',
  "requested_at" timestamptz DEFAULT now(),
  "requested_by" uuid NOT NULL,
  "requested_hours" integer DEFAULT 0,
  "status" public.maintenance_unlock_status DEFAULT 'none'::public.maintenance_unlock_status,
  "unlock_expires_at" timestamptz DEFAULT now(),
  "unlock_started_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "billing_period" text NOT NULL;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "decided_at" timestamptz DEFAULT now();
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "decided_by" uuid;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "decision_reason" text DEFAULT '';
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "duration_minutes" integer DEFAULT 0;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "payment_status_at_request" public.maintenance_payment_status NOT NULL;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "payment_verified_at_request" text DEFAULT '';
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "plan_code" text DEFAULT '';
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "reason" text DEFAULT '';
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "requested_at" timestamptz DEFAULT now();
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "requested_by" uuid NOT NULL;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "requested_hours" integer DEFAULT 0;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "status" public.maintenance_unlock_status DEFAULT 'none'::public.maintenance_unlock_status;
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "unlock_expires_at" timestamptz DEFAULT now();
ALTER TABLE public.maintenance_unlock_requests ADD COLUMN IF NOT EXISTS "unlock_started_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.maintenance_unlock_requests ALTER COLUMN "billing_period" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_unlock_requests ALTER COLUMN "payment_status_at_request" SET DEFAULT 'pending'::public.maintenance_payment_status; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_unlock_requests ALTER COLUMN "plan_code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_unlock_requests ALTER COLUMN "requested_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_unlock_requests ALTER COLUMN "requested_hours" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.maintenance_unlock_requests ALTER COLUMN "status" SET DEFAULT 'none'::public.maintenance_unlock_status; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.market_facts (
  "category" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "effective_date" date NOT NULL,
  "expiry_date" date,
  "geography" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "metric" text NOT NULL,
  "notes" text DEFAULT '',
  "review_date" date,
  "source_name" text NOT NULL,
  "source_url" text DEFAULT '',
  "status" text DEFAULT '',
  "unit" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "value" text NOT NULL,
  "verified_at" timestamptz DEFAULT now(),
  "verified_by" uuid,
  "version" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "category" text NOT NULL;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "effective_date" date NOT NULL;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "expiry_date" date;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "geography" text DEFAULT '';
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "metric" text NOT NULL;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "review_date" date;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "source_name" text NOT NULL;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "source_url" text DEFAULT '';
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "unit" text DEFAULT '';
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "value" text NOT NULL;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "verified_at" timestamptz DEFAULT now();
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "verified_by" uuid;
ALTER TABLE public.market_facts ADD COLUMN IF NOT EXISTS "version" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "metric" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "source_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
