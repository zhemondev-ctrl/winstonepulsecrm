DO $guard$ BEGIN ALTER TABLE public.it_notices ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_notices ALTER COLUMN "published_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_notices ALTER COLUMN "severity" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_notices ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "approved_at" timestamptz DEFAULT now();
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "approved_by" uuid;
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "email" text NOT NULL;
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "invited_at" timestamptz DEFAULT now();
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "invited_by" uuid NOT NULL;
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "name" text NOT NULL;
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "password_set_at" timestamptz DEFAULT now();
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "profile_id" uuid;
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "role_assigned_at" timestamptz DEFAULT now();
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "role_assigned_by" uuid;
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.it_officer_onboarding ADD COLUMN IF NOT EXISTS "user_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.it_officer_onboarding ALTER COLUMN "email" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_officer_onboarding ALTER COLUMN "invited_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_officer_onboarding ALTER COLUMN "name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.it_officer_onboarding ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.knowledge_versions (
  "action" text NOT NULL,
  "actor" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "entity" text NOT NULL,
  "entity_id" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "snapshot" jsonb NOT NULL,
  "version" integer NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.knowledge_versions ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.knowledge_versions ADD COLUMN IF NOT EXISTS "actor" text NOT NULL;
ALTER TABLE public.knowledge_versions ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.knowledge_versions ADD COLUMN IF NOT EXISTS "entity" text NOT NULL;
ALTER TABLE public.knowledge_versions ADD COLUMN IF NOT EXISTS "entity_id" uuid NOT NULL;
ALTER TABLE public.knowledge_versions ADD COLUMN IF NOT EXISTS "snapshot" jsonb NOT NULL;
ALTER TABLE public.knowledge_versions ADD COLUMN IF NOT EXISTS "version" integer NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.knowledge_versions ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.knowledge_versions ALTER COLUMN "actor" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.knowledge_versions ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.knowledge_versions ALTER COLUMN "entity" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.knowledge_versions ALTER COLUMN "snapshot" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.knowledge_versions ALTER COLUMN "version" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_assignments (
  "changed_by" uuid,
  "created_at" timestamptz DEFAULT now(),
  "from_agent_id" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "note" text DEFAULT '',
  "source" text DEFAULT '',
  "to_agent_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_assignments ADD COLUMN IF NOT EXISTS "changed_by" uuid;
ALTER TABLE public.lead_assignments ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_assignments ADD COLUMN IF NOT EXISTS "from_agent_id" uuid;
ALTER TABLE public.lead_assignments ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_assignments ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.lead_assignments ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.lead_assignments ADD COLUMN IF NOT EXISTS "to_agent_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.lead_assignments ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_assignments ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "authority" numeric DEFAULT 0;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "budget" numeric DEFAULT 0;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "confidence" text DEFAULT '';
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "created_by" uuid;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "evidence" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "model" text NOT NULL;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "need" numeric DEFAULT 0;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "timeline" numeric DEFAULT 0;
ALTER TABLE public.lead_bant_scores ADD COLUMN IF NOT EXISTS "total" numeric NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_bant_scores ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_bant_scores ALTER COLUMN "evidence" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_bant_scores ALTER COLUMN "model" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_bant_scores ALTER COLUMN "total" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_classifications (
  "agent_id" uuid,
  "classified_at" timestamptz DEFAULT now(),
  "grade" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "note" text DEFAULT '',
  "report_id" uuid,
  "source" text DEFAULT '',
  "temperature" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "classified_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "grade" text NOT NULL;
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "report_id" uuid;
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.lead_classifications ADD COLUMN IF NOT EXISTS "temperature" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_classifications ALTER COLUMN "classified_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_classifications ALTER COLUMN "grade" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_classifications ALTER COLUMN "source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_classifications ALTER COLUMN "temperature" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "actor" text DEFAULT '';
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "consent_text" text DEFAULT '';
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "phone" text NOT NULL;
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "purpose" text NOT NULL;
ALTER TABLE public.lead_consent_events ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.lead_consent_events ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_consent_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_consent_events ALTER COLUMN "phone" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_consent_events ALTER COLUMN "purpose" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_daily_assignment_ledger (
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "lead_id" uuid NOT NULL,
  "work_date" date NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_daily_assignment_ledger ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.lead_daily_assignment_ledger ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_daily_assignment_ledger ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.lead_daily_assignment_ledger ADD COLUMN IF NOT EXISTS "work_date" date NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_daily_assignment_ledger ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.lead_distribution_runs (
  "actor_label" text DEFAULT '',
  "actor_profile_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "cursor_created_at" timestamptz DEFAULT now(),
  "cursor_lead_id" uuid,
  "duplicates_skipped" integer DEFAULT 0,
  "moved" integer DEFAULT 0,
  "per_agent" numeric DEFAULT 0,
  "status" text DEFAULT '',
  "trigger" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "work_date" date NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "actor_profile_id" uuid;
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "cursor_created_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "cursor_lead_id" uuid;
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "duplicates_skipped" integer DEFAULT 0;
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "moved" integer DEFAULT 0;
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "per_agent" numeric DEFAULT 0;
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "trigger" text DEFAULT '';
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.lead_distribution_runs ADD COLUMN IF NOT EXISTS "work_date" date NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.lead_distribution_runs ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.lead_distribution_runs ALTER COLUMN "duplicates_skipped" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
