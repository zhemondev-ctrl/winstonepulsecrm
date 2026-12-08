import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const source = readFileSync(".github/workflows/android-test-apk.yml", "utf8");
// Comments explain what the workflow must NOT do (it references the official
// release script by name), so behaviour is asserted on the executable lines only.
const workflow = source
  .split("\n")
  .filter((line) => !line.trimStart().startsWith("#"))
  .join("\n");
const tests = readFileSync(".github/workflows/android-tests.yml", "utf8");
const release = readFileSync(".github/workflows/android-release.yml", "utf8");

/**
 * `android-tests.yml` proves the app builds but keeps APKs off its upload path.
 * The separate `android-test-apk.yml` is the only workflow that publishes an
 * installable file, and only as a debug-key test build. These tests pin that
 * separation so a convenient APK job can never quietly become the release path.
 */
describe("Installable test APK workflow", () => {
  it("is started only by hand and never by push or pull request", () => {
    const trigger = workflow.slice(workflow.indexOf("on:"), workflow.indexOf("permissions:"));
    expect(trigger).toMatch(/workflow_dispatch:/);
    expect(trigger).not.toMatch(/^\s+(push|pull_request|schedule):/m);
  });

  it("has no access to signing secrets", () => {
    expect(workflow).not.toMatch(/\$\{\{\s*secrets\./);
    expect(workflow).not.toMatch(/secrets:/);
  });

  it("never uses the official release script, keystores or signing values", () => {
    expect(workflow).not.toMatch(/build-signed-apk/);
    expect(workflow).not.toMatch(/RELEASE_STORE|WINSTONE_KEY|ANDROID_KEYSTORE_BASE64/);
    for (const wf of [workflow]) {
      expect(wf).not.toMatch(/actions\/cache@/);
      expect(wf).not.toMatch(/cache-encryption-key/);
      expect(wf).not.toMatch(/configuration-cache/i);
    }
    // Gradle caches dependencies only, read-only.
    expect(workflow).toMatch(/gradle\/actions\/setup-gradle@v4[\s\S]*?cache-read-only: true/);
  });

  it("refuses to publish anything but a separately packaged test build", () => {
    expect(workflow).toContain("com.winstone.connect.test");
    expect(workflow).toContain("com.winstone.connect.sandbox");
    expect(workflow).toContain("refusing to publish a release-package APK");
  });

  it("keeps PR and fork runs off the artifact path", () => {
    expect(workflow).toMatch(/if: github\.repository_owner == 'zhemondev-ctrl'/);
  });

  it("publishes only the APK, its checksum and build info, short-lived", () => {
    const upload = workflow.slice(workflow.indexOf("Upload test APK"));
    expect(upload).toMatch(/path: android\/build\/test-apk\//);
    expect(upload).toMatch(/retention-days: 7/);
    expect(upload).not.toMatch(/local\.properties|\.jks|\.keystore|RUNNER_TEMP/);
  });

  it("records the public signer digest but never a key file", () => {
    // The binary is resolved from the SDK build-tools dir, so it is quoted as a
    // variable rather than a bare command; what matters is that only the public
    // certificate is read.
    expect(workflow).toMatch(/apksigner"? verify --print-certs/);
    expect(workflow).not.toMatch(/keytool|storepass|keypass/);
  });

  it("the existing tests workflow still uploads no APK", () => {
    expect(tests).not.toMatch(/^[ \t]+android\/[^\n]*\.apk\s*$/m);
    expect(tests).not.toContain("${{ secrets.");
    expect(tests).toContain(":app:assembleRelease :app:assembleSandbox");
  });

  it("the official release workflow remains the only signed, version-pinned path", () => {
    expect(release).toMatch(/on:\s+workflow_dispatch:/);
    expect(release).toMatch(/default: "2\.22"/);
    expect(release).toMatch(/default: "33"/);
    expect(release).toContain("scripts/build-signed-apk.sh");
  });
});
