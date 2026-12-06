import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

import { langFromStored } from "@/lib/i18n";

describe("UI language default", () => {
  it("keeps the homepage English-only (owner decision 2026-10-27)", () => {
    const home = readFileSync("src/routes/index.tsx", "utf8");
    // Drop the shared error boundary first: PageLoadFailure is deliberately
    // bilingual so a Bengali-speaking agent understands a failure on any page.
    // That is the failure path, not the homepage copy this test protects.
    const copy = home.replace(
      /errorComponent:\s*\(\{[^}]*\}\)\s*=>\s*\([\s\S]*?\)\s*,\n|errorComponent:\s*\([\s\S]*?\n  \),\n/,
      "",
    );
    expect(copy).not.toMatch(/[\u0980-\u09ff]/);
    expect(copy).not.toContain('lang="bn"');
  });

  it("opens in English when no language was saved", () => {
    expect(langFromStored(null)).toBe("en");
  });

  it("keeps a saved Bengali choice", () => {
    expect(langFromStored("bn")).toBe("bn");
  });

  it("falls back to English for an unexpected stored value", () => {
    expect(langFromStored("fr")).toBe("en");
  });
});
