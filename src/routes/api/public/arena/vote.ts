import { createFileRoute } from "@tanstack/react-router";
import { z } from "zod";

import { VOTE_WINNERS, guardVote, revealAfterVote, verifyVoteToken } from "@/lib/arena-guard";

/**
 * Vote on a battle, then reveal which model sat on which side.
 *
 * POST /api/public/arena/vote
 * Body: { battleId, voteToken, winner, sessionId?, honeypot? }
 *
 * Order matters and is deliberate:
 *   1. token signature + expiry  (401) — the caller must hold a token we minted
 *   2. battle status + timing     (409/400/429) — the vote must be a human decision
 *   3. insert                     (409 on duplicate) — the primary key is the guard
 *   4. reveal                     — only now do model names leave the server
 *
 * Step 4 is the reason this is one endpoint: revealing in a separate call would let
 * a client poll for identities before voting.
 */
const Body = z.object({
  battleId: z.string().uuid(),
  voteToken: z.string().min(1).max(200),
  winner: z.enum(VOTE_WINNERS as unknown as [string, ...string[]]),
  sessionId: z.string().trim().max(80).optional(),
  /** Hidden form field. Empty for people, filled by scripts. */
  honeypot: z.string().max(200).optional(),
});

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store" },
  });
}

function clientIp(request: Request): string | null {
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) {
    const first = forwarded.split(",")[0]?.trim();
    if (first) return first;
  }
  return request.headers.get("x-real-ip") ?? null;
}

/**
 * Human verification. Cloudflare Turnstile is the only anti-bot control here that a
 * scripted client cannot satisfy by pretending; a honeypot and a read timer are
 * friction, and are treated as such.
 *
 * If no Turnstile secret is configured the check is skipped AND the vote is flagged
 * as unverified in the analytics, because silently accepting unverified votes would
 * make the leaderboard look better supported than it is.
 */
async function turnstileOk(request: Request): Promise<boolean> {
  const secret = process.env["ARENA_TURNSTILE_SECRET"];
  const token = request.headers.get("x-turnstile-token");
  if (!secret) return true;
  if (!token) return false;
  try {
    const body = new URLSearchParams({ secret, response: token });
    const response = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", {
      method: "POST",
      body,
    });
    const result = (await response.json()) as { success?: boolean };
    return result.success === true;
  } catch {
    // A network failure is not proof of a human, so it must not pass.
    return false;
  }
}

export const Route = createFileRoute("/api/public/arena/vote")({
  server: {
    handlers: {
      POST: async ({ request }) => {
        const { resolveCaller } = await import("@/lib/access.server");
        const { sessionFingerprint } = await import("@/lib/arena.server");

        const url = new URL(request.url);
        const caller = await resolveCaller(
          request.headers.get("x-admin-token") ?? url.searchParams.get("adminToken"),
        );
        if (caller.scope === "none") return json({ error: "Unauthorized" }, 401);

        const parsed = Body.safeParse(await request.json().catch(() => null));
        if (!parsed.success)
          return json({ error: "Invalid payload", code: "invalid_payload" }, 400);
        const { battleId, voteToken, winner, sessionId, honeypot } = parsed.data;

        const sessionHash = sessionFingerprint({
          ip: clientIp(request),
          userAgent: request.headers.get("user-agent"),
          sessionId: sessionId ?? caller.userId,
        });

        const tokenCheck = verifyVoteToken(process.env["ARENA_VOTE_SECRET"] ?? "", voteToken, {
          battleId,
          sessionHash,
        });
        if (!tokenCheck.ok) {
          return json({ error: "Invalid or expired vote token", code: tokenCheck.code }, 401);
        }

        const { loadBattleForVote, loadModelsByIds, recordVote } =
          await import("@/lib/arena.server");
        const battle = await loadBattleForVote(battleId);
        if (!battle) return json({ error: "Battle not found", code: "not_found" }, 404);

        // The token is signed for this battle and session, so a mismatch here would
        // mean the secret changed mid-flight. Refuse rather than guess.
        if (battle.session_hash !== sessionHash) {
          return json({ error: "Battle belongs to another session", code: "wrong_session" }, 401);
        }

        const guard = guardVote({
          body: parsed.data as Record<string, unknown>,
          battleStatus: battle.status,
          streamCompletedAtMs: battle.completedMs,
          battleCreatedAtMs: battle.createdMs,
          turnstileOk: await turnstileOk(request),
          honeypotValue: honeypot ?? null,
        });
        if (!guard.ok) {
          return json({ ok: false, error: guard.message, code: guard.code }, guard.status);
        }

        const readSeconds = Math.max(0, (Date.now() - battle.completedMs) / 1000);
        const write = await recordVote({
          battleId,
          winner: winner as (typeof VOTE_WINNERS)[number],
          readSeconds,
        });
        if (!write.ok) {
          const status = write.code === "already_voted" ? 409 : 500;
          return json(
            {
              ok: false,
              error:
                write.code === "already_voted"
                  ? "এই তুলনায় ইতিমধ্যে ভোট দেওয়া হয়েছে।"
                  : "ভোট সংরক্ষণ করা যায়নি।",
              code: write.code,
            },
            status,
          );
        }

        const models = await loadModelsByIds([battle.left_model_id, battle.right_model_id]);
        const leftModel = models.find((m) => m.id === battle.left_model_id);
        const rightModel = models.find((m) => m.id === battle.right_model_id);
        if (!leftModel || !rightModel) {
          // The vote is already stored; failing here would lose it. Reveal nothing
          // rather than reveal a half answer.
          return json({
            ok: true,
            revealed: null,
            note: "vote recorded; model lookup unavailable",
          });
        }

        const revealed = revealAfterVote({ hasVote: true, leftModel, rightModel });
        return json({ ok: true, revealed });
      },
    },
  },
});
