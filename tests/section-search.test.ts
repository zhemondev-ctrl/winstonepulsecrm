import { describe, expect, it } from "vitest";

import { PAGE_SECTIONS, sectionMatches } from "@/lib/page-sections";

/**
 * ⌘K is the only way an agent can reach a section by typing, and half the team reads
 * Bengali while the other half reads English. A section that can only be found under
 * one of its two names is a dead end for the other half.
 */
describe("command palette section search", () => {
  const desk = PAGE_SECTIONS["/desk"];

  it("matches the English name as well as the Bengali label", () => {
    const leads = desk.find((s) => s.key === "leads")!;
    expect(sectionMatches(leads, "my leads")).toBe(true); // English, as shown in the menu
    expect(sectionMatches(leads, "আমার লিড")).toBe(true); // Bengali
    expect(sectionMatches(leads, "leads")).toBe(true);
  });

  it("is case-insensitive and ignores surrounding space", () => {
    const calls = desk.find((s) => s.key === "calls")!;
    expect(sectionMatches(calls, "  CALL records ")).toBe(true);
  });

  it("does not hide everything when the query is empty", () => {
    for (const section of desk) expect(sectionMatches(section, "")).toBe(true);
    for (const section of desk) expect(sectionMatches(section, "   ")).toBe(true);
  });

  it("still filters out what does not match", () => {
    const calls = desk.find((s) => s.key === "calls")!;
    expect(sectionMatches(calls, "whatsapp")).toBe(false);
  });

  it("finds every section by its key, so no section is unreachable", () => {
    for (const section of desk) expect(sectionMatches(section, section.key)).toBe(true);
  });
});
