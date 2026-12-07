/**
 * Nitro emits the Worker bundle into .output but leaves the deploy config to the
 * caller. Without it, `wrangler deploy --config .output/wrangler.json` fails with
 * ENOENT — which is exactly how the first version of the deploy workflow would have
 * failed on its first real run.
 *
 * Written after every build so the two cannot drift: `assets.directory` has to point
 * at `public`, because that is what serves the icons, the manual PDF and every
 * prerendered page. The Worker bundle itself is everything else.
 *
 * A dry run proves the artefact is deployable without any credentials:
 *   npx wrangler deploy --config .output/wrangler.json --dry-run
 */
import { writeFileSync } from "node:fs";

const config = {
  name: process.env.WORKER_NAME ?? "winflux-crm",
  main: "server/index.mjs",
  compatibility_date: "2026-12-01",
  // Supabase, pdf-lib and the email templates use Node built\-ins.
  compatibility_flags: ["nodejs_compat"],
  assets: { directory: "public" },
};

// Only .output: `vite build` writes there, while Lovable's sandbox mode writes dist/
// and manages its own config. Writing into dist/ here would create a second source of
// truth for the same bundle.
writeFileSync(".output/wrangler.json", `${JSON.stringify(config, null, 2)}\n`);
console.log("[deploy-config] wrote .output/wrangler.json");
