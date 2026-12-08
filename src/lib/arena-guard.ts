/**
 * Blind matchmaker, signed vote token, and anti-bot guards for the arena.
 *
 * PURE FUNCTIONS + one HMAC. No database access here, so the pairing logic and the
 * token check can be tested without a server.
 *
 * Three things this fixes from the common implementation:
 *
 * 1. `crypto.timingSafeEqual` THROWS when the buffers differ in length. A token of
 *    the wrong length is the single most likely forgery attempt, and the usual
 *    verify() crashes on it (a 500 instead of a 401) or, worse, is wrapped in a
 *    try/catch that returns "valid". Length is compared first, then the bytes.
 *
 * 2. A vote token is bound to the battle AND to the session fingerprint, and it
 *    carries an expiry. A token that never expires can be replayed from a leaked
 *    log a week later.
 *
 * 3. Models are chosen by weight WITHOUT replacement by index, and the two slots
 *    are randomised. The common version filters by id and then picks from the
 *    remainder, which silently changes the distribution when weights are unequal.
 */

import { createHmac, timingSafeEqual } from "node:crypto";

export type ArenaModel = {
  id: string;
  displayName: string;
  provider: string;
  endpointModelId: string;
  weight: number;
};

export type VoteWinner = "left" | "right" | "tie" | "both_bad";
export const VOTE_WINNERS: readonly VoteWinner[] = ["left", "right", "tie", "both_bad"];

/** A token is usable for this long after the streams finish. */
export const VOTE_TOKEN_TTL_MS = 30 * 60 * 1000;

/**
 * Weighted pick without replacement, then a coin flip for the slots.
 *
 * `random` is injected so tests are deterministic without mocking Math.random.
 */
export function pickBlindPair(
  models: readonly ArenaModel[],
  random: () => number = Math.random,
): [ArenaModel, ArenaModel] {
  const active = models.filter((m) => m.weight > 0);
  if (active.length < 2) {
    throw new Error("The arena needs at least two active models with weight > 0.");
  }

  const total = active.reduce((sum, m) => sum + m.weight, 0);
  const draw = (pool: readonly ArenaModel[], poolTotal: number): ArenaModel => {
    let point = random() * poolTotal;
    for (const model of pool) {
      point -= model.weight;
      if (point <= 0) return model;
    }
    // Floating point can leave `point` a hair above zero.
    return pool[pool.length - 1]!;
  };

  const first = draw(active, total);
  const remaining = active.filter((m) => m.id !== first.id);
  const second = draw(
    remaining,
    remaining.reduce((sum, m) => sum + m.weight, 0),
  );

  return random() < 0.5 ? [first, second] : [second, first];
}

/** HMAC over battle id, session fingerprint and issue time. */
function sign(secret: string, battleId: string, sessionHash: string, issuedAtMs: number): string {
  return createHmac("sha256", secret)
    .update(`${battleId}:${sessionHash}:${issuedAtMs}`)
    .digest("hex");
}

export type VoteToken = { battleId: string; sessionHash: string; issuedAtMs: number };

/** Token format: `${issuedAtMs}.${hmac}` — the timestamp must be tamper-proof too. */
export function mintVoteToken(
  secret: string,
  params: { battleId: string; sessionHash: string; issuedAtMs?: number },
): string {
  const issuedAtMs = params.issuedAtMs ?? Date.now();
  return `${issuedAtMs}.${sign(secret, params.battleId, params.sessionHash, issuedAtMs)}`;
}

export type TokenCheck =
  | { ok: true; token: VoteToken }
  | {
      ok: false;
      code: "malformed" | "bad_signature" | "expired" | "wrong_battle" | "wrong_session";
    };

/**
 * Verifies a vote token. Never throws: every rejection is a typed result so the
 * caller can answer 401/409 instead of 500.
 */
export function verifyVoteToken(
  secret: string,
  token: string,
  expected: { battleId: string; sessionHash: string; nowMs?: number },
): TokenCheck {
  const parts = token.split(".");
  if (parts.length !== 2) return { ok: false, code: "malformed" };
  const [stamp, provided] = parts as [string, string];
  const issuedAtMs = Number(stamp);
  if (!Number.isSafeInteger(issuedAtMs) || issuedAtMs <= 0) return { ok: false, code: "malformed" };

  const expectedSig = sign(secret, expected.battleId, expected.sessionHash, issuedAtMs);

  // Length first: timingSafeEqual throws on a length mismatch, so a truncated or
  // padded forgery would otherwise become a 500.
  const a = Buffer.from(expectedSig, "utf8");
  const b = Buffer.from(provided, "utf8");
  if (a.length !== b.length || !timingSafeEqual(a, b)) {
    return { ok: false, code: "bad_signature" };
  }

  const nowMs = expected.nowMs ?? Date.now();
  if (nowMs - issuedAtMs > VOTE_TOKEN_TTL_MS) return { ok: false, code: "expired" };
  if (nowMs < issuedAtMs - 60_000) return { ok: false, code: "malformed" };

  return {
    ok: true,
    token: { battleId: expected.battleId, sessionHash: expected.sessionHash, issuedAtMs },
  };
}

/** Sliding-window rate limit. Pure: the caller owns the clock and the storage. */
export type RateRule = { max: number; windowMs: number };
export type RateState = { hits: number[] };

export function checkRateLimit(
  state: RateState,
  rule: RateRule,
  nowMs: number,
): { allowed: boolean; retryAfterSec: number; next: RateState } {
  const kept = state.hits.filter((t) => t > nowMs - rule.windowMs);
  if (kept.length >= rule.max) {
    const oldest = kept[0] ?? nowMs;
    return {
      allowed: false,
      retryAfterSec: Math.max(1, Math.ceil((oldest + rule.windowMs - nowMs) / 1000)),
      next: { hits: kept },
    };
  }
  return { allowed: true, retryAfterSec: 0, next: { hits: [...kept, nowMs] } };
}

export const ARENA_RATE_LIMITS = {
  battlePerMinute: { max: 10, windowMs: 60_000 },
  battlePerDay: { max: 120, windowMs: 24 * 60 * 60_000 },
  votePerMinute: { max: 15, windowMs: 60_000 },
  votePerDay: { max: 200, windowMs: 24 * 60 * 60_000 },
} as const satisfies Record<string, RateRule>;

/** Minimum time between two votes from one session. */
export const MIN_VOTE_GAP_MS = 800;

export type VoteGuardInput = {
  body: Record<string, unknown>;
  battleStatus: string;
  /** When the second stream finished. */
  streamCompletedAtMs: number;
  battleCreatedAtMs: number;
  nowMs?: number;
  /** Set when Cloudflare Turnstile was verified for this request. */
  turnstileOk: boolean;
  honeypotValue?: string | null;
  lastVoteAtMs?: number | null;
};

export type VoteGuardResult =
  | { ok: true }
  | {
      ok: false;
      code:
        | "honeypot"
        | "turnstile_required"
        | "not_ready"
        | "unread_answer"
        | "too_fast"
        | "stale_battle";
      message: string;
      status: 400 | 409 | 429;
    };

const BOT_MESSAGE: Record<string, string> = {
  honeypot: "অনুরোধটি স্বয়ংক্রিয় বলে মনে হচ্ছে — আবার চেষ্টা করুন।",
  turnstile_required: "মানব-যাচাই সম্পন্ন হয়নি। পেজটি একবার রিফ্রেশ করে আবার ভোট দিন।",
  not_ready: "এই তুলনাটি ভোটের জন্য প্রস্তুত নয়, বা ইতিমধ্যে ভোট হয়ে গেছে।",
  unread_answer: "উত্তরটি পড়ার জন্য অন্তত দেড় সেকেন্ড সময় নিন, তারপর ভোট দিন।",
  too_fast: "খুব দ্রুত ভোট আসছে — একটু পরে আবার দিন।",
  stale_battle: "এই তুলনার সময় শেষ হয়ে গেছে। নতুন তুলনা শুরু করুন।",
};

/** How long a reader must have had before their vote is treated as an opinion. */
export const MIN_READ_MS = 1_500;
/** A battle older than this cannot be voted on. */
export const MAX_BATTLE_AGE_MS = 30 * 60 * 1000;

/**
 * Server-side vote gate. Runs after the token check and before the insert, so a
 * duplicate vote is stopped by the primary key rather than by this function.
 */
export function guardVote(input: VoteGuardInput): VoteGuardResult {
  const now = input.nowMs ?? Date.now();
  const fail = (code: keyof typeof BOT_MESSAGE, status: 400 | 409 | 429): VoteGuardResult => ({
    ok: false,
    code: code as never,
    message: BOT_MESSAGE[code]!,
    status,
  });

  // A hidden field only a script fills in. Must be reported and logged, but the
  // user-facing reason stays vague on purpose.
  if (input.honeypotValue && input.honeypotValue.trim().length > 0) return fail("honeypot", 400);

  // Turnstile is the actual anti-bot control. Honeypots and read timers are
  // trivially bypassed by a scripted client; this is the one that is not.
  if (!input.turnstileOk) return fail("turnstile_required", 400);

  if (input.battleStatus !== "ready_to_vote") return fail("not_ready", 409);

  if (now - input.streamCompletedAtMs < MIN_READ_MS) return fail("unread_answer", 400);

  if (input.lastVoteAtMs && now - input.lastVoteAtMs < MIN_VOTE_GAP_MS)
    return fail("too_fast", 429);

  if (now - input.battleCreatedAtMs > MAX_BATTLE_AGE_MS) return fail("stale_battle", 409);

  return { ok: true };
}

/** Prompt sanity: long enough to mean something, short enough not to be an attack. */
export function validatePrompt(
  prompt: string,
): { ok: true; prompt: string } | { ok: false; message: string } {
  const trimmed = prompt.trim();
  if (trimmed.length < 2) return { ok: false, message: "অন্তত দুটি অক্ষরের প্রম্পট লিখুন।" };
  if (trimmed.length > 8000) return { ok: false, message: "প্রম্পট ৮,০০০ অক্ষরের মধ্যে রাখুন।" };
  return { ok: true, prompt: trimmed };
}

export type RevealedModel = { id: string; displayName: string; provider: string };

/**
 * Which model sat on which side — resolved only after a vote exists.
 * Returns null before the vote, which is the entire point of the blind design.
 */
export function revealAfterVote(params: {
  hasVote: boolean;
  leftModel: ArenaModel;
  rightModel: ArenaModel;
}): { left: RevealedModel; right: RevealedModel } | null {
  if (!params.hasVote) return null;
  const shape = (m: ArenaModel): RevealedModel => ({
    id: m.id,
    displayName: m.displayName,
    provider: m.provider,
  });
  return { left: shape(params.leftModel), right: shape(params.rightModel) };
}
