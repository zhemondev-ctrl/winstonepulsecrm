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
    // Verified 2026-12-07: the project is running but empty. Claiming it is paused
    // would send the owner to a restore that cannot help.
    expect(doc).toMatch(/ACTIVE_HEALTHY/);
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
      "ACTIVE_HEALTHY", // the real state of the database is stated, not assumed
      "Redirect URLs", // auth redirect, or sign-in bounces
      "CNAME", // DNS record type
      "DNS only", // SSL first
      "rollback", // undo path
    ]) {
      expect(doc.toLowerCase()).toContain(needle.toLowerCase());
    }
  });
});

describe("corrections the owner required", () => {
  const runbook = readFileSync("docs/RUNBOOK_LIVE_2026-12-07.md", "utf8");

  it("does not claim a plain CNAME is enough for a Custom Domain", () => {
    // Cloudflare's docs: a Custom Domain needs an active Cloudflare zone, and
    // Cloudflare creates the DNS record itself. The first version of this runbook
    // said a Hostinger CNAME to workers.dev would work. It would not.
    expect(runbook).toMatch(/An active Cloudflare zone|active Cloudflare zone/);
    expect(runbook).toMatch(/Cloudflare নিজেই|Cloudflare creates/i);
    expect(runbook).toMatch(/পথ B|Path B/i); // the honest zero-risk alternative
  });

  it("forbids a workers.dev wildcard in the auth redirect list", () => {
    // The runbook *quotes* the wildcard only to forbid it, so asserting its absence
    // would fail on the warning itself. Assert the shape instead: every redirect URL
    // listed in the config block must be a concrete host, and the wildcard may only
    // appear on a line that also says not to use it.
    // The warning wraps across lines, so the check is per sentence, not per line.
    const wildcardSentences = runbook
      .split(/(?<=।)|\n\n/)
      .filter((part) => part.includes("*.workers.dev"));
    expect(wildcardSentences.length).toBeGreaterThan(0); // the warning really is there
    for (const sentence of wildcardSentences) {
      expect(sentence).toMatch(/দেবেন না|not use|forbid/i);
    }
    // The config block must name the real Worker hostname, not a pattern.
    expect(runbook).toMatch(/winflux-crm\.<account>\.workers\.dev\/auth/);
  });

  it("gives staging its own Worker so a staging deploy cannot overwrite production", () => {
    // write-wrangler-config.mjs defaults the Worker to `winflux-crm` and there is no
    // `deploy` trigger on push, so the only protection is the workflow passing a
    // different WORKER_NAME. Without it, "staging" republishes production.
    expect(wf).toMatch(/name=winflux-crm-staging/);
    expect(wf).toMatch(/WORKER_NAME: \$\{\{ steps\.target\.outputs\.name \}\}/);
    // And the generator must actually honour the variable.
    const writer = readFileSync("scripts/deploy/write-wrangler-config.mjs", "utf8");
    expect(writer).toMatch(/process\.env\.WORKER_NAME/);
  });

  it("keeps the existing production Site URL untouched", () => {
    expect(runbook).toContain("https://crm.winstonebd.com");
    expect(runbook).toMatch(/অপরিবর্তিত/);
  });

  it("states the verified Supabase situation instead of a stale INACTIVE claim", () => {
    // Verified 2026-12-07 through the connected Supabase account: both projects are
    // ACTIVE_HEALTHY but have zero public tables and zero auth users, and the real
    // production ref is not reachable from that account. The runbook must not send
    // the owner to "restore" a project that is already running and already empty.
    expect(runbook).toMatch(/ACTIVE_HEALTHY/);
    expect(runbook).toContain("rdqtnggktqtoulrgcmkp");
    expect(runbook).toContain("siepfegeubbqwhodyxcg");
    expect(runbook).toMatch(/৪০৩|403/); // access denial is stated, not glossed over
    expect(runbook).toMatch(/খালি/); // and so is the emptiness
    expect(runbook).not.toMatch(/Restore project\b.*প্ল্যান/); // the old wrong step
  });

  it("records the measured platform limits and names the real CPU risk", () => {
    expect(runbook).toContain("16.9 MiB");
    expect(runbook).toContain("394");
    expect(runbook).toMatch(/CPU.{0,12}10 ms|১০ ms/);
    expect(runbook).toMatch(/মাপা হয়নি/); // honest: never deployed, so unmeasured
  });

  it("documents migration 0168 as reviewed but not applied", () => {
    const doc = readFileSync("docs/MIGRATION_0168_REVIEW_2026-12-07.md", "utf8");
    expect(doc).toMatch(/প্রয়োগ করা হয় \*\*নেই\*\*|not applied/i);
    expect(doc).toMatch(/ব্যাকআপ/); // backup is mandatory first
    expect(doc).toMatch(/034|IF NOT EXISTS/); // the re-run hazard is stated
    // All four tables it touches are new, which is why data loss is not a risk.
    expect(doc).toMatch(/চারটিই নতুন|all four are new/i);
  });
});
