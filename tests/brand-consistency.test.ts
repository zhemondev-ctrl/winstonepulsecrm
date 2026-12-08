import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";

import { BRAND_NAME, BRAND_TITLE, ANDROID_APP_NAME, ANDROID_PACKAGE } from "@/lib/brand";

/**
 * The rename was done in passes, and each pass missed something: the web UI kept the
 * old product name in 53 files, the Android screens in five, the APK that was
 * *downloaded* was still called winstone-pulse.apk, and the social card advertised
 * the old brand to every shared link. These tests exist so a future edit cannot
 * quietly bring any of it back.
 */

function walk(dir: string, out: string[] = []): string[] {
  for (const entry of readdirSync(dir)) {
    const path = join(dir, entry);
    if (statSync(path).isDirectory()) walk(path, out);
    else out.push(path);
  }
  return out;
}

const isSource = (p: string) => /\.(ts|tsx)$/.test(p) && !p.includes(".test.");

describe("the product name appears nowhere it should not", () => {
  it("has no 'Winstone Pulse' left in the web source", () => {
    const offenders = walk("src")
      .filter(isSource)
      .filter((p) => readFileSync(p, "utf8").includes("Winstone Pulse"));
    expect(offenders).toEqual([]);
  });

  it("has no 'Winstone Pulse' left in the Android sources or resources", () => {
    const offenders = [...walk("android/app/src/main/java"), ...walk("android/app/src/main/res")]
      .filter((p) => /\.(kt|xml)$/.test(p))
      .filter((p) => readFileSync(p, "utf8").includes("Winstone Pulse"));
    expect(offenders).toEqual([]);
  });

  it("names the brand from one module, not a literal", () => {
    expect(BRAND_NAME).toBe("WinFlux");
    expect(BRAND_TITLE).toContain("WinFlux");
    expect(ANDROID_APP_NAME).toBe("WinFlux Connect");
    // Load-bearing: changing the package id makes Android treat a new build as a
    // different app, so anyone who already installed it can never update.
    expect(ANDROID_PACKAGE).toBe("com.winstone.connect");
  });
});

describe("what the agent downloads carries the current name", () => {
  it("offers the APK as winflux-connect.apk from both entry points", () => {
    for (const f of ["src/components/crm/AppShell.tsx", "src/components/crm/InstallAppButton.tsx"]) {
      const src = readFileSync(f, "utf8");
      expect(src, f).toContain("winflux-connect.apk");
      expect(src, f).not.toContain("winstone-pulse.apk");
    }
  });

  it("keeps the legacy storage object as a fallback, so the live APK still resolves", () => {
    // The object already uploaded is still named for the old brand. Dropping the
    // fallback would 404 every existing download link.
    const route = readFileSync("src/routes/api/public/download/apk.ts", "utf8");
    expect(route).toContain('download("winflux-connect.apk")');
    expect(route).toContain('download("winstone-pulse.apk")');
    expect(route).toContain('filename="winflux-connect.apk"');
  });

  it("leaves the migration bundle format id alone", () => {
    // A bundle written before the rename must stay readable: this is a format
    // identifier, not branding.
    const src = readFileSync("src/routes/migration-export.tsx", "utf8");
    expect(src).toContain('kind: "winstone-pulse-migration-bundle"');
    expect(src).toContain("winflux-migration-");
  });
});

describe("shared links advertise the current brand", () => {
  it("points og:image and twitter:image at a WinFlux card", () => {
    const home = readFileSync("src/routes/index.tsx", "utf8");
    expect(home).toContain("/social/winflux-social.png");
    expect(home).not.toContain("winstone-pulse.jpg");
  });

  it("ships that card at the size crawlers require", () => {
    // 1200x630 is what Facebook, WhatsApp and Twitter crop to; anything else gets
    // letterboxed or downscaled into a thumbnail of the old logo.
    const png = readFileSync("public/social/winflux-social.png");
    const width = png.readUInt32BE(16);
    const height = png.readUInt32BE(20);
    expect([width, height]).toEqual([1200, 630]);
    // And it is a real PNG, not an empty placeholder.
    expect(png.subarray(1, 4).toString("ascii")).toBe("PNG");
    expect(png.length).toBeGreaterThan(4000);
  });

  it("keeps one renderer for the mark, so card and icon cannot drift", () => {
    const social = readFileSync("scripts/brand/render-social.mjs", "utf8");
    expect(social).toContain('from "./icon-mark.mjs"');
    expect(social).toMatch(/renderMark\(/);
  });
});
