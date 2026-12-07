/**
 * In-process rate-limit store for the arena.
 *
 * This is a small adapter, not a limiter: the rules and the arithmetic live in the
 * pure `checkRateLimit` in arena-guard.ts and are unit-tested there. This file only
 * owns the map and the clock.
 *
 * LIMITATION, stated rather than hidden: the counters live in one process. Behind
 * more than one instance each instance counts separately, so the effective limit
 * becomes limit × instances. Before production traffic, move this to Redis/Upstash
 * or a Postgres counter table. The arena is an internal tool today, so the simpler
 * form is the honest trade — but it must not be described as a hard limit.
 */

import { checkRateLimit, type RateRule, type RateState } from "@/lib/arena-guard";

const MAX_KEYS = 5_000;

class ArenaRateStore {
  private readonly buckets = new Map<string, RateState>();

  hit(key: string, rule: RateRule, nowMs: number): { allowed: boolean; retryAfterSec: number } {
    const current = this.buckets.get(key) ?? { hits: [] };
    const result = checkRateLimit(current, rule, nowMs);
    this.buckets.set(key, result.next);

    // Bounded memory: an unbounded map keyed by client is a slow leak.
    if (this.buckets.size > MAX_KEYS) {
      const oldest = this.buckets.keys().next();
      if (!oldest.done) this.buckets.delete(oldest.value);
    }

    return { allowed: result.allowed, retryAfterSec: result.retryAfterSec };
  }

  /** Test-only escape hatch; also useful after a deploy to clear stale windows. */
  reset(): void {
    this.buckets.clear();
  }
}

export const arenaRateStore = new ArenaRateStore();
