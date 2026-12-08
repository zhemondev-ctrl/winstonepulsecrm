import { Link, useRouter } from "@tanstack/react-router";
import { RefreshCw, ShieldCheck } from "lucide-react";

import { Button } from "@/components/ui/button";

/**
 * Standard in-page failure for a single screen.
 *
 * The root boundary (__root.tsx) already catches everything, but it replaces the
 * whole page — including the sidebar the agent navigates with. It also says
 * "this page didn't load", which leaves the one question an agent actually has
 * unanswered: *is the work I already saved still there?*
 *
 * This component answers that, in both languages, and stays inside the shell so
 * the rest of the CRM keeps working. It never prints a stack trace or an internal
 * table name; the technical detail goes to the console for IT instead.
 */
export function PageLoadFailure({
  what,
  whatBn,
  detail,
}: {
  /** English name of the screen, e.g. "Call records". */
  what: string;
  /** Bangla name of the same screen. */
  whatBn: string;
  /** Optional technical hint, shown only to help IT (kept short). */
  detail?: string;
}) {
  const router = useRouter();
  return (
    <div className="mx-auto flex max-w-md flex-col items-center gap-4 rounded-2xl border border-border bg-card px-6 py-12 text-center">
      <span className="grid size-14 place-items-center rounded-full bg-warning/15 text-warning">
        <ShieldCheck className="size-7" aria-hidden />
      </span>
      <div>
        <h1 className="text-xl font-bold tracking-tight">{whatBn} এই মুহূর্তে লোড হয়নি</h1>
        <p className="mt-1 text-sm text-muted-foreground">{what} could not load right now.</p>
      </div>
      <p className="text-sm text-foreground">
        <strong>আপনার সংরক্ষিত কাজ অক্ষত আছে।</strong> শুধু এই পাতাটি খোলা যায়নি — বাকি CRM আগের মতোই
        কাজ করছে। একটু পরে আবার চেষ্টা করুন।
      </p>
      <div className="flex flex-wrap justify-center gap-2">
        <Button onClick={() => void router.invalidate()}>
          <RefreshCw className="size-4" aria-hidden /> আবার চেষ্টা করুন
        </Button>
        <Button variant="secondary" asChild>
          <Link to="/desk">আমার ডেস্কে ফিরুন</Link>
        </Button>
      </div>
      {detail ? (
        <details className="w-full text-left">
          <summary className="cursor-pointer text-xs text-muted-foreground">
            আইটি-র জন্য বিস্তারিত
          </summary>
          <p className="mt-1 break-words font-mono text-xs text-muted-foreground">{detail}</p>
        </details>
      ) : null}
    </div>
  );
}
