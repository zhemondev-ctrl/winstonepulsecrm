import { createFileRoute } from "@tanstack/react-router";
import { useMutation, useQuery } from "@tanstack/react-query";
import { Check, Eye, Loader2, RotateCcw, Send, Sparkles } from "lucide-react";
import { useCallback, useRef, useState } from "react";

import { AppShell } from "@/components/crm/AppShell";
import { PageLoadFailure } from "@/components/crm/PageLoadFailure";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { useAdminToken } from "@/lib/local-session";

export const Route = createFileRoute("/arena")({
  errorComponent: ({ error }) => (
    <PageLoadFailure
      what="Model arena"
      whatBn="মডেল এরিনা"
      detail={String((error as Error)?.message ?? error)}
    />
  ),
  head: () => ({
    meta: [
      { title: "মডেল এরিনা — Winstone Pulse" },
      {
        name: "description",
        content:
          "দুটি অজ্ঞাত মডেলের উত্তর পাশাপাশি দেখুন, ভোট দিন, তারপর নাম জানুন। বাংলা, কোডিং ও সাধারণ ক্যাটাগরিতে আলাদা লিডারবোর্ড।",
      },
      { name: "robots", content: "noindex" },
    ],
  }),
  component: ArenaPage,
});

type Winner = "left" | "right" | "tie" | "both_bad";
type Category = "bengali" | "coding" | "general";
type Phase = "idle" | "streaming" | "ready" | "voted" | "failed";
type Revealed = {
  left: { displayName: string; provider: string };
  right: { displayName: string; provider: string };
};

const CATEGORY_LABEL: Record<Category, { bn: string; en: string }> = {
  bengali: { bn: "বাংলা", en: "Bengali" },
  coding: { bn: "কোডিং", en: "Coding" },
  general: { bn: "সাধারণ", en: "General" },
};

const WINNER_LABEL: { id: Winner; bn: string }[] = [
  { id: "left", bn: "বাম দিক ভালো" },
  { id: "right", bn: "ডান দিক ভালো" },
  { id: "tie", bn: "দুটোই সমান" },
  { id: "both_bad", bn: "দুটোই দুর্বল" },
];

function ArenaPage() {
  const adminToken = useAdminToken();
  const [prompt, setPrompt] = useState("");
  const [category, setCategory] = useState<Category>("bengali");
  const [left, setLeft] = useState("");
  const [right, setRight] = useState("");
  const [phase, setPhase] = useState<Phase>("idle");
  const [battleId, setBattleId] = useState<string | null>(null);
  const [voteToken, setVoteToken] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [chosen, setChosen] = useState<Winner | null>(null);
  const [revealed, setRevealed] = useState<Revealed | null>(null);
  const [readyAt, setReadyAt] = useState<number | null>(null);
  // Hidden field: a person never fills it, a script usually does.
  const [honeypot, setHoneypot] = useState("");
  const abortRef = useRef<AbortController | null>(null);

  const leaderboard = useQuery({
    queryKey: ["arena-leaderboard"],
    queryFn: async () => {
      const response = await fetch("/api/public/arena/leaderboard?category=all");
      if (!response.ok) throw new Error("লিডারবোর্ড আসছে না");
      return (await response.json()) as {
        computedAt: string | null;
        note: string | null;
        rows: {
          modelId: string;
          displayName: string;
          provider: string;
          elo: number;
          ciLower: number;
          ciUpper: number;
          battles: number;
          winRatePct: number;
          provisional: boolean;
        }[];
      };
    },
    staleTime: 60_000,
  });

  const reset = useCallback(() => {
    abortRef.current?.abort();
    abortRef.current = null;
    setLeft("");
    setRight("");
    setPhase("idle");
    setBattleId(null);
    setVoteToken(null);
    setError(null);
    setChosen(null);
    setRevealed(null);
    setReadyAt(null);
  }, []);

  const vote = useMutation({
    mutationFn: async (winner: Winner) => {
      if (!battleId || !voteToken) throw new Error("তুলনা এখনো প্রস্তুত নয়");
      const response = await fetch("/api/public/arena/vote", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          ...(adminToken ? { "x-admin-token": adminToken } : {}),
        },
        body: JSON.stringify({ battleId, voteToken, winner, honeypot }),
      });
      const payload = (await response.json()) as {
        ok?: boolean;
        error?: string;
        revealed?: Revealed | null;
      };
      if (!response.ok || !payload.ok) throw new Error(payload.error ?? "ভোট সংরক্ষণ ব্যর্থ");
      return payload;
    },
    onSuccess: (payload, winner) => {
      setChosen(winner);
      setPhase("voted");
      if (payload.revealed) setRevealed(payload.revealed);
      void leaderboard.refetch();
    },
    onError: (mutationError: Error) => setError(mutationError.message),
  });

  async function start() {
    if (!prompt.trim() || phase === "streaming") return;
    reset();
    setPhase("streaming");
    const abort = new AbortController();
    abortRef.current = abort;

    try {
      const response = await fetch("/api/public/arena/battle", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          ...(adminToken ? { "x-admin-token": adminToken } : {}),
        },
        body: JSON.stringify({ prompt: prompt.trim(), category }),
        signal: abort.signal,
      });

      if (!response.ok) {
        const payload = (await response.json().catch(() => ({}))) as { error?: string };
        throw new Error(payload.error ?? "তুলনা শুরু করা যায়নি");
      }
      if (!response.body) throw new Error("স্ট্রিমিং সংযোগ পাওয়া যায়নি");

      const reader = response.body.getReader();
      const decoder = new TextDecoder();
      let buffer = "";

      for (;;) {
        const { value, done } = await reader.read();
        if (done) break;
        // Same buffering rule as the server: an SSE frame can arrive in two reads.
        buffer += decoder.decode(value, { stream: true });
        const frames = buffer.split("\n\n");
        buffer = frames.pop() ?? "";
        for (const frame of frames) {
          const line = frame.split("\n").find((l) => l.startsWith("data:"));
          if (!line) continue;
          const event = JSON.parse(line.slice(5).trim()) as {
            type: string;
            slot?: "left" | "right";
            delta?: string;
            battleId?: string;
            voteToken?: string;
            message?: string;
          };
          if (event.type === "init" && event.battleId) setBattleId(event.battleId);
          if (event.type === "chunk") {
            if (event.slot === "left") setLeft((prev) => prev + (event.delta ?? ""));
            if (event.slot === "right") setRight((prev) => prev + (event.delta ?? ""));
          }
          if (event.type === "ready" && event.voteToken) {
            setVoteToken(event.voteToken);
            setReadyAt(Date.now());
            setPhase("ready");
          }
          if (event.type === "error") {
            setError(event.message ?? "তুলনা বাতিল হয়েছে");
            setPhase("failed");
          }
        }
      }
    } catch (caught) {
      if ((caught as Error).name === "AbortError") return;
      setError((caught as Error).message);
      setPhase("failed");
    }
  }

  const readable = readyAt !== null && Date.now() - readyAt > 1500;

  return (
    <AppShell>
      <div className="mx-auto w-full max-w-6xl space-y-5">
        <header className="space-y-1">
          <h1 className="flex items-center gap-2 text-2xl font-bold tracking-tight">
            <Sparkles className="size-6" aria-hidden /> মডেল এরিনা
          </h1>
          <p className="text-sm text-muted-foreground">
            দুটি অজ্ঞাত মডেল পাশাপাশি উত্তর দেবে। ভোট দেওয়ার পরেই নাম দেখা যাবে — তাই ব্র্যান্ড-পক্ষপাত কাজ
            করে না।
          </p>
        </header>

        <Card className="space-y-3 p-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap gap-1.5" role="group" aria-label="ক্যাটাগরি">
              {(Object.keys(CATEGORY_LABEL) as Category[]).map((key) => (
                <Button
                  key={key}
                  type="button"
                  size="sm"
                  variant={category === key ? "default" : "outline"}
                  aria-pressed={category === key}
                  onClick={() => setCategory(key)}
                >
                  {CATEGORY_LABEL[key].bn}
                </Button>
              ))}
            </div>
            {phase === "voted" ? (
              <Button type="button" size="sm" variant="outline" onClick={reset}>
                <RotateCcw className="size-4" /> নতুন তুলনা
              </Button>
            ) : null}
          </div>

          <label className="block">
            <span className="text-xs font-semibold">প্রশ্ন বা নির্দেশনা</span>
            <textarea
              value={prompt}
              onChange={(event) => setPrompt(event.target.value)}
              rows={3}
              disabled={phase === "streaming"}
              placeholder="যেমন: একজন ক্রেতা বলছেন বাজেট কম, কিন্তু সাইট দেখতে চান — কোন যুক্তিতে এগোবেন?"
              className="mt-1 w-full rounded-lg border border-border bg-background p-3 text-sm outline-none focus-visible:ring-2 focus-visible:ring-ring"
            />
          </label>

          {/* Honeypot: hidden from people and from assistive tech. */}
          <input
            type="text"
            value={honeypot}
            onChange={(event) => setHoneypot(event.target.value)}
            tabIndex={-1}
            aria-hidden="true"
            autoComplete="off"
            className="hidden"
            name="company_fax"
          />

          <div className="flex items-center justify-between gap-2">
            <p className="text-xs text-muted-foreground">
              {category === "bengali"
                ? "বাংলা ভাষার উত্তরেই এই ক্যাটাগরির র‌্যাঙ্কিং হয়।"
                : "প্রতি ভোট লিডারবোর্ডে যোগ হবে, তবে স্কোর শুধু রাতের জবে হিসাব হয়।"}
            </p>
            <Button
              type="button"
              onClick={start}
              disabled={phase === "streaming" || !prompt.trim()}
            >
              {phase === "streaming" ? (
                <>
                  <Loader2 className="size-4 animate-spin" /> উত্তর আসছে…
                </>
              ) : (
                <>
                  <Send className="size-4" /> তুলনা শুরু করুন
                </>
              )}
            </Button>
          </div>
        </Card>

        {error ? (
          <p
            role="alert"
            className="rounded-lg border border-destructive/40 bg-destructive/10 p-3 text-sm"
          >
            {error}
          </p>
        ) : null}

        <div className="grid gap-4 md:grid-cols-2">
          {(["left", "right"] as const).map((side) => (
            <Card key={side} className="flex min-h-[240px] flex-col p-4">
              <div className="mb-2 flex items-center justify-between gap-2 border-b border-border pb-2">
                <span className="text-xs font-bold uppercase tracking-wide text-muted-foreground">
                  {side === "left" ? "মডেল A" : "মডেল B"}
                </span>
                {revealed ? (
                  <Badge variant="secondary">
                    <Eye className="mr-1 size-3" aria-hidden />
                    {revealed[side].displayName} · {revealed[side].provider}
                  </Badge>
                ) : (
                  <Badge variant="outline">নাম গোপন</Badge>
                )}
              </div>
              <div className="whitespace-pre-wrap text-sm leading-relaxed">
                {(side === "left" ? left : right) ||
                  (phase === "streaming" ? "অপেক্ষা করুন…" : "উত্তর এখানে দেখা যাবে।")}
              </div>
            </Card>
          ))}
        </div>

        {phase === "ready" || phase === "voted" ? (
          <Card className="space-y-2 p-3">
            <p className="text-center text-xs text-muted-foreground">
              {phase === "voted"
                ? "ভোট সংরক্ষিত হয়েছে।"
                : readable
                  ? "কোন উত্তরটি ভালো?"
                  : "উত্তরটি পড়ে নিন — একটু পরেই ভোট দেওয়া যাবে।"}
            </p>
            <div className="flex flex-wrap items-center justify-center gap-2">
              {WINNER_LABEL.map((option) => (
                <Button
                  key={option.id}
                  type="button"
                  size="sm"
                  disabled={phase === "voted" || !readable}
                  variant={chosen === option.id ? "default" : "outline"}
                  onClick={() => vote.mutate(option.id)}
                >
                  {chosen === option.id ? <Check className="size-4" /> : null}
                  {option.bn}
                </Button>
              ))}
            </div>
          </Card>
        ) : null}

        <Card className="space-y-3 p-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2 className="text-sm font-bold tracking-tight">লিডারবোর্ড (সব ক্যাটাগরি)</h2>
            <span className="text-xs text-muted-foreground">
              {leaderboard.data?.computedAt
                ? `হিসাব হয়েছে ${new Date(leaderboard.data.computedAt).toLocaleString("en-GB", {
                    timeZone: "Asia/Dhaka",
                    dateStyle: "medium",
                    timeStyle: "short",
                  })}`
                : "এখনো হিসাব হয়নি"}
            </span>
          </div>

          {leaderboard.isLoading ? (
            <p className="text-sm text-muted-foreground">লোড হচ্ছে…</p>
          ) : leaderboard.error ? (
            <p className="text-sm text-muted-foreground">লিডারবোর্ড এখন পাওয়া যাচ্ছে না।</p>
          ) : (leaderboard.data?.rows.length ?? 0) === 0 ? (
            <p className="rounded-lg border border-dashed border-border p-4 text-center text-sm text-muted-foreground">
              এখনো কোনো স্কোর নেই। কয়েকটি তুলনা করে ভোট দিন — রাতের জব স্কোর হিসাব করবে।
            </p>
          ) : (
            <>
              {leaderboard.data?.note ? (
                <p className="rounded-md border border-warning/40 bg-warning/10 p-2 text-xs">
                  {leaderboard.data.note}
                </p>
              ) : null}
              <div className="table-scroll">
                <table className="w-full min-w-[640px] text-sm">
                  <thead className="bg-surface-2 text-left text-xs uppercase tracking-wide text-muted-foreground">
                    <tr>
                      <th className="px-3 py-2">#</th>
                      <th className="px-3 py-2">মডেল</th>
                      <th className="px-3 py-2 text-right">স্কোর</th>
                      <th className="px-3 py-2 text-right">৯৫% সীমা</th>
                      <th className="px-3 py-2 text-right">জয়ের হার</th>
                      <th className="px-3 py-2 text-right">ব্যাটল</th>
                    </tr>
                  </thead>
                  <tbody className="zebra">
                    {leaderboard.data?.rows.map((row, index) => (
                      <tr key={row.modelId}>
                        <td className="px-3 py-2 tabular-nums text-muted-foreground">
                          {index + 1}
                        </td>
                        <td className="px-3 py-2">
                          <span className="font-semibold">{row.displayName}</span>
                          <span className="ml-2 rounded bg-muted px-1.5 py-0.5 text-[11px] text-muted-foreground">
                            {row.provider}
                          </span>
                          {row.provisional ? (
                            <span className="ml-2 rounded bg-warning/15 px-1.5 py-0.5 text-[11px] font-medium">
                              প্রাথমিক
                            </span>
                          ) : null}
                        </td>
                        <td className="px-3 py-2 text-right font-bold tabular-nums">{row.elo}</td>
                        <td className="px-3 py-2 text-right text-xs tabular-nums text-muted-foreground">
                          {row.ciLower} – {row.ciUpper}
                        </td>
                        <td className="px-3 py-2 text-right tabular-nums">{row.winRatePct}%</td>
                        <td className="px-3 py-2 text-right tabular-nums text-muted-foreground">
                          {row.battles}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <p className="text-[11px] text-muted-foreground">
                স্কোর হলো <strong>পছন্দের</strong> মাপকাঠি, সঠিকতার নয়। আত্মবিশ্বাসী কিন্তু ভুল উত্তর সতর্ক
                কিন্তু সঠিক উত্তরকে হারাতে পারে। তাই ২–৩টি মডেল বাছাই করে তারপর লেবেল করা সঠিক উত্তরে
                যাচাই করুন।
              </p>
            </>
          )}
        </Card>
      </div>
    </AppShell>
  );
}
