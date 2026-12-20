import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";

const read = (p: string) => readFileSync(p, "utf8");

/**
 * Three small honesty fixes, pinned so a later refactor cannot quietly undo them.
 *
 * The theme: every one of these screens used to state something untrue in a state the
 * happy path never reaches — no leads, no database, no PIN. Those are the states a new
 * agent and a new owner meet first.
 */
describe("an agent with no leads is not an agent who finished", () => {
  const hero = read("src/components/crm/desk/TodayHero.tsx");

  it("checks for an empty board before it draws a 0% ring", () => {
    const empty = hero.indexOf("if (!isPending && leads.length === 0)");
    const ring = hero.indexOf("%</span>");
    expect(empty).toBeGreaterThan(-1);
    expect(ring).toBeGreaterThan(empty);
  });

  it("says the desk is empty on purpose, and what happens next", () => {
    expect(hero).toContain("FirstDayHero");
    expect(hero).toMatch(/ডেস্ক এখনো খালি/);
    // The one page written for the first hour, and a way out if it is not that.
    expect(hero).toContain('to="/first-day"');
    expect(hero).toContain('to="/help"');
  });

  it("does not congratulate the agent for work that was never assigned", () => {
    // The old copy is still right for "every lead is finished" — it must simply not be
    // reachable from the empty branch, which returns before the ring.
    const firstDayBlock = hero.slice(
      hero.indexOf("function FirstDayHero"),
      hero.indexOf("export function TodayHero"),
    );
    expect(firstDayBlock).not.toContain("great work");
    expect(hero).toContain("great work");
  });

  it("offers a refresh, because 'wait' is the actual advice", () => {
    expect(hero).toContain("onRefresh={refetch}");
    expect(hero).toMatch(/Check again|আবার দেখুন/);
  });
});

describe("a number the snapshot already knows is not 'Not available'", () => {
  it("falls back to the account id when the desk-work read is silent", () => {
    const card = read("src/components/crm/desk/MyProgressCard.tsx");
    expect(card).toMatch(/work\.data\?\.agentId \?\? account\?\.profile\?\.id/);
    // The comment matters as much as the code: the next reader must know why.
    expect(card).toMatch(/snapshot already knows/);
    expect(card).toMatch(/whose leads these are/);
  });
});

describe("the demo closes LeadHub instead of faking a PIN", () => {
  const route = read("src/routes/leadhub.tsx");

  it("answers before the PIN form, not after it", () => {
    const demo = route.indexOf("if (DEMO_MODE) return <LeadHubDemoNote />");
    const gate = route.indexOf('if (access.data?.allowed)');
    expect(demo).toBeGreaterThan(-1);
    expect(gate).toBeGreaterThan(demo);
  });

  it("explains why, and points somewhere useful", () => {
    const note = route.slice(route.indexOf("function LeadHubDemoNote"));
    expect(note).toMatch(/ডেটাবেস নেই|no database/i);
    expect(note).toContain('to="/desk"');
    // No half-working credential field: the form is the thing being replaced.
    expect(note).not.toMatch(/<input|PinInput|placeholder=/);
  });
});
