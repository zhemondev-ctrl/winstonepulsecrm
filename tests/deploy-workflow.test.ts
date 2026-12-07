import { describe, expect, it } from "vitest";
import { readFileSync, existsSync } from "node:fs";

const path = ".github/workflows/deploy-cloudflare.yml";
const wf = readFileSync(path, "utf8");

describe("deploy workflow", () => {
  it("never publishes as a side effect of a push", () => {
    // The whole point of the gate: merging a branch must not reach production.
    expect(wf).not.toMatch(/^\s{2}push:/m);
    expect(wf).toMatch(/workflow_dispatch:/);
  });

  it("requires an explicit confirmation before the job runs", () => {
    expect(wf).toMatch(/if:\s*inputs\.confirm == 'DEPLOY'/);
  });

  it("fails early and clearly when credentials are missing", () => {
    expect(wf).toMatch(/Require credentials/);
    expect(wf).toContain("::error::Missing repository secrets");
  });

  it("builds before it deploys", () => {
    const build = wf.indexOf("npm run build");
    const deploy = wf.indexOf("wrangler@4 deploy");
    expect(build).toBeGreaterThan(-1);
    expect(deploy).toBeGreaterThan(build);
  });

  it("passes the three VITE_ values at build time", () => {
    // They are inlined into the bundle; a Worker secret set afterwards cannot reach
    // the browser, and the app loads but cannot sign in.
    for (const name of [
      "VITE_SUPABASE_URL",
      "VITE_SUPABASE_PROJECT_ID",
      "VITE_SUPABASE_PUBLISHABLE_KEY",
    ]) {
      expect(wf).toContain(name);
    }
  });

  it("smoke-checks that the API answers JSON, not the HTML error page", () => {
    // The case statement rejects any content-type that is not JSON, which is what
    // would catch a regression to the HTML error page.
    expect(wf).toContain("application/json*)");
    expect(wf).toMatch(/not JSON/);
  });

  it("documents the prerequisites", () => {
    expect(existsSync("docs/DEPLOY_CLOUDFLARE_2026-12-07.md")).toBe(true);
    const doc = readFileSync("docs/DEPLOY_CLOUDFLARE_2026-12-07.md", "utf8");
    expect(doc).toMatch(/INACTIVE/); // the database is paused; say so, do not hide it
    expect(doc).toMatch(/rollback/i);
  });
});

describe("deploy prerequisites found by dry run", () => {
  it("writes the wrangler config the deploy step points at", () => {
    // `wrangler deploy --config .output/wrangler.json` used to fail with ENOENT:
    // nitro emits the bundle but not the config. Reproduced with --dry-run.
    const pkg = JSON.parse(readFileSync("package.json", "utf8"));
    expect(pkg.scripts["build:cf"]).toMatch(/write-wrangler-config\.mjs/);
    expect(pkg.scripts["build"]).toBe("vite build"); // Lovable's pipeline stays untouched
    expect(existsSync("scripts/deploy/write-wrangler-config.mjs")).toBe(true);
    const script = readFileSync("scripts/deploy/write-wrangler-config.mjs", "utf8");
    expect(script).toContain('assets: { directory: "public" }');
    expect(script).toContain("nodejs_compat");
  });

  it("dry-runs before publishing", () => {
    expect(wf.indexOf("--dry-run")).toBeLessThan(wf.indexOf("wrangler@4 deploy \\"));
  });

  it("shows the runbook's verification steps are all in it", () => {
    const doc = readFileSync("docs/RUNBOOK_LIVE_2026-12-07.md", "utf8");
    for (const needle of [
      "INACTIVE", // the real blocker is stated
      "Redirect URLs", // auth redirect, or sign-in bounces
      "CNAME", // DNS record type
      "DNS only", // SSL first
      "rollback", // undo path
    ]) {
      expect(doc.toLowerCase()).toContain(needle.toLowerCase());
    }
  });
});
