import { Link } from "@tanstack/react-router";
import {
  ArrowRight,
  BookOpen,
  CheckCircle2,
  ChevronRight,
  CircleHelp,
  Flame,
  MousePointerClick,
  PhoneCall,
  ShieldCheck,
  Smartphone,
  Sparkles,
} from "lucide-react";

import { Button } from "@/components/ui/button";
import { useT } from "@/lib/i18n";

/**
 * "Your first hour" — the answer to the one question a new sales agent actually has.
 *
 * The full walkthrough (four workspaces, thirteen steps) is written for people who
 * administer the CRM. An agent who has never used a CRM opens it, sees permissions and
 * evidence boundaries, and closes the tab. This page is four screens long and answers:
 * what do I do today, what do I press, what do I say, what do I not do.
 *
 * Says nothing that is not true of this build: the call still happens on the agent's own
 * phone SIM through the Android app, the report is mandatory, and the server — not the
 * screen — decides scores and assignments.
 */
export function FirstHourGuide() {
  // Bengali unless this reader has explicitly chosen English.
  const t = useT("bn");

  const steps = [
    {
      icon: PhoneCall,
      title: t({ bn: "১. সকালে সাইন ইন করুন", en: "1. Sign in each morning" }),
      body: t({
        bn: "ফোনে WinFlux খুলুন, নিজের অ্যাকাউন্ট দিয়ে সাইন ইন করুন, দিনের সংক্ষিপ্ত ব্রিফিংটি একবার পড়ে নিন।",
        en: "Open WinFlux on your phone, sign in with your own account, and read the day's briefing once.",
      }),
      note: t({
        bn: "ব্রিফিং মিস হলে ডেস্ক বন্ধ থাকবে — এটি ভাঙার উপায় নেই।",
        en: "The desk stays closed until the briefing is acknowledged — there is no way around it.",
      }),
    },
    {
      icon: MousePointerClick,
      title: t({ bn: "২. নিজের কাজ দেখুন", en: "2. Look at your own work" }),
      body: t({
        bn: "‘আমার কাজ’ পাতায় উপরে বড় করে লেখা থাকে আজ কার সাথে কথা বলতে হবে। রিং দেখায় আজকের কতটা শেষ।",
        en: "On My Work, the top of the screen shows who to call next and a ring shows how much of today is done.",
      }),
      note: t({
        bn: "নম্বর, শেষ কল ও গ্রাহকের আগের উত্তর এক জায়গায় দেখা যায় — আলাদা খাতায় লিখতে হয় না।",
        en: "The number, the last call and the customer's earlier answers sit together — no separate notebook.",
      }),
    },
    {
      icon: Smartphone,
      title: t({ bn: "৩. ফোনের সিম দিয়ে কল দিন", en: "3. Call from your own SIM" }),
      body: t({
        bn: "‘এখনই কল করুন’ চাপলে ফোনের ডায়ালার খুলবে। কল শেষে CRM নিজেই রিপোর্ট চাইবে — কে কী বলল, ছোট ছোট প্রশ্নে।",
        en: "Press Call now and your phone's dialler opens. When the call ends the CRM asks for the report itself, as a few short questions.",
      }),
      note: t({
        bn: "রিপোর্ট ছাড়া পরের কাজ খুলবে না — এতে করে কোনো কল হারায় না।",
        en: "The next task does not open until the report is saved, so no call is lost.",
      }),
    },
    {
      icon: CheckCircle2,
      title: t({ bn: "৪. দিনের শেষে কিছুই করতে হয় না", en: "4. Nothing to file at the end of the day" }),
      body: t({
        bn: "প্রতিটি রিপোর্ট সাথে সাথে সার্ভারে যায়। দিনশেষে আলাদা খাতা বা Excel তুলতে হয় না।",
        en: "Every report reaches the server as you save it. There is no end-of-day spreadsheet to fill in.",
      }),
      note: t({
        bn: "ইন্টারনেট না থাকলে কাজ ফোনে জমা থাকে, সংযোগ ফিরলে নিজেই সিঙ্ক হয়।",
        en: "With no internet the work waits on the phone and syncs by itself when the connection returns.",
      }),
    },
  ];

  return (
    <main id="main-content" tabIndex={-1} className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6 sm:py-12">
      <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-gold-ink">
        {t({ bn: "নতুন এজেন্টের জন্য", en: "For a new agent" })}
      </p>
      <h1 className="mt-2 text-3xl font-bold leading-tight tracking-tight text-balance sm:text-4xl">
        {t({ bn: "প্রথম এক ঘণ্টা", en: "Your first hour" })}
      </h1>
      <p className="mt-3 text-base leading-relaxed text-muted-foreground text-pretty">
        {t({
          bn: "চার ধাপ। এর বাইরে কিছু জানার দরকার নেই — বাকিটা সিস্টেম নিজে করে।",
          en: "Four steps. You do not need anything else to start — the system handles the rest.",
        })}
      </p>

      <ol className="mt-8 space-y-3">
        {steps.map(({ icon: Icon, title, body, note }) => (
          <li key={title} className="rounded-2xl border border-border bg-card p-4 shadow-lift sm:p-5">
            <div className="flex items-start gap-3">
              <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-accent text-primary">
                <Icon aria-hidden className="size-5" />
              </span>
              <div className="min-w-0">
                <h2 className="text-base font-bold leading-snug sm:text-lg">{title}</h2>
                <p className="mt-1 text-sm leading-relaxed text-foreground/90">{body}</p>
                <p className="mt-2 flex items-start gap-1.5 text-xs leading-relaxed text-muted-foreground">
                  <ShieldCheck aria-hidden className="mt-0.5 size-3.5 shrink-0" />
                  <span>{note}</span>
                </p>
              </div>
            </div>
          </li>
        ))}
      </ol>

      <section className="mt-8 rounded-2xl border border-border bg-surface-2/60 p-4 sm:p-5">
        <h2 className="flex items-center gap-2 text-base font-bold">
          <Flame aria-hidden className="size-4 text-destructive" />
          {t({ bn: "তিনটি নিয়ম", en: "Three rules" })}
        </h2>
        <ul className="mt-2 space-y-1.5 text-sm leading-relaxed text-muted-foreground">
          <li>
            {t({
              bn: "শুধু নিজের লিডে কাজ করুন — অন্যের লিড খোলা যায় না, এবং খোলার চেষ্টা লগে থাকে।",
              en: "Work only your own leads — others cannot be opened, and attempts are logged.",
            })}
          </li>
          <li>
            {t({
              bn: "যা শুনেছেন তাই লিখুন। বানানো উত্তর পরে আপনার নিজের স্কোরই কমাবে।",
              en: "Write what you heard. Invented answers only lower your own score later.",
            })}
          </li>
          <li>
            {t({
              bn: "গ্রাহক পরে কথা বলতে চাইলে সময় ও কারণ দিন — ভুলে যাওয়ার দরকার নেই।",
              en: "If the customer wants to talk later, set a time and a reason — nothing depends on memory.",
            })}
          </li>
        </ul>
      </section>

      <div className="mt-8 flex flex-col gap-2.5 sm:flex-row">
        <Button asChild size="lg" className="h-auto w-full py-3 text-base font-bold sm:w-auto sm:px-6">
          <Link to="/desk">
            {t({ bn: "আমার কাজ খুলুন", en: "Open My Work" })}
            <ChevronRight aria-hidden />
          </Link>
        </Button>
        <Button asChild variant="outline" size="lg" className="h-auto w-full py-3 sm:w-auto sm:px-5">
          <Link to="/walkthrough">
            <BookOpen aria-hidden />
            {t({ bn: "পুরো গাইড", en: "Full walkthrough" })}
          </Link>
        </Button>
      </div>

      <div className="mt-6 flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
        <Link to="/help" className="inline-flex items-center gap-1 font-semibold text-gold-ink hover:underline">
          <CircleHelp aria-hidden className="size-3.5" />
          {t({ bn: "সহায্য দরকার?", en: "Need help?" })}
        </Link>
        <Link to="/coach" className="inline-flex items-center gap-1 font-semibold text-gold-ink hover:underline">
          <Sparkles aria-hidden className="size-3.5" />
          {t({ bn: "এআই প্রশিক্ষক", en: "AI coach" })}
        </Link>
        <Link to="/" className="inline-flex items-center gap-1 hover:text-foreground">
          {t({ bn: "হোম", en: "Home" })}
          <ArrowRight aria-hidden className="size-3" />
        </Link>
      </div>
    </main>
  );
}
