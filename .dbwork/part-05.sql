ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "attempts" integer DEFAULT 0;
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "completed_at" timestamptz DEFAULT now();
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "error_message" text DEFAULT '';
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "job_type" text NOT NULL;
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "provider" text DEFAULT '';
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "recording_id" uuid NOT NULL;
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "started_at" timestamptz DEFAULT now();
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.call_processing_jobs ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.call_processing_jobs ALTER COLUMN "attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_processing_jobs ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_processing_jobs ALTER COLUMN "job_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_processing_jobs ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_processing_jobs ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.call_recordings (
  "agent_id" uuid,
  "agent_phone" text DEFAULT '',
  "ai_grade" text DEFAULT '',
  "ai_intent" text DEFAULT '',
  "ai_lead_category" text DEFAULT '',
  "ai_next_action" text DEFAULT '',
  "ai_summary" text DEFAULT '',
  "ai_temperature" text DEFAULT '',
  "analysis_attempts" integer DEFAULT 0,
  "analysis_error" text DEFAULT '',
  "analysis_status" text DEFAULT '',
  "answered_at" timestamptz DEFAULT now(),
  "audio_url" text DEFAULT '',
  "call_direction" public.call_direction DEFAULT 'outgoing'::public.call_direction,
  "call_log_id" uuid,
  "call_source" text DEFAULT '',
  "call_status" text DEFAULT '',
  "checksum" text DEFAULT '',
  "client_upload_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "customer_objections" text[] DEFAULT '{}'::text[],
  "deal_stage" text DEFAULT '',
  "device_id" uuid,
  "device_reported_duration_seconds" integer DEFAULT 0,
  "duration_seconds" integer DEFAULT 0,
  "external_call_id" uuid,
  "file_name" text DEFAULT '',
  "file_size_bytes" numeric DEFAULT 0,
  "finished_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "is_two_sided" boolean DEFAULT false,
  "lead_id" uuid,
  "mime_type" text DEFAULT '',
  "phone_number" text NOT NULL,
  "recorder_source" text DEFAULT '',
  "recording_status" text DEFAULT '',
  "sentiment" public.call_sentiment DEFAULT 'positive'::public.call_sentiment,
  "started_at" timestamptz DEFAULT now(),
  "storage_bucket" text DEFAULT '',
  "storage_path" text DEFAULT '',
  "stt_duration_ms" integer DEFAULT 0,
  "stt_error_code" text DEFAULT '',
  "stt_error_message" text DEFAULT '',
  "stt_fallback_used" boolean DEFAULT false,
  "stt_language" text DEFAULT '',
  "stt_model" text DEFAULT '',
  "stt_provider" text DEFAULT '',
  "stt_request_id" uuid,
  "stt_status" text DEFAULT '',
  "sync_status" public.sync_status DEFAULT 'uploaded'::public.sync_status,
  "talk_time_source" text DEFAULT '',
  "talk_time_verified_at" timestamptz DEFAULT now(),
  "transcribed_at" timestamptz DEFAULT now(),
  "transcription_text" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now(),
  "upload_status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "agent_phone" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "ai_grade" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "ai_intent" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "ai_lead_category" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "ai_next_action" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "ai_summary" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "ai_temperature" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "analysis_attempts" integer DEFAULT 0;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "analysis_error" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "analysis_status" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "answered_at" timestamptz DEFAULT now();
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "audio_url" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "call_direction" public.call_direction DEFAULT 'outgoing'::public.call_direction;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "call_log_id" uuid;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "call_source" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "call_status" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "checksum" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "client_upload_id" uuid;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "customer_objections" text[] DEFAULT '{}'::text[];
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "deal_stage" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "device_id" uuid;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "device_reported_duration_seconds" integer DEFAULT 0;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "duration_seconds" integer DEFAULT 0;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "external_call_id" uuid;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "file_name" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "file_size_bytes" numeric DEFAULT 0;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "finished_at" timestamptz DEFAULT now();
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "is_two_sided" boolean DEFAULT false;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "mime_type" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "phone_number" text NOT NULL;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "recorder_source" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "recording_status" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "sentiment" public.call_sentiment DEFAULT 'positive'::public.call_sentiment;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "started_at" timestamptz DEFAULT now();
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "storage_bucket" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "storage_path" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_duration_ms" integer DEFAULT 0;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_error_code" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_error_message" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_fallback_used" boolean DEFAULT false;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_language" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_model" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_provider" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_request_id" uuid;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "stt_status" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "sync_status" public.sync_status DEFAULT 'uploaded'::public.sync_status;
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "talk_time_source" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "talk_time_verified_at" timestamptz DEFAULT now();
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "transcribed_at" timestamptz DEFAULT now();
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "transcription_text" text DEFAULT '';
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.call_recordings ADD COLUMN IF NOT EXISTS "upload_status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "analysis_attempts" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "analysis_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "call_direction" SET DEFAULT 'outgoing'::public.call_direction; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "call_source" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "call_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "customer_objections" SET DEFAULT '{}'::text[]; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "duration_seconds" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "is_two_sided" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "phone_number" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "recording_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "stt_fallback_used" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "sync_status" SET DEFAULT 'uploaded'::public.sync_status; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.call_recordings ALTER COLUMN "upload_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.call_reports (
  "agent_id" uuid,
  "ai_brief" text DEFAULT '',
  "ai_brief_at" timestamptz DEFAULT now(),
  "ai_decision" text DEFAULT '',
  "ai_suggestion" jsonb DEFAULT '{}'::jsonb,
  "call_ended_at" timestamptz DEFAULT now(),
  "call_started_at" timestamptz DEFAULT now(),
  "call_started_source" text DEFAULT '',
  "category" text DEFAULT '',
  "channel" text DEFAULT '',
  "connected" boolean DEFAULT false,
  "connection_verified" boolean DEFAULT false,
  "created_at" timestamptz DEFAULT now(),
  "customer_response" text DEFAULT '',
  "device_id" uuid,
  "device_reported_duration_seconds" integer DEFAULT 0,
  "duration_seconds" integer DEFAULT 0,
  "duration_source" text DEFAULT '',
  "duration_synced_at" timestamptz DEFAULT now(),
  "duration_verified_at" timestamptz DEFAULT now(),
  "duration_verified_by" uuid,
  "evaluation_answers" jsonb DEFAULT '{}'::jsonb,
  "evaluation_model" text DEFAULT '',
  "evaluation_score" integer DEFAULT 0,
  "follow_up_at" timestamptz DEFAULT now(),
  "follow_up_priority" text DEFAULT '',
  "grade" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "interest" text DEFAULT '',
  "lead_id" uuid NOT NULL,
  "next_action" text DEFAULT '',
  "next_best_action" text DEFAULT '',
  "no_follow_up_note" text DEFAULT '',
  "no_follow_up_reason" text DEFAULT '',
  "note" text DEFAULT '',
  "phone_number" text DEFAULT '',
  "reason" text DEFAULT '',
  "recording_id" uuid,
  "requirement" text DEFAULT '',
  "smart_reasons" jsonb DEFAULT '{}'::jsonb,
  "status" text DEFAULT '',
  "submitted_at" timestamptz DEFAULT now(),
  "summary" text DEFAULT '',
  "temperature" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "ai_brief" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "ai_brief_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "ai_decision" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "ai_suggestion" jsonb DEFAULT '{}'::jsonb;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "call_ended_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "call_started_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "call_started_source" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "category" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "channel" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "connected" boolean DEFAULT false;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "connection_verified" boolean DEFAULT false;
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "customer_response" text DEFAULT '';
ALTER TABLE public.call_reports ADD COLUMN IF NOT EXISTS "device_id" uuid;
