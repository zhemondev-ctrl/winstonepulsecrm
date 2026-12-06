import { readFileSync, readdirSync } from "node:fs";
import { describe, expect, it } from "vitest";

/**
 * Every page must fail inside itself, not just at the root.
 *
 * Before this, 60 of 70 pages had no `errorComponent`. When one of them threw,
 * the root boundary replaced the entire screen — sidebar included — with "This
 * page didn't load", which does not tell the agent whether the work already
 * saved is intact. Each page now renders `PageLoadFailure` inside the shell.
 */
const ALLOWED_WITHOUT_BOUNDARY = new Set([
  // Redirect-only or overlay shells with no data of their own.
  "[.]lovable.oauth.consent",
  "__root",
  "api",
]);

describe("every route has its own error boundary", () => {
  it("no page is left to the root boundary alone", () => {
    const bare: string[] = [];
    for (const file of readdirSync("src/routes")) {
      if (!file.endsWith(".tsx")) continue;
      const name = file.replace(/\.tsx$/, "");
      if (ALLOWED_WITHOUT_BOUNDARY.has(name) || name.startsWith("api")) continue;
      const source = readFileSync(`src/routes/${file}`, "utf8");
      if (!source.includes("errorComponent")) bare.push(name);
    }
    expect(bare.sort()).toEqual([]);
  });

  it("uses the shared component so the message stays consistent", () => {
    const desk = readFileSync("src/routes/desk.tsx", "utf8");
    expect(desk).toContain("PageLoadFailure");
    const component = readFileSync("src/components/crm/PageLoadFailure.tsx", "utf8");
    // The promise that matters to an agent: saved work is not lost.
    expect(component).toContain("সংরক্ষিত কাজ অক্ষত");
    expect(component).toContain("আবার চেষ্টা করুন");
  });
});
