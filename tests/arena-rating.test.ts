import { describe, expect, it } from "vitest";

import {
  PROVISIONAL_BATTLES,
  computeLeaderboard,
  prepareBattles,
  styleScore,
  type ArenaBattleRow,
  type VoteWinner,
} from "@/lib/arena-rating";

const battle = (
  leftModelId: string,
  rightModelId: string,
  winner: VoteWinner,
  extra: Partial<ArenaBattleRow> = {},
): ArenaBattleRow => ({ leftModelId, rightModelId, winner, readSeconds: 5, ...extra });

const repeat = (n: number, make: () => ArenaBattleRow) => Array.from({ length: n }, make);

describe("styleScore", () => {
  it("grows with length but not linearly", () => {
    const short = styleScore("x".repeat(100));
    const long = styleScore("x".repeat(4000));
    expect(long).toBeGreaterThan(short);
    // 40x the characters must not be 40x the score, or style control would
    // overwhelm quality for any long answer.
    expect(long / short).toBeLessThan(3);
  });

  it("counts markdown structure, not the words inside it", () => {
    const prose = styleScore("a".repeat(200));
    const formatted = styleScore(`${"- a\n".repeat(20)}${"a".repeat(100)}`);
    expect(formatted).toBeGreaterThan(prose);
  });

  it("is zero for an empty response", () => {
    expect(styleScore("")).toBe(0);
  });
});

describe("Bradley-Terry fit", () => {
  it("ranks the model that won in both positions higher", () => {
    // Same model left and right across battles, so position bias cannot explain it.
    const rows = [
      ...repeat(20, () => battle("strong", "weak", "left")),
      ...repeat(20, () => battle("weak", "strong", "right")),
    ];
    const { ratings } = computeLeaderboard(rows, { bootstrapSamples: 40 });
    expect(ratings[0]!.modelId).toBe("strong");
    expect(ratings[0]!.elo).toBeGreaterThan(ratings[1]!.elo);
  });

  it("gives the same score to a winner whether it sat left or right", () => {
    // Same winner (a), different seat. Position must not move the number.
    const asLeft = computeLeaderboard(
      repeat(30, () => battle("a", "b", "left")),
      {
        bootstrapSamples: 40,
      },
    );
    const asRight = computeLeaderboard(
      repeat(30, () => battle("b", "a", "right")),
      {
        bootstrapSamples: 40,
      },
    );
    const score = (r: typeof asLeft, id: string) => r.ratings.find((x) => x.modelId === id)!.elo;
    expect(score(asLeft, "a")).toBe(score(asRight, "a"));
    expect(score(asLeft, "b")).toBe(score(asRight, "b"));
  });

  it("flips the ranking when the winner changes side", () => {
    const aWins = computeLeaderboard(
      repeat(30, () => battle("a", "b", "left")),
      {
        bootstrapSamples: 40,
      },
    );
    const bWins = computeLeaderboard(
      repeat(30, () => battle("b", "a", "left")),
      {
        bootstrapSamples: 40,
      },
    );
    expect(aWins.ratings[0]!.modelId).toBe("a");
    expect(bWins.ratings[0]!.modelId).toBe("b");
  });

  it("keeps an unbeaten model honest with a wide interval, not a zero-wide one", () => {
    // 40-0 is complete separation: the maximum-likelihood estimate does not exist.
    // A bootstrap that reports ±0 there would present the least certain model as
    // the most certain, which is exactly backwards.
    const { ratings } = computeLeaderboard(
      repeat(40, () => battle("ace", "other", "left")),
      { bootstrapSamples: 40 },
    );
    const ace = ratings.find((r) => r.modelId === "ace")!;
    expect(ace.ciUpper - ace.ciLower).toBeGreaterThan(20);
    expect(ace.ciLower).toBeLessThan(ace.elo);
    expect(ace.ciUpper).toBeGreaterThan(ace.elo);
  });

  it("gives a model with one vote a wider interval than one with forty", () => {
    const rows = [
      ...repeat(40, () => battle("veteran", "sparring", "left")),
      battle("newcomer", "veteran", "left"),
    ];
    const { ratings } = computeLeaderboard(rows, { bootstrapSamples: 40 });
    const width = (id: string) => {
      const r = ratings.find((x) => x.modelId === id)!;
      return r.ciUpper - r.ciLower;
    };
    expect(width("newcomer")).toBeGreaterThan(width("veteran"));
  });

  it("marks thin records as provisional instead of ranking them confidently", () => {
    const { ratings } = computeLeaderboard(
      repeat(3, () => battle("a", "b", "left")),
      { bootstrapSamples: 20 },
    );
    expect(ratings.every((r) => r.provisional)).toBe(true);
    expect(PROVISIONAL_BATTLES).toBeGreaterThan(3);
  });

  it("treats ties as half a win, so neither side pulls ahead", () => {
    const { ratings } = computeLeaderboard(
      repeat(30, () => battle("a", "b", "tie")),
      { bootstrapSamples: 40 },
    );
    expect(Math.abs(ratings[0]!.elo - ratings[1]!.elo)).toBeLessThan(5);
    expect(ratings[0]!.ties).toBe(30);
  });
});

describe("style control", () => {
  it("shrinks the advantage that length and formatting alone produced", () => {
    // The left answer is always longer and always wins. Without style control that
    // becomes a large quality gap; with it, part of the gap is attributed to style.
    const rows = repeat(30, () =>
      battle("verbose", "terse", "left", { styleLeft: 9, styleRight: 6 }),
    );
    const plain = computeLeaderboard(rows, { bootstrapSamples: 20, styleWeight: 0 });
    const controlled = computeLeaderboard(rows, { bootstrapSamples: 20, styleWeight: 0.15 });
    const gap = (r: typeof plain) => r.ratings[0]!.elo - r.ratings[1]!.elo;
    expect(gap(controlled)).toBeLessThan(gap(plain));
  });

  it("with styleWeight 0 is plain Bradley-Terry", () => {
    const rows = repeat(10, () => battle("a", "b", "left", { styleLeft: 20, styleRight: 0 }));
    const zero = computeLeaderboard(rows, { bootstrapSamples: 10, styleWeight: 0 });
    const noStyleData = computeLeaderboard(
      repeat(10, () => battle("a", "b", "left")),
      { bootstrapSamples: 10, styleWeight: 0 },
    );
    expect(zero.ratings[0]!.elo).toBe(noStyleData.ratings[0]!.elo);
  });
});

describe("audit trail of dropped votes", () => {
  it("excludes both_bad from the fit and reports the count", () => {
    const rows = [
      ...repeat(10, () => battle("a", "b", "left")),
      ...repeat(4, () => battle("a", "b", "both_bad")),
    ];
    const { ratings, dropped, usedBattles } = computeLeaderboard(rows, { bootstrapSamples: 10 });
    expect(dropped.bothBad).toBe(4);
    expect(usedBattles).toBe(10);
    expect(ratings.find((r) => r.modelId === "a")!.bothBad).toBe(4);
  });

  it("drops votes cast before a person could read the answer", () => {
    const rows = [
      ...repeat(10, () => battle("a", "b", "left", { readSeconds: 0.2 })),
      ...repeat(5, () => battle("a", "b", "left", { readSeconds: 9 })),
    ];
    const { dropped, usedBattles } = computeLeaderboard(rows, { bootstrapSamples: 10 });
    expect(dropped.tooFast).toBe(10);
    expect(usedBattles).toBe(5);
  });

  it("keeps votes with unknown read time rather than guessing", () => {
    const rows = repeat(6, () => battle("a", "b", "left", { readSeconds: null }));
    const { dropped, usedBattles } = computeLeaderboard(rows, { bootstrapSamples: 10 });
    expect(dropped.tooFast).toBe(0);
    expect(usedBattles).toBe(6);
  });

  it("refuses a battle a model fought against itself", () => {
    const { models, dropped } = prepareBattles([battle("a", "a", "left")]);
    expect(dropped.selfBattle).toBe(1);
    expect(models).toEqual([]);
  });
});

describe("determinism", () => {
  it("returns the same numbers for the same rows and seed", () => {
    const rows = repeat(20, () => battle("a", "b", "left"));
    const first = computeLeaderboard(rows, { bootstrapSamples: 25 });
    const second = computeLeaderboard(rows, { bootstrapSamples: 25 });
    expect(first.ratings).toEqual(second.ratings);
  });

  it("is empty, not crashing, with no votes at all", () => {
    const { ratings } = computeLeaderboard([], { bootstrapSamples: 5 });
    expect(ratings).toEqual([]);
  });
});
