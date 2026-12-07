// @vitest-environment jsdom
import { describe, expect, it, vi, beforeEach, afterEach } from "vitest";
import { renderHook, act, cleanup as rtlCleanup } from "@testing-library/react";

// The queue picker and the shortcut matcher are pure and already covered; what was
// never covered is the wiring — that a saved report advances the queue, that the
// shortcut uses the same rule, and that both refuse to move while a dialog is open.
// Getting either wrong drops an agent onto a lead they already called, or skips a
// mandatory report. Both are silent failures in production.

const pickNextEligible = vi.fn();
vi.mock("@/lib/call-shortcuts", () => ({
  pickNextEligible: (...args: unknown[]) => pickNextEligible(...args),
  matchCallShortcut: (e: { altKey: boolean; shiftKey: boolean; code: string }) =>
    e.altKey && e.shiftKey && e.code === "KeyN" ? "next" : null,
}));

const tFn = (x: { bn: string; en: string }) => x.en;
vi.mock("@/lib/i18n", () => ({ useT: () => tFn }));

const toastSuccess = vi.fn();
const toastMessage = vi.fn();
vi.mock("sonner", () => ({ toast: { success: toastSuccess, message: toastMessage } }));

const { useCallModeAdvance, REPORT_SUBMITTED_EVENT } =
  await import("@/components/crm/desk/useCallModeAdvance");

type Lead = { id: string; name: string } & Record<string, unknown>;
const rows = [
  { id: "a", name: "A" },
  { id: "b", name: "B" },
] as Lead[];

function setup(overrides: Partial<Parameters<typeof useCallModeAdvance>[0]> = {}) {
  const setSelectedId = vi.fn();
  const setDoneIds = vi.fn();
  const opts = {
    rows,
    selectedId: "a",
    doneIds: [] as string[],
    setDoneIds,
    setSelectedId,
    callMode: true,
    ...overrides,
  };
  const view = renderHook((p) => useCallModeAdvance(p as never), { initialProps: opts as never });
  return { setSelectedId, setDoneIds, view };
}

function submitReport(leadId: string | null) {
  act(() => {
    window.dispatchEvent(new CustomEvent(REPORT_SUBMITTED_EVENT, { detail: { leadId } }));
  });
}

beforeEach(() => {
  pickNextEligible.mockReset();
  toastSuccess.mockReset();
  toastMessage.mockReset();
});
afterEach(() => {
  rtlCleanup();
  document.body.innerHTML = "";
});

describe("call-mode auto-advance", () => {
  it("opens the next eligible lead and marks the reported one done", () => {
    pickNextEligible.mockReturnValue({ id: "b", name: "B" });
    const { setSelectedId, setDoneIds } = setup();
    submitReport("a");
    expect(setDoneIds).toHaveBeenCalled();
    expect(setSelectedId).toHaveBeenCalledWith("b");
    expect(toastSuccess).toHaveBeenCalledWith("Next lead: B");
  });

  it("passes the reported lead through the same exclusion list the picker uses", () => {
    pickNextEligible.mockReturnValue(null);
    const { setSelectedId } = setup({ doneIds: ["z"] });
    submitReport("a");
    // doneIds + the lead just reported, so the picker cannot pick it again.
    const [, excluded] = pickNextEligible.mock.calls.at(-1)!;
    expect(excluded).toEqual(["z", "a"]);
    expect(setSelectedId).not.toHaveBeenCalled();
    expect(toastSuccess).toHaveBeenCalledWith("All leads in this list are done!");
  });

  it("does nothing when call mode is off", () => {
    const { setSelectedId } = setup({ callMode: false });
    submitReport("a");
    expect(pickNextEligible).not.toHaveBeenCalled();
    expect(setSelectedId).not.toHaveBeenCalled();
  });
});

describe("call-mode shortcut", () => {
  const shortcut = () =>
    act(() => {
      window.dispatchEvent(
        new KeyboardEvent("keydown", { key: "N", code: "KeyN", altKey: true, shiftKey: true }),
      );
    });

  it("moves to the next eligible lead", () => {
    pickNextEligible.mockReturnValue({ id: "b", name: "B" });
    const { setSelectedId } = setup();
    shortcut();
    expect(setSelectedId).toHaveBeenCalledWith("b");
  });

  it("refuses to move while a dialog is open", () => {
    // The mandatory call report is a dialog. Skipping it would lose the record.
    const dialog = document.createElement("div");
    dialog.setAttribute("role", "dialog");
    document.body.appendChild(dialog);
    const { setSelectedId } = setup();
    shortcut();
    expect(setSelectedId).not.toHaveBeenCalled();
  });

  it("still refuses when an alert dialog is open", () => {
    const dialog = document.createElement("div");
    dialog.setAttribute("role", "alertdialog");
    document.body.appendChild(dialog);
    const { setSelectedId } = setup();
    shortcut();
    expect(setSelectedId).not.toHaveBeenCalled();
  });

  it("says so when the list is exhausted instead of moving silently", () => {
    pickNextEligible.mockReturnValue(null);
    const { setSelectedId } = setup();
    shortcut();
    expect(setSelectedId).not.toHaveBeenCalled();
    expect(toastMessage).toHaveBeenCalledWith("No more eligible leads");
  });

  it("ignores keys that are not the shortcut", () => {
    pickNextEligible.mockReturnValue({ id: "b", name: "B" });
    const { setSelectedId } = setup();
    act(() => {
      window.dispatchEvent(new KeyboardEvent("keydown", { key: "N", code: "KeyN" }));
    });
    expect(setSelectedId).not.toHaveBeenCalled();
  });
});
