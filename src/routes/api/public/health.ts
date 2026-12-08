import { createFileRoute } from "@tanstack/react-router";

import {
  supabasePublicKey,
  supabaseServiceRoleKey,
  supabaseUrl,
} from "@/lib/supabase-env.server";

/**
 * GET /api/public/health
 *
 * Answers from the Worker itself, with no database round trip, so it separates two
 * failures that otherwise look identical from outside:
 *
 *   - the Worker is not deployed / the route is not wired → connection error
 *   - the Worker is fine but the database or its secrets are not → this still says
 *     "ok" and the CRM pages are the ones that fail
 *
 * It reports only whether each variable is *present*, never a value, and never the
 * project host — the publishable key that ships in the bundle is not a secret, but
 * there is no reason to print infrastructure detail either.
 */
// Asked through the same resolver the app uses, so this endpoint cannot report
// "ok" for a configuration the server functions would still reject.
const CHECKS = [
  ["SUPABASE_URL or VITE_SUPABASE_URL", supabaseUrl],
  ["SUPABASE_PUBLISHABLE_KEY or VITE_SUPABASE_PUBLISHABLE_KEY", supabasePublicKey],
  ["SUPABASE_SERVICE_ROLE_KEY", supabaseServiceRoleKey],
] as const;

export const Route = createFileRoute("/api/public/health")({
  server: {
    handlers: {
      GET: () => {
        const env = Object.fromEntries(
          CHECKS.map(([name, read]) => [name.split(" ")[0], read() ? "set" : "missing"]),
        );
        const missing = CHECKS.filter(([, read]) => !read()).map(([name]) => name);
        const body = {
          ok: missing.length === 0,
          app: "winflux",
          checkedAt: new Date().toISOString(),
          env,
        };
        return new Response(JSON.stringify(body), {
          status: 200,
          headers: {
            "content-type": "application/json; charset=utf-8",
            // Never cached: this is the one endpoint that must always tell the truth.
            "cache-control": "no-store",
          },
        });
      },
    },
  },
});
