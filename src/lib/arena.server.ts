/**
 * Arena server engine (server-only).
 *
 * Every function here assumes the caller has already been authorised. The HTTP
 * routes in src/routes/api/public/arena/* do the gating; this file does the work.
 *
 * The blind guarantee is enforced HERE, not in the UI:
 *   - `toClientBattle()` is the only shape that ever leaves the server while a
 *     battle is unvoted, and it carries slots, not model names.
 *   - model_left_id / model_right_id are read only by the vote path, after the vote
 *     row exists.
 *
 * Failure policy: if either stream fails, the battle is marked `failed` and voting
 * is refused. A half-answer vote is worse than no vote — it silently corrupts the
 * rating of both models.
 */

import { createHash } from "node:crypto";

import { mintVoteToken } from "@/lib/arena-guard";
import { styleScore } from "@/lib/arena-rating";
import type { ArenaModel, VoteWinner } from "@/lib/arena-guard";

export type BattleRow = {
  id: string;
  session_hash: string;
  category: string;
  prompt: string;
  left_model_id: string;
  right_model_id: string;
  status: "streaming" | "ready_to_vote" | "voted" | "failed";
  created_at: string;
  completed_at: string | null;
};

const VOTE_SECRET_ENV = "ARENA_VOTE_SECRET";

/** Fails loudly rather than signing with a default that would be public knowledge. */
function voteSecret(): string {
  const secret = process.env[VOTE_SECRET_ENV];
  if (!secret || secret.length < 32) {
    throw new Error(`${VOTE_SECRET_ENV} must be set to at least 32 characters`);
  }
  return secret;
}

/**
 * Stable session fingerprint. Not reversible to an IP: it is a salted hash, and the
 * salt is per-deployment. This is the only identity the arena stores.
 */
export function sessionFingerprint(params: {
  ip: string | null;
  userAgent: string | null;
  sessionId: string | null;
}): string {
  const salt = process.env["ARENA_FINGERPRINT_SALT"] ?? process.env[VOTE_SECRET_ENV] ?? "arena";
  const raw = `${params.ip ?? "unknown"}|${params.userAgent ?? "unknown"}|${params.sessionId ?? "anon"}`;
  return createHash("sha256").update(`${salt}:${raw}`).digest("hex").slice(0, 32);
}

/** Loads the active model pool. */
export async function loadArenaModels(): Promise<ArenaModel[]> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { data, error } = await supabaseAdmin
    .from("arena_models")
    .select("id, display_name, provider, endpoint_model_id, weight")
    .eq("is_active", true);
  if (error) throw new Error(`Arena models unavailable: ${error.message}`);
  return (data ?? []).map((row) => ({
    id: row.id,
    displayName: row.display_name,
    provider: row.provider,
    endpointModelId: row.endpoint_model_id,
    weight: Number(row.weight),
  }));
}

/**
 * Creates a battle row and returns its id. Both model ids are stored, but the
 * caller (the HTTP route) must not pass them to the client.
 */
export async function createBattle(params: {
  sessionHash: string;
  category: string;
  prompt: string;
  leftModelId: string;
  rightModelId: string;
}): Promise<string> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { data, error } = await supabaseAdmin
    .from("arena_battles")
    .insert({
      session_hash: params.sessionHash,
      category: params.category,
      prompt: params.prompt,
      left_model_id: params.leftModelId,
      right_model_id: params.rightModelId,
      status: "streaming",
    })
    .select("id")
    .single();
  if (error || !data) throw new Error(`Battle could not be created: ${error?.message ?? "no row"}`);
  return data.id;
}

export type StreamOutcome =
  { ok: true; text: string; latencyMs: number } | { ok: false; reason: string };

const GATEWAY_TIMEOUT_MS = 90_000;

/**
 * Streams one model through the configured OpenAI-compatible gateway.
 *
 * Reads the upstream body as a stream rather than buffering, so the first token
 * reaches the browser at roughly the same time it left the provider. A non-200, an
 * empty body, or an abort all become `{ ok: false }` instead of throwing into the
 * SSE writer.
 */
export async function streamModel(params: {
  model: ArenaModel;
  prompt: string;
  signal: AbortSignal;
  onDelta: (delta: string) => void;
}): Promise<StreamOutcome> {
  const base = process.env["ARENA_LLM_BASE_URL"];
  const key = process.env["ARENA_LLM_API_KEY"];
  if (!base || !key) return { ok: false, reason: "gateway_not_configured" };

  const startedAt = Date.now();
  const timeout = AbortSignal.timeout(GATEWAY_TIMEOUT_MS);
  const signal = AbortSignal.any([params.signal, timeout]);

  let response: Response;
  try {
    response = await fetch(`${base.replace(/\/$/, "")}/chat/completions`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${key}` },
      body: JSON.stringify({
        model: params.model.endpointModelId,
        messages: [{ role: "user", content: params.prompt }],
        stream: true,
      }),
      signal,
    });
  } catch {
    return { ok: false, reason: "network_error" };
  }

  if (!response.ok || !response.body) return { ok: false, reason: `http_${response.status}` };

  const reader = response.body.getReader();
  const decoder = new TextDecoder();
  let buffer = "";
  let text = "";

  try {
    for (;;) {
      const { value, done } = await reader.read();
      if (done) break;
      // Buffering matters: a chunk can split a JSON object or a data: line in half,
      // which is how naive SSE parsers lose tokens or throw.
      buffer += decoder.decode(value, { stream: true });
      const lines = buffer.split("\n");
      buffer = lines.pop() ?? "";
      for (const line of lines) {
        const trimmed = line.trim();
        if (!trimmed.startsWith("data:")) continue;
        const payload = trimmed.slice(5).trim();
        if (payload === "[DONE]") continue;
        try {
          const json = JSON.parse(payload) as { choices?: { delta?: { content?: string } }[] };
          const delta = json.choices?.[0]?.delta?.content ?? "";
          if (delta) {
            text += delta;
            params.onDelta(delta);
          }
        } catch {
          // A keep-alive or a partial object: not an error worth failing the battle.
        }
      }
    }
  } catch {
    return { ok: false, reason: "stream_interrupted" };
  }

  if (!text.trim()) return { ok: false, reason: "empty_response" };
  return { ok: true, text, latencyMs: Date.now() - startedAt };
}

/** Marks a battle finished and stores both answers plus their style scores. */
export async function finishBattle(params: {
  battleId: string;
  leftText: string;
  rightText: string;
  leftLatencyMs: number;
  rightLatencyMs: number;
}): Promise<void> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { error } = await supabaseAdmin
    .from("arena_battles")
    .update({
      response_left: params.leftText,
      response_right: params.rightText,
      latency_left_ms: params.leftLatencyMs,
      latency_right_ms: params.rightLatencyMs,
      // Frozen now: a later edit of the text cannot move a published score.
      style_left: styleScore(params.leftText),
      style_right: styleScore(params.rightText),
      status: "ready_to_vote",
      completed_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .eq("id", params.battleId);
  if (error) throw new Error(`Battle could not be completed: ${error.message}`);
}

export async function failBattle(battleId: string, reason: string): Promise<void> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  await supabaseAdmin
    .from("arena_battles")
    .update({ status: "failed", updated_at: new Date().toISOString() })
    .eq("id", battleId);
  console.warn(`[arena] battle ${battleId} failed: ${reason}`);
}

export function makeVoteToken(battleId: string, sessionHash: string): string {
  return mintVoteToken(voteSecret(), { battleId, sessionHash });
}

/** Battle metadata for the vote gate. Contains model ids — server-side only. */
export async function loadBattleForVote(
  battleId: string,
): Promise<(BattleRow & { completedMs: number; createdMs: number }) | null> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { data, error } = await supabaseAdmin
    .from("arena_battles")
    .select(
      "id, session_hash, category, prompt, left_model_id, right_model_id, status, created_at, completed_at",
    )
    .eq("id", battleId)
    .maybeSingle();
  if (error || !data) return null;
  return {
    ...(data as BattleRow),
    createdMs: new Date(data.created_at).getTime(),
    completedMs: new Date(data.completed_at ?? data.created_at).getTime(),
  };
}

export async function hasVote(battleId: string): Promise<boolean> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { data } = await supabaseAdmin
    .from("arena_votes")
    .select("battle_id")
    .eq("battle_id", battleId)
    .maybeSingle();
  return Boolean(data);
}

/**
 * Records the vote and flips the battle to `voted` in one step.
 *
 * The insert is the duplicate guard: battle_id is the primary key, so a second vote
 * cannot land even if two requests race. The status update only runs if the insert
 * succeeded, otherwise a duplicate would still mark the battle as voted.
 */
export async function recordVote(params: {
  battleId: string;
  winner: VoteWinner;
  readSeconds: number | null;
}): Promise<{ ok: true } | { ok: false; code: "already_voted" | "write_failed" }> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { error } = await supabaseAdmin.from("arena_votes").insert({
    battle_id: params.battleId,
    winner: params.winner,
    read_seconds: params.readSeconds,
  });
  if (error) {
    // 23505 = unique_violation
    if (error.code === "23505") return { ok: false, code: "already_voted" };
    return { ok: false, code: "write_failed" };
  }
  await supabaseAdmin
    .from("arena_battles")
    .update({ status: "voted", updated_at: new Date().toISOString() })
    .eq("id", params.battleId);
  return { ok: true };
}

/** Model rows for the two ids on a battle, for the post-vote reveal. */
export async function loadModelsByIds(ids: readonly string[]): Promise<ArenaModel[]> {
  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { data } = await supabaseAdmin
    .from("arena_models")
    .select("id, display_name, provider, endpoint_model_id, weight")
    .in("id", [...ids]);
  return (data ?? []).map((row) => ({
    id: row.id,
    displayName: row.display_name,
    provider: row.provider,
    endpointModelId: row.endpoint_model_id,
    weight: Number(row.weight),
  }));
}

// ---------------------------------------------------------------------------
// Client-facing shapes. The blind guarantee lives in these two functions.
// ---------------------------------------------------------------------------

export type ClientBattle = {
  battleId: string;
  /** Slots only. Never a model name, provider or endpoint id. */
  slots: ["left", "right"];
  category: string;
  prompt: string;
};

/** The ONLY battle shape that may be sent while the battle is unvoted. */
export function toClientBattle(row: Pick<BattleRow, "id" | "category" | "prompt">): ClientBattle {
  return {
    battleId: row.id,
    slots: ["left", "right"],
    category: row.category,
    prompt: row.prompt,
  };
}
