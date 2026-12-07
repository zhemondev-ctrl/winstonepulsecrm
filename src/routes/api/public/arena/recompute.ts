import { createFileRoute } from "@tanstack/react-router";

/**
 * Recomputes and stores the leaderboard snapshot.
 *
 * POST /api/public/arena/recompute   (x-arena-job-token)
 *
 * Why a secret header and not an account session: this runs from cron, where there
 * is no browser and no PIN. The token is compared in constant time and the endpoint
 * refuses to run at all when the secret is unset — an unprotected scoring endpoint
 * would let anyone rewrite the published numbers.
 *
 * It is deliberately not expensive: the fit is O(epochs × battles), so a few
 * thousand battles finish in seconds. The bootstrap inside computeLeaderboard is the
 * expensive part, which is why this is a scheduled call and not a page load.
 */
const CATEGORIES = ["all", "bengali", "coding", "general"] as const;
type Category = (typeof CATEGORIES)[number];

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store" },
  });
}

/** Constant-time compare; length is checked first because timingSafeEqual throws. */
async function tokenMatches(provided: string | null): Promise<boolean> {
  const expected = process.env["ARENA_JOB_TOKEN"];
  if (!expected || !provided) return false;
  const { createHash, timingSafeEqual } = await import("node:crypto");
  const a = createHash("sha256").update(expected).digest();
  const b = createHash("sha256").update(provided).digest();
  return timingSafeEqual(a, b);
}

export const Route = createFileRoute("/api/public/arena/recompute")({
  server: {
    handlers: {
      POST: async ({ request }) => {
        if (!(await tokenMatches(request.headers.get("x-arena-job-token")))) {
          return json({ error: "Unauthorized" }, 401);
        }

        const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
        const { computeLeaderboard } = await import("@/lib/arena-rating");

        // Pull voted battles with their vote. Range-paged: a single select caps at
        // 1,000 rows and would silently rank on a truncated history.
        type Row = {
          left_model_id: string;
          right_model_id: string;
          category: string;
          style_left: number | null;
          style_right: number | null;
          arena_votes: { winner: string; read_seconds: number | null };
        };
        const rows: Row[] = [];
        const PAGE = 1000;
        for (let from = 0; ; from += PAGE) {
          const { data, error } = await supabaseAdmin
            .from("arena_battles")
            .select(
              "left_model_id, right_model_id, category, style_left, style_right, arena_votes!inner(winner, read_seconds)",
            )
            .eq("status", "voted")
            .range(from, from + PAGE - 1);
          if (error) return json({ error: `Read failed: ${error.message}` }, 503);
          const page = (data ?? []) as unknown as Row[];
          rows.push(...page);
          if (page.length < PAGE) break;
        }

        if (rows.length === 0) {
          return json({ ok: true, categories: {}, note: "No votes yet" });
        }

        const computedAt = new Date().toISOString();
        const summary: Record<string, number> = {};

        for (const category of CATEGORIES) {
          const subset =
            category === "all" ? rows : rows.filter((row) => row.category === category);
          if (subset.length === 0) continue;

          const { ratings, dropped, usedBattles } = computeLeaderboard(
            subset.map((row) => ({
              leftModelId: row.left_model_id,
              rightModelId: row.right_model_id,
              winner: row.arena_votes.winner as "left" | "right" | "tie" | "both_bad",
              readSeconds: row.arena_votes.read_seconds,
              styleLeft: row.style_left,
              styleRight: row.style_right,
              category: row.category,
            })),
          );

          if (ratings.length === 0) continue;

          const { error: writeError } = await supabaseAdmin.from("arena_ratings").insert(
            ratings.map((rating) => ({
              computed_at: computedAt,
              category,
              model_id: rating.modelId,
              elo: rating.elo,
              ci_lower: rating.ciLower,
              ci_upper: rating.ciUpper,
              wins: rating.wins,
              losses: rating.losses,
              ties: rating.ties,
              both_bad: rating.bothBad,
              battles: rating.battles,
              style_share: rating.styleShare,
            })),
          );
          if (writeError) return json({ error: `Write failed: ${writeError.message}` }, 503);

          summary[category] = usedBattles;
          // Dropped votes are reported, not swallowed: a leaderboard built on 10 of
          // 400 votes should be visible as such.
          if (dropped.bothBad + dropped.tooFast + dropped.selfBattle > 0) {
            summary[`${category}_dropped`] = dropped.bothBad + dropped.tooFast + dropped.selfBattle;
          }
        }

        return json({ ok: true, computedAt, usedBattlesByCategory: summary });
      },
    },
  },
});
