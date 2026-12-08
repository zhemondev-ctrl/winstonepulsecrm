-- Blind LLM evaluation arena: models, battles, votes, and rating snapshots.
--
-- Design notes that matter for correctness, not just structure:
--  * arena_votes has no "both_bad" in the same bucket as a win. A both_bad vote
--    says "neither answer is usable" and is excluded from Bradley-Terry, so it is
--    stored and counted separately rather than silently folded in.
--  * position_bias is defeated by storing which side each model sat on, not by
--    trusting the vote. left_model_id/right_model_id are the positions; the
--    rating job reads those, so a swap is data, never an inference.
--  * Every battle keeps its prompt and both responses. A leaderboard that cannot
--    be re-audited against the answers it came from is not evidence.
--  * No model name reaches the browser before the vote. The reveal endpoint reads
--    these rows only after arena_votes has a row for the battle.

CREATE TABLE public.arena_models (
  id text PRIMARY KEY,
  display_name text NOT NULL,
  provider text NOT NULL,
  endpoint_model_id text NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  -- Sampling weight: a new model can be given more traffic without editing code.
  weight numeric NOT NULL DEFAULT 1.0 CHECK (weight > 0 AND weight <= 100),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.arena_battles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  -- HMAC fingerprint of ip + user agent + session: the vote quota key, never a
  -- raw IP address. There is deliberately no column that could link a battle to a
  -- person.
  session_hash text NOT NULL,
  category text NOT NULL DEFAULT 'general',
  prompt text NOT NULL,
  left_model_id text NOT NULL REFERENCES public.arena_models(id),
  right_model_id text NOT NULL REFERENCES public.arena_models(id),
  response_left text,
  response_right text,
  latency_left_ms integer,
  latency_right_ms integer,
  turnstile_ok boolean NOT NULL DEFAULT false,
  status text NOT NULL DEFAULT 'streaming'
    CHECK (status IN ('streaming', 'ready_to_vote', 'voted', 'failed')),
  -- Style covariates are frozen at vote time so a later edit of the response
  -- cannot change a score that was already published.
  style_left numeric,
  style_right numeric,
  created_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT arena_battles_distinct_models CHECK (left_model_id <> right_model_id)
);
CREATE INDEX arena_battles_session_idx ON public.arena_battles (session_hash, created_at DESC);
CREATE INDEX arena_battles_status_idx ON public.arena_battles (status, created_at);
CREATE INDEX arena_battles_category_idx ON public.arena_battles (category, status);

CREATE TABLE public.arena_votes (
  battle_id uuid PRIMARY KEY REFERENCES public.arena_battles(id) ON DELETE CASCADE,
  winner text NOT NULL CHECK (winner IN ('left', 'right', 'tie', 'both_bad')),
  -- Seconds between the last token arriving and the vote. Stored so the rating job
  -- can drop votes that were cast before a human could have read the answer.
  read_seconds numeric,
  voted_at timestamptz NOT NULL DEFAULT now()
);

-- Append-only rating history: every run is kept so a drop in a model's score can
-- be explained by the votes that caused it, not asserted.
CREATE TABLE public.arena_ratings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  computed_at timestamptz NOT NULL DEFAULT now(),
  category text NOT NULL DEFAULT 'all',
  model_id text NOT NULL REFERENCES public.arena_models(id),
  elo integer NOT NULL,
  ci_lower integer NOT NULL,
  ci_upper integer NOT NULL,
  wins integer NOT NULL DEFAULT 0,
  losses integer NOT NULL DEFAULT 0,
  ties integer NOT NULL DEFAULT 0,
  both_bad integer NOT NULL DEFAULT 0,
  battles integer NOT NULL DEFAULT 0,
  -- 0..1: how much of this run's score difference is attributed to length and
  -- formatting rather than to answer quality.
  style_share numeric NOT NULL DEFAULT 0
);
CREATE INDEX arena_ratings_latest_idx ON public.arena_ratings (category, computed_at DESC);

GRANT SELECT ON public.arena_models TO anon;
GRANT ALL ON public.arena_models, public.arena_battles, public.arena_votes, public.arena_ratings TO service_role;

ALTER TABLE public.arena_models ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arena_battles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arena_votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arena_ratings ENABLE ROW LEVEL SECURITY;

-- Battles and votes are written only by the server (service_role). No policy is
-- added for anon/authenticated: without one, RLS denies by default. That is the
-- point — a browser must never be able to read response_left of an unvoted battle,
-- because that would break the blind comparison entirely.

CREATE POLICY "arena models are readable" ON public.arena_models
  FOR SELECT TO anon, authenticated USING (is_active);

COMMENT ON TABLE public.arena_battles IS
  'One blind comparison. Model identity is withheld until the vote row exists.';
COMMENT ON TABLE public.arena_votes IS
  'One vote per battle; both_bad is stored but excluded from ratings.';
COMMENT ON TABLE public.arena_ratings IS
  'Append-only Bradley-Terry snapshots with style-controlled covariates.';

-- Turnstile verification is the only anti-bot control here that a scripted client
-- cannot satisfy by pretending. Honeypots and read timers are friction, not proof.
COMMENT ON COLUMN public.arena_battles.turnstile_ok IS
  'True when Cloudflare Turnstile was verified for this request. Votes with false are rejected by the route, never silently counted.';
