DO $guard$ BEGIN ALTER TABLE public.pin_vault ALTER COLUMN "hint" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pin_vault ALTER COLUMN "secret_cipher" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pin_vault ALTER COLUMN "surface" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pin_vault ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.pitch_events (
  "action" text NOT NULL,
  "agent_id" uuid NOT NULL,
  "ai_grounded" boolean DEFAULT false,
  "call_id" uuid,
  "correlation_key" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "fact_ids" text[] DEFAULT '{}'::text[],
  "final_text" text DEFAULT '',
  "follow_up_id" uuid,
  "generated_text" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "objection_code" text NOT NULL,
  "project" text DEFAULT '',
  "template_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "ai_grounded" boolean DEFAULT false;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "call_id" uuid;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "correlation_key" text NOT NULL;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "fact_ids" text[] DEFAULT '{}'::text[];
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "final_text" text DEFAULT '';
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "follow_up_id" uuid;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "generated_text" text DEFAULT '';
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "objection_code" text NOT NULL;
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "project" text DEFAULT '';
ALTER TABLE public.pitch_events ADD COLUMN IF NOT EXISTS "template_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.pitch_events ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_events ALTER COLUMN "ai_grounded" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_events ALTER COLUMN "correlation_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_events ALTER COLUMN "fact_ids" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_events ALTER COLUMN "objection_code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.pitch_templates (
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "objection_code" text NOT NULL,
  "status" text DEFAULT '',
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "version" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "objection_code" text NOT NULL;
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.pitch_templates ADD COLUMN IF NOT EXISTS "version" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.pitch_templates ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_templates ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_templates ALTER COLUMN "objection_code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_templates ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_templates ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_templates ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.pitch_templates ALTER COLUMN "version" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.privileged_account_allowlist (
  "account_kind" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "email" text NOT NULL,
  "provisioned_at" timestamptz DEFAULT now(),
  "provisioned_user_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.privileged_account_allowlist ADD COLUMN IF NOT EXISTS "account_kind" text NOT NULL;
ALTER TABLE public.privileged_account_allowlist ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.privileged_account_allowlist ADD COLUMN IF NOT EXISTS "email" text NOT NULL;
ALTER TABLE public.privileged_account_allowlist ADD COLUMN IF NOT EXISTS "provisioned_at" timestamptz DEFAULT now();
ALTER TABLE public.privileged_account_allowlist ADD COLUMN IF NOT EXISTS "provisioned_user_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.privileged_account_allowlist ALTER COLUMN "account_kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.privileged_account_allowlist ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.privileged_account_allowlist ALTER COLUMN "email" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.profiles (
  "approval_status" text DEFAULT '',
  "avatar_hue" numeric DEFAULT 0,
  "created_at" timestamptz DEFAULT now(),
  "current_call_started_at" timestamptz DEFAULT now(),
  "email" text DEFAULT '',
  "employee_id" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "is_active" boolean DEFAULT false,
  "last_active_at" timestamptz DEFAULT now(),
  "legal_name" text DEFAULT '',
  "name" text NOT NULL,
  "phone" text DEFAULT '',
  "photo_path" text DEFAULT '',
  "photo_updated_at" timestamptz DEFAULT now(),
  "pin_hash" text DEFAULT '',
  "presence" public.agent_presence DEFAULT 'on_call'::public.agent_presence,
  "requested_role" public.app_role DEFAULT 'admin'::public.app_role,
  "role" public.app_role DEFAULT 'admin'::public.app_role,
  "sim_bound_at" timestamptz DEFAULT now(),
  "sim_number" text DEFAULT '',
  "status" text DEFAULT '',
  "user_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "approval_status" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "avatar_hue" numeric DEFAULT 0;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "current_call_started_at" timestamptz DEFAULT now();
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "email" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "employee_id" uuid;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "is_active" boolean DEFAULT false;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "last_active_at" timestamptz DEFAULT now();
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "legal_name" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "name" text NOT NULL;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "phone" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "photo_path" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "photo_updated_at" timestamptz DEFAULT now();
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "pin_hash" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "presence" public.agent_presence DEFAULT 'on_call'::public.agent_presence;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "requested_role" public.app_role DEFAULT 'admin'::public.app_role;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "role" public.app_role DEFAULT 'admin'::public.app_role;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "sim_bound_at" timestamptz DEFAULT now();
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "sim_number" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS "user_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "approval_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "avatar_hue" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "is_active" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "presence" SET DEFAULT 'on_call'::public.agent_presence; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "requested_role" SET DEFAULT 'admin'::public.app_role; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.profiles ALTER COLUMN "role" SET DEFAULT 'admin'::public.app_role; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "amenities" text[] DEFAULT '{}'::text[];
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "down_payment" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "extra_charges" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "facing" text[] DEFAULT '{}'::text[];
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "image_url" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "installment_plan" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "location" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "name" text NOT NULL;
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "parking_charge" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "price_max" numeric DEFAULT 0;
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "price_min" numeric DEFAULT 0;
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "price_per_sqft" numeric DEFAULT 0;
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "total_price" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "unit_sizes" text DEFAULT '';
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.project_catalog ADD COLUMN IF NOT EXISTS "updated_by" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.project_catalog ALTER COLUMN "amenities" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_catalog ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_catalog ALTER COLUMN "facing" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_catalog ALTER COLUMN "name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_catalog ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.project_catalog ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
