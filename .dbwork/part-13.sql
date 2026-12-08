DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "value" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_facts ALTER COLUMN "version" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.market_news (
  "ai_model" text DEFAULT '',
  "category" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "dedupe_key" text NOT NULL,
  "headline" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "key_points" jsonb DEFAULT '{}'::jsonb,
  "origin" text NOT NULL,
  "retrieved_excerpt" text DEFAULT '',
  "sales_insight" text DEFAULT '',
  "source" text DEFAULT '',
  "source_name" text DEFAULT '',
  "source_published_at" timestamptz DEFAULT now(),
  "source_title" text DEFAULT '',
  "source_url" text DEFAULT '',
  "status" text DEFAULT '',
  "summary" text NOT NULL,
  "tags" text[] DEFAULT '{}'::text[],
  "updated_at" timestamptz DEFAULT now(),
  "updated_by" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "ai_model" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "category" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "dedupe_key" text NOT NULL;
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "headline" text NOT NULL;
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "key_points" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "origin" text NOT NULL;
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "retrieved_excerpt" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "sales_insight" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "source" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "source_name" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "source_published_at" timestamptz DEFAULT now();
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "source_title" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "source_url" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "summary" text NOT NULL;
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "tags" text[] DEFAULT '{}'::text[];
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.market_news ADD COLUMN IF NOT EXISTS "updated_by" uuid;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "dedupe_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "headline" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "key_points" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "origin" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "summary" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "tags" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.market_news_audit (
  "action" text NOT NULL,
  "actor" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "detail" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "news_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.market_news_audit ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.market_news_audit ADD COLUMN IF NOT EXISTS "actor" text NOT NULL;
ALTER TABLE public.market_news_audit ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.market_news_audit ADD COLUMN IF NOT EXISTS "detail" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.market_news_audit ADD COLUMN IF NOT EXISTS "news_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.market_news_audit ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news_audit ALTER COLUMN "actor" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news_audit ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.market_news_runs (
  "added" integer DEFAULT 0,
  "error" text DEFAULT '',
  "fetched" integer DEFAULT 0,
  "finished_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lease_until" text NOT NULL,
  "skipped" integer DEFAULT 0,
  "started_at" timestamptz DEFAULT now(),
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "added" integer DEFAULT 0;
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "error" text DEFAULT '';
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "fetched" integer DEFAULT 0;
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "finished_at" timestamptz DEFAULT now();
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "lease_until" text NOT NULL;
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "skipped" integer DEFAULT 0;
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "started_at" timestamptz DEFAULT now();
ALTER TABLE public.market_news_runs ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.market_news_runs ALTER COLUMN "lease_until" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news_runs ALTER COLUMN "started_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.market_news_runs ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.meeting_approval_events ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.meeting_approval_events ADD COLUMN IF NOT EXISTS "actor" text NOT NULL;
ALTER TABLE public.meeting_approval_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_events ADD COLUMN IF NOT EXISTS "details" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.meeting_approval_events ADD COLUMN IF NOT EXISTS "item_id" uuid;
ALTER TABLE public.meeting_approval_events ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.meeting_approval_events ADD COLUMN IF NOT EXISTS "request_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_events ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_events ALTER COLUMN "actor" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_events ALTER COLUMN "details" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "decided_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "decided_by" uuid;
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "decision" text DEFAULT '';
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "decision_comment" text DEFAULT '';
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "detail" text DEFAULT '';
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "implementation_note" text DEFAULT '';
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "implementation_status" text DEFAULT '';
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "implemented_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "implemented_by" uuid;
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "md_decision_date" date;
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "position" numeric NOT NULL;
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "request_id" uuid NOT NULL;
ALTER TABLE public.meeting_approval_items ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_items ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_items ALTER COLUMN "decision" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_items ALTER COLUMN "implementation_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_items ALTER COLUMN "position" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_items ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "attendees" text DEFAULT '';
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "created_by" uuid;
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "final_note" text DEFAULT '';
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "final_signer" text DEFAULT '';
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "finalized_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "first_opened_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "meeting_date" date NOT NULL;
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "summary" text DEFAULT '';
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "withdrawn_at" timestamptz DEFAULT now();
ALTER TABLE public.meeting_approval_requests ADD COLUMN IF NOT EXISTS "withdrawn_reason" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_requests ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_requests ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_requests ALTER COLUMN "summary" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_requests ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meeting_approval_requests ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
