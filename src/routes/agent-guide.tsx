import { createFileRoute } from "@tanstack/react-router";

import guideMarkdown from "../../docs/AGENT_GUIDE_BN.md?raw";
import { parseManual } from "@/lib/manual-source";
import { PageLoadFailure } from "@/components/crm/PageLoadFailure";

/**
 * Bengali agent guide. Built from docs/AGENT_GUIDE_BN.md with the same parser the
 * English manual uses, so the two never drift in structure. This page exists
 * because the full operations manual is English-only and 25 KB long — no use to an
 * agent who needs one answer on the floor.
 */
export const Route = createFileRoute("/agent-guide")({
  errorComponent: ({ error }) => (
    <PageLoadFailure
      what="Agent guide"
      whatBn="ব্যবহার নির্দেশিকা"
      detail={String((error as Error)?.message ?? error)}
    />
  ),
  head: () => ({
    meta: [
      { title: "ব্যবহার নির্দেশিকা — Winstone Pulse" },
      {
        name: "description",
        content:
          "এজেন্ট ও টিম লিডারের জন্য বাংলায় সংক্ষিপ্ত নির্দেশিকা — দিনের কাজ, কল রিপোর্ট, ফলো-আপ ও স্ক্রিনের বার্তার অর্থ।",
      },
      { property: "og:title", content: "ব্যবহার নির্দেশিকা — Winstone Pulse" },
      { property: "og:type", content: "article" },
      { property: "og:locale", content: "bn_BD" },
    ],
  }),
  component: AgentGuidePage,
});

const GUIDE = parseManual(guideMarkdown);

function AgentGuidePage() {
  return (
    <main lang="bn" className="mx-auto max-w-3xl px-5 py-10 print:py-0">
      <header className="border-b border-border pb-5">
        <p className="text-xs font-semibold uppercase tracking-[0.2em] text-primary">
          Winstone Pulse
        </p>
        <h1 className="mt-1 text-3xl font-bold tracking-tight">{GUIDE.title}</h1>
        <p className="mt-2 text-sm text-muted-foreground">
          সংস্করণ {GUIDE.version} · হালনাগাদ {GUIDE.updated}
        </p>
        <a
          href="/manual"
          className="mt-3 inline-block text-sm font-semibold text-primary hover:underline print:hidden"
        >
          পূর্ণ সিস্টেম ম্যানুয়াল (ইংরেজি)
        </a>
      </header>
      <nav className="mt-6 grid gap-1 text-sm sm:grid-cols-2 print:hidden">
        {GUIDE.sections.map((s) => (
          <a key={s.id} href={`#${s.id}`} className="text-muted-foreground hover:text-foreground">
            {s.title}
          </a>
        ))}
      </nav>
      {GUIDE.sections.map((s) => (
        <section key={s.id} id={s.id} className="mt-8 break-inside-avoid scroll-mt-6">
          <h2 className="text-lg font-bold">{s.title}</h2>
          {s.body.map((p, i) => (
            <p key={i} className="mt-2 text-sm leading-relaxed">
              {p}
            </p>
          ))}
        </section>
      ))}
    </main>
  );
}
