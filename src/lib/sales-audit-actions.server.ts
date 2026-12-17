import { z } from "zod";
import { actionEvent, validateActionWindow, type SaveActionInput } from "./sales-audit-actions";
import { dhakaDate } from "./accountability";
export type ActionRpc = { rpc: (name: string, args: Record<string,unknown>) => PromiseLike<{ data: unknown; error: {code?:string;message:string}|null }> };
async function db(): Promise<ActionRpc> {
  return (await import("@/integrations/supabase/client.server")).supabaseAdmin as unknown as ActionRpc;
}
export async function actionAuthority(token: string|null|undefined, write=false) {
  const { resolveCaller, requireWrite } = await import("./access.server");
  const c = await resolveCaller(token ?? null);
  if(c.scope !== "authority") throw new Error("Executive HQ or IT access required");
  if(write) requireWrite(c);
  return { canWrite: !c.readOnly, key: c.userId ? "account:"+c.userId : "it-pin", label: c.profile?.name ?? (c.readOnly ? "Executive HQ" : "IT Console (shared PIN)") };
}
const setupMissing = (code?: string) => ["PGRST202","42P01","42883"].includes(code ?? "");
export async function readActions(token: string|null|undefined, from: string, to: string, client?: ActionRpc) {
  const a = await actionAuthority(token);
  validateActionWindow(from,to,dhakaDate(0));
  const {data,error} = await (client ?? await db()).rpc("read_sales_audit_action_events",{_from:from,_to:to});
  if(error) {
    if(setupMissing(error.code)) return {ready:false as const,canWrite:false,events:[]};
    throw new Error("Sales audit action history is unavailable. Refresh before editing.");
  }
  const events = z.array(actionEvent).parse(data);
  if(events.length > 2000) throw new Error("Audit action history exceeds the safe read limit; no partial results shown.");
  return {ready:true as const,canWrite:a.canWrite,events};
}
export async function saveAction(input: SaveActionInput, client?: ActionRpc) {
  const a = await actionAuthority(input.adminToken,true);
  validateActionWindow(input.from,input.to,dhakaDate(0));
  const f=input.fields;
  const {data,error} = await (client ?? await db()).rpc("append_sales_audit_action",{
    _action:input.actionId,_request:input.requestId,_expected:input.expectedRevision,
    _from:input.from,_to:input.to,_title:f.title,_owner:f.owner,_due:f.due,_status:f.status,
    _note:f.note,_actor:a.key,_actor_label:a.label,
  });
  if(error) {
    if(setupMissing(error.code)) throw new Error("Action storage not activated; nothing confirmed saved.");
    if(error.code==="40001"||error.message.includes("Request key already used")) throw new Error("Action changed or request differs. Refresh before a new edit.");
    throw new Error("Save not confirmed. Retry the same request or refresh.");
  }
  return actionEvent.parse(data);
}
