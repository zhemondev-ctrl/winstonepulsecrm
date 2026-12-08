DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "system_maintenance_unlock_status_idx" ON public.system_maintenance ("unlock_status"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_admins_created_at_idx" ON public.team_support_admins ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_admins_profile_id_idx" ON public.team_support_admins ("profile_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_replies_author_profile_id_idx" ON public.team_support_replies ("author_profile_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_replies_created_at_idx" ON public.team_support_replies ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_tickets_agent_profile_id_idx" ON public.team_support_tickets ("agent_profile_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_tickets_assigned_profile_id_idx" ON public.team_support_tickets ("assigned_profile_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_tickets_created_at_idx" ON public.team_support_tickets ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "team_support_tickets_status_idx" ON public.team_support_tickets ("status"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "unit_inventory_backups_created_at_idx" ON public.unit_inventory_backups ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "user_roles_created_at_idx" ON public.user_roles ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "user_roles_user_id_idx" ON public.user_roles ("user_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "version_data_ledger_agent_id_idx" ON public.version_data_ledger ("agent_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "webhook_deliveries_created_at_idx" ON public.webhook_deliveries ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "webhook_deliveries_status_idx" ON public.webhook_deliveries ("status"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "website_enquiries_created_at_idx" ON public.website_enquiries ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "website_enquiries_lead_id_idx" ON public.website_enquiries ("lead_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "website_pages_created_at_idx" ON public.website_pages ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "website_visit_requests_created_at_idx" ON public.website_visit_requests ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "website_visit_requests_lead_id_idx" ON public.website_visit_requests ("lead_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "website_visit_requests_status_idx" ON public.website_visit_requests ("status"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "whatsapp_interactions_agent_id_idx" ON public.whatsapp_interactions ("agent_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "whatsapp_interactions_created_at_idx" ON public.whatsapp_interactions ("created_at"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "whatsapp_interactions_lead_id_idx" ON public.whatsapp_interactions ("lead_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "whatsapp_interactions_status_idx" ON public.whatsapp_interactions ("status"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;
DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS "workspace_role_grants_user_id_idx" ON public.workspace_role_grants ("user_id"); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;


