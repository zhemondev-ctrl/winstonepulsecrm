ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "fee_bdt" numeric DEFAULT 0;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "fee_usd" numeric DEFAULT 0;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "invoice_approved_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "invoice_approved_by" uuid;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "invoice_issued_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "lock_at" timestamptz NOT NULL;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "lock_status" text DEFAULT '';
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "locked_logged_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "payment_ref" text DEFAULT '';
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "payment_rejected_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "payment_rejected_reason" text DEFAULT '';
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "payment_status" public.maintenance_payment_status DEFAULT 'pending'::public.maintenance_payment_status;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "payment_verified_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "payment_verified_by" uuid;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "plan_code" text DEFAULT '';
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "review_status" text DEFAULT '';
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "reviewed_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "reviewed_by" uuid;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "total_cents" numeric DEFAULT 0;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "unlock_expires_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "unlock_started_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "unlock_status" public.maintenance_unlock_status DEFAULT 'none'::public.maintenance_unlock_status;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "vat_cents" numeric DEFAULT 0;
ALTER TABLE public.system_maintenance ADD COLUMN IF NOT EXISTS "vat_rate_bps" numeric DEFAULT 0;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "billing_period" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "currency" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "fee_usd" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "lock_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "lock_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "payment_status" SET DEFAULT 'pending'::public.maintenance_payment_status; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "plan_code" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "review_status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "unlock_status" SET DEFAULT 'none'::public.maintenance_unlock_status; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_maintenance ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.system_settings (
  "key" text NOT NULL,
  "updated_at" timestamptz DEFAULT now(),
  "value" jsonb NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.system_settings ADD COLUMN IF NOT EXISTS "key" text NOT NULL;
ALTER TABLE public.system_settings ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
ALTER TABLE public.system_settings ADD COLUMN IF NOT EXISTS "value" jsonb NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.system_settings ALTER COLUMN "key" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_settings ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.system_settings ALTER COLUMN "value" SET DEFAULT '{}'::jsonb; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.team_support_admins (
  "created_at" timestamptz DEFAULT now(),
  "profile_id" uuid NOT NULL,
  "role_label" text DEFAULT ''
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.team_support_admins ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.team_support_admins ADD COLUMN IF NOT EXISTS "profile_id" uuid NOT NULL;
ALTER TABLE public.team_support_admins ADD COLUMN IF NOT EXISTS "role_label" text DEFAULT '';
DO $guard$ BEGIN ALTER TABLE public.team_support_admins ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_admins ALTER COLUMN "role_label" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.team_support_replies (
  "author_kind" text NOT NULL,
  "author_label" text DEFAULT '',
  "author_profile_id" uuid,
  "body" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "ticket_id" uuid NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.team_support_replies ADD COLUMN IF NOT EXISTS "author_kind" text NOT NULL;
ALTER TABLE public.team_support_replies ADD COLUMN IF NOT EXISTS "author_label" text DEFAULT '';
ALTER TABLE public.team_support_replies ADD COLUMN IF NOT EXISTS "author_profile_id" uuid;
ALTER TABLE public.team_support_replies ADD COLUMN IF NOT EXISTS "body" text NOT NULL;
ALTER TABLE public.team_support_replies ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.team_support_replies ADD COLUMN IF NOT EXISTS "ticket_id" uuid NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.team_support_replies ALTER COLUMN "author_kind" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_replies ALTER COLUMN "body" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_replies ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.team_support_tickets (
  "agent_name" text NOT NULL,
  "agent_profile_id" uuid NOT NULL,
  "agent_role" text DEFAULT '',
  "assigned_profile_id" uuid,
  "assigned_role" text DEFAULT '',
  "attachment_url" text DEFAULT '',
  "category" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "device_label" text DEFAULT '',
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "last_message_at" timestamptz DEFAULT now(),
  "message" text NOT NULL,
  "platform" text DEFAULT '',
  "priority" text DEFAULT '',
  "ref" text NOT NULL,
  "reply_count" integer DEFAULT 0,
  "resolution_note" text DEFAULT '',
  "resolved_at" timestamptz DEFAULT now(),
  "status" text DEFAULT '',
  "subject" text NOT NULL,
  "unread_for_admin" boolean DEFAULT false,
  "unread_for_agent" boolean DEFAULT false,
  "updated_at" timestamptz DEFAULT now()
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "agent_name" text NOT NULL;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "agent_profile_id" uuid NOT NULL;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "agent_role" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "assigned_profile_id" uuid;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "assigned_role" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "attachment_url" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "category" text NOT NULL;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "device_label" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "last_message_at" timestamptz DEFAULT now();
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "message" text NOT NULL;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "platform" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "priority" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "ref" text NOT NULL;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "reply_count" integer DEFAULT 0;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "resolution_note" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "resolved_at" timestamptz DEFAULT now();
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "status" text DEFAULT '';
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "subject" text NOT NULL;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "unread_for_admin" boolean DEFAULT false;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "unread_for_agent" boolean DEFAULT false;
ALTER TABLE public.team_support_tickets ADD COLUMN IF NOT EXISTS "updated_at" timestamptz DEFAULT now();
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "agent_name" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "agent_role" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "assigned_role" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "category" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "last_message_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "message" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "platform" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "priority" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "ref" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "reply_count" SET DEFAULT 0; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "status" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "subject" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "unread_for_admin" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "unread_for_agent" SET DEFAULT false; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.team_support_tickets ALTER COLUMN "updated_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
CREATE TABLE IF NOT EXISTS public.unit_inventory_backups (
  "checksum" text NOT NULL,
  "created_at" timestamptz DEFAULT now(),
  "created_by" uuid,
  "filename" text NOT NULL,
  "format_version" integer NOT NULL,
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "payload" jsonb NOT NULL,
  "reason" text NOT NULL,
  "record_count" integer NOT NULL
);
EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "checksum" text NOT NULL;
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "created_at" timestamptz DEFAULT now();
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "created_by" uuid;
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "filename" text NOT NULL;
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "format_version" integer NOT NULL;
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "payload" jsonb NOT NULL;
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "reason" text NOT NULL;
ALTER TABLE public.unit_inventory_backups ADD COLUMN IF NOT EXISTS "record_count" integer NOT NULL;
DO $guard$ BEGIN ALTER TABLE public.unit_inventory_backups ALTER COLUMN "checksum" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.unit_inventory_backups ALTER COLUMN "created_at" SET DEFAULT now(); EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN ALTER TABLE public.unit_inventory_backups ALTER COLUMN "filename" SET DEFAULT ''; EXCEPTION WHEN undefined_column THEN NULL; END $guard$;
