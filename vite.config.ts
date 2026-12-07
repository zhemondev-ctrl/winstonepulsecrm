// @lovable.dev/vite-tanstack-config already includes the following — do NOT add them manually
// or the app will break with duplicate plugins:
//   - TanStack devtools (dev-only, first), tanstackStart, viteReact, tailwindcss, tsConfigPaths,
//     nitro (build-only using cloudflare as a default target), VITE_* env injection, @ path alias,
//     React/TanStack dedupe, error logger plugins, and sandbox detection (port/host/strictPort).
// You can pass additional config via defineConfig({ vite: { ... }, etc... }) if needed.
import fs from "node:fs";
import path from "node:path";
import { loadEnv } from "vite";
import { defineConfig } from "@lovable.dev/vite-tanstack-config";
import { mcpPlugin } from "@lovable.dev/mcp-js/stacks/tanstack/vite";

// Load non-VITE_ env vars into process.env for server-side code only (email API keys,
// service role key). These are never injected into the client bundle.
const serverEnv = loadEnv(process.env["NODE_ENV"] || "development", process.cwd(), "");
Object.assign(process.env, serverEnv);

// Build-tool guard: refuse to start the preview/build on anything but the pinned
// version (2.26.x crashes the live Worker; drifts to 2.25.3 have blanked previews).
{
  const PINNED_BUILD_TOOL = "2.25.2";
  const installed = JSON.parse(
    fs.readFileSync(
      path.resolve(
        import.meta.dirname,
        "node_modules/@lovable.dev/vite-tanstack-config/package.json",
      ),
      "utf8",
    ),
  ).version as string;
  if (installed !== PINNED_BUILD_TOOL) {
    throw new Error(
      `[build-tool guard] @lovable.dev/vite-tanstack-config is ${installed}, but only ${PINNED_BUILD_TOOL} is supported. ` +
        `Set it back to ${PINNED_BUILD_TOOL} in package.json and reinstall. Preview start refused.`,
    );
  }
}

/**
 * True when this build is producing a Node server rather than a Cloudflare Worker.
 *
 * The Lovable build wrapper forces `cloudflare-module` when it believes it is inside
 * its own sandbox, which is why the check mirrors its two sandbox signals rather than
 * trusting NITRO_PRESET alone.
 */
function isNodeServerTarget(): boolean {
  // An explicit request always wins. This is how CI and the Hostinger deploy build.
  if (process.env["NITRO_PRESET"] === "node-server") return true;
  if (process.env["SERVER_PRESET"] === "node-server") return true;
  // Never infer "Node" from the absence of a sandbox marker. An earlier version did,
  // and this container defines E2B_SANDBOX, which is not one of the markers the build
  // tool checks, so a Cloudflare build silently stopped prerendering (15 pages -> 0)
  // while still reporting a cloudflare preset. Prerender by default; opt out explicitly.
  return false;
}

const BROWSER_ASYNC_HOOKS = path.resolve(
  import.meta.dirname,
  "src/lib/browser-async-hooks-stub.js",
);
const BROWSER_ASYNC_HOOKS_SRC = fs.readFileSync(BROWSER_ASYNC_HOOKS, "utf8");

// TanStack Start's storage context runs `new AsyncLocalStorage()` at module load.
// Vite externalises node:async_hooks for the browser to an empty warning proxy, so
// the constructor is undefined: the throw "AsyncLocalStorage is not a constructor"
// kills the server-function client before it can read the session, and every page
// silently renders signed out with no boards or widgets. Serve a no-op store to
// browser code only — the server keeps the real implementation, which stores the
// request context every server function depends on.
const asyncHooksStub: { name: string; setup(build: any): void } = {
  name: "browser-async-hooks-stub",
  setup(build: any) {
    build.onResolve({ filter: /^node:async_hooks$/ }, () => ({
      path: "node:async_hooks",
      namespace: "async-hooks-stub",
    }));
    build.onLoad({ filter: /.*/, namespace: "async-hooks-stub" }, () => ({
      contents: BROWSER_ASYNC_HOOKS_SRC,
      loader: "js",
    }));
  },
};

// Same swap for the client build, which goes through Vite's plugin container
// rather than esbuild. `options.ssr` keeps the server on the real module.
function browserAsyncHooksStub() {
  return {
    name: "browser-async-hooks-stub",
    enforce: "pre",
    resolveId(id: string, _importer: string | undefined, options?: { ssr?: boolean }) {
      if (id === "node:async_hooks" && !options?.ssr) return BROWSER_ASYNC_HOOKS;
      return null;
    },
  };
}

export default defineConfig({
  plugins: [mcpPlugin(), browserAsyncHooksStub()],
  vite: {
    // Build stamp shown in the nav so staff can confirm which published build they run.
    define: {
      __BUILD_STAMP__: JSON.stringify(new Date().toISOString()),
    },
    // Dev-server host allowlist. Vite refuses unknown Host headers, which breaks
    // remote previews (e.g. a proxied sandbox URL). Ignored by `vite build`, and
    // empty unless the operator opts in, so Lovable/live behaviour is unchanged.
    server: {
      allowedHosts: (process.env["DEV_ALLOWED_HOSTS"] ?? "")
        .split(",")
        .map((h) => h.trim())
        .filter(Boolean),
    },
    // Root cause of "Failed to fetch dynamically imported module" / "Invalid server
    // function ID" after a restart: Vite discovered these deps late on every cold
    // start, re-optimized and force-reloaded, invalidating chunk hashes that open
    // tabs still referenced. Pre-bundling them up front removes that reload.
    //
    // react-start's /client entry is deliberately NOT listed: pre-bundling it drags
    // the storage-context module (and its node:async_hooks import) into a browser
    // chunk, where the shim above is the only thing keeping it alive.
    optimizeDeps: {
      include: [
        "@tanstack/history",
        "@tanstack/router-core",
        "@tanstack/router-core/isServer",
        "@tanstack/router-core/ssr/client",
        "@tanstack/router-core/ssr/server",
        "h3-v2",
        "seroval",
      ],
      esbuildOptions: {
        plugins: [asyncHooksStub],
      },
    },
    // NOTE: there used to be an alias forcing every `entities` import to the
    // hoisted copy at node_modules/entities (v4.5, published before `entities/decode`
    // existed as a subpath). That broke the build once @react-email/render pulled in
    // html-to-text@10 -> htmlparser2@10, which imports `entities/decode` from its own
    // nested entities@7. A bare specifier must now resolve from the importer's own
    // node_modules, which is the default. Do not re-add a global `entities` alias:
    // two major versions of that package are legitimately installed side by side.
    resolve: {
      alias: {
        // Nothing here yet. Keep the block so a targeted alias can be added later.
      },
    },
  },
  tanstackStart: {
    // Redirect TanStack Start's bundled server entry to src/server.ts (our SSR error wrapper).
    // nitro/vite builds from this
    server: { entry: "server" },
    // Prerender the public gateway page to static HTML so first paint skips SSR
    // entirely. Discovery stays off: authenticated workspaces must never be
    // captured into a shared static file.
    pages: [{ path: "/" }],
    prerender: {
      // Node targets only. The prerender pass runs a preview server that calls
      // `default.fetch(...)` on the built entry; nitro's node-server preset exports a
      // listener for `serve()`, not a fetch handler, so prerendering there fails with
      // "server.fetch is not a function" and takes the build's exit code with it.
      //
      // The Cloudflare build keeps prerendering (its entry is a fetch handler, and 15
      // prerendered pages are what make first paint fast). Detect the target the same
      // way the build tool decides: an explicit NITRO_PRESET, or a non-sandbox host.
      enabled: !isNodeServerTarget(),
      autoStaticPathsDiscovery: false,
      // The manual links to /winstone-system-manual.pdf, so the crawler finds it and
      // tries to prerender it as an HTML page. It is a static file served by Workers
      // Assets, not a route: on the cloudflare-module preset the prerender server has
      // no static handler and answers 404, which fails the whole build.
      //
      // `filter` receives the page object ({ path }), not the path string — the
      // regex must be applied to page.path or every file is filtered out. Two public
      // pages link to a committed file, so this must not exclude `public/docs`
      // siblings either (see the collision guard in the lovable vite config).
      filter: (page: { path: string }) =>
        !/\.(pdf|png|jpe?g|svg|webp|ico|txt|xml|zip|apk)$/i.test(page.path),
    },
  },
});
