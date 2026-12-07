/**
 * Call mode: the behaviour that keeps an agent on the phone without touching the
 * queue.
 *
 * Two things drive it and they must agree — the post-report auto-advance and the
 * Alt+Shift+N shortcut — because an agent who skips the wrong lead, or lands on one
 * that already has a pending report, is worse off than one with no shortcut at all.
 * Keeping both rules in one hook is what makes that agreement checkable.
 *
 * Extracted from DeskCommandCenter, which had grown to 1400 lines and mixed this
 * with layout, data fetching and report state.
 */
import { useEffect, useRef } from "react";
import { matchCallShortcut, pickNextEligible } from "@/lib/call-shortcuts";
import { useT } from "@/lib/i18n";
import { toast } from "sonner";
import type { Lead } from "@/lib/crm-types";

/** Fired by the call report dialog once a report is stored. */
export const REPORT_SUBMITTED_EVENT = "winstone:report-submitted";

type Options = {
  /** The current queue, in the order the agent sees it. */
  rows: Lead[];
  /** Lead currently open, so auto-advance never re-selects it. */
  selectedId: string | null;
  /** Leads already reported in this session. */
  doneIds: string[];
  setDoneIds: (update: (prev: string[]) => string[]) => void;
  setSelectedId: (id: string) => void;
  /** Off means the agent is browsing, and nothing should move under them. */
  callMode: boolean;
};

/**
 * Returns nothing: it is behaviour only. Every state change is pushed back through
 * the setters so the queue stays owned by the caller.
 */
export function useCallModeAdvance({
  rows,
  selectedId,
  doneIds,
  setDoneIds,
  setSelectedId,
  callMode,
}: Options) {
  const t = useT();

  // The listeners are installed once per mode, but they must read the *current*
  // queue. Refs carry that without re-subscribing on every keystroke.
  const rowsRef = useRef(rows);
  rowsRef.current = rows;
  const doneRef = useRef(doneIds);
  doneRef.current = doneIds;
  const selectedRef = useRef(selectedId);
  selectedRef.current = selectedId;
  // toast and translate are stable in practice, but a stale closure here would
  // speak the previous language, so they are refreshed too.
  const tRef = useRef(t);
  tRef.current = t;

  // After a report is saved: mark the lead done and open the next eligible one.
  useEffect(() => {
    if (!callMode) return;
    const onSubmitted = (e: Event) => {
      const leadId = (e as CustomEvent<{ leadId: string | null }>).detail?.leadId ?? null;
      const nextDone = leadId ? [...doneRef.current, leadId] : doneRef.current;
      setDoneIds((prev) => (leadId ? [...prev, leadId] : prev));
      const next = pickNextEligible(rowsRef.current, nextDone);
      const currentT = tRef.current;
      if (next) {
        setSelectedId(next.id);
        toast.success(currentT({ bn: `পরের লিড: ${next.name}`, en: `Next lead: ${next.name}` }));
      } else {
        toast.success(
          currentT({ bn: "এই তালিকার সব লিড শেষ!", en: "All leads in this list are done!" }),
        );
      }
    };
    window.addEventListener(REPORT_SUBMITTED_EVENT, onSubmitted);
    return () => window.removeEventListener(REPORT_SUBMITTED_EVENT, onSubmitted);
  }, [callMode, setDoneIds, setSelectedId]);

  // Alt+Shift+N uses the same selection rule. It is blocked while any dialog is
  // open, including the mandatory call report, so the shortcut can never skip a
  // report that has not been saved.
  useEffect(() => {
    if (!callMode) return;
    const onKey = (e: KeyboardEvent) => {
      if (matchCallShortcut(e) !== "next") return;
      if (document.querySelector('[role="dialog"], [role="alertdialog"]')) return;
      e.preventDefault();
      const next = pickNextEligible(rowsRef.current, doneRef.current, selectedRef.current);
      if (next) setSelectedId(next.id);
      else
        toast.message(
          tRef.current({ bn: "এই তালিকায় আর কোনো যোগ্য লিড নেই", en: "No more eligible leads" }),
        );
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [callMode, setSelectedId]);
}
