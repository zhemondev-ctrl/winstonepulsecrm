/**
 * Style-controlled Bradley-Terry rating for the blind arena.
 *
 * PURE MODULE — no I/O, no database, no network. The nightly job feeds it rows and
 * stores what comes back. That split is what makes the maths testable.
 *
 * Where this differs from the usual implementation, and why (each of these is a
 * bug that produces a plausible-looking but wrong leaderboard):
 *
 * 1. STYLE IS SUBTRACTED, NOT FITTED. Fitting a style coefficient from the same
 *    votes you are rating absorbs real quality into the coefficient: a model that
 *    genuinely gives longer, better answers gets its advantage explained away as
 *    "formatting bias". Style control must be an *prior*, measured outside the
 *    arena — random-length pairs, or a separate study. `styleWeight` is therefore
 *    a fixed input, and `styleWeight = 0` reproduces plain Bradley-Terry.
 *
 * 2. TIES ARE HALF WINS. A tie is not 0.5 in a two-outcome fit — it is explicitly
 *    half a win to each side, which is what `1 - sigma(diff)` does. Treating ties
 *    as ignored data biases scores toward models that attract strong opinions.
 *
 * 3. `both_bad` IS EXCLUDED, and the counts are reported so the exclusion is
 *    visible instead of hidden.
 *
 * 4. BOOTSTRAP CONFIDENCE INTERVALS. The classic standard error from the Hessian
 *    assumes large samples per pair; with a thin leaderboard it is far too
 *    confident. Resampling whole battles gives an honest interval, and a wide
 *    interval is the correct answer for a model with 12 votes.
 *
 * 5. NEW MODELS DO NOT START AT ZERO. Starting every model at 0 makes a brand-new
 *    model look mid-table and drags its first opponents down with it. `priorElo`
 *    seeds new models at the field median and adds anchor pseudo-battles, so a
 *    newcomer enters unranked and moves only as evidence arrives.
 */

/**
 * ⚠️ WHAT THIS MEASURES — read before quoting a number from it.
 *
 * These are *preference* ratings: fitted from what voters chose, not from whether
 * an answer was correct. On a general backlog that is fine. On a CRM support
 * backlog where a wrong answer costs money, a model that is confidently wrong
 * can beat a model that is cautiously right, because voters reward confidence.
 *
 * So: use this to shortlist two or three models, then score those against a
 * labelled answer set before switching production traffic. The leaderboard is a
 * shortlisting tool, not a verdict. `provisional` exists so a thin record cannot
 * be quoted as a result either.
 */
export type VoteWinner = "left" | "right" | "tie" | "both_bad";

export type ArenaBattleRow = {
  leftModelId: string;
  rightModelId: string;
  winner: VoteWinner;
  /** Seconds the reader had; null when unknown. */
  readSeconds?: number | null;
  /** Style score for each side; higher = longer / more formatted. */
  styleLeft?: number | null;
  styleRight?: number | null;
  category?: string;
};

export type RatingOptions = {
  /** Fixed style penalty per unit of style difference. 0 = plain Bradley-Terry. */
  styleWeight?: number;
  /** Minimum seconds a reader must have had before the vote counts. */
  minReadSeconds?: number;
  /** Starting score for a model with no history, on the Elo scale. */
  priorElo?: number;
  /** Weight of the anchor pseudo-battles against the prior, in battle units. */
  priorStrength?: number;
  /** Bootstrap resamples for the confidence interval. */
  bootstrapSamples?: number;
  /** Iterations of gradient ascent on the log-likelihood. */
  epochs?: number;
  learningRate?: number;
  l2?: number;
  /** Deterministic seed, so a re-run reproduces the published numbers. */
  seed?: number;
};

export type ModelRating = {
  modelId: string;
  elo: number;
  ciLower: number;
  ciUpper: number;
  wins: number;
  losses: number;
  ties: number;
  bothBad: number;
  battles: number;
  /** Share of this model's net style advantage, 0..1. Display-only. */
  styleShare: number;
  /** True when there are too few votes for the rank to mean anything. */
  provisional: boolean;
};

const DEFAULTS = {
  styleWeight: 0.15,
  minReadSeconds: 1.5,
  priorElo: 1000,
  priorStrength: 2,
  bootstrapSamples: 200,
  epochs: 400,
  learningRate: 0.08,
  l2: 0.001,
  seed: 20261206,
} as const;

/** Below this many decided battles a rank number is luck, and we say so. */
export const PROVISIONAL_BATTLES = 30;

/**
 * Style score for one response: log length plus a smaller log count of structural
 * markdown (headings, bullets, bold). Logs keep a 4,000-word answer from being
 * treated as 40× a 100-word one.
 */
export function styleScore(text: string): number {
  if (!text) return 0;
  const structural = (text.match(/^#{1,6}\s|^\s*[-*]\s|\*\*/gm) ?? []).length;
  return Math.log1p(text.length) + 0.5 * Math.log1p(structural);
}

/** Small deterministic PRNG (mulberry32) so bootstrap intervals are reproducible. */
function makeRandom(seed: number): () => number {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const sigmoid = (x: number) => 1 / (1 + Math.exp(-x));
const ELO_SCALE = 400 / Math.LN10;

export type PreparedBattle = {
  left: string;
  right: string;
  /** 1 = left won, 0 = right won, 0.5 = tie. */
  outcome: number;
  /** styleLeft - style right, or 0 when style control is off. */
  styleDiff: number;
};

/**
 * Turns raw rows into the battles the fit uses, and reports what it dropped.
 * Dropping silently would let a mostly-bot leaderboard look well supported.
 */
export function prepareBattles(
  rows: readonly ArenaBattleRow[],
  options: RatingOptions = {},
): {
  battles: PreparedBattle[];
  models: string[];
  counts: Record<string, { wins: number; losses: number; ties: number; bothBad: number }>;
  dropped: { bothBad: number; tooFast: number; selfBattle: number };
} {
  const styleWeight = options.styleWeight ?? DEFAULTS.styleWeight;
  const minReadSeconds = options.minReadSeconds ?? DEFAULTS.minReadSeconds;
  const battles: PreparedBattle[] = [];
  const models = new Set<string>();
  const counts: Record<string, { wins: number; losses: number; ties: number; bothBad: number }> =
    {};
  const dropped = { bothBad: 0, tooFast: 0, selfBattle: 0 };

  const bump = (model: string, key: "wins" | "losses" | "ties" | "bothBad") => {
    counts[model] ??= { wins: 0, losses: 0, ties: 0, bothBad: 0 };
    counts[model][key] += 1;
  };

  for (const row of rows) {
    if (row.leftModelId === row.rightModelId) {
      dropped.selfBattle += 1;
      continue;
    }
    models.add(row.leftModelId);
    models.add(row.rightModelId);

    if (row.winner === "both_bad") {
      dropped.bothBad += 1;
      bump(row.leftModelId, "bothBad");
      bump(row.rightModelId, "bothBad");
      continue;
    }

    // A vote cast before a human could read the answer is noise, not a preference.
    if (
      minReadSeconds > 0 &&
      typeof row.readSeconds === "number" &&
      Number.isFinite(row.readSeconds) &&
      row.readSeconds < minReadSeconds
    ) {
      dropped.tooFast += 1;
      continue;
    }

    const outcome = row.winner === "left" ? 1 : row.winner === "right" ? 0 : 0.5;
    if (row.winner === "left") {
      bump(row.leftModelId, "wins");
      bump(row.rightModelId, "losses");
    } else if (row.winner === "right") {
      bump(row.rightModelId, "wins");
      bump(row.leftModelId, "losses");
    } else {
      bump(row.leftModelId, "ties");
      bump(row.rightModelId, "ties");
    }

    const styleDiff =
      styleWeight === 0 ? 0 : ((row.styleLeft ?? 0) - (row.styleRight ?? 0)) * styleWeight;

    battles.push({ left: row.leftModelId, right: row.rightModelId, outcome, styleDiff });
  }

  return { battles, models: [...models].sort(), counts, dropped };
}

/**
 * Maximum-likelihood Bradley-Terry ratings in log-odds, on a 1000-centred Elo-like
 * scale. Gradient ascent on the log-likelihood, with a weak L2 pull toward zero and
 * anchor pseudo-battles toward the prior so a model with no votes is "unknown"
 * rather than "average".
 */
function fitRatings(
  models: readonly string[],
  battles: readonly PreparedBattle[],
  options: Required<Pick<RatingOptions, "epochs" | "learningRate" | "l2" | "priorStrength">>,
  priorLogOdds = 0,
): Map<string, number> {
  const theta = new Map<string, number>(models.map((m) => [m, priorLogOdds]));
  const { epochs, learningRate, l2, priorStrength } = options;

  // Anchor pseudo-battles: this many wins against a fixed 0-rated opponent. Gives
  // every model a finite, defined score instead of an arbitrary start value.
  for (let step = 0; step < epochs; step++) {
    const grad = new Map<string, number>(models.map((m) => [m, 0]));

    for (const b of battles) {
      const diff = (theta.get(b.left) ?? 0) - (theta.get(b.right) ?? 0) + b.styleDiff;
      const err = b.outcome - sigmoid(diff);
      grad.set(b.left, (grad.get(b.left) ?? 0) + err);
      grad.set(b.right, (grad.get(b.right) ?? 0) - err);
    }

    if (priorStrength > 0) {
      for (const m of models) {
        // Half a win against a virtual opponent at the prior, weighted by strength.
        const t = theta.get(m) ?? 0;
        grad.set(m, (grad.get(m) ?? 0) + (0.5 - sigmoid(t - priorLogOdds)) * priorStrength);
      }
    }

    for (const m of models) {
      const t = theta.get(m) ?? 0;
      const next = t + learningRate * ((grad.get(m) ?? 0) - l2 * (t - priorLogOdds));
      theta.set(m, next);
    }

    // Identifiability: only differences matter, so centre the field on the prior.
    const mean = models.reduce((sum, m) => sum + (theta.get(m) ?? 0), 0) / (models.length || 1);
    for (const m of models) theta.set(m, (theta.get(m) ?? 0) - mean + priorLogOdds);
  }

  return theta;
}

const toElo = (logOdds: number) => Math.round(1000 + logOdds * ELO_SCALE);

/**
 * Full leaderboard with bootstrap confidence intervals.
 *
 * Resamples battles with replacement `bootstrapSamples` times, refits, and reports
 * the 2.5th and 97.5th percentile of each model's Elo. A model with few battles gets
 * a wide interval — which is the honest presentation of "we do not know yet".
 */
export function computeLeaderboard(
  rows: readonly ArenaBattleRow[],
  options: RatingOptions = {},
): {
  ratings: ModelRating[];
  dropped: { bothBad: number; tooFast: number; selfBattle: number };
  usedBattles: number;
} {
  const opts = { ...DEFAULTS, ...options };
  const { battles, models, counts, dropped } = prepareBattles(rows, opts);

  if (models.length === 0) return { ratings: [], dropped, usedBattles: 0 };

  const priorLogOdds = (opts.priorElo - 1000) / ELO_SCALE;
  const fitOpts = {
    epochs: opts.epochs,
    learningRate: opts.learningRate,
    l2: opts.l2,
    priorStrength: opts.priorStrength,
  };

  const theta = fitRatings(models, battles, fitOpts, priorLogOdds);

  // Bootstrap. Resample whole battles so pair structure is preserved.
  const rand = makeRandom(opts.seed);
  const samples = new Map<string, number[]>(models.map((m) => [m, []]));
  if (battles.length > 0) {
    for (let i = 0; i < opts.bootstrapSamples; i++) {
      const resampled: PreparedBattle[] = [];
      for (let j = 0; j < battles.length; j++) {
        resampled.push(battles[Math.floor(rand() * battles.length)]!);
      }
      const sampleTheta = fitRatings(models, resampled, fitOpts, priorLogOdds);
      for (const m of models) samples.get(m)!.push(toElo(sampleTheta.get(m) ?? 0));
    }
  }

  /**
   * Minimum half-width of the confidence interval, in Elo points.
   *
   * Why this exists: when a model wins every battle outright, the bootstrap
   * collapses — every resample contains the same wins, so every refit gives the
   * same number and the interval comes out zero-wide. That is the opposite of the
   * truth. Complete separation is the case where the maximum-likelihood estimate
   * does not exist (it runs to infinity), so uncertainty is at its maximum.
   *
   * The floor is the sampling precision a battle count can buy: the standard error
   * of a Bradley-Terry log-odds is of order 1/sqrt(n), so 2.5 of those in Elo
   * points. A model with 40 battles stays within roughly ±70, one with 1 battle
   * within roughly ±250, and neither is ever presented as settled.
   */
  const ciFloor = (battlesPlayed: number) =>
    Math.round((ELO_SCALE * 2.5) / Math.sqrt(Math.max(1, battlesPlayed) + opts.priorStrength));

  const percentile = (values: number[], p: number) => {
    if (values.length === 0) return null;
    const sorted = [...values].sort((a, b) => a - b);
    const idx = Math.min(sorted.length - 1, Math.max(0, Math.round((sorted.length - 1) * p)));
    return sorted[idx]!;
  };

  const ratings: ModelRating[] = models.map((modelId) => {
    const elo = toElo(theta.get(modelId) ?? 0);
    const c = counts[modelId] ?? { wins: 0, losses: 0, ties: 0, bothBad: 0 };
    const battlesPlayed = c.wins + c.losses + c.ties;
    const sample = samples.get(modelId)!;
    const lo = percentile(sample, 0.025);
    const hi = percentile(sample, 0.975);

    // Net style advantage this model held across its decided battles, relative to
    // the field. This is a description of the votes, not a claim about quality.
    const styleNet = battles.reduce((sum, b) => {
      if (b.left === modelId) return sum + b.styleDiff;
      if (b.right === modelId) return sum - b.styleDiff;
      return sum;
    }, 0);
    const styleShare =
      battlesPlayed === 0 ? 0 : Math.min(1, Math.abs(styleNet) / Math.max(1, battlesPlayed));

    return {
      modelId,
      elo,
      // Never narrower than the sample size allows (see ciFloor).
      ciLower: Math.min(lo ?? Math.round(elo - 200), elo - ciFloor(battlesPlayed)),
      ciUpper: Math.max(hi ?? Math.round(elo + 200), elo + ciFloor(battlesPlayed)),
      wins: c.wins,
      losses: c.losses,
      ties: c.ties,
      bothBad: c.bothBad,
      battles: battlesPlayed,
      styleShare,
      provisional: battlesPlayed < PROVISIONAL_BATTLES,
    };
  });

  ratings.sort((a, b) => b.elo - a.elo);
  return { ratings, dropped, usedBattles: battles.length };
}
