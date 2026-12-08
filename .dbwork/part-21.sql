DO $guard$ BEGIN ALTER TABLE public.support_article_categories ALTER COLUMN "slug" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_article_categories ALTER COLUMN "sort_order" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_articles (
  "author_profile_id" uuid,
  "body_markdown" text NOT NULL,
  "category_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "published_at" timestamptz DEFAULT now(),
  "search_tsv" text DEFAULT '',
  "slug" text NOT NULL,
  "status" text DEFAULT '',
  "summary" text DEFAULT '',
  "tags" text[] DEFAULT '{}'::text[],
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "view_count" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "author_profile_id" uuid;
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "body_markdown" text NOT NULL;
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "category_id" uuid;
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "published_at" timestamptz DEFAULT now();
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "search_tsv" text DEFAULT '';
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "slug" text NOT NULL;
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "summary" text DEFAULT '';
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "tags" text[] DEFAULT '{}'::text[];
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.support_articles ADD COLUMN IF NOT EXISTS "view_count" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "body_markdown" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "search_tsv" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "slug" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "tags" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_articles ALTER COLUMN "view_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_canned_replies (
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "shortcut" text NOT NULL,
  "title" text NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_canned_replies ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.support_canned_replies ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_canned_replies ADD COLUMN IF NOT EXISTS "shortcut" text NOT NULL;
ALTER TABLE public.support_canned_replies ADD COLUMN IF NOT EXISTS "title" text NOT NULL;
ALTER TABLE public.support_canned_replies ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.support_canned_replies ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_canned_replies ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_canned_replies ALTER COLUMN "shortcut" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_canned_replies ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_canned_replies ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_conversations (
  "access_token" text NOT NULL,
  "ai_handled" boolean DEFAULT false,
  "assignee_profile_id" uuid,
  "category" text DEFAULT '',
  "channel" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "customer_id" uuid NOT NULL,
  "escalated_at" timestamptz DEFAULT now(),
  "escalation_reason" text DEFAULT '',
  "first_customer_message_at" timestamptz DEFAULT now(),
  "first_human_response_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "intent" text DEFAULT '',
  "last_message_at" timestamptz DEFAULT now(),
  "message_count" integer DEFAULT 0,
  "priority" text DEFAULT '',
  "resolved_at" timestamptz DEFAULT now(),
  "sentiment" text DEFAULT '',
  "sla_due_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "subject" text DEFAULT '',
  "summary" text DEFAULT '',
  "tags" text[] DEFAULT '{}'::text[],
  "unread_for_agent" boolean DEFAULT false,
  "unread_for_customer" boolean DEFAULT false,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "access_token" text NOT NULL;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "ai_handled" boolean DEFAULT false;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "assignee_profile_id" uuid;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "category" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "channel" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "customer_id" uuid NOT NULL;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "escalated_at" timestamptz DEFAULT now();
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "escalation_reason" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "first_customer_message_at" timestamptz DEFAULT now();
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "first_human_response_at" timestamptz DEFAULT now();
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "intent" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "last_message_at" timestamptz DEFAULT now();
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "message_count" integer DEFAULT 0;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "priority" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "resolved_at" timestamptz DEFAULT now();
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "sentiment" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "sla_due_at" timestamptz DEFAULT now();
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "subject" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "summary" text DEFAULT '';
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "tags" text[] DEFAULT '{}'::text[];
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "unread_for_agent" boolean DEFAULT false;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "unread_for_customer" boolean DEFAULT false;
ALTER TABLE public.support_conversations ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "access_token" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "ai_handled" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "channel" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "last_message_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "message_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "priority" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "tags" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "unread_for_agent" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "unread_for_customer" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_conversations ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_csat (
  "comment" text DEFAULT '',
  "conversation_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "rating" integer NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_csat ADD COLUMN IF NOT EXISTS "comment" text DEFAULT '';
ALTER TABLE public.support_csat ADD COLUMN IF NOT EXISTS "conversation_id" uuid NOT NULL;
ALTER TABLE public.support_csat ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_csat ADD COLUMN IF NOT EXISTS "rating" integer NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.support_csat ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_csat ALTER COLUMN "rating" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_customers (
  "company" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "email" text DEFAULT '',
  "first_seen_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "last_seen_at" timestamptz DEFAULT now(),
  "name" text DEFAULT '',
  "notes" text DEFAULT '',
  "phone" text DEFAULT '',
  "tags" text[] DEFAULT '{}'::text[],
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "company" text DEFAULT '';
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "email" text DEFAULT '';
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "first_seen_at" timestamptz DEFAULT now();
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "last_seen_at" timestamptz DEFAULT now();
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "name" text DEFAULT '';
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "notes" text DEFAULT '';
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "phone" text DEFAULT '';
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "tags" text[] DEFAULT '{}'::text[];
ALTER TABLE public.support_customers ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.support_customers ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_customers ALTER COLUMN "first_seen_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_customers ALTER COLUMN "last_seen_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_customers ALTER COLUMN "tags" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.support_customers ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.support_messages (
  "ai_citations" jsonb DEFAULT '{}'::jsonb,
  "ai_confidence" numeric DEFAULT 0,
  "ai_model" text DEFAULT '',
  "ai_needs_human" boolean DEFAULT false,
  "attachments" jsonb DEFAULT '{}'::jsonb,
  "author_kind" text NOT NULL,
  "author_label" text DEFAULT '',
  "author_profile_id" uuid,
  "body" text NOT NULL,
  "conversation_id" uuid NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "ai_citations" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "ai_confidence" numeric DEFAULT 0;
ALTER TABLE public.support_messages ADD COLUMN IF NOT EXISTS "ai_model" text DEFAULT '';
