DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "title" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.doc_pages ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.drive_agent_folders (
  "created_at" timestamptz DEFAULT now(),
  "folder_id" uuid NOT NULL,
  "folder_name" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "last_synced_at" timestamptz DEFAULT now(),
  "parent_folder_id" uuid NOT NULL,
  "profile_id" uuid NOT NULL,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.drive_agent_folders ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.drive_agent_folders ADD COLUMN IF NOT EXISTS "folder_id" uuid NOT NULL;
ALTER TABLE public.drive_agent_folders ADD COLUMN IF NOT EXISTS "folder_name" text NOT NULL;
ALTER TABLE public.drive_agent_folders ADD COLUMN IF NOT EXISTS "last_synced_at" timestamptz DEFAULT now();
ALTER TABLE public.drive_agent_folders ADD COLUMN IF NOT EXISTS "parent_folder_id" uuid NOT NULL;
ALTER TABLE public.drive_agent_folders ADD COLUMN IF NOT EXISTS "profile_id" uuid NOT NULL;
ALTER TABLE public.drive_agent_folders ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.drive_agent_folders ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_agent_folders ALTER COLUMN "folder_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_agent_folders ALTER COLUMN "last_synced_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_agent_folders ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.drive_documents (
  "content" text DEFAULT '',
  "created_at" timestamptz DEFAULT now(),
  "file_id" uuid NOT NULL,
  "folder_id" uuid,
  "folder_name" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "indexed_at" timestamptz DEFAULT now(),
  "mime_type" text DEFAULT '',
  "modified_time" text DEFAULT '',
  "name" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "web_view_link" text DEFAULT '',
  "word_count" integer DEFAULT 0
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "content" text DEFAULT '';
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "file_id" uuid NOT NULL;
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "folder_id" uuid;
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "folder_name" text DEFAULT '';
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "indexed_at" timestamptz DEFAULT now();
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "mime_type" text DEFAULT '';
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "modified_time" text DEFAULT '';
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "name" text NOT NULL;
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "web_view_link" text DEFAULT '';
ALTER TABLE public.drive_documents ADD COLUMN IF NOT EXISTS "word_count" integer DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.drive_documents ALTER COLUMN "content" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_documents ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_documents ALTER COLUMN "indexed_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_documents ALTER COLUMN "mime_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_documents ALTER COLUMN "name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_documents ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_documents ALTER COLUMN "word_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.drive_recording_imports (
  "agent_id" uuid,
  "call_recording_id" uuid,
  "created_at" timestamptz DEFAULT now(),
  "drive_file_id" uuid NOT NULL,
  "drive_link" text DEFAULT '',
  "file_created_at" timestamptz DEFAULT now(),
  "file_name" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "linked_by" uuid,
  "match_method" text DEFAULT '',
  "mime_type" text DEFAULT '',
  "status" text DEFAULT '',
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "agent_id" uuid;
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "call_recording_id" uuid;
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "drive_file_id" uuid NOT NULL;
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "drive_link" text DEFAULT '';
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "file_created_at" timestamptz DEFAULT now();
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "file_name" text NOT NULL;
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "linked_by" uuid;
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "match_method" text DEFAULT '';
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "mime_type" text DEFAULT '';
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.drive_recording_imports ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.drive_recording_imports ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_recording_imports ALTER COLUMN "file_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_recording_imports ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.drive_recording_imports ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.email_event_receipts (
  "event_key" text NOT NULL,
  "event_type" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "mailbox" text DEFAULT '',
  "payload_hash" text NOT NULL,
  "provider" text DEFAULT '',
  "received_at" timestamptz DEFAULT now(),
  "status" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.email_event_receipts ADD COLUMN IF NOT EXISTS "event_key" text NOT NULL;
ALTER TABLE public.email_event_receipts ADD COLUMN IF NOT EXISTS "event_type" text NOT NULL;
ALTER TABLE public.email_event_receipts ADD COLUMN IF NOT EXISTS "mailbox" text DEFAULT '';
ALTER TABLE public.email_event_receipts ADD COLUMN IF NOT EXISTS "payload_hash" text NOT NULL;
ALTER TABLE public.email_event_receipts ADD COLUMN IF NOT EXISTS "provider" text DEFAULT '';
ALTER TABLE public.email_event_receipts ADD COLUMN IF NOT EXISTS "received_at" timestamptz DEFAULT now();
ALTER TABLE public.email_event_receipts ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.email_event_receipts ALTER COLUMN "event_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.email_event_receipts ALTER COLUMN "event_type" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.email_event_receipts ALTER COLUMN "payload_hash" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.email_event_receipts ALTER COLUMN "provider" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.email_event_receipts ALTER COLUMN "received_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.email_event_receipts ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.executive_vip_recovery_reviews (
  "action" text NOT NULL,
  "actor_id" uuid,
  "actor_name" text NOT NULL,
  "cohort_key" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "decision" text NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid NOT NULL,
  "note" text NOT NULL,
  "request_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "actor_id" uuid;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "actor_name" text NOT NULL;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "cohort_key" text NOT NULL;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "decision" text NOT NULL;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "lead_id" uuid NOT NULL;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "note" text NOT NULL;
ALTER TABLE public.executive_vip_recovery_reviews ADD COLUMN IF NOT EXISTS "request_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.executive_vip_recovery_reviews ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.executive_vip_recovery_reviews ALTER COLUMN "actor_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.executive_vip_recovery_reviews ALTER COLUMN "cohort_key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.executive_vip_recovery_reviews ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.executive_vip_recovery_reviews ALTER COLUMN "decision" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.executive_vip_recovery_reviews ALTER COLUMN "note" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.follow_up_changes (
  "action" text NOT NULL,
  "changed_at" timestamptz DEFAULT now(),
  "changed_by" uuid,
  "correlation_id" uuid,
  "follow_up_id" uuid NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "lead_id" uuid,
  "new_scheduled_at" timestamptz DEFAULT now(),
  "new_status" text DEFAULT '',
  "note" text DEFAULT '',
  "old_note" text DEFAULT '',
  "old_reason_code" text DEFAULT '',
  "old_scheduled_at" timestamptz DEFAULT now(),
  "old_status" text DEFAULT '',
  "reason_code" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "action" text NOT NULL;
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "changed_at" timestamptz DEFAULT now();
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "changed_by" uuid;
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "correlation_id" uuid;
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "follow_up_id" uuid NOT NULL;
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "lead_id" uuid;
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "new_scheduled_at" timestamptz DEFAULT now();
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "new_status" text DEFAULT '';
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "note" text DEFAULT '';
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "old_note" text DEFAULT '';
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "old_reason_code" text DEFAULT '';
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "old_scheduled_at" timestamptz DEFAULT now();
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "old_status" text DEFAULT '';
ALTER TABLE public.follow_up_changes ADD COLUMN IF NOT EXISTS "reason_code" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.follow_up_changes ALTER COLUMN "action" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.follow_up_changes ALTER COLUMN "changed_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
