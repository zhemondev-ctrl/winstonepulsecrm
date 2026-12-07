import { describe, expect, it } from "vitest";

import {
  ARENA_RATE_LIMITS,
  MIN_VOTE_GAP_MS,
  VOTE_TOKEN_TTL_MS,
  checkRateLimit,
  guardVote,
  mintVoteToken,
  pickBlindPair,
  revealAfterVote,
  validatePrompt,
  verifyVoteToken,
  type ArenaModel,
} from "@/lib/arena-guard";

const model = (id: string, weight = 1): ArenaModel => ({
  id,
  displayName: id.toUpperCase(),
  provider: "test",
  endpointModelId: id,
  weight,
});

const BATTLES = [model("alpha"), model("beta"), model("gamma"), model("delta"), model("epsilon")];

/** Deterministic sequence, so weighting assertions do not depend on luck. */
const sequence = (values: number[]) => {
  let i = 0;
  return () => values[i++ % values.length]!;
};

describe("pickBlindPair", () => {
  it("never pairs a model with itself", () => {
    for (let i = 0; i < 200; i++) {
      const [left, right] = pickBlindPair(BATTLES);
      expect(left.id).not.toBe(right.id);
    }
  });

  it("puts both slots on each side roughly half the time", () => {
    // Position bias is the failure this randomisation exists to prevent, so it is
    // measured rather than assumed.
    let leftFirst = 0;
    for (let i = 0; i < 400; i++) {
      const [left] = pickBlindPair(BATTLES);
      if (left.id === "alpha") leftFirst += 1;
    }
    // alpha appears in about 40% of pairs; of those, half should be on the left.
    expect(leftFirst).toBeGreaterThan(50);
    expect(leftFirst).toBeLessThan(150);
  });

  it("gives a heavier model more traffic", () => {
    const weighted = [model("heavy", 9), model("light", 1)];
    let heavyDrawn = 0;
    const rand = sequence([0.5]);
    for (let i = 0; i < 100; i++) {
      pickBlindPair(weighted, rand);
      // With two models both appear in every pair; test the single draw instead.
      heavyDrawn += pickBlindPair(weighted, sequence([0.05]))[0].id === "heavy" ? 1 : 0;
    }
    // A 0.05 draw point falls inside the heavy model's 90% share.
    expect(heavyDrawn).toBe(100);
  });

  it("ignores zero-weight models", () => {
    const pool = [model("live"), model("retired", 0), model("other")];
    for (let i = 0; i < 100; i++) {
      const [l, r] = pickBlindPair(pool);
      expect(l.id).not.toBe("retired");
      expect(r.id).not.toBe("retired");
    }
  });

  it("refuses to run with fewer than two usable models", () => {
    expect(() => pickBlindPair([model("only")])).toThrow(/at least two/i);
    expect(() => pickBlindPair([model("a"), model("b", 0)])).toThrow(/at least two/i);
  });
});

describe("vote token", () => {
  const secret = "test-secret";
  const battleId = "battle-1";
  const sessionHash = "session-1";

  it("accepts a token it minted", () => {
    const token = mintVoteToken(secret, { battleId, sessionHash });
    const result = verifyVoteToken(secret, token, { battleId, sessionHash });
    expect(result.ok).toBe(true);
  });

  it("rejects a token of the wrong length instead of throwing", () => {
    // timingSafeEqual throws on a length mismatch; a crash here would turn the most
    // common forgery attempt into a 500.
    for (const bad of ["", "x", "123.", ".abc", "123.short", "x".repeat(200)]) {
      const result = verifyVoteToken(secret, bad, { battleId, sessionHash });
      expect(result.ok).toBe(false);
    }
  });

  it("rejects a token signed with another secret", () => {
    const token = mintVoteToken("other-secret", { battleId, sessionHash });
    expect(verifyVoteToken(secret, token, { battleId, sessionHash }).ok).toBe(false);
  });

  it("rejects a token issued for a different battle", () => {
    const token = mintVoteToken(secret, { battleId: "battle-2", sessionHash });
    const result = verifyVoteToken(secret, token, { battleId, sessionHash });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.code).toBe("bad_signature");
  });

  it("expires, so a leaked token cannot be replayed later", () => {
    const issuedAtMs = 1_000_000;
    const token = mintVoteToken(secret, { battleId, sessionHash, issuedAtMs });
    const fresh = verifyVoteToken(secret, token, {
      battleId,
      sessionHash,
      nowMs: issuedAtMs + 1000,
    });
    const stale = verifyVoteToken(secret, token, {
      battleId,
      sessionHash,
      nowMs: issuedAtMs + VOTE_TOKEN_TTL_MS + 1,
    });
    expect(fresh.ok).toBe(true);
    expect(stale.ok).toBe(false);
    if (!stale.ok) expect(stale.code).toBe("expired");
  });

  it("cannot be extended by editing the timestamp", () => {
    const token = mintVoteToken(secret, { battleId, sessionHash, issuedAtMs: 1_000_000 });
    const forged = `9999999999.${token.split(".")[1]}`;
    expect(verifyVoteToken(secret, forged, { battleId, sessionHash }).ok).toBe(false);
  });
});

describe("rate limit", () => {
  it("allows up to the limit then reports how long to wait", () => {
    let state = { hits: [] as number[] };
    const rule = { max: 3, windowMs: 60_000 };
    for (let i = 0; i < 3; i++) {
      const r = checkRateLimit(state, rule, 1_000 + i * 100);
      expect(r.allowed).toBe(true);
      state = r.next;
    }
    const blocked = checkRateLimit(state, rule, 1_500);
    expect(blocked.allowed).toBe(false);
    expect(blocked.retryAfterSec).toBeGreaterThan(0);
  });

  it("forgets hits that fall out of the window", () => {
    const rule = { max: 1, windowMs: 1_000 };
    const first = checkRateLimit({ hits: [] }, rule, 0);
    expect(checkRateLimit(first.next, rule, 500).allowed).toBe(false);
    expect(checkRateLimit(first.next, rule, 2_000).allowed).toBe(true);
  });

  it("uses the documented limits", () => {
    expect(ARENA_RATE_LIMITS.votePerDay.max).toBeGreaterThan(ARENA_RATE_LIMITS.votePerMinute.max);
  });
});

describe("vote guard", () => {
  const base = {
    body: {},
    battleStatus: "ready_to_vote",
    streamCompletedAtMs: 10_000,
    battleCreatedAtMs: 5_000,
    nowMs: 20_000,
    turnstileOk: true,
  };

  it("accepts an ordinary vote", () => {
    expect(guardVote(base)).toEqual({ ok: true });
  });

  it("requires human verification, not just a honeypot", () => {
    const result = guardVote({ ...base, turnstileOk: false });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.code).toBe("turnstile_required");
  });

  it("rejects a hidden-field submission", () => {
    const result = guardVote({ ...base, honeypotValue: "bot" });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.code).toBe("honeypot");
  });

  it("refuses with a conflict code when the battle is not ready", () => {
    for (const status of ["streaming", "failed", "voted"]) {
      const result = guardVote({ ...base, battleStatus: status });
      expect(result.ok).toBe(false);
      if (!result.ok) {
        expect(result.code).toBe("not_ready");
        expect(result.status).toBe(409);
      }
    }
  });

  it("stops a vote cast before a person could read the answer", () => {
    const result = guardVote({ ...base, streamCompletedAtMs: 19_500, nowMs: 20_000 });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.code).toBe("unread_answer");
  });

  it("enforces the gap between two votes from one session", () => {
    const result = guardVote({ ...base, lastVoteAtMs: 20_000 - MIN_VOTE_GAP_MS + 1 });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBe(429);
  });

  it("expires battles nobody voted on", () => {
    const result = guardVote({
      ...base,
      battleCreatedAtMs: 0,
      streamCompletedAtMs: 1_000,
      nowMs: 31 * 60 * 1000,
    });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.code).toBe("stale_battle");
  });
});

describe("prompt and reveal", () => {
  it("rejects prompts too short or too long to be a real request", () => {
    expect(validatePrompt(" ").ok).toBe(false);
    expect(validatePrompt("hi").ok).toBe(true);
    expect(validatePrompt("x".repeat(8001)).ok).toBe(false);
  });

  it("trims the prompt it accepts", () => {
    const result = validatePrompt("  hello  ");
    expect(result.ok).toBe(true);
    if (result.ok) expect(result.prompt).toBe("hello");
  });

  it("reveals nothing before a vote exists", () => {
    const left = model("alpha");
    const right = model("beta");
    expect(revealAfterVote({ hasVote: false, leftModel: left, rightModel: right })).toBeNull();
  });

  it("reveals both sides after the vote", () => {
    const revealed = revealAfterVote({
      hasVote: true,
      leftModel: model("a"),
      rightModel: model("b"),
    });
    expect(revealed?.left.id).toBe("a");
    expect(revealed?.right.id).toBe("b");
    // No endpoint model id or weight leaks to the client.
    expect(Object.keys(revealed!.left).sort()).toEqual(["displayName", "id", "provider"]);
  });
});
