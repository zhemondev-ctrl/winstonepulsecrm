import { createFileRoute } from "@tanstack/react-router";
import { z } from "zod";

import { pickBlindPair } from "@/lib/arena-guard";

/**
 * Blind battle stream.
 *
 * POST /api/public/arena/battle
 * Body: { prompt, category?, sessionId? }
 * Returns: text/event-stream of {type:"init"|"chunk"|"ready"|"error"}
 *
 * The model identities never leave the server while the battle is unvoted. The
 * only thing the browser learns is a battle id and two slots.
 *
 * Access: signed-in CRM account OR a valid master PIN. The arena calls paid model
 * endpoints, so it must not be open to anonymous traffic — that is also why the
 * per-session quota exists as a second wall.
 */
const Body = z.object({
  prompt: z.string().min(2).max(8000),
  category: z.enum(["general", "bengali", "coding"]).default("bengali"),
  sessionId: z.string().trim().max(80).optional(),
});

const CATEGORIES = ["general", "bengali", "coding"] as const;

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

export const Route = createFileRoute("/api/public/arena/battle")({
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
        const { prompt, category, sessionId } = parsed.data;

        if (!CATEGORIES.includes(category)) return json({ error: "Unknown category" }, 400);

        const { checkRateLimit, ARENA_RATE_LIMITS } = await import("@/lib/arena-guard");
        const sessionHash = sessionFingerprint({
          ip: clientIp(request),
          userAgent: request.headers.get("user-agent"),
          sessionId: sessionId ?? caller.userId,
        });

        // Quota is enforced per session fingerprint in process memory. On a
        // multi-instance deployment this must move to Redis or a DB counter; the
        // limitation is documented rather than hidden.
        const { arenaRateStore } = await import("@/lib/arena-rate-store.server");
        const minute = arenaRateStore.hit(
          `battle:min:${sessionHash}`,
          ARENA_RATE_LIMITS.battlePerMinute,
          Date.now(),
        );
        if (!minute.allowed) {
          return new Response(JSON.stringify({ error: "Too many battles", code: "rate_limited" }), {
            status: 429,
            headers: {
              "Content-Type": "application/json",
              "Retry-After": String(minute.retryAfterSec),
            },
          });
        }
        const day = arenaRateStore.hit(
          `battle:day:${sessionHash}`,
          ARENA_RATE_LIMITS.battlePerDay,
          Date.now(),
        );
        if (!day.allowed) {
          return new Response(
            JSON.stringify({ error: "Daily battle limit reached", code: "rate_limited" }),
            {
              status: 429,
              headers: {
                "Content-Type": "application/json",
                "Retry-After": String(day.retryAfterSec),
              },
            },
          );
        }

        const {
          createBattle,
          failBattle,
          finishBattle,
          loadArenaModels,
          makeVoteToken,
          streamModel,
        } = await import("@/lib/arena.server");

        let models: Awaited<ReturnType<typeof loadArenaModels>>;
        try {
          models = await loadArenaModels();
        } catch {
          return json({ error: "Arena is not configured", code: "no_models" }, 503);
        }

        let pair: [(typeof models)[number], (typeof models)[number]];
        try {
          pair = pickBlindPair(models);
        } catch {
          return json({ error: "At least two active models are required", code: "no_models" }, 503);
        }
        const [leftModel, rightModel] = pair;

        const battleId = await createBattle({
          sessionHash,
          category,
          prompt,
          leftModelId: leftModel.id,
          rightModelId: rightModel.id,
        });

        const encoder = new TextEncoder();
        const abort = new AbortController();

        const stream = new ReadableStream<Uint8Array>({
          async start(controller) {
            let closed = false;
            const send = (payload: Record<string, unknown>) => {
              if (closed) return;
              try {
                controller.enqueue(encoder.encode(`data: ${JSON.stringify(payload)}\n\n`));
              } catch {
                closed = true;
              }
            };

            send({ type: "init", battleId, category, slots: ["left", "right"] });

            try {
              const [left, right] = await Promise.all([
                streamModel({
                  model: leftModel,
                  prompt,
                  signal: abort.signal,
                  onDelta: (delta) => send({ type: "chunk", slot: "left", delta }),
                }),
                streamModel({
                  model: rightModel,
                  prompt,
                  signal: abort.signal,
                  onDelta: (delta) => send({ type: "chunk", slot: "right", delta }),
                }),
              ]);

              if (!left.ok || !right.ok) {
                await failBattle(
                  battleId,
                  `${left.ok ? "" : left.reason}/${right.ok ? "" : right.reason}`,
                );
                send({
                  type: "error",
                  code: "stream_failed",
                  message:
                    "একটি মডেলের উত্তর সম্পূর্ণ হয়নি, তাই এই তুলনাটি বাতিল করা হলো — অর্ধেক উত্তর দেখে ভোট নিলে র‌্যাঙ্কিং নষ্ট হয়।",
                });
                return;
              }

              await finishBattle({
                battleId,
                leftText: left.text,
                rightText: right.text,
                leftLatencyMs: left.latencyMs,
                rightLatencyMs: right.latencyMs,
              });

              send({ type: "ready", battleId, voteToken: makeVoteToken(battleId, sessionHash) });
            } catch (error) {
              await failBattle(battleId, String((error as Error)?.message ?? error));
              send({
                type: "error",
                code: "battle_failed",
                message: "তুলনা সম্পন্ন করা যায়নি। আবার চেষ্টা করুন।",
              });
            } finally {
              closed = true;
              try {
                controller.close();
              } catch {
                /* already closed by the client */
              }
            }
          },
          cancel() {
            abort.abort();
          },
        });

        return new Response(stream, {
          status: 200,
          headers: {
            "Content-Type": "text/event-stream; charset=utf-8",
            "Cache-Control": "no-cache, no-transform",
            Connection: "keep-alive",
            "X-Accel-Buffering": "no",
          },
        });
      },
    },
  },
});
