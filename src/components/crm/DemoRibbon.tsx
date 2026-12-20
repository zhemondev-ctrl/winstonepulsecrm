import { FlaskConical } from "lucide-react";

import { DEMO_MODE, DEMO_NOTICE_BN, DEMO_NOTICE_EN } from "@/lib/demo/demo-mode";
import { useLang } from "@/lib/i18n";

/**
 * The one thing a demo must never do is let someone mistake it for the real system.
 *
 * It sits bottom-left, out of the way of the phone header and of anything actionable,
 * and it is static: no dismiss button, because a dismissed banner is how a screenshot of
 * fake data ends up in a training deck six months later.
 */
export function DemoRibbon() {
  const lang = useLang();
  if (!DEMO_MODE) return null;
  return (
    <div
      role="status"
      aria-label={lang === "bn" ? DEMO_NOTICE_BN : DEMO_NOTICE_EN}
      className="pointer-events-none fixed bottom-3 left-3 z-[60] flex items-center gap-2 rounded-full bg-brand-navy px-3 py-1.5 text-[11px] font-semibold text-brand-on-navy shadow-lift ring-1 ring-brand-on-navy/20"
    >
      <FlaskConical className="size-3.5" aria-hidden />
      <span>{lang === "bn" ? DEMO_NOTICE_BN : DEMO_NOTICE_EN}</span>
    </div>
  );
}
