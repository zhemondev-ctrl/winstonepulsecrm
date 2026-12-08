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
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "body" text DEFAULT '';
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "body_ciphertext" text DEFAULT '';
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "delivery_status" text DEFAULT '';
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "direction" text NOT NULL;
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "error_code" text DEFAULT '';
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "mid" text DEFAULT '';
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "sent_by" uuid;
ALTER TABLE public.messenger_messages ADD COLUMN IF NOT EXISTS "thread_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.messenger_messages ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_messages ALTER COLUMN "direction" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "attempts" integer DEFAULT 0;
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "created_by" uuid;
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "last_error" text DEFAULT '';
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "next_retry_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "request_id" uuid NOT NULL;
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "sent_mid" text DEFAULT '';
ALTER TABLE public.messenger_outbox ADD COLUMN IF NOT EXISTS "thread_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.messenger_outbox ALTER COLUMN "attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_outbox ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_outbox ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.messenger_sync_decisions ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.messenger_sync_decisions ADD COLUMN IF NOT EXISTS "actor" text DEFAULT '';
ALTER TABLE public.messenger_sync_decisions ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.messenger_sync_decisions ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_sync_decisions ADD COLUMN IF NOT EXISTS "missing_tracks" text[] DEFAULT '{}'::text[];
ALTER TABLE public.messenger_sync_decisions ADD COLUMN IF NOT EXISTS "reason" text NOT NULL;
ALTER TABLE public.messenger_sync_decisions ADD COLUMN IF NOT EXISTS "verified_tracks" text[] DEFAULT '{}'::text[];
DO $guard$ BEGIN ALTER TABLE public.messenger_sync_decisions ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_sync_decisions ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_sync_decisions ALTER COLUMN "missing_tracks" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_sync_decisions ALTER COLUMN "reason" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_sync_decisions ALTER COLUMN "verified_tracks" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.messenger_thread_events ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.messenger_thread_events ADD COLUMN IF NOT EXISTS "actor" text DEFAULT '';
ALTER TABLE public.messenger_thread_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_thread_events ADD COLUMN IF NOT EXISTS "detail" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.messenger_thread_events ADD COLUMN IF NOT EXISTS "thread_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.messenger_thread_events ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_thread_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_thread_events ALTER COLUMN "detail" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "assigned_agent_id" uuid;
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "last_inbound_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "last_message_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "page_id" uuid NOT NULL;
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "psid" text NOT NULL;
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.messenger_threads ADD COLUMN IF NOT EXISTS "unread_count" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.messenger_threads ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_threads ALTER COLUMN "psid" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_threads ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_threads ALTER COLUMN "unread_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.messenger_webhook_receipts (
  "event_key" text NOT NULL,
  "payload_sha256" text NOT NULL,
  "processed_at" timestamptz DEFAULT now(),
  "received_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.messenger_webhook_receipts ADD COLUMN IF NOT EXISTS "event_key" text NOT NULL;
ALTER TABLE public.messenger_webhook_receipts ADD COLUMN IF NOT EXISTS "payload_sha256" text NOT NULL;
ALTER TABLE public.messenger_webhook_receipts ADD COLUMN IF NOT EXISTS "processed_at" timestamptz DEFAULT now();
ALTER TABLE public.messenger_webhook_receipts ADD COLUMN IF NOT EXISTS "received_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.messenger_webhook_receipts ALTER COLUMN "event_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_webhook_receipts ALTER COLUMN "payload_sha256" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.messenger_webhook_receipts ALTER COLUMN "received_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "connected_at" timestamptz DEFAULT now();
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "connected_by" uuid;
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "last_validated_at" timestamptz DEFAULT now();
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "page_id" uuid NOT NULL;
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "page_name" text DEFAULT '';
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "scopes" text[] DEFAULT '{}'::text[];
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.meta_page_connections ADD COLUMN IF NOT EXISTS "token_ciphertext" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.meta_page_connections ALTER COLUMN "connected_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meta_page_connections ALTER COLUMN "scopes" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meta_page_connections ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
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
ALTER TABLE public.meta_verification_records ADD COLUMN IF NOT EXISTS "actor" text DEFAULT '';
ALTER TABLE public.meta_verification_records ADD COLUMN IF NOT EXISTS "actor_label" text DEFAULT '';
ALTER TABLE public.meta_verification_records ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.meta_verification_records ADD COLUMN IF NOT EXISTS "note" text NOT NULL;
ALTER TABLE public.meta_verification_records ADD COLUMN IF NOT EXISTS "outcome" text NOT NULL;
ALTER TABLE public.meta_verification_records ADD COLUMN IF NOT EXISTS "track" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.meta_verification_records ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meta_verification_records ALTER COLUMN "note" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meta_verification_records ALTER COLUMN "outcome" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.meta_verification_records ALTER COLUMN "track" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.n8n_event_receipts (
  "created_at" timestamptz DEFAULT now(),
  "event_key" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payload_sha256" text NOT NULL,
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.n8n_event_receipts ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.n8n_event_receipts ADD COLUMN IF NOT EXISTS "event_key" text NOT NULL;
ALTER TABLE public.n8n_event_receipts ADD COLUMN IF NOT EXISTS "payload_sha256" text NOT NULL;
ALTER TABLE public.n8n_event_receipts ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.n8n_event_receipts ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.n8n_event_receipts ALTER COLUMN "event_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.n8n_event_receipts ALTER COLUMN "payload_sha256" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.n8n_event_receipts ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
