import { createFileRoute } from "@tanstack/react-router";

/**
 * Public leaderboard read.
 *
 * GET /api/public/arena/leaderboard?category=all|bengali|coding|general
 *
 * Reads the newest `arena_ratings` snapshot for the category. Ratings are computed
 * by a scheduled job, not on request: a bootstrap fit over every battle is far too
 * slow to run inside a page load, and a leaderboard that changes on every refresh
 * invites people to refresh until their model wins.
 *
 * Returns `provisional` per model and a `note` when there is too little data, so the
 * UI cannot present a two-vote table as a result.
 */
const CATEGORIES = ["all", "bengali", "coding", "general"] as const;
type Category = (typeof CATEGORIES)[number];

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      // Short cache: the snapshot only changes when the job runs.
      "Cache-Control": "public, max-age=60, stale-while-revalidate=300",
    },
  });
}

/**
 * A read that failed is not the same as "no scores yet".
 *
 * The client distinguishes the two by `code`, and by not caching: a 503 that says
 * "unavailable" with no code and a five-minute stale-while-revalidate header meant a
 * transient database error kept being served after it had cleared. The Supabase error
 * is logged, never returned — it can carry the project URL and table names.
 */
function unavailable(cause: unknown, where: string): Response {
  console.error(`[arena/leaderboard] ${where} read failed`, cause);
  return new Response(
    JSON.stringify({
      error: "স্কোর এখন পাওয়া যাচ্ছে না — একটু পরে আবার চেষ্টা করুন।",
      code: "leaderboard_unavailable",
    }),
    {
      status: 503,
      headers: {
        "Content-Type": "application/json",
        "Cache-Control": "no-store",
        "Retry-After": "30",
      },
    },
  );
}

export const Route = createFileRoute("/api/public/arena/leaderboard")({
  server: {
    handlers: {
      GET: async ({ request }) => {
        const url = new URL(request.url);
        const raw = url.searchParams.get("category") ?? "all";
        if (!CATEGORIES.includes(raw as Category)) {
          return json({ error: "Unknown category", code: "invalid_category" }, 400);
        }
        const category = raw as Category;

        const { supabaseAdmin } = await import("@/integrations/supabase/client.server");

        // Newest snapshot per category, then the rows that belong to it.
        const { data: latest, error: latestError } = await supabaseAdmin
          .from("arena_ratings")
          .select("computed_at")
          .eq("category", category)
          .order("computed_at", { ascending: false })
          .limit(1)
          .maybeSingle();

        if (latestError) return unavailable(latestError, "latest rating snapshot");
        if (!latest) {
          return json({
            category,
            computedAt: null,
            rows: [],
            note: "এখনো কোনো স্কোর হিসাব হয়নি — সাপ্তাহিক জব এখনো চলে নি।",
          });
        }

        const { data: rows, error } = await supabaseAdmin
          .from("arena_ratings")
          .select(
            "model_id, elo, ci_lower, ci_upper, wins, losses, ties, both_bad, battles, style_share",
          )
          .eq("category", category)
          .eq("computed_at", latest.computed_at)
          .order("elo", { ascending: false });

        if (error) return unavailable(error, "rating rows");

        const { data: models } = await supabaseAdmin
          .from("arena_models")
          .select("id, display_name, provider");
        const names = new Map((models ?? []).map((m) => [m.id, m]));

        const shaped = (rows ?? []).map((row) => {
          const meta = names.get(row.model_id);
          const decided = row.wins + row.losses + row.ties;
          return {
            modelId: row.model_id,
            displayName: meta?.display_name ?? row.model_id,
            provider: meta?.provider ?? "unknown",
            elo: row.elo,
            ciLower: row.ci_lower,
            ciUpper: row.ci_upper,
            wins: row.wins,
            losses: row.losses,
            ties: row.ties,
            bothBad: row.both_bad,
            battles: row.battles,
            styleShare: Number(row.style_share),
            winRatePct:
              decided === 0 ? 0 : Math.round(((row.wins + row.ties / 2) / decided) * 1000) / 10,
            // Same threshold the scorer uses; kept here so the API is honest even if
            // a client ignores it.
            provisional: row.battles < 30,
          };
        });

        return json({
          category,
          computedAt: latest.computed_at,
          rows: shaped,
          note:
            shaped.length > 0 && shaped.every((r) => r.provisional)
              ? "সব মডেলের ব্যাটল সংখ্যা এখনো কম — এই র‌্যাঙ্কিং প্রাথমিক।"
              : null,
        });
      },
    },
  },
});
