import { createFileRoute } from "@tanstack/react-router";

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
const REQUIRED = ["SUPABASE_URL", "SUPABASE_PUBLISHABLE_KEY", "SUPABASE_SERVICE_ROLE_KEY"] as const;

export const Route = createFileRoute("/api/public/health")({
  server: {
    handlers: {
      GET: () => {
        const missing = REQUIRED.filter((name) => !process.env[name]);
        const body = {
          ok: missing.length === 0,
          app: "winflux",
          checkedAt: new Date().toISOString(),
          env: Object.fromEntries(REQUIRED.map((name) => [name, process.env[name] ? "set" : "missing"])),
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
