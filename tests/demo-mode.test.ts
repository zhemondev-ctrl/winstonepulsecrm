import { describe, expect, it } from "vitest";
import { readFileSync, readdirSync } from "node:fs";

/**
 * The demo build exists so an owner can look at the real screens without a database.
 * The risk is the opposite direction: that the same switch reaches production and a
 * live CRM starts serving invented leads. These tests are the fence — they check that
 * the flag is build-time only, that no deploy path sets it, and that the demo refuses
 * the server-function transport instead of trusting a label that says "read-only".
 */

const read = (p: string) => readFileSync(p, "utf8");
const pkg = JSON.parse(read("package.json")) as { scripts: Record<string, string> };

describe("demo is a build, not a switch", () => {
  it("is turned on by exactly one script", () => {
    expect(pkg.scripts["build:demo"]).toContain("VITE_WINFLUX_DEMO=1");
    // Every other build must stay production. If one of these grew the flag, a normal
    // deploy would start serving fixture data.
    for (const script of ["build", "build:node", "build:cf"]) {
      expect(pkg.scripts[script]).not.toContain("VITE_WINFLUX_DEMO");
    }
  });

  it("is not set by any deploy path", () => {
    const workflows = readdirSync(".github/workflows").map((f) => `.github/workflows/${f}`);
    for (const file of workflows) {
      expect(read(file)).not.toContain("VITE_WINFLUX_DEMO");
    }
    expect(read("deploy/hostinger/deploy.sh")).not.toContain("VITE_WINFLUX_DEMO");
    expect(read("deploy/hostinger/winflux.service")).not.toContain("VITE_WINFLUX_DEMO");
  });

  it("reads the flag nothing else but the build inlines", () => {
    const mode = read("src/lib/demo/demo-mode.ts");
    // Dot access is the part that works: a bracket lookup is not inlined by the build,
    // which is exactly how the first demo build shipped with an inert flag.
    expect(mode).toContain("import.meta.env.VITE_WINFLUX_DEMO === \"1\"");
    // No query parameter, no cookie, no localStorage: a live build cannot be argued
    // into demo mode from the browser.
    expect(mode).not.toMatch(/searchParams|localStorage|document\.cookie/);
  });
});

describe("read-only is enforced, not advertised", () => {
  const mode = read("src/lib/demo/demo-mode.ts");

  it("refuses the server-function transport", () => {
    // TanStack Start posts every createServerFn call here. Refusing the prefix means no
    // screen can read or write the database, whatever a user clicks.
    expect(mode).toContain('path.startsWith("/_serverFn/")');
    expect(mode).toContain("throw new Error");
  });

  it("is installed once per tab and only in the browser", () => {
    expect(mode).toContain("if (!DEMO_MODE || installed || typeof window === \"undefined\") return;");
    expect(read("src/routes/__root.tsx")).toContain("installDemoGuards()");
  });

  it("says so on screen, and cannot be dismissed", () => {
    const ribbon = read("src/components/crm/DemoRibbon.tsx");
    expect(ribbon).toContain("DEMO_NOTICE_BN");
    // A dismissable banner is how a screenshot of fake data outlives the demo.
    expect(ribbon).not.toMatch(/onClick|useState|close/);
    expect(read("src/routes/__root.tsx")).toContain("<DemoRibbon />");
  });

  it("skips the gates that describe a real floor", () => {
    const root = read("src/routes/__root.tsx");
    for (const gate of [
      "MustChangePasswordGate",
      "FloorLockGate",
      "MaintenanceGate",
      "TemporaryClosureNotice",
    ]) {
      expect(root).toMatch(new RegExp(`!DEMO_MODE && <${gate} />`));
    }
  });

  it("signs itself in so the shell renders, without a session", () => {
    const session = read("src/lib/session.ts");
    expect(session).toContain("DEMO_ACCOUNT");
    expect(session).toMatch(/if \(DEMO_MODE\) return \{ account: DEMO_ACCOUNT/);
    // And it must not ask the server for an account in the meantime.
    expect(session).toContain("enabled: !DEMO_MODE,");
  });

  it("answers the board from fixtures instead of the database", () => {
    const data = read("src/lib/crm-data.ts");
    expect(data).toContain("DEMO_SNAPSHOT");
    expect(data).toContain("enabled: !DEMO_MODE && !accountPending");
  });
});

describe("the fixtures are shaped like the rows they stand in for", () => {
  const fixtures = read("src/lib/demo/demo-data.ts");

  it("builds every row through a complete default, so no column is undefined", () => {
    // A missing column renders as "NaN" or an empty cell the first time a panel reads
    // it; the factories above each row are what prevent that.
    expect(fixtures).toContain("const lead = (over: Partial<Lead>");
    expect(fixtures).toContain("const call = (over: Partial<CallRecording>");
    expect(fixtures).toContain("const profile = (over: Partial<Profile>");
  });

  it("covers the states the screens are built to show", () => {
    for (const state of [
      '"hot"', // a lead to call first
      '"warm"', // and one to follow up
      '"pending"', // not reached yet
      '"closed"', // finished, so the board can prove it hides it
      "carried", // carried over from yesterday
      "follow_up",
      "proposal",
      "booking",
      "no_answer", // a call that did not connect
      "positive", // sentiment the charts group by
    ]) {
      expect(fixtures).toContain(state);
    }
  });

  it("uses obviously fictional numbers, so nobody dials a stranger", () => {
    // Valid Bangladeshi shape (so the formatters render them) but a run of zeros in the
    // middle: no live line. A demo that ships plausible real numbers is a liability.
    expect(fixtures).toContain("01700000001");
    expect(fixtures).toMatch(/017000000\d{2}/);
    expect(fixtures).not.toContain("018123456");
    expect(fixtures).toContain("winflux.local");
  });

  it("dates the work for today, so the desk has something to show", () => {
    expect(fixtures).toContain("const today = new Date().toISOString().slice(0, 10)");
    expect(fixtures).toContain("work_date: today");
  });
});
