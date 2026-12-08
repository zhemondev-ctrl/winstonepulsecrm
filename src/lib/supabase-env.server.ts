/**
 * One place that answers "where is the database, and with which key".
 *
 * The same value has two names in this project. The browser bundle needs
 * `VITE_SUPABASE_*` because Vite inlines anything with that prefix at build time; the
 * server reads `SUPABASE_*` from the process environment, which is what Vercel and
 * Cloudflare Workers inject.
 *
 * Before this file, a deployment that set only the `VITE_` pair — the natural thing to
 * do, since those are the names the build documents — booted, served every page, and
 * then failed every server function with "Missing Supabase environment variable(s)".
 * Reading both names here means one dashboard configuration works for both halves of
 * the app.
 *
 * Server-only: never import this from a component.
 */

const read = (primary: string, fallback: string): string | undefined => {
  const value = process.env[primary] ?? process.env[fallback];
  return value && value.length > 0 ? value : undefined;
};

/** `https://<ref>.supabase.co`, without a trailing slash. */
export function supabaseUrl(): string | undefined {
  return read("SUPABASE_URL", "VITE_SUPABASE_URL")?.replace(/\/+$/, "");
}

/** The public key. Safe to expose to a browser; it grants nothing on its own. */
export function supabasePublicKey(): string | undefined {
  return (
    read("SUPABASE_PUBLISHABLE_KEY", "VITE_SUPABASE_PUBLISHABLE_KEY") ??
    process.env["SUPABASE_ANON_KEY"] ??
    process.env["VITE_SUPABASE_ANON_KEY"]
  );
}

/** The admin key. Bypasses row level security — never send it to a browser. */
export function supabaseServiceRoleKey(): string | undefined {
  return read("SUPABASE_SERVICE_ROLE_KEY", "SUPABASE_SERVICE_ROLE_KEY");
}

/** Which names to print in an error, so a deploy tells you what to add. */
export function missingSupabaseEnv(keys: Array<"url" | "public" | "service">): string[] {
  const missing: string[] = [];
  if (keys.includes("url") && !supabaseUrl()) missing.push("SUPABASE_URL (or VITE_SUPABASE_URL)");
  if (keys.includes("public") && !supabasePublicKey())
    missing.push("SUPABASE_PUBLISHABLE_KEY (or VITE_SUPABASE_PUBLISHABLE_KEY)");
  if (keys.includes("service") && !supabaseServiceRoleKey()) missing.push("SUPABASE_SERVICE_ROLE_KEY");
  return missing;
}
