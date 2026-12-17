import { z } from "zod";
export const actionDate = z.string().regex(/^\d{4}-\d{2}-\d{2}$/).refine(value => {
  const time = Date.parse(value + "T00:00:00Z");
  return Number.isFinite(time) && new Date(time).toISOString().slice(0,10) === value;
}, "Invalid calendar day");
const token = z.string().nullable().optional();
export const actionWindow = z.object({ adminToken: token, from: actionDate, to: actionDate });
export const actionStatus = z.enum(["open","in_progress","done"]);
export const actionFields = z.object({
  title: z.string().trim().min(1).max(160),
  owner: z.string().trim().min(1).max(120),
  due: actionDate,
  status: actionStatus,
  note: z.string().trim().min(1).max(1000),
});
export const saveActionInput = actionWindow.extend({
  actionId: z.string().uuid(), requestId: z.string().uuid(),
  expectedRevision: z.number().int().min(0).max(1000000),
  fields: actionFields,
});
export const actionEvent = z.object({
  action_id: z.string().uuid(), revision: z.number().int().positive(),
  window_from: actionDate, window_to: actionDate,
  title: z.string(), owner_label: z.string(), due_date: actionDate,
  status: actionStatus, note: z.string(), actor_label: z.string(), recorded_at: z.string(),
});
export type ActionEvent = z.infer<typeof actionEvent>;
export type ActionFields = z.infer<typeof actionFields>;
export type SaveActionInput = z.infer<typeof saveActionInput>;
export function validateActionWindow(from: string, to: string, today: string) {
  if (from > to || to > today || Date.parse(to)-Date.parse(from) >= 30*86400000) throw new Error("Select a valid window of up to 30 Dhaka days");
}
export function latestActions(events: ActionEvent[]) {
  const latest = new Map<string,ActionEvent>();
  for (const e of events) if ((latest.get(e.action_id)?.revision ?? 0) < e.revision) latest.set(e.action_id,e);
  return [...latest.values()].sort((a,b) => Number(a.status==="done")-Number(b.status==="done") || a.due_date.localeCompare(b.due_date) || a.action_id.localeCompare(b.action_id));
}
