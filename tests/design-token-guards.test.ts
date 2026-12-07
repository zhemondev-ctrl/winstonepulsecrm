import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const css = readFileSync("src/styles.css", "utf8");
const root = css.slice(css.indexOf(":root {"), css.indexOf("@layer base"));

/**
 * These pin the *defects* that were silent on screen, not a preferred style:
 * a hover lift that resolved to the resting shadow, and small grey text under
 * the WCAG AA ratio. Both looked "fine" in code review and failed in use.
 */
describe("design tokens that must not silently collapse", () => {
  it("hover elevation differs from the resting card shadow", () => {
    const card = /--shadow-card:\s*([^;]+);/.exec(root)?.[1]?.trim();
    const hover = /--shadow-card-hover:\s*([^;]+);/.exec(root)?.[1]?.trim();
    expect(card).toBeTruthy();
    expect(hover).toBeTruthy();
    // `var(--shadow-card)` here means every hover in the app is an invisible no-op.
    expect(hover).not.toBe(card);
    expect(hover).not.toBe("var(--shadow-card)");
  });

  it("muted support text clears WCAG AA on the WinFlux page tint", () => {
    // #F6F8FC page tint; #5B6472 measures 5.63:1 (AA needs 4.5:1 for body text).
    // #77736C measured 4.22:1 on the old ivory page and was rejected.
    expect(root).toContain("--muted-foreground: oklch(from #5b6472 l c h);");
    // The old value may only survive in the explanatory comment above it.
    expect(root).not.toMatch(/--muted-foreground:\s*oklch\(from #77736C/);
  });

  it("does not flatten letter-spacing on every element", () => {
    // Display headings (Winstone Pulse, KPI numerals) rely on their designed
    // tracking; a `[class*="tracking-"]` reset cancelled all of it, including
    // Tailwind's own tracking-tight used on 90+ headings.
    expect(css).not.toMatch(/\[class\*="tracking-"\]\s*\{\s*letter-spacing:\s*0/);
  });

  it("keeps the Google sign-in mark's brand colours as tokens, not literals in JSX", () => {
    for (const name of ["blue", "green", "yellow", "red"]) {
      expect(root).toContain(`--google-brand-${name}:`);
    }
    const route = readFileSync("src/routes/it-access.tsx", "utf8");
    expect(route).not.toMatch(/#(?:4285F4|34A853|FBBC05|EA4335)/);
    expect(route).toContain("var(--google-brand-blue)");
  });

  it("gives the skip link a real style and a focus state", () => {
    expect(css).toMatch(/\.skip-link\s*\{[\s\S]*?translateY\(-200%\)/);
    expect(css).toMatch(/\.skip-link:focus[^{]*\{[\s\S]*?transform:\s*translateY\(0\)/);
  });

  it("scopes hover-only affordances to devices that have hover", () => {
    const hoverBlocks = [...css.matchAll(/\.kpi-tile:hover[^{]*\{/g)];
    expect(hoverBlocks.length).toBeGreaterThan(0);
    const idx = css.indexOf(".kpi-tile:hover");
    const before = css.slice(Math.max(0, idx - 400), idx);
    expect(before).toContain("@media (hover: hover)");
  });
});

describe("gateway page honesty and structure", () => {
  const page = readFileSync("src/routes/index.tsx", "utf8");

  it("never hardcodes a green 'online' claim", () => {
    // It used to say "Server online" unconditionally while /api/public/smoke
    // reported 8/10 for the same deployment.
    expect(page).not.toMatch(
      /className="[^"]*bg-live[^"]*"[^>]*\/>\s*<span[^>]*>\s*<span lang="en" className="block">Server online/,
    );
    expect(page).toContain("/api/public/smoke");
    expect(page).toContain("Status unverified");
  });

  it("does not put block content inside a paragraph", () => {
    // A <p> holding a block <span> or a link is auto-closed by the HTML parser.
    expect(page).not.toMatch(
      /<p[^>]*>\s*<span lang="en" className="block">Already signed in<\/span>\s*<Link/,
    );
  });

  it("uses gold-ink, not decorative gold, for small text", () => {
    expect(page).not.toMatch(/text-gold hover:underline/); // 2.17:1 links
    expect(page).toContain("text-gold-ink");
  });
});
