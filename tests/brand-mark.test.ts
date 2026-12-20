import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

import { BRAND_COLORS, BRAND_NAME } from "@/lib/brand";
import { markSvg } from "../scripts/brand/icon-mark.mjs";

/**
 * The mark used to exist three times: a bitmap on the CDN, an SVG in public/icons, and a
 * renderer in scripts/brand. They drifted — the icon was a two-stroke "W" that turned to
 * mush at 32px while the header showed a photo logo of the old brand.
 *
 * These pin the single source and the one consumer, so the next rebrand cannot ship a
 * header mark that is not the icon the phone installs.
 */
describe("one mark, one geometry", () => {
  const icon = readFileSync("scripts/brand/icon-mark.mjs", "utf8");

  it("draws the bolt and the steps the app header also draws", () => {
    // The bolt path, as it appears in both the rasteriser and BrandMark.
    expect(icon).toContain("[355, 40]");
    expect(icon).toContain("[223, 250]");
    const svg = readFileSync("src/components/crm/BrandMark.tsx", "utf8");
    expect(svg).toContain("M355 40 223 250");
    // Two steps, back to front.
    expect(svg).toContain("M89 412h134v38H89z");
    expect(svg).toContain("M169 352h154v38H169z");
  });

  it("takes both colours from the brand module rather than a literal in JSX", () => {
    const svg = readFileSync("src/components/crm/BrandMark.tsx", "utf8");
    expect(svg).toContain("var(--brand-navy)");
    expect(svg).toContain("var(--brand-blue)");
    expect(svg).not.toMatch(/#[0-9a-fA-F]{3,8}/);
    // And the CSS tokens are the sampled values, not eyeballed neighbours.
    const css = readFileSync("src/styles.css", "utf8");
    expect(css).toContain(`--brand-navy: oklch(from ${BRAND_COLORS.midnightNavy.toLowerCase()} l c h);`);
    expect(css).toContain(`--brand-blue: oklch(from ${BRAND_COLORS.electricBlue.toLowerCase()} l c h);`);
  });

  it("no longer ships the old photo logo anywhere in the web app", () => {
    const files = ["src/components/crm/AppShell.tsx", "src/components/crm/NavSidebar.tsx", "src/routes/index.tsx", "src/routes/signin.tsx", "src/routes/auth.tsx"];
    for (const f of files) {
      expect(readFileSync(f, "utf8"), f).not.toContain("winstone-properties-logo");
    }
    expect(readFileSync("src/routes/index.tsx", "utf8")).toContain("<BrandMark");
  });

  it("renders every icon size from that one function", () => {
    const renderer = readFileSync("scripts/brand/render-icons.mjs", "utf8");
    for (const target of ["icon-512", "icon-192", "favicon-32", "apple-touch-icon", "icon-maskable-512", "ic_launcher_foreground"]) {
      expect(renderer, target).toContain(target);
    }
    // The maskable and adaptive variants must inset the art, or a launcher crop eats it.
    expect(renderer).toMatch(/icon-maskable-512\.png", 512, "tile", 0\.7/);
    expect(renderer).toMatch(/ic_launcher_foreground\.png", \d+, "transparent", 0\.62/);
  });

  it("ships a vector that is generated, not hand-drawn", async () => {
    // public/icons/winflux-mark.svg was a hand-traced "W" that outlived the rebrand:
    // nothing imported it, so nothing broke. It is now written by the same source as
    // the PNGs, and this compares the committed file with a fresh render — the only
    // way the two can stay honest without a build step.
    const committed = readFileSync("public/icons/winflux-mark.svg", "utf8");
    expect(committed).toBe(markSvg());
    // The bolt, in vector form, from the same coordinates.
    expect(committed).toContain("355,40 223,250");
    expect(committed).toContain(BRAND_COLORS.electricBlue);
    // And the old two-stroke W is gone, not sitting beside it.
    expect(committed).not.toContain("M 92 150");
    expect(readFileSync("scripts/brand/render-icons.mjs", "utf8")).toContain(
      "public/icons/winflux-mark.svg",
    );
  });

  it("keeps the manifest and the browser chrome on the same navy", () => {
    const manifest = JSON.parse(readFileSync("public/manifest.webmanifest", "utf8"));
    expect(manifest.theme_color).toBe(BRAND_COLORS.midnightNavy);
    expect(manifest.short_name).toBe(BRAND_NAME);
    expect(readFileSync("src/routes/__root.tsx", "utf8")).toContain("BRAND_COLORS.midnightNavy");
  });
});
