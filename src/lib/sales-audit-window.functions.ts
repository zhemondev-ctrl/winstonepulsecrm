import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";
import { auditWindow, type ReportEvidence, type AssignmentEvidence, type FollowEvidence, type VisitEvidence } from "@/lib/sales-audit-window";

const date = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const input = z.object({ adminToken: z.string().nullable().optional(), from: date, to: date });
function dateMs(value: string) {
  const t = Date.parse(value + "T00:00:00Z");
  if (!Number.isFinite(t) || new Date(t).toISOString().slice(0, 10) !== value) throw new Error("Invalid calendar day");
  return t;
}

/** Read-only, authority-only. No customer names, phone numbers or note text returned. */
export const getSalesAuditWindow = createServerFn({ method: "POST" })
  .validator((v: unknown) => input.parse(v))
  .handler(async ({ data }) => {
    const { resolveCaller } = await import("@/lib/access.server");
    const caller = await resolveCaller(data.adminToken ?? null);
    if (caller.scope !== "authority") throw new Error("Executive HQ or IT access required");
    const { dhakaDate, dhakaDayBounds } = await import("@/lib/accountability");
    const { activeAgents } = await import("@/lib/lead-pool.server");
    const { pageAllParallel } = await import("@/lib/page-all");
    const { supabaseAdmin: db } = await import("@/integrations/supabase/client.server");
    const fromMs = dateMs(data.from), toMs = dateMs(data.to);
    if (fromMs > toMs || toMs - fromMs >= 30 * 86400000 || data.to > dhakaDate(0)) throw new Error("Select a valid window of up to 30 Dhaka calendar days");
    const { start } = dhakaDayBounds(data.from);
    const endExclusive = new Date(dateMs(data.to) + 86400000 - 6 * 3600000).toISOString();
    const snapshot = Date.now();
    const [reports, assignments, followups, visits, roster] = await Promise.all([
      pageAllParallel<ReportEvidence>((a,b) => db.from("call_reports").select("id,agent_id,lead_id,category,summary,note,duration_seconds,device_reported_duration_seconds,submitted_at")
        .eq("status","submitted").gte("submitted_at",start).lt("submitted_at",endExclusive).order("id").range(a,b)),
      pageAllParallel<AssignmentEvidence>((a,b) => db.from("lead_daily_assignment_ledger").select("agent_id,lead_id,work_date")
        .gte("work_date",data.from).lte("work_date",data.to).order("work_date").order("agent_id").order("lead_id").range(a,b)),
      pageAllParallel<FollowEvidence>((a,b) => db.from("follow_up_events").select("id,agent_id,lead_id,status,scheduled_at,completed_at")
        .gte("scheduled_at",start).lt("scheduled_at",endExclusive).order("id").range(a,b)),
      pageAllParallel<VisitEvidence>((a,b) => db.from("site_visits").select("id,agent_id,lead_id,status")
        .gte("visit_at",start).lt("visit_at",endExclusive).order("id").range(a,b)),
      activeAgents(),
    ]);
    if (reports.error || assignments.error || followups.error || visits.error) throw new Error("Audit evidence unavailable. No partial totals displayed.");
    if ([reports, assignments, followups, visits].some(result => (result.data?.length ?? 0) > 25000)) throw new Error("Audit cohort too large. Choose a shorter window.");
    const audit = auditWindow({ reports: reports.data ?? [], assignments: assignments.data ?? [],
      followups: followups.data ?? [], visits: visits.data ?? [], activeAgents: roster, now: snapshot });
    const ids = [...new Set(audit.leads.map(l => l.leadId))];
    if (ids.length > 25000) throw new Error("Lead cohort too large. Choose a shorter window.");
    const grades = new Map<string, string | null>();
    // Fetch only current grade for the cohort, with bounded chunks and no customer contact details.
    for (let i = 0; i < ids.length; i += 100) {
      const res = await db.from("leads").select("id,grade").in("id",ids.slice(i,i+100));
      if (res.error) throw new Error("Lead grade evidence unavailable");
      for (const l of res.data ?? []) grades.set(l.id, l.grade);
    }
    return { ...audit, from: data.from, to: data.to, asOf: new Date(snapshot).toISOString(),
      leads: audit.leads.map(l => ({...l, grade: grades.get(l.leadId) ?? null})),
      rankAvailable: false as const };
  });
