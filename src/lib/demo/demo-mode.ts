/**
 * Read-only demo build.
 *
 * The flag is baked in at build time (`VITE_WINFLUX_DEMO=1 npm run build:demo`), which
 * is the only thing that turns it on. A normal `npm run build:node` — the one the deploy
 * script and the workflows run — inlines `false`, and a minifier drops every branch
 * below. There is no runtime switch, no cookie, no query parameter: a live deployment
 * cannot be argued into demo mode.
 *
 * When it is on, three things happen and nothing else:
 *   1. `useMyAccount` answers with the demo HQ account, so the shell renders its real
 *      gates instead of the sign-in wall.
 *   2. `useSnapshot` answers with the fixtures in `demo-data.ts`.
 *   3. Every server-function call from the browser is refused, so no screen can read
 *      or write the database — not by accident, and not by clicking something.
 *
 * The point of (3): a demo that talks to production is not a demo, and a "read-only"
 * label enforced only by CSS is not read-only. Refusing at the transport is the part a
 * user cannot click past.
 */

// Dot access, not a bracket lookup: Vite inlines a statically-known property and leaves
// a bracket lookup to the runtime, where this value does not exist.
export const DEMO_MODE = import.meta.env.VITE_WINFLUX_DEMO === "1";

/** Shown in the ribbon and in the console. Short enough for a phone header. */
export const DEMO_NOTICE_BN = "ডেমো — শুধু দেখা, কিছু সেভ হয় না";
export const DEMO_NOTICE_EN = "Demo — read-only, nothing is saved";

let installed = false;

/**
 * Blocks the server-function transport for the lifetime of the tab.
 *
 * TanStack Start posts every `createServerFn` call to `/_serverFn/<id>`. Refusing that
 * prefix is narrower than refusing all `fetch`: the Supabase client and static assets
 * keep working, so the shell still loads and the pages still paint.
 */
export function installDemoGuards() {
  if (!DEMO_MODE || installed || typeof window === "undefined") return;
  installed = true;

  const original = window.fetch.bind(window);
  window.fetch = async (input: RequestInfo | URL, init?: RequestInit) => {
    const url =
      typeof input === "string" ? input : input instanceof URL ? input.pathname : input.url;
    const path = url.startsWith("http") ? new URL(url).pathname : url;
    if (path.startsWith("/_serverFn/")) {
      throw new Error(
        "Demo build: server functions are disabled, so this screen has no live data. Nothing was saved.",
      );
    }
    return original(input, init);
  };

  // One line in the console, so nobody wonders why a panel is quiet.
  console.info(`[WinFlux] ${DEMO_NOTICE_EN}. Server calls are refused; data is fixture data.`);
}
