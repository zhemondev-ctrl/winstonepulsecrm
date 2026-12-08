ALTER TABLE public.ai_usage_events ADD COLUMN IF NOT EXISTS "category" text NOT NULL;
ALTER TABLE public.ai_usage_events ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.ai_usage_events ADD COLUMN IF NOT EXISTS "detail" text DEFAULT '';
ALTER TABLE public.ai_usage_events ADD COLUMN IF NOT EXISTS "est_credits" numeric NOT NULL;
ALTER TABLE public.ai_usage_events ADD COLUMN IF NOT EXISTS "model" text DEFAULT '';
ALTER TABLE public.ai_usage_events ADD COLUMN IF NOT EXISTS "units" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.ai_usage_events ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_usage_events ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_usage_events ALTER COLUMN "est_credits" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_usage_events ALTER COLUMN "units" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.ai_voice_sessions (
  "call_sid" text DEFAULT '',
  "direction" text DEFAULT '',
  "ended_at" timestamptz DEFAULT now(),
  "error_message" text DEFAULT '',
  "from_number" text DEFAULT '',
  "handoff_agent_id" uuid,
  "handoff_reason" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "language" text DEFAULT '',
  "lead_id" uuid,
  "session_id" uuid,
  "started_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "to_number" text DEFAULT '',
  "turn_count" integer DEFAULT 0,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "call_sid" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "direction" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "ended_at" timestamptz DEFAULT now();
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "from_number" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "handoff_agent_id" uuid;
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "handoff_reason" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "language" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "session_id" uuid;
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "started_at" timestamptz DEFAULT now();
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "to_number" text DEFAULT '';
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "turn_count" integer DEFAULT 0;
ALTER TABLE public.ai_voice_sessions ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.ai_voice_sessions ALTER COLUMN "direction" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_sessions ALTER COLUMN "language" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_sessions ALTER COLUMN "started_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_sessions ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_sessions ALTER COLUMN "turn_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_sessions ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.ai_voice_turns (
  "content" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "interrupted" boolean DEFAULT false,
  "language" text DEFAULT '',
  "role" text NOT NULL,
  "session_row_id" uuid NOT NULL,
  "turn_index" integer NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.ai_voice_turns ADD COLUMN IF NOT EXISTS "content" text NOT NULL;
ALTER TABLE public.ai_voice_turns ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.ai_voice_turns ADD COLUMN IF NOT EXISTS "interrupted" boolean DEFAULT false;
ALTER TABLE public.ai_voice_turns ADD COLUMN IF NOT EXISTS "language" text DEFAULT '';
ALTER TABLE public.ai_voice_turns ADD COLUMN IF NOT EXISTS "role" text NOT NULL;
ALTER TABLE public.ai_voice_turns ADD COLUMN IF NOT EXISTS "session_row_id" uuid NOT NULL;
ALTER TABLE public.ai_voice_turns ADD COLUMN IF NOT EXISTS "turn_index" integer NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_turns ALTER COLUMN "content" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_turns ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_turns ALTER COLUMN "interrupted" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_turns ALTER COLUMN "role" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.ai_voice_turns ALTER COLUMN "turn_index" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.app_config (
  "data" jsonb DEFAULT '{}'::jsonb,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS "data" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.app_config ALTER COLUMN "data" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.app_config ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.app_releases (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "is_mandatory" boolean DEFAULT false,
  "release_notes" text DEFAULT '',
  "released_at" timestamptz DEFAULT now(),
  "storage_path" text DEFAULT '',
  "version_code" integer NOT NULL,
  "version_name" text NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.app_releases ADD COLUMN IF NOT EXISTS "is_mandatory" boolean DEFAULT false;
ALTER TABLE public.app_releases ADD COLUMN IF NOT EXISTS "release_notes" text DEFAULT '';
ALTER TABLE public.app_releases ADD COLUMN IF NOT EXISTS "released_at" timestamptz DEFAULT now();
ALTER TABLE public.app_releases ADD COLUMN IF NOT EXISTS "storage_path" text DEFAULT '';
ALTER TABLE public.app_releases ADD COLUMN IF NOT EXISTS "version_code" integer NOT NULL;
ALTER TABLE public.app_releases ADD COLUMN IF NOT EXISTS "version_name" text NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.app_releases ALTER COLUMN "is_mandatory" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.app_releases ALTER COLUMN "released_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.app_releases ALTER COLUMN "storage_path" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.app_releases ALTER COLUMN "version_code" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.app_releases ALTER COLUMN "version_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.architect_auth_attempts (
  "at" text DEFAULT '',
  "email" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "ip" text DEFAULT '',
  "stage" text NOT NULL,
  "success" boolean NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.architect_auth_attempts ADD COLUMN IF NOT EXISTS "at" text DEFAULT '';
ALTER TABLE public.architect_auth_attempts ADD COLUMN IF NOT EXISTS "email" text DEFAULT '';
ALTER TABLE public.architect_auth_attempts ADD COLUMN IF NOT EXISTS "ip" text DEFAULT '';
ALTER TABLE public.architect_auth_attempts ADD COLUMN IF NOT EXISTS "stage" text NOT NULL;
ALTER TABLE public.architect_auth_attempts ADD COLUMN IF NOT EXISTS "success" boolean NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.architect_auth_attempts ALTER COLUMN "at" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.architect_auth_attempts ALTER COLUMN "stage" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.architect_auth_attempts ALTER COLUMN "success" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.arena_battles (
  "category" text DEFAULT '',
  "completed_at" timestamptz DEFAULT now(),
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "latency_left_ms" integer DEFAULT 0,
  "latency_right_ms" integer DEFAULT 0,
  "left_model_id" uuid NOT NULL,
  "prompt" text NOT NULL,
  "response_left" text DEFAULT '',
  "response_right" text DEFAULT '',
  "right_model_id" uuid NOT NULL,
  "session_hash" text NOT NULL,
  "status" text DEFAULT '',
  "style_left" numeric DEFAULT 0,
  "style_right" numeric DEFAULT 0,
  "turnstile_ok" boolean DEFAULT false,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "category" text DEFAULT '';
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "completed_at" timestamptz DEFAULT now();
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "latency_left_ms" integer DEFAULT 0;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "latency_right_ms" integer DEFAULT 0;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "left_model_id" uuid NOT NULL;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "prompt" text NOT NULL;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "response_left" text DEFAULT '';
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "response_right" text DEFAULT '';
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "right_model_id" uuid NOT NULL;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "session_hash" text NOT NULL;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "style_left" numeric DEFAULT 0;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "style_right" numeric DEFAULT 0;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "turnstile_ok" boolean DEFAULT false;
ALTER TABLE public.arena_battles ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.arena_battles ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_battles ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_battles ALTER COLUMN "prompt" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_battles ALTER COLUMN "session_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_battles ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_battles ALTER COLUMN "turnstile_ok" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_battles ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.arena_models (
  "created_at" timestamptz DEFAULT now(),
  "display_name" text NOT NULL,
  "endpoint_model_id" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "is_active" boolean DEFAULT false,
  "provider" text NOT NULL,
  "weight" numeric DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.arena_models ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.arena_models ADD COLUMN IF NOT EXISTS "display_name" text NOT NULL;
ALTER TABLE public.arena_models ADD COLUMN IF NOT EXISTS "endpoint_model_id" uuid NOT NULL;
ALTER TABLE public.arena_models ADD COLUMN IF NOT EXISTS "is_active" boolean DEFAULT false;
ALTER TABLE public.arena_models ADD COLUMN IF NOT EXISTS "provider" text NOT NULL;
ALTER TABLE public.arena_models ADD COLUMN IF NOT EXISTS "weight" numeric DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.arena_models ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_models ALTER COLUMN "display_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_models ALTER COLUMN "is_active" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_models ALTER COLUMN "provider" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.arena_models ALTER COLUMN "weight" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
