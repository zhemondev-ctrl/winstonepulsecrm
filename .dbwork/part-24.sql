DO $guard$ BEGIN ALTER TABLE public.unit_inventory_backups ALTER COLUMN "format_version" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.unit_inventory_backups ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.unit_inventory_backups ALTER COLUMN "reason" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.unit_inventory_backups ALTER COLUMN "record_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.user_roles (
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "role" public.app_role NOT NULL,
  "user_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.user_roles ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.user_roles ADD COLUMN IF NOT EXISTS "role" public.app_role NOT NULL;
ALTER TABLE public.user_roles ADD COLUMN IF NOT EXISTS "user_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.user_roles ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.user_roles ALTER COLUMN "role" SET DEFAULT 'admin'::public.app_role; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.version_data_ledger (
  "agent_id" uuid,
  "app_version" text DEFAULT '',
  "captured_offline" boolean DEFAULT false,
  "client_ref" text DEFAULT '',
  "created_offline_at" timestamptz DEFAULT now(),
  "device_id" uuid,
  "employee_id" uuid,
  "entity_id" uuid NOT NULL,
  "entity_type" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payload" jsonb DEFAULT '{}'::jsonb,
  "restored_at" timestamptz DEFAULT now(),
  "restored_version_code" integer DEFAULT 0,
  "synced_at" timestamptz DEFAULT now(),
  "version_code" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "app_version" text DEFAULT '';
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "captured_offline" boolean DEFAULT false;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "client_ref" text DEFAULT '';
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "created_offline_at" timestamptz DEFAULT now();
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "device_id" uuid;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "employee_id" uuid;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "entity_id" uuid NOT NULL;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "entity_type" text NOT NULL;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "payload" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "restored_at" timestamptz DEFAULT now();
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "restored_version_code" integer DEFAULT 0;
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "synced_at" timestamptz DEFAULT now();
ALTER TABLE public.version_data_ledger ADD COLUMN IF NOT EXISTS "version_code" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.version_data_ledger ALTER COLUMN "captured_offline" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.version_data_ledger ALTER COLUMN "entity_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.version_data_ledger ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.version_data_ledger ALTER COLUMN "synced_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.webhook_deliveries (
  "attempts" integer DEFAULT 0,
  "created_at" timestamptz DEFAULT now(),
  "error_message" text DEFAULT '',
  "event_id" uuid NOT NULL,
  "event_type" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payload" jsonb DEFAULT '{}'::jsonb,
  "payload_sha256" text DEFAULT '',
  "processed_at" timestamptz DEFAULT now(),
  "provider" text NOT NULL,
  "signature_valid" boolean DEFAULT false,
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "attempts" integer DEFAULT 0;
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "event_id" uuid NOT NULL;
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "event_type" text NOT NULL;
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "payload" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "payload_sha256" text DEFAULT '';
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "processed_at" timestamptz DEFAULT now();
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "provider" text NOT NULL;
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "signature_valid" boolean DEFAULT false;
ALTER TABLE public.webhook_deliveries ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "event_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "payload" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "provider" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "signature_valid" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.webhook_deliveries ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "amenities" text[] DEFAULT '{}'::text[];
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "budget_max_bdt" numeric DEFAULT 0;
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "budget_min_bdt" numeric DEFAULT 0;
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "customer_name" text NOT NULL;
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "facing" text DEFAULT '';
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "hub_request_id" uuid NOT NULL;
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "message" text DEFAULT '';
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "outcome" text NOT NULL;
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "page_url" text DEFAULT '';
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "phone" text NOT NULL;
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "project" text DEFAULT '';
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "property_type" text DEFAULT '';
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_campaign" text DEFAULT '';
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_medium" text DEFAULT '';
ALTER TABLE public.website_enquiries ADD COLUMN IF NOT EXISTS "utm_source" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "amenities" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "customer_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "outcome" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_enquiries ALTER COLUMN "phone" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.website_pages (
  "content" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "fetched_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "title" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "url" text NOT NULL,
  "word_count" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.website_pages ADD COLUMN IF NOT EXISTS "content" text DEFAULT '';
ALTER TABLE public.website_pages ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.website_pages ADD COLUMN IF NOT EXISTS "fetched_at" timestamptz DEFAULT now();
ALTER TABLE public.website_pages ADD COLUMN IF NOT EXISTS "title" text DEFAULT '';
ALTER TABLE public.website_pages ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.website_pages ADD COLUMN IF NOT EXISTS "url" text NOT NULL;
ALTER TABLE public.website_pages ADD COLUMN IF NOT EXISTS "word_count" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "content" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "fetched_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "url" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_pages ALTER COLUMN "word_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "customer_name" text DEFAULT '';
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "decided_at" timestamptz DEFAULT now();
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "decided_by" uuid;
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "hub_request_id" uuid NOT NULL;
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "phone" text NOT NULL;
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "preferred_date" date;
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "preferred_time" text DEFAULT '';
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "project" text DEFAULT '';
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "site_visit_id" uuid;
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.website_visit_requests ADD COLUMN IF NOT EXISTS "visitors" numeric DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "phone" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.website_visit_requests ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
