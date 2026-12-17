import { useState } from "react";
import { useQuery, useMutation } from "@tanstack/react-query";
import { useServerFn } from "@tanstack/react-start";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { dhakaDate } from "@/lib/accountability";
import { buildAuditCsv } from "@/lib/audit-export";
import { downloadBlob } from "@/lib/download";
import { readSalesAuditActions, saveSalesAuditAction } from "@/lib/sales-audit-actions.functions";
import { actionFields, latestActions, type ActionEvent, type ActionFields } from "@/lib/sales-audit-actions";
type Draft={actionId:string;requestId:string;expectedRevision:number;fields:ActionFields};
export function SalesAuditActions({from,to,adminToken}:{from:string;to:string;adminToken:string|null|undefined}) {
  const read=useServerFn(readSalesAuditActions), save=useServerFn(saveSalesAuditAction);
  const [draft,setDraft]=useState<Draft|null>(null);
  const [attempted,setAttempted]=useState(false);
  const [notice,setNotice]=useState("");
  const q=useQuery({queryKey:["sales-audit-actions",adminToken,from,to],queryFn:()=>read({data:{adminToken,from,to}}),enabled:Boolean(adminToken),retry:0});
  const m=useMutation({
    mutationFn:(d:Draft)=>save({data:{...d,adminToken,from,to}}),
    onSuccess:async()=>{setNotice("Saved to CRM.");setAttempted(false);setDraft(null);await q.refetch();},
    onError:(error)=>setNotice(error instanceof Error?error.message:"Save not confirmed. Retry or refresh."),
  });
  const history=q.data?.events??[];
  const rows=latestActions(history);
  const canWrite=q.data?.ready===true&&q.data.canWrite;
  function edit(e?:ActionEvent) {
    setNotice("");setAttempted(false);
    setDraft({actionId:e?.action_id??crypto.randomUUID(),requestId:crypto.randomUUID(),expectedRevision:e?.revision??0,
      fields:{title:e?.title??"",owner:e?.owner_label??"",due:e?.due_date??dhakaDate(0),status:e?.status??"open",note:""}});
  }
  function field<K extends keyof ActionFields>(key:K,value:ActionFields[K]){
    setDraft(d=>d?{...d,fields:{...d.fields,[key]:value}}:d);
  }
  function exportActions(){
    if(!q.data?.ready||q.isError)return;
    const csv=buildAuditCsv([["WinFlux action review",from,to],["Action","Owner label","Due day","Status","Latest note","Last updated"],...rows.map(e=>[e.title,e.owner_label,e.due_date,e.status,e.note,e.recorded_at])]);
    downloadBlob(new Blob([csv],{type:"text/csv;charset=utf-8"}),`sales-audit-actions-${from}-${to}.csv`);
  }
  return <section className="space-y-3 rounded-md border border-border p-3" aria-label="Persistent management action tracker">
    <h3 className="font-semibold">Management actions &amp; audit notes</h3>
    <p className="text-xs text-muted-foreground">Stored CRM work items for this audit window. Owner labels are management responsibilities, not CRM lead assignments. Do not enter customer contact details or credentials.</p>
    {q.isFetching&&<p role="status" className="text-sm">Loading saved actions…</p>}
    {q.isError&&<p role="alert" className="text-sm text-destructive">Action history unavailable. No incomplete results shown.</p>}
    {q.data?.ready===false&&<p role="status" className="text-sm text-muted-foreground">Persistent storage is not activated on this database. Actions cannot be saved until the reviewed migration is applied.</p>}
    <div className="flex flex-wrap gap-2">
      <Button variant="outline" size="sm" disabled={q.isFetching||m.isPending} onClick={()=>void q.refetch()}>Refresh actions</Button>
      <Button variant="outline" size="sm" disabled={!q.data?.ready||q.isError||q.isFetching} onClick={exportActions}>Action CSV</Button>
      {q.data?.ready&&q.data.canWrite&&!q.isError&&<Button size="sm" disabled={Boolean(draft)||q.isFetching||m.isPending} onClick={()=>edit()}>New action</Button>}
    </div>
    {q.data?.ready&&!q.isError&&<>
      {!q.data.canWrite&&<p className="text-xs text-muted-foreground">Read-only HQ view. Writable IT/approved admin access is required to change actions.</p>}
      {!rows.length&&<p className="text-sm text-muted-foreground">No saved actions in this date window.</p>}
      {rows.map(e=><article key={e.action_id} className="space-y-1 rounded-md border border-border p-3">
        <div className="flex flex-wrap items-start justify-between gap-2"><h4 className="font-medium break-words">{e.title}</h4>
          <span className="text-sm">{e.status.replaceAll("_"," ")}{e.status!=="done"&&e.due_date<dhakaDate(0)?" · overdue":""}</span></div>
        <p className="text-sm break-words">{e.owner_label} · Due {e.due_date}</p><p className="text-sm break-words">{e.note}</p>
        <details><summary className="cursor-pointer text-xs">Audit history</summary>
          <ol className="space-y-1 text-xs">{history.filter(x=>x.action_id===e.action_id).map(h=><li key={h.revision} className="break-words">{new Date(h.recorded_at).toLocaleString("en-GB",{timeZone:"Asia/Dhaka"})} · {h.actor_label} · rev {h.revision} · {h.status} · {h.note}</li>)}</ol>
        </details>
        {canWrite&&<Button variant="outline" size="sm" disabled={Boolean(draft)||q.isFetching||m.isPending} onClick={()=>edit(e)}>Edit / update</Button>}
      </article>)}
    </>}
    {draft&&q.data?.ready&&q.data.canWrite&&!q.isError&&<form className="space-y-2 border-t border-border pt-3" onSubmit={e=>{
      e.preventDefault();if(m.isPending)return;const validated=actionFields.safeParse(draft.fields);if(!validated.success){setNotice("Complete all action fields.");return;}
      setAttempted(true);setNotice("");m.mutate({...draft,fields:validated.data});
    }}>
      <fieldset disabled={attempted||m.isPending} className="space-y-2">
        <label className="block text-sm">Action<Input required maxLength={160} value={draft.fields.title} onChange={e=>field("title",e.target.value)}/></label>
        <label className="block text-sm">Responsible person / team<Input required maxLength={120} value={draft.fields.owner} onChange={e=>field("owner",e.target.value)}/></label>
        <label className="block text-sm">Due date<Input type="date" required value={draft.fields.due} onChange={e=>field("due",e.target.value)}/></label>
        <label className="block text-sm">Status<select className="ml-2 rounded-md border border-input bg-background p-2" value={draft.fields.status} disabled={draft.expectedRevision===0} onChange={e=>field("status",e.target.value as ActionFields["status"])}><option value="open">Open / reopened</option><option value="in_progress">In progress</option><option value="done">Done</option></select></label>
        <label className="block text-sm">Audit note (required for every revision)<Textarea required maxLength={1000} value={draft.fields.note} onChange={e=>field("note",e.target.value)}/></label>
      </fieldset>
      <div className="flex flex-wrap gap-2"><Button type="submit" disabled={m.isPending||q.isFetching}>{m.isPending?"Saving…":attempted?"Retry same save":"Save action"}</Button><Button type="button" variant="outline" disabled={m.isPending} onClick={()=>{setDraft(null);setAttempted(false);setNotice("");void q.refetch();}}>Discard draft &amp; refresh</Button></div>
      {attempted&&!m.isPending&&<p className="text-xs text-muted-foreground">Retry uses the same request ID to avoid duplicates. Refresh before starting a different change.</p>}
    </form>}
    {notice&&<p role="status" className="text-sm">{notice}</p>}
  </section>;
}
