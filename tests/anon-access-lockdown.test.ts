import { readFileSync, readdirSync } from "node:fs";
import { describe, expect, it } from "vitest";

/**
 * The publishable key is inlined into the browser bundle (`VITE_SUPABASE_...`), so
 * anyone who opens the page source has it. Everything in the database must therefore
 * assume that key is public.
 *
 * These tests exist because the gap they describe was real: a generated policy
 * `FOR ALL TO anon, authenticated USING (true)` meant the CRM — lead phone numbers,
 * staff records, call notes — could be read and written with nothing but the key
 * from the bundle. The anon role must never hold table access; staff work happens in
 * the `authenticated` role after sign-in.
 */

const migration = readFileSync("drizzle/migrations/0169_lock_down_anon_access.sql", "utf8");
const generator = readFileSync("scripts/db/generate-schema-reconcile.mjs", "utf8");

describe("the publishable key cannot read the CRM", () => {
  it("revokes anon table access and gives back only the two public reads", () => {
    expect(migration).toMatch(/REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon/i);
    const granted = [...migration.matchAll(/GRANT SELECT ON ([^;]+) TO anon/gi)].map((m) => m[1]);
    expect(granted).toHaveLength(1);
    expect(granted[0]).toMatch(/doc_pages/);
    expect(granted[0]).toMatch(/support_articles/);
    expect(granted[0]).toMatch(/support_article_categories/);
    // Nothing else: a new table must be added here deliberately, not by accident.
    expect(granted[0].split(",").map((t) => t.trim())).toHaveLength(3);
  });

  it("never creates a policy that hands anon a business table", () => {
    // `TO anon` is only ever a SELECT, and only on the three public-content tables.
    const allowed = ["doc_pages", "support_articles", "support_article_categories"];
    const anonPolicies = [...migration.matchAll(/CREATE POLICY[^;]+TO anon[^;]*;/gi)].map((m) => m[0]);
    expect(anonPolicies.length).toBe(3);
    for (const policy of anonPolicies) {
      expect(policy).toMatch(/FOR SELECT/);
      const table = / ON public\.([a-z_]+)/.exec(policy)?.[1] ?? "";
      expect(allowed).toContain(table);
    }
  });

  it("keeps the schema generator from reintroducing it", () => {
    // The generator is what created the bad policy in the first place; a future
    // `node scripts/db/generate-schema-reconcile.mjs` must not undo this.
    expect(generator).not.toMatch(/FOR ALL TO anon/);
    expect(generator).toContain("signed-in staff");
    expect(generator).toMatch(/ADMIN_ONLY_TABLES/);
  });

  it("keeps the generated SQL free of anonymous grants", () => {
    // Guard against `GRANT ... TO anon, authenticated` coming back on a new table.
    const generated = generator.match(/GRANT SELECT, INSERT, UPDATE, DELETE ON public\.\$\{table\} TO ([a-z_, ]+);/);
    expect(generated?.[1]).toBe("authenticated");
  });
});

describe("every table added later still reaches signed-in staff", () => {
  it("names the tables that must stay admin-only", () => {
    for (const table of [
      "crm_backup_secret",
      "credential_incidents",
      "architect_auth_attempts",
      "service_invoices",
    ]) {
      expect(generator).toContain(`"${table}"`);
    }
  });

  it("ships exactly one lockdown migration", () => {
    const lockdowns = readdirSync("drizzle/migrations").filter((f) => /lock_down_anon/.test(f));
    expect(lockdowns).toEqual(["0169_lock_down_anon_access.sql"]);
  });
});
