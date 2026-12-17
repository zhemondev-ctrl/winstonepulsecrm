import { createServerFn } from "@tanstack/react-start";
import { actionWindow, saveActionInput } from "./sales-audit-actions";
export const readSalesAuditActions = createServerFn({method:"POST"})
  .validator((value:unknown)=>actionWindow.parse(value))
  .handler(async ({data}) => (await import("./sales-audit-actions.server")).readActions(data.adminToken,data.from,data.to));
export const saveSalesAuditAction = createServerFn({method:"POST"})
  .validator((value:unknown)=>saveActionInput.parse(value))
  .handler(async ({data}) => (await import("./sales-audit-actions.server")).saveAction(data));
