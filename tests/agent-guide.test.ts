import { describe, expect, it } from "vitest";

import guideMarkdown from "../docs/AGENT_GUIDE_BN.md?raw";
import { parseManual } from "@/lib/manual-source";

/**
 * The Bengali agent guide is user-facing documentation. If it stops parsing, or if
 * it quietly loses a section, agents land on a half-empty page with no warning.
 */
const guide = parseManual(guideMarkdown);

describe("Bengali agent guide", () => {
  it("parses with a version and date", () => {
    expect(guide.version).toMatch(/^\d+\.\d+\.\d+$/);
    expect(guide.updated).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  });

  it("explains the screens an agent actually uses", () => {
    const ids = guide.sections.map((s) => s.id);
    for (const required of ["roles", "agent", "report", "trouble", "help"]) {
      expect(ids).toContain(required);
    }
  });

  it("is written in Bengali, not machine-mixed English", () => {
    // Every section body must contain Bengali script. A section that slipped back
    // to English would be unreadable to the people this guide exists for.
    for (const section of guide.sections) {
      const body = section.body.join(" ");
      expect(body, `section ${section.id} has no Bengali`).toMatch(/[\u0980-\u09FF]/);
    }
  });

  it("states the retry cadence the code actually enforces", () => {
    const text = guide.sections.flatMap((s) => s.body).join(" ");
    // 2 hours, 48 hours and 7 days come from no-answer-cadence.ts.
    expect(text).toContain("২ ঘণ্টা");
    expect(text).toContain("৪৮ ঘণ্টা");
    expect(text).toContain("৭ দিন");
  });

  it("does not offer a Coordinator role, which no longer exists", () => {
    // The changelog may mention the word to explain that it was removed; what
    // must not happen is the roles section listing it as something you can be.
    const roles = guide.sections.find((s) => s.id === "roles");
    expect(roles).toBeDefined();
    const offered = roles!.body.join(" ");
    expect(offered).not.toMatch(/Coordinator/);
    // And it must not appear anywhere except where it is explained as removed.
    const explained = new Set(["changelog", "roles"]);
    for (const section of guide.sections) {
      if (explained.has(section.id)) continue;
      expect(section.body.join(" "), `section ${section.id}`).not.toMatch(/Coordinator/);
    }
  });
});
