-- The blind LLM-evaluation arena (0168) was a game with no navigation and no relation
-- to a property CRM. Its pages, routes, library and tests are gone; the tables would
-- otherwise sit in the public schema being backed up and audited forever.
--
-- Order matters: the rating snapshot references models, the votes reference battles.
-- 0168 defines no enum or function of its own, so there is nothing else to remove.
-- Guarded so it is safe on a database where the arena was never applied.
--
-- The `DROP ... IF EXISTS` below is deliberate, not a placeholder: replaying the
-- migration chain from scratch creates these tables in 0168 and removes them here, so
-- a fresh database never carries them either.

DO $guard$
BEGIN
  DROP TABLE IF EXISTS public.arena_ratings CASCADE;
  DROP TABLE IF EXISTS public.arena_votes CASCADE;
  DROP TABLE IF EXISTS public.arena_battles CASCADE;
  DROP TABLE IF EXISTS public.arena_models CASCADE;
EXCEPTION WHEN undefined_table THEN NULL;
END $guard$;
