/** Pure, source-defined audit metrics. No phone numbers or customer content in the result. */
export type ReportEvidence = {
  id: string; agent_id: string | null; lead_id: string; category: string | null;
  summary: string | null; note: string | null; duration_seconds: number; submitted_at: string | null;
  device_reported_duration_seconds: number | null;
};
export type AssignmentEvidence = { agent_id: string; lead_id: string; work_date: string };
export type FollowEvidence = {
  id: string; agent_id: string | null; lead_id: string; status: string;
  scheduled_at: string; completed_at: string | null;
};
export type VisitEvidence = { id: string; agent_id: string | null; lead_id: string; status: string };
export type AgentEvidence = { id: string; name: string };
export type ReviewFlag = {
  kind: "missing_summary" | "duration_mismatch" | "overdue_followup" | "late_followup" | "followup_timing_unknown";
  agentId: string | null; leadId: string; evidenceId: string;
};
export type LeadAudit = { leadId: string; agentId: string; touch: "active" | "untouched"; latestAssignmentDay: string };
export type AgentAudit = {
  agentId: string | null; name: string; reports: number; uniqueLeads: number;
  categorizedReports: number; notInterested: number; missingSummary: number;
  optionalNotePresent: number; durationPairs: number; durationMismatch: number;
  assignedLeads: number; touchedAssignments: number; untouchedAssignments: number;
  followups: number; overdue: number; late: number; visitLeads: number;
};
export type AuditWindowInput = {
  reports: ReportEvidence[]; assignments: AssignmentEvidence[]; followups: FollowEvidence[];
  visits: VisitEvidence[]; activeAgents: AgentEvidence[]; now: number;
};
const uniqueRows = <T extends { id: string }>(rows: T[]) => [...new Map(rows.map(r => [r.id, r])).values()];
const key = (agent: string | null, lead: string) => JSON.stringify([agent, lead]);
const completed = new Set(["completed", "done"]);
const excluded = new Set(["cancelled", "canceled", "rescheduled"]);
export function auditWindow(input: AuditWindowInput) {
  const reports = uniqueRows(input.reports), followups = uniqueRows(input.followups), visits = uniqueRows(input.visits);
  const names = new Map(input.activeAgents.map(a => [a.id, a.name]));
  const agents = new Map<string | null, AgentAudit>(), touched = new Set<string>();
  const latestReportDay = new Map<string, string>();
  const leadSets = new Map<string | null, Set<string>>();
  const visitSets = new Map<string | null, Set<string>>();
  const allLeads = new Set<string>(), allVisitLeads = new Set<string>();
  const flags: ReviewFlag[] = [];
  const row = (agentId: string | null) => {
    let a = agents.get(agentId);
    if (!a) {
      a = { agentId, name: agentId ? names.get(agentId) ?? `Former/unlisted (${agentId.slice(0, 8)})` : "Unattributed",
        reports: 0, uniqueLeads: 0, categorizedReports: 0, notInterested: 0, missingSummary: 0,
        optionalNotePresent: 0, durationPairs: 0, durationMismatch: 0, assignedLeads: 0,
        touchedAssignments: 0, untouchedAssignments: 0, followups: 0, overdue: 0, late: 0, visitLeads: 0 };
      agents.set(agentId, a);
    }
    return a;
  };
  input.activeAgents.forEach(a => row(a.id));
  for (const r of reports) {
    const a = row(r.agent_id); a.reports++; allLeads.add(r.lead_id);
    const set = leadSets.get(r.agent_id) ?? new Set<string>(); set.add(r.lead_id); leadSets.set(r.agent_id, set);
    const pair = key(r.agent_id, r.lead_id);
    touched.add(pair);
    const submitted = r.submitted_at ? Date.parse(r.submitted_at) : NaN;
    if (Number.isFinite(submitted)) {
      const dhakaDay = new Date(submitted + 6 * 3600000).toISOString().slice(0, 10);
      if (dhakaDay > (latestReportDay.get(pair) ?? "")) latestReportDay.set(pair, dhakaDay);
    }
    if (r.category?.trim()) a.categorizedReports++;
    if (r.category === "not_interested") a.notInterested++;
    if (r.note?.trim()) a.optionalNotePresent++;
    if ((r.summary?.trim().length ?? 0) < 2) {
      a.missingSummary++; flags.push({ kind: "missing_summary", agentId: r.agent_id, leadId: r.lead_id, evidenceId: r.id });
    }
    const device = r.device_reported_duration_seconds;
    if (device !== null && Number.isFinite(device) && device >= 0 && Number.isFinite(r.duration_seconds) && r.duration_seconds >= 0) {
      a.durationPairs++;
      if (Math.abs(device - r.duration_seconds) > 5) {
        a.durationMismatch++; flags.push({ kind: "duration_mismatch", agentId: r.agent_id, leadId: r.lead_id, evidenceId: r.id });
      }
    }
  }
  const assignmentPairs = new Map<string, AssignmentEvidence>(), leads: LeadAudit[] = [];
  for (const r of input.assignments) {
    const k = key(r.agent_id, r.lead_id);
    const previous = assignmentPairs.get(k);
    if (!previous || r.work_date > previous.work_date) assignmentPairs.set(k, r);
  }
  for (const [k, r] of assignmentPairs) {
    const a = row(r.agent_id); a.assignedLeads++;
    const touch = (latestReportDay.get(k) ?? "") >= r.work_date ? "active" : "untouched";
    if (touch === "active") a.touchedAssignments++; else a.untouchedAssignments++;
    leads.push({ leadId: r.lead_id, agentId: r.agent_id, touch, latestAssignmentDay: r.work_date });
  }
  for (const r of followups) {
    if (excluded.has(r.status)) continue;
    const due = Date.parse(r.scheduled_at);
    if (!Number.isFinite(due)) continue;
    const a = row(r.agent_id); a.followups++;
    const done = r.completed_at ? Date.parse(r.completed_at) : NaN;
    if (completed.has(r.status)) {
      if (!Number.isFinite(done)) {
        flags.push({ kind: "followup_timing_unknown", agentId: r.agent_id, leadId: r.lead_id, evidenceId: r.id });
      } else if (done > due) {
        a.late++; flags.push({ kind: "late_followup", agentId: r.agent_id, leadId: r.lead_id, evidenceId: r.id });
      }
    } else if (r.status === "missed" || (due < input.now && !Number.isFinite(done))) {
      a.overdue++; flags.push({ kind: "overdue_followup", agentId: r.agent_id, leadId: r.lead_id, evidenceId: r.id });
    }
  }
  for (const v of visits) {
    // Completed visits are a proxy, not independent proof of conversion or a sale.
    if (v.status !== "completed" || v.agent_id === null || !touched.has(key(v.agent_id, v.lead_id))) continue;
    const set = visitSets.get(v.agent_id) ?? new Set<string>(); set.add(v.lead_id); visitSets.set(v.agent_id, set);
    allVisitLeads.add(v.lead_id);
  }
  const rows = [...agents.values()].map(a => ({ ...a, uniqueLeads: leadSets.get(a.agentId)?.size ?? 0, visitLeads: visitSets.get(a.agentId)?.size ?? 0 }));
  const sum = (k: Exclude<keyof AgentAudit, "agentId" | "name">) => rows.reduce((n, a) => n + a[k], 0);
  return { rows, leads, flags, totals: {
    reports: reports.length, uniqueLeads: allLeads.size, currentActiveAgents: input.activeAgents.length,
    reportingAgents: rows.filter(a => a.agentId !== null && a.reports > 0).length,
    categorizedReports: sum("categorizedReports"), notInterested: sum("notInterested"),
    missingSummary: sum("missingSummary"), optionalNotePresent: sum("optionalNotePresent"),
    durationPairs: sum("durationPairs"), durationMismatch: sum("durationMismatch"),
    assignedLeadPairs: assignmentPairs.size, touchedAssignments: sum("touchedAssignments"),
    untouchedAssignments: sum("untouchedAssignments"), followups: sum("followups"),
    overdue: sum("overdue"), late: sum("late"), completedVisitLeads: allVisitLeads.size
  }};
}
export function rate(n: number, d: number) { return d > 0 ? (100 * n / d).toFixed(1) + "%" : "—"; }
