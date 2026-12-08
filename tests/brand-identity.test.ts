import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { BRAND_COLORS, BRAND_NAME, BRAND_TAGLINE } from "@/lib/brand";

describe("brand identity", () => {
  it("uses the name the owner chose", () => {
    expect(BRAND_NAME).toBe("WinFlux");
    expect(BRAND_TAGLINE).toBe("Beyond CRM. Built for Execution.");
  });

  it("keeps the logo's sampled colours", () => {
    // Same palette as README.md and the Android launcher; drift here is how a
    // product ends up with two blues. Adds a fourth: each build must not invent one.
    expect(BRAND_COLORS.midnightNavy).toBe("#002161");
    expect(BRAND_COLORS.electricBlue).toBe("#0063FE");
    expect(Object.keys(BRAND_COLORS)).toHaveLength(3);
  });

  it("never changes the Android package id", () => {
    const gradle = readFileSync("android/app/build.gradle.kts", "utf8");
    expect(gradle).toContain('applicationId = "com.winstone.connect"');
  });

  it("never changes the APK signer subject", () => {
    // ApkInstallCard verifies this exact string against the published certificate.
    const src = readFileSync("src/lib/apk-release.ts", "utf8");
    expect(src).toContain('"CN=Winstone Connect, O=Winstone, C=BD"');
  });
});
