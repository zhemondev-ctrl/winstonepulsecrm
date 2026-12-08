DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'ai_usage_events' AND c.conname = 'ai_usage_events_actor_profile_id_fkey') THEN
    ALTER TABLE public.ai_usage_events ADD CONSTRAINT "ai_usage_events_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'ai_voice_sessions' AND c.conname = 'ai_voice_sessions_handoff_agent_id_fkey') THEN
    ALTER TABLE public.ai_voice_sessions ADD CONSTRAINT "ai_voice_sessions_handoff_agent_id_fkey" FOREIGN KEY ("handoff_agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'ai_voice_sessions' AND c.conname = 'ai_voice_sessions_lead_id_fkey') THEN
    ALTER TABLE public.ai_voice_sessions ADD CONSTRAINT "ai_voice_sessions_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'ai_voice_turns' AND c.conname = 'ai_voice_turns_session_row_id_fkey') THEN
    ALTER TABLE public.ai_voice_turns ADD CONSTRAINT "ai_voice_turns_session_row_id_fkey" FOREIGN KEY ("session_row_id") REFERENCES public.ai_voice_sessions ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'arena_battles' AND c.conname = 'arena_battles_left_model_id_fkey') THEN
    ALTER TABLE public.arena_battles ADD CONSTRAINT "arena_battles_left_model_id_fkey" FOREIGN KEY ("left_model_id") REFERENCES public.arena_models ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'arena_battles' AND c.conname = 'arena_battles_right_model_id_fkey') THEN
    ALTER TABLE public.arena_battles ADD CONSTRAINT "arena_battles_right_model_id_fkey" FOREIGN KEY ("right_model_id") REFERENCES public.arena_models ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'arena_ratings' AND c.conname = 'arena_ratings_model_id_fkey') THEN
    ALTER TABLE public.arena_ratings ADD CONSTRAINT "arena_ratings_model_id_fkey" FOREIGN KEY ("model_id") REFERENCES public.arena_models ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'arena_votes' AND c.conname = 'arena_votes_battle_id_fkey') THEN
    ALTER TABLE public.arena_votes ADD CONSTRAINT "arena_votes_battle_id_fkey" FOREIGN KEY ("battle_id") REFERENCES public.arena_battles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'audit_logs' AND c.conname = 'audit_logs_actor_profile_id_fkey') THEN
    ALTER TABLE public.audit_logs ADD CONSTRAINT "audit_logs_actor_profile_id_fkey" FOREIGN KEY ("actor_profile_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'audit_remediation_events' AND c.conname = 'audit_remediation_events_finding_key_fkey') THEN
    ALTER TABLE public.audit_remediation_events ADD CONSTRAINT "audit_remediation_events_finding_key_fkey" FOREIGN KEY ("finding_key") REFERENCES public.audit_findings ("finding_key") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'bookings' AND c.conname = 'bookings_agent_id_fkey') THEN
    ALTER TABLE public.bookings ADD CONSTRAINT "bookings_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'bookings' AND c.conname = 'bookings_lead_id_fkey') THEN
    ALTER TABLE public.bookings ADD CONSTRAINT "bookings_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_processing_jobs' AND c.conname = 'call_processing_jobs_recording_id_fkey') THEN
    ALTER TABLE public.call_processing_jobs ADD CONSTRAINT "call_processing_jobs_recording_id_fkey" FOREIGN KEY ("recording_id") REFERENCES public.call_recordings ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_recordings' AND c.conname = 'call_recordings_agent_id_fkey') THEN
    ALTER TABLE public.call_recordings ADD CONSTRAINT "call_recordings_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_recordings' AND c.conname = 'call_recordings_device_id_fkey') THEN
    ALTER TABLE public.call_recordings ADD CONSTRAINT "call_recordings_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES public.agent_devices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_recordings' AND c.conname = 'call_recordings_lead_id_fkey') THEN
    ALTER TABLE public.call_recordings ADD CONSTRAINT "call_recordings_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_reports' AND c.conname = 'call_reports_agent_id_fkey') THEN
    ALTER TABLE public.call_reports ADD CONSTRAINT "call_reports_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_reports' AND c.conname = 'call_reports_device_id_fkey') THEN
    ALTER TABLE public.call_reports ADD CONSTRAINT "call_reports_device_id_fkey" FOREIGN KEY ("device_id") REFERENCES public.agent_devices ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_reports' AND c.conname = 'call_reports_lead_id_fkey') THEN
    ALTER TABLE public.call_reports ADD CONSTRAINT "call_reports_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'call_reports' AND c.conname = 'call_reports_recording_id_fkey') THEN
    ALTER TABLE public.call_reports ADD CONSTRAINT "call_reports_recording_id_fkey" FOREIGN KEY ("recording_id") REFERENCES public.call_recordings ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'consent_records' AND c.conname = 'consent_records_lead_id_fkey') THEN
    ALTER TABLE public.consent_records ADD CONSTRAINT "consent_records_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'consent_records' AND c.conname = 'consent_records_recorded_by_fkey') THEN
    ALTER TABLE public.consent_records ADD CONSTRAINT "consent_records_recorded_by_fkey" FOREIGN KEY ("recorded_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'crm_activities' AND c.conname = 'crm_activities_agent_id_fkey') THEN
    ALTER TABLE public.crm_activities ADD CONSTRAINT "crm_activities_agent_id_fkey" FOREIGN KEY ("agent_id") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'crm_activities' AND c.conname = 'crm_activities_lead_id_fkey') THEN
    ALTER TABLE public.crm_activities ADD CONSTRAINT "crm_activities_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'crm_usage_events' AND c.conname = 'crm_usage_events_lead_id_fkey') THEN
    ALTER TABLE public.crm_usage_events ADD CONSTRAINT "crm_usage_events_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES public.leads ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
DO $guard$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = 'do_not_contact' AND c.conname = 'do_not_contact_added_by_fkey') THEN
    ALTER TABLE public.do_not_contact ADD CONSTRAINT "do_not_contact_added_by_fkey" FOREIGN KEY ("added_by") REFERENCES public.profiles ("id") ON DELETE SET NULL;
  END IF;
EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; WHEN undefined_column THEN NULL; END $guard$;
