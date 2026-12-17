import { describe, it, expect } from "vitest";
import { auditWindow, rate, type ReportEvidence } from "@/lib/sales-audit-window";
const report: ReportEvidence = { id: "c1", agent_id: "a", lead_id: "l1", category: "not_interested", summary: "valid", note: null, duration_seconds: 25, submitted_at: "2026-12-02T00:00:00Z", device_reported_duration_seconds: 0 };
describe("sales audit window", () => {
  it("deduplicates evidence and distinguishes assignment pairs from distinct reported leads", () => {
    const d = auditWindow({ reports: [report,report,{...report,id:"c2",agent_id:"b"}],
      assignments:[{agent_id:"a",lead_id:"l1",work_date:"2026-12-01"},{agent_id:"a",lead_id:"l1",work_date:"2026-12-01"},{agent_id:"a",lead_id:"l2",work_date:"2026-12-01"},{agent_id:"b",lead_id:"l1",work_date:"2026-12-01"}],
      followups:[], visits:[], activeAgents:[{id:"a",name:"A"},{id:"b",name:"B"}],now:0 });
    expect(d.totals.reports).toBe(2); expect(d.totals.uniqueLeads).toBe(1);
    expect(d.totals.assignedLeadPairs).toBe(3); expect(d.totals.untouchedAssignments).toBe(1);
    expect(d.totals.durationMismatch).toBe(2); expect(d.totals.missingSummary).toBe(0);
    expect(d.totals.optionalNotePresent).toBe(0); expect(d.flags).toHaveLength(2);
  });
  it("does not confuse missing device evidence with zero mismatches and excludes cancelled follow-ups",()=>{
    const d = auditWindow({reports:[{...report,category:null,device_reported_duration_seconds:null,summary:""}],assignments:[],
      followups:[{id:"f1",agent_id:"a",lead_id:"l1",status:"cancelled",scheduled_at:"2026-12-01T00:00:00Z",completed_at:null},
      {id:"f2",agent_id:"a",lead_id:"l1",status:"pending",scheduled_at:"2026-12-01T00:00:00Z",completed_at:null}],
      visits:[{id:"v1",agent_id:"a",lead_id:"l1",status:"completed"},{id:"v2",agent_id:"a",lead_id:"l1",status:"completed"}],
      activeAgents:[],now:Date.parse("2026-12-17T00:00:00Z")});
    expect(d.totals.durationPairs).toBe(0); expect(rate(0,0)).toBe("—"); expect(d.totals.overdue).toBe(1);
    expect(d.totals.completedVisitLeads).toBe(1); expect(d.totals.missingSummary).toBe(1);
  });
  it("counts touch only on or after the latest assignment day in Dhaka", () => {
    const d = auditWindow({ reports: [
      {...report, submitted_at:"2026-12-02T17:59:59.999Z"},
      {...report,id:"c2",lead_id:"l2",submitted_at:"2026-12-02T18:00:00Z"},
    ], assignments:[
      {agent_id:"a",lead_id:"l1",work_date:"2026-12-03"},
      {agent_id:"a",lead_id:"l1",work_date:"2026-12-01"},
      {agent_id:"a",lead_id:"l2",work_date:"2026-12-03"},
    ], followups:[],visits:[],activeAgents:[],now:0 });
    expect(d.leads.find(l => l.leadId === "l1")?.touch).toBe("untouched");
    expect(d.leads.find(l => l.leadId === "l2")?.touch).toBe("active");
    expect(d.totals.assignedLeadPairs).toBe(2);
    expect(d.totals.touchedAssignments).toBe(1);
  });
  it("does not credit unattributed visits or assume missing completion timestamps are on time", () => {
    const d = auditWindow({ reports:[{...report,agent_id:null}], assignments:[],
      visits:[{id:"v1",agent_id:null,lead_id:"l1",status:"completed"}],
      followups:[{id:"f1",agent_id:"a",lead_id:"l1",status:"completed",scheduled_at:"2026-12-01T00:00:00Z",completed_at:null}],
      activeAgents:[],now:Date.parse("2026-12-17T00:00:00Z") });
    expect(d.totals.completedVisitLeads).toBe(0);
    expect(d.flags.some(f => f.kind === "followup_timing_unknown")).toBe(true);
    expect(d.totals.late).toBe(0);
  });
});
