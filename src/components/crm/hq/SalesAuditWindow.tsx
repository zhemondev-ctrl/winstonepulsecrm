import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { useServerFn } from "@tanstack/react-start";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { dhakaDate } from "@/lib/accountability";
import { buildAuditCsv } from "@/lib/audit-export";
import { downloadBlob } from "@/lib/download";
import { useAdminToken } from "@/lib/local-session";
import { getSalesAuditWindow } from "@/lib/sales-audit-window.functions";
import { rate } from "@/lib/sales-audit-window";
import { SalesAuditActions } from "./SalesAuditActions";

const fmt = (n: number) => n.toLocaleString("en-US");
export function SalesAuditWindow() {
  const adminToken = useAdminToken();
  const getAudit = useServerFn(getSalesAuditWindow);
  const [from, setFrom] = useState(() => dhakaDate(-30));
  const [to, setTo] = useState(() => dhakaDate(-1));
  const [request, setRequest] = useState({ from, to });
  const [touch, setTouch] = useState<"all" | "active" | "untouched">("all");
  const [grade, setGrade] = useState("all");
  const [leadPage, setLeadPage] = useState(0);
  const [flagPage, setFlagPage] = useState(0);
  const q = useQuery({ queryKey: ["sales-audit-window", adminToken, request],
    queryFn: () => getAudit({ data: { ...request, adminToken } }), enabled: Boolean(adminToken), retry: 0 });
  const d = q.data;
  const matchedLeads = d?.leads.filter(l => (touch === "all" || l.touch === touch) && (grade === "all" || (grade === "unknown" ? !l.grade : l.grade === grade))) ?? [];
  const pageSize = 100;
  const currentLeadPage = Math.min(leadPage, Math.max(0, Math.ceil(matchedLeads.length / pageSize) - 1));
  const currentFlagPage = Math.min(flagPage, Math.max(0, Math.ceil((d?.flags.length ?? 0) / pageSize) - 1));
  const summary = () => {
    if (!d) return;
    const header = ["Agent", "Submitted reports", "Unique reported leads", "Not interested", "Known categories",
      "Missing summary", "Optional notes present", "Duration pairs", "Duration mismatch",
      "Assigned lead pairs", "Touched pairs", "Untouched pairs", "Follow-ups", "Overdue", "Late", "Completed site-visit leads"];
    const rows = d.rows.map(a => [a.name, a.reports, a.uniqueLeads, a.notInterested, a.categorizedReports,
      a.missingSummary, a.optionalNotePresent, a.durationPairs, a.durationMismatch, a.assignedLeads,
      a.touchedAssignments, a.untouchedAssignments, a.followups, a.overdue, a.late, a.visitLeads]);
    const content = buildAuditCsv([["WinFlux CRM — sales audit", d.from, d.to, d.asOf],
      ["Submitted reports", d.totals.reports], ["Distinct reported leads", d.totals.uniqueLeads],
      ["Reporting agents", d.totals.reportingAgents], ["Current active sales roster", d.totals.currentActiveAgents],
      ["Completed site-visit proxy", rate(d.totals.completedVisitLeads, d.totals.uniqueLeads)],
      ["Review signals only; reported device values are not independently verified."], header, ...rows]);
    downloadBlob(new Blob([content], { type: "text/csv;charset=utf-8" }), `sales-audit-${d.from}-${d.to}.csv`);
  };
  return <section className="space-y-4 rounded-lg border border-border bg-card p-4" aria-label="Sales audit window">
    <div className="flex flex-wrap items-start justify-between gap-3">
      <div className="min-w-0"><h2 className="text-xl font-semibold">Sales Audit &amp; Action Review</h2>
        <p className="text-sm text-muted-foreground">CRM evidence across up to 30 Dhaka days. Review signals, not employee verdicts.</p></div>
      <Button variant="outline" disabled={!d || q.isFetching || q.isError} onClick={summary}>Management CSV</Button>
    </div>
    <form className="flex flex-wrap items-end gap-3" onSubmit={e => { e.preventDefault(); setLeadPage(0); setFlagPage(0); if (request.from === from && request.to === to) void q.refetch(); else setRequest({ from, to }); }}>
      <label className="text-sm font-medium">From<Input type="date" value={from} max={to} onChange={e=>setFrom(e.target.value)} required/></label>
      <label className="text-sm font-medium">To<Input type="date" value={to} min={from} max={dhakaDate(0)} onChange={e=>setTo(e.target.value)} required/></label>
      <Button type="submit" disabled={!adminToken || q.isFetching}>Refresh audit</Button>
    </form>
    {!adminToken && <p className="text-sm text-muted-foreground">Sign in via the existing HQ/IT session.</p>}
    {q.isFetching && <p role="status">Loading CRM evidence…</p>}
    {q.isError && <p role="alert" className="text-sm text-destructive">Audit data could not be loaded. No incomplete results are shown.</p>}
    {d && !q.isError && <div className="space-y-4">
      <p className="text-sm text-muted-foreground">Window {d.from}–{d.to} · read at {new Date(d.asOf).toLocaleString("en-GB", { timeZone: "Asia/Dhaka" })} Dhaka. Follow-up and visit status reflect the present read, not a historical snapshot.</p>
      <dl className="grid grid-cols-2 gap-2 sm:grid-cols-4">
        {([["Submitted reports", d.totals.reports], ["Unique reported leads", d.totals.uniqueLeads],
          ["Reporting agents", d.totals.reportingAgents], ["Current active roster", d.totals.currentActiveAgents],
          ["Not interested", rate(d.totals.notInterested,d.totals.categorizedReports)],
          ["Completed site-visit proxy", rate(d.totals.completedVisitLeads,d.totals.uniqueLeads)],
          ["Missing required summary", d.totals.missingSummary], ["Late / overdue follow-ups", d.totals.late+d.totals.overdue],
          ["Device duration mismatches", d.totals.durationPairs ? d.totals.durationMismatch : "—"],
          ["Untouched assignment pairs", d.totals.untouchedAssignments], ["Active assignment pairs", d.totals.touchedAssignments], ["Review flags", d.flags.length]] as const)
          .map(([label,value]) => <div key={label} className="rounded-md border border-border p-3"><dt className="text-xs text-muted-foreground">{label}</dt><dd className="text-lg font-semibold tabular-nums">{typeof value==="number"?fmt(value):value}</dd></div>)}
      </dl>
      <p className="text-xs text-muted-foreground">Not interested uses categorized submitted reports. Visit proxy = distinct reported leads with a completed site visit in this window; not confirmed sales. Missing notes alone are not a red flag, as the agent note is optional. Paired device/report duration difference &gt; 5s is a review signal, not verified call evidence. Touch means a same-agent report submitted on or after the latest recorded assignment day (Dhaka date only), within the window. Missing completion times are review signals, not proof of lateness.</p>
      <div className="overflow-x-auto"><table className="w-full whitespace-nowrap text-sm"><thead><tr className="text-left">
        {["Agent","Reports","Unique leads","Not interested","Visit proxy","Missing summary","Optional note","Mismatch","Late / overdue","Untouched"].map(x=><th className="p-2" key={x}>{x}</th>)}</tr></thead>
        <tbody>{d.rows.map(a=><tr key={a.agentId??"unattributed"} className="border-t border-border"><td className="p-2">{a.name}</td>
          {[a.reports,a.uniqueLeads,rate(a.notInterested,a.categorizedReports),rate(a.visitLeads,a.uniqueLeads),
            a.missingSummary,rate(a.optionalNotePresent,a.reports),a.durationPairs?a.durationMismatch:"—",a.late+a.overdue,a.untouchedAssignments].map((x,i)=><td className="p-2 tabular-nums" key={i}>{x}</td>)}</tr>)}</tbody>
      </table></div>
      <details><summary className="cursor-pointer font-medium">Lead review ({d.leads.length})</summary>
        <div className="my-2 flex flex-wrap gap-2">
          <label className="text-sm">Touch <select className="rounded-md border border-input bg-background p-2" value={touch} onChange={e=>{setTouch(e.target.value as typeof touch);setLeadPage(0);}}><option value="all">All</option><option value="active">Active</option><option value="untouched">Untouched</option></select></label>
          <label className="text-sm">Grade <select className="rounded-md border border-input bg-background p-2" value={grade} onChange={e=>{setGrade(e.target.value);setLeadPage(0);}}>{["all","A","B","C","D","unknown"].map(s=><option key={s}>{s}</option>)}</select></label></div>
        <p className="text-xs text-muted-foreground">Current CRM grade only. No canonical 1–192 rank field is available. {matchedLeads.length} matching pairs. Latest assignment day is used for touch coverage.</p>
        <div className="max-h-72 overflow-auto"><table className="w-full text-left text-sm"><thead><tr><th className="p-2">Lead ID</th><th className="p-2">Agent</th><th className="p-2">Grade</th><th className="p-2">Latest assignment</th><th className="p-2">Touch</th></tr></thead><tbody>
          {matchedLeads.slice(currentLeadPage*pageSize,(currentLeadPage+1)*pageSize).map(l=><tr className="border-t border-border" key={JSON.stringify([l.agentId,l.leadId])}><td className="p-2 break-all">{l.leadId}</td><td className="p-2">{d.rows.find(a=>a.agentId===l.agentId)?.name??"Unknown"}</td><td className="p-2">{l.grade??"—"}</td><td className="p-2">{l.latestAssignmentDay}</td><td className="p-2">{l.touch}</td></tr>)}</tbody></table></div>
        <div className="mt-2 flex flex-wrap items-center gap-2"><Button size="sm" variant="outline" disabled={currentLeadPage === 0} onClick={()=>setLeadPage(currentLeadPage-1)}>Previous</Button><span className="text-sm">Page {currentLeadPage+1} / {Math.max(1,Math.ceil(matchedLeads.length/pageSize))}</span><Button size="sm" variant="outline" disabled={(currentLeadPage+1)*pageSize >= matchedLeads.length} onClick={()=>setLeadPage(currentLeadPage+1)}>Next</Button></div>
      </details>
      <details><summary className="cursor-pointer font-medium">Red flag review ({d.flags.length})</summary><p className="text-xs text-muted-foreground">Review in existing CRM; no automatic punitive decisions or lead changes.</p>
        <ul className="max-h-72 overflow-auto text-sm">{d.flags.slice(currentFlagPage*pageSize,(currentFlagPage+1)*pageSize).map((f,i)=><li className="border-t border-border p-2 break-all" key={JSON.stringify([f.kind,f.evidenceId,i])}>{f.kind.replaceAll("_"," ")} · {d.rows.find(a=>a.agentId===f.agentId)?.name??"Unattributed"} · Lead {f.leadId} · Evidence {f.evidenceId}</li>)}</ul>
        <div className="mt-2 flex flex-wrap items-center gap-2"><Button size="sm" variant="outline" disabled={currentFlagPage===0} onClick={()=>setFlagPage(currentFlagPage-1)}>Previous</Button><span className="text-sm">Page {currentFlagPage+1} / {Math.max(1,Math.ceil(d.flags.length/pageSize))}</span><Button size="sm" variant="outline" disabled={(currentFlagPage+1)*pageSize>=d.flags.length} onClick={()=>setFlagPage(currentFlagPage+1)}>Next</Button></div>
      </details>
      <SalesAuditActions key={JSON.stringify([adminToken,d.from,d.to])} from={d.from} to={d.to} adminToken={adminToken}/>
    </div>}
    <p className="text-xs text-muted-foreground">Company-First · Execution over Activity · Zero Lead Waste · Data over Assumptions · System over Dependency · Simplicity</p>
  </section>;
}
