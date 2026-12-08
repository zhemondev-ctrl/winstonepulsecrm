DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.shift_summaries (
  "agents" jsonb DEFAULT '{}'::jsonb,
  "created_at" timestamptz DEFAULT now(),
  "generated_at" timestamptz DEFAULT now(),
  "hq_visible" boolean DEFAULT false,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "shift_key" text NOT NULL,
  "shift_label" text NOT NULL,
  "totals" jsonb DEFAULT '{}'::jsonb,
  "window_end" text NOT NULL,
  "window_start" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "agents" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "generated_at" timestamptz DEFAULT now();
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "hq_visible" boolean DEFAULT false;
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "shift_key" text NOT NULL;
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "shift_label" text NOT NULL;
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "totals" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "window_end" text NOT NULL;
ALTER TABLE public.shift_summaries ADD COLUMN IF NOT EXISTS "window_start" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "agents" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "generated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "hq_visible" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "shift_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "shift_label" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "totals" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "window_end" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.shift_summaries ALTER COLUMN "window_start" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.site_visits (
  "agent_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid NOT NULL,
  "created_by_profile_id" uuid,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "notes" text DEFAULT '',
  "outcome" text DEFAULT '',
  "outcome_at" timestamptz DEFAULT now(),
  "outcome_by" uuid,
  "outcome_interest" text DEFAULT '',
  "project" text DEFAULT '',
  "status" text DEFAULT '',
  "team_calendar_added_at" timestamptz DEFAULT now(),
  "team_calendar_added_by" uuid,
  "team_calendar_event_id" uuid,
  "updated_at" timestamptz DEFAULT now(),
  "updated_by" uuid,
  "visit_at" timestamptz NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "created_by" uuid NOT NULL;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "created_by_profile_id" uuid;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "outcome" text DEFAULT '';
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "outcome_at" timestamptz DEFAULT now();
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "outcome_by" uuid;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "outcome_interest" text DEFAULT '';
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "project" text DEFAULT '';
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "team_calendar_added_at" timestamptz DEFAULT now();
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "team_calendar_added_by" uuid;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "team_calendar_event_id" uuid;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "updated_by" uuid;
ALTER TABLE public.site_visits ADD COLUMN IF NOT EXISTS "visit_at" timestamptz NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.site_visits ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.site_visits ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.site_visits ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.site_visits ALTER COLUMN "visit_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.social_activity_logs (
  "agent_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text NOT NULL,
  "lead_id" uuid,
  "link" text DEFAULT '',
  "note" text DEFAULT '',
  "page_id" uuid,
  "reply_count" integer DEFAULT 0,
  "voided_at" timestamptz DEFAULT now(),
  "voided_by" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "agent_id" uuid NOT NULL;
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "kind" text NOT NULL;
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "link" text DEFAULT '';
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "page_id" uuid;
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "reply_count" integer DEFAULT 0;
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "voided_at" timestamptz DEFAULT now();
ALTER TABLE public.social_activity_logs ADD COLUMN IF NOT EXISTS "voided_by" uuid;
DO $guard$ BEGIN ALTER TABLE public.social_activity_logs ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_activity_logs ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_activity_logs ALTER COLUMN "reply_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.social_pages (
  "active" boolean DEFAULT false,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "kind" text DEFAULT '',
  "name" text NOT NULL,
  "url" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.social_pages ADD COLUMN IF NOT EXISTS "active" boolean DEFAULT false;
ALTER TABLE public.social_pages ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.social_pages ADD COLUMN IF NOT EXISTS "kind" text DEFAULT '';
ALTER TABLE public.social_pages ADD COLUMN IF NOT EXISTS "name" text NOT NULL;
ALTER TABLE public.social_pages ADD COLUMN IF NOT EXISTS "url" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.social_pages ALTER COLUMN "active" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_pages ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_pages ALTER COLUMN "kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_pages ALTER COLUMN "name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.social_reply_templates (
  "active" boolean DEFAULT false,
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.social_reply_templates ADD COLUMN IF NOT EXISTS "active" boolean DEFAULT false;
ALTER TABLE public.social_reply_templates ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.social_reply_templates ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.social_reply_templates ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
ALTER TABLE public.social_reply_templates ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.social_reply_templates ALTER COLUMN "active" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_reply_templates ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_reply_templates ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_reply_templates ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.social_reply_templates ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.subscriptions (
  "buyer_email" text DEFAULT '',
  "cancel_at_period_end" boolean DEFAULT false,
  "created_at" timestamptz DEFAULT now(),
  "current_period_end" text DEFAULT '',
  "current_period_start" text DEFAULT '',
  "environment" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "last_webhook_event_id" uuid,
  "last_webhook_occurred_at" timestamptz DEFAULT now(),
  "paddle_customer_id" uuid NOT NULL,
  "paddle_subscription_id" uuid NOT NULL,
  "price_id" uuid NOT NULL,
  "product_id" uuid NOT NULL,
  "seats" integer DEFAULT 0,
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "user_id" uuid
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "buyer_email" text DEFAULT '';
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "cancel_at_period_end" boolean DEFAULT false;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "current_period_end" text DEFAULT '';
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "current_period_start" text DEFAULT '';
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "environment" text DEFAULT '';
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "last_webhook_event_id" uuid;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "last_webhook_occurred_at" timestamptz DEFAULT now();
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "paddle_customer_id" uuid NOT NULL;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "paddle_subscription_id" uuid NOT NULL;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "price_id" uuid NOT NULL;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "product_id" uuid NOT NULL;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "seats" integer DEFAULT 0;
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.subscriptions ADD COLUMN IF NOT EXISTS "user_id" uuid;
DO $guard$ BEGIN ALTER TABLE public.subscriptions ALTER COLUMN "cancel_at_period_end" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.subscriptions ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.subscriptions ALTER COLUMN "environment" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.subscriptions ALTER COLUMN "seats" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.subscriptions ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.subscriptions ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_article_categories (
  "created_at" timestamptz DEFAULT now(),
  "description" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "sort_order" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_article_categories ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_article_categories ADD COLUMN IF NOT EXISTS "description" text DEFAULT '';
ALTER TABLE public.support_article_categories ADD COLUMN IF NOT EXISTS "name" text NOT NULL;
ALTER TABLE public.support_article_categories ADD COLUMN IF NOT EXISTS "slug" text NOT NULL;
ALTER TABLE public.support_article_categories ADD COLUMN IF NOT EXISTS "sort_order" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.support_article_categories ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_article_categories ALTER COLUMN "name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
