import { readFileSync } from "node:fs";

import { describe, expect, it } from "vitest";

/**
 * Wiring tests. These guard the properties that are easy to break by accident and
 * impossible to notice: a model name leaking into a response, a reveal happening
 * before the vote, a rate-limited endpoint that silently does nothing.
 */
const read = (path: string) => readFileSync(path, "utf8");

const battle = read("src/routes/api/public/arena/battle.ts");
const vote = read("src/routes/api/public/arena/vote.ts");
const leaderboard = read("src/routes/api/public/arena/leaderboard.ts");
const recompute = read("src/routes/api/public/arena/recompute.ts");
const server = read("src/lib/arena.server.ts");
const migration = read("drizzle/migrations/0168_llm_arena.sql");

describe("arena routes are gated", () => {
  it("every mutating arena route resolves a caller and refuses anonymous use", () => {
    for (const source of [battle, vote]) {
      expect(source).toMatch(/resolveCaller\(/);
      expect(source).toMatch(/scope === "none"/);
    }
  });

  it("the recompute route needs a job token, not an account", () => {
    expect(recompute).toMatch(/x-arena-job-token/);
    expect(recompute).toMatch(/timingSafeEqual/);
    // An unset secret must fail closed: `return false` when expected is missing.
    expect(recompute).toMatch(/if \(!expected \|\| !provided\) return false/);
  });

  it("the leaderboard is a cached read and never an anonymous action", () => {
    expect(leaderboard).toMatch(/Cache-Control/);
    expect(leaderboard).not.toMatch(/POST:/);
  });
});

describe("blindness is enforced in code, not in the UI", () => {
  it("the battle route never sends a model id to the client", () => {
    // The SSE frames go through `send`. Every payload must be slot-based.
    const sends = battle.match(/send\(\{[^}]*\}\)/g) ?? [];
    expect(sends.length).toBeGreaterThan(0);
    for (const frame of sends) {
      expect(frame).not.toMatch(/model_?(left|right)_id|leftModelId|rightModelId|endpointModelId/);
    }
  });

  it("`toClientBattle` is the only client shape and carries slots", () => {
    expect(server).toMatch(/export function toClientBattle/);
    const shape = server.slice(server.indexOf("export function toClientBattle"));
    expect(shape).toMatch(/slots: \["left", "right"\]/);
  });

  it("the vote route reveals only after the vote row is written", () => {
    const voteIndex = vote.indexOf("await recordVote(");
    const revealIndex = vote.indexOf("await loadModelsByIds(");
    expect(voteIndex).toBeGreaterThan(0);
    expect(revealIndex).toBeGreaterThan(voteIndex);
  });

  it("a failed stream cannot leave a voteable battle behind", () => {
    expect(battle).toMatch(/if \(!left\.ok \|\| !right\.ok\)/);
    expect(battle).toMatch(/await failBattle\(/);
  });
});

describe("the schema keeps the evidence", () => {
  it("battles store both answers and frozen style scores", () => {
    for (const column of ["response_left", "response_right", "style_left", "style_right"]) {
      expect(migration).toContain(column);
    }
  });

  it("a battle cannot pair a model with itself", () => {
    expect(migration).toMatch(/CHECK \(left_model_id <> right_model_id\)/);
  });

  it("votes cannot be cast twice, by primary key", () => {
    const voteTable = migration.slice(migration.indexOf("CREATE TABLE public.arena_votes"));
    expect(voteTable.slice(0, 400)).toMatch(/battle_id uuid PRIMARY KEY/);
  });

  it("no RLS policy exposes battles or votes to the browser", () => {
    // Only arena_models gets a SELECT policy. Anything else would break blindness.
    const policies = migration.match(/CREATE POLICY[^;]+;/g) ?? [];
    expect(policies.length).toBe(1);
    expect(policies[0]).toContain("arena_models");
  });

  it("every arena table has RLS enabled", () => {
    for (const table of ["arena_models", "arena_battles", "arena_votes", "arena_ratings"]) {
      expect(migration).toContain(`ALTER TABLE public.${table} ENABLE ROW LEVEL SECURITY`);
    }
  });
});

describe("the leaderboard endpoint stays honest", () => {
  it("marks thin records provisional and says so in a note", () => {
    expect(leaderboard).toMatch(/provisional: row\.battles < 30/);
    expect(leaderboard).toMatch(/প্রাথমিক/);
  });

  it("distinguishes 'no snapshot yet' from 'no models'", () => {
    expect(leaderboard).toMatch(/এখনো কোনো স্কোর হিসাব হয়নি/);
  });

  it("the recompute job reports dropped votes instead of discarding them", () => {
    expect(recompute).toMatch(/_dropped/);
  });
});
