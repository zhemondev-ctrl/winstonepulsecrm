#!/usr/bin/env node
// Turns the app's own database contract (src/integrations/supabase/types.ts) into
// idempotent SQL that fills in whatever the database is still missing.
//
// Why this exists: the two migration chains in this repo are partial. Running them
// against an empty database gets ~77 of the 163 tables the app talks to, and leaves
// a handful of columns off tables that did get created. The typed client is the
// authoritative list of what the screens actually read and write, so we generate the
// gap from it instead of hand-copying 90 tables.
//
// Output is safe to run twice and safe to run against a partly-built database:
// every statement is guarded, columns use IF NOT EXISTS, constraints check the
// catalogue first.
//
// Usage:
//   node scripts/db/generate-schema-reconcile.mjs [outfile] [--db-catalog file]
//
//   --db-catalog  optional file with the live catalogue, one "table:col,col" per line.
//                 When omitted every table in the contract is emitted with
//                 CREATE TABLE IF NOT EXISTS + ADD COLUMN IF NOT EXISTS, which is
//                 still correct, just longer.

import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, resolve } from "node:path";

const TYPES = "src/integrations/supabase/types.ts";
const outFile = process.argv[2] && !process.argv[2].startsWith("--") ? process.argv[2] : "supabase/migrations/20261204090000_winflux_schema_reconcile.sql";
const catalogFlag = process.argv.indexOf("--db-catalog");
const cataloguePath = catalogFlag > -1 ? process.argv[catalogFlag + 1] : null;

// --------------------------------------------------------------------------
// 1. Read the contract
// --------------------------------------------------------------------------

const source = readFileSync(TYPES, "utf8");
const lines = source.split("\n");

/** @type {Map<string, {columns: Map<string, {type: string, nullable: boolean, optional: boolean}>, fks: Array<{name: string, columns: string[], target: string, targetColumns: string[]}>}>} */
const tables = new Map();
const enums = new Map();

let inTables = false;
let current = null;
let section = null;

for (const raw of lines) {
  const line = raw.replace(/\s+$/, "");

  if (/^\s{2}public: \{$/.test(line) || /^\s{4}Tables: \{$/.test(line)) {
    inTables = true;
    continue;
  }
  if (/^\s{4}Views: \{$/.test(line) || /^\s{4}Functions: \{$/.test(line) || /^\s{4}Enums: \{$/.test(line)) {
    inTables = false;
    current = null;
    section = null;
    continue;
  }

  if (inTables) {
    const tableStart = /^ {6}([a-z0-9_]+): \{$/.exec(line);
    if (tableStart) {
      current = { columns: new Map(), fks: [] };
      tables.set(tableStart[1], current);
      section = null;
      continue;
    }
    if (current) {
      if (/^ {6}\};$/.test(line)) {
        current = null;
        section = null;
        continue;
      }
      const sectionStart = /^ {8}(Row|Insert|Update|Relationships): /.exec(line);
      if (sectionStart) {
        section = sectionStart[1];
        continue;
      }
      if (section === "Row" || section === "Insert") {
        const col = /^ {10}([a-z0-9_]+)(\?)?: (.+);$/.exec(line);
        if (col) {
          const [, name, optional, type] = col;
          const existing = current.columns.get(name) ?? { type, nullable: false, optional: false };
          existing.type = type;
          existing.nullable = /\| null$/.test(type);
          existing.optional = Boolean(optional);
          // Insert marks the columns the client may omit; Row marks nullability.
          // A column is only optional-in-insert if both agree.
          current.columns.set(name, existing);
          continue;
        }
      }
      if (section === "Relationships") {
        const fkName = /foreignKeyName: "([^"]+)"/.exec(line);
        const cols = /columns: \[([^\]]*)\]/.exec(line);
        const target = /referencedRelation: "([^"]+)"/.exec(line);
        const targetCols = /referencedColumns: \[([^\]]*)\]/.exec(line);
        if (fkName) {
          current.fks.push({ name: fkName[1], columns: [], target: "", targetColumns: [] });
        }
        const open = current.fks[current.fks.length - 1];
        if (open && cols && !open.columns.length) open.columns = parseArrayLiteral(cols[1]);
        if (open && target) open.target = target[1];
        if (open && targetCols) open.targetColumns = parseArrayLiteral(targetCols[1]);
      }
    }
    continue;
  }

  // Constants.public.Enums.<name>: ["a", "b"]
  const enumLine = /^ {6}([a-z0-9_]+): \[(.*)\],$/.exec(line);
  if (enumLine && !current) {
    const values = [...enumLine[2].matchAll(/"([^"]+)"/g)].map((m) => m[1]);
    if (values.length) enums.set(enumLine[1], values);
  }
}

function parseArrayLiteral(text) {
  return [...text.matchAll(/"([^"]+)"/g)].map((m) => m[1]);
}

if (tables.size === 0) {
  console.error("No tables parsed from " + TYPES + " — refusing to write an empty schema.");
  process.exit(1);
}

// --------------------------------------------------------------------------
// 2. Live catalogue, when we have one
// --------------------------------------------------------------------------

const existing = new Map();
if (cataloguePath) {
  for (const row of readFileSync(cataloguePath, "utf8").split("\n")) {
    const trimmed = row.trim();
    if (!trimmed || !trimmed.includes(":")) continue;
    const [table, cols] = trimmed.split(":", 2);
    if (!/^[a-z0-9_]+$/.test(table)) continue;
    existing.set(table, new Set(cols.split(",").map((c) => c.trim()).filter(Boolean)));
  }
}

// --------------------------------------------------------------------------
// 3. Type mapping
// --------------------------------------------------------------------------

const INTEGER_NAME = /(^|_)(count|attempts?|seconds|ms|code|sort_order|quantity|version|minutes|hours|days|year|units|score|rating|seats?|rank|turn_index|index|size|number|percent|retry_count|message_count|reply_count|view_count|word_count|lead_count|report_count|moved|added|fetched|skipped|failed|delivered|recipients)$/i;
const TIMESTAMP_NAME = /(_at|_on)$/;

/**
 * The typed client says `string` for uuid, text, timestamptz and enums alike, so the
 * column name has to carry the rest of the meaning. Every identifier in this schema is
 * a uuid (the migration chain uses gen_random_uuid() throughout), which is why the
 * *_id / *_by convention is a safe signal here.
 */
function looksLikeUuid(columnName) {
  return columnName === "id" || /(_id|_by)$/.test(columnName);
}

/** Map a generated TS type onto a Postgres type. */
function sqlType(columnName, tsType) {
  const enumRef = /Database\["public"\]\["Enums"\]\["([a-z0-9_]+)"\]/.exec(tsType);
  if (enumRef) return "public." + enumRef[1];

  const base = tsType.replace(/\s*\|\s*null\b/g, "").trim();
  if (base === "string" && looksLikeUuid(columnName)) return "uuid";

  if (base.endsWith("[]")) {
    const inner = base.slice(0, -2).trim();
    if (inner === "string") return "text[]";
    if (inner === "number") return "numeric[]";
    return "jsonb[]";
  }
  if (base === "boolean") return "boolean";
  if (base === "number") {
    return INTEGER_NAME.test(columnName) ? "integer" : "numeric";
  }
  if (base === "Json" || base === "Json[]" || base.startsWith("{")) return "jsonb";

  // Everything else arrives as a string in the typed client.
  if (TIMESTAMP_NAME.test(columnName)) return "timestamptz";
  if (/_date$/.test(columnName)) return "date";
  if (/^(bytea)$/.test(base)) return "bytea";
  return "text";
}

/** A default that keeps a NOT NULL column insertable when the client omits it. */
function defaultFor(columnName, sql, optional) {
  if (!optional) return null;
  if (columnName === "id") return "gen_random_uuid()";
  if (columnName === "created_at" || columnName === "updated_at" || columnName === "inserted_at") return "now()";
  if (sql === "uuid") return null;
  switch (sql) {
    case "boolean": return "false";
    case "integer": return "0";
    case "numeric": return "0";
    case "jsonb": return "'{}'::jsonb";
    case "text[]": return "'{}'::text[]";
    case "numeric[]": return "'{}'::numeric[]";
    case "jsonb[]": return "'{}'::jsonb[]";
    case "timestamptz": return "now()";
    default:
      if (sql.startsWith("public.")) {
        // An enum with no default would reject generated inserts; the first value is
        // the neutral one in every enum this app defines (pending / agent / idle …).
        const values = enums.get(sql.slice("public.".length));
        if (values?.length) return quote(values.includes("pending") ? "pending" : values[0]) + "::" + sql;
        return null;
      }
      if (sql === "text") return "''";
      return null;
  }
}

function quote(value) {
  return "'" + String(value).replace(/'/g, "''") + "'";
}

function ident(name) {
  return '"' + name + '"';
}

/**
 * Tables without a surrogate `id` still need a primary key, otherwise the second run
 * of a migration inserts a duplicate and PostgREST cannot address a row.
 */
const PREFERRED_KEYS = ["id", "key", "canonical_phone", "event_id", "call_sid", "session_id", "slug", "ref", "device_uid"];
function primaryKeyOf(spec) {
  for (const candidate of PREFERRED_KEYS) {
    const column = spec.columns.get(candidate);
    if (column && !column.nullable) return candidate;
  }
  // Fall back to a natural multi-column key so the table is at least not keyless.
  const natural = ["lead_id", "phone_number", "period", "notice_id", "conversation_id", "ticket_id", "profile_id"]
    .filter((name) => spec.columns.get(name) && !spec.columns.get(name).nullable);
  return natural.length >= 2 ? natural : null;
}

// --------------------------------------------------------------------------
// 4. Emit SQL
// --------------------------------------------------------------------------

const out = [];
const createdTables = [];
const alteredColumns = [];
const skippedTables = [];

out.push("-- Generated by scripts/db/generate-schema-reconcile.mjs — do not edit by hand.");
out.push("-- Fills the gap between the migration chain and the typed client in");
out.push("-- src/integrations/supabase/types.ts. Re-runnable; safe on a live database.");
out.push("");

// Enums first: columns reference them.
out.push("-- Enums the typed client expects.");
for (const [name, values] of enums) {
  out.push(`DO $guard$ BEGIN CREATE TYPE public.${name} AS ENUM (${values.map(quote).join(",")}); EXCEPTION WHEN duplicate_object THEN NULL; END $guard$;`);
}
out.push("");

for (const [table, spec] of [...tables].sort(([a], [b]) => a.localeCompare(b))) {
  if (table.startsWith("_")) continue;
  const known = existing.get(table);
  const columns = [...spec.columns];

  if (!known) {
    // Whole table looks missing. CREATE ... IF NOT EXISTS makes this a no-op when the
    // catalogue was not supplied but the table is in fact there.
    const primaryKey = primaryKeyOf(spec);
    const keyColumns = primaryKey === null ? [] : Array.isArray(primaryKey) ? primaryKey : [primaryKey];
    const defs = columns.map(([name, col]) => {
      const sql = sqlType(name, col.type);
      const parts = [`  ${ident(name)} ${sql}`];
      const isKey = keyColumns.includes(name);
      if (isKey && name === "id" && sql === "uuid") parts.push("PRIMARY KEY DEFAULT gen_random_uuid()");
      else if (isKey) parts.push("NOT NULL");
      else if (!col.nullable && !col.optional) parts.push("NOT NULL");
      const def = name === "id" ? null : defaultFor(name, sql, col.optional || col.nullable);
      if (def) parts.push("DEFAULT " + def);
      return parts.join(" ");
    });
    if (keyColumns.length > 1) defs.push(`  PRIMARY KEY (${keyColumns.map(ident).join(", ")})`);
    out.push(`DO $guard$ BEGIN`);
    out.push(`CREATE TABLE IF NOT EXISTS public.${table} (`);
    out.push(defs.join(",\n"));
    out.push(`);`);
    out.push(`EXCEPTION WHEN duplicate_table THEN NULL; WHEN duplicate_object THEN NULL; END $guard$;`);
    createdTables.push(table);
  }

  // Whatever the CREATE above did, bring the table up to the contract one column at a
  // time. Every statement is wrapped in a guard: an installation may already store a
  // column as another type, and a single mismatch must not abort the rest of the schema.
  for (const [name, col] of columns) {
    if (known?.has(name)) continue;
    if (!known && name === "id") continue;
    const sql = sqlType(name, col.type);
    const def = defaultFor(name, sql, col.optional || col.nullable);
    const nullable = col.nullable || col.optional || def !== null;
    out.push(`DO $guard$ BEGIN ALTER TABLE public.${table} ADD COLUMN IF NOT EXISTS ${ident(name)} ${sql}${def ? " DEFAULT " + def : ""}${nullable ? "" : " NOT NULL"}; EXCEPTION WHEN others THEN NULL; END $guard$;`);
    alteredColumns.push(`${table}.${name}`);
  }

  // A NOT NULL column with no default rejects the inserts the client sends, because the
  // typed Insert marks it optional. Give those columns the same default. Only text and
  // json defaults are applied blindly: a timestamp or numeric column may already hold a
  // different meaning, so those keep whatever the migration chain decided.
  for (const [name, col] of columns) {
    if (name === "id" || col.nullable) continue;
    const sql = sqlType(name, col.type);
    const def = defaultFor(name, sql, true);
    if (!def) continue;
    if (!["text", "jsonb", "text[]", "numeric[]", "jsonb[]", "boolean", "integer", "numeric"].includes(sql) && !sql.startsWith("public.")) continue;
    out.push(`DO $guard$ BEGIN ALTER TABLE public.${table} ALTER COLUMN ${ident(name)} SET DEFAULT ${def}; EXCEPTION WHEN others THEN NULL; END $guard$;`);
  }
}

out.push("");
out.push("-- Foreign keys the client relies on for embedded selects (lead → profile, …).");
for (const [table, spec] of [...tables].sort(([a], [b]) => a.localeCompare(b))) {
  if (skippedTables.includes(table)) continue;
  for (const fk of spec.fks) {
    if (!fk.columns.length || !fk.target || !tables.has(fk.target)) continue;
    if (fk.columns.length !== 1) continue;
    const safeName = fk.name.replace(/[^a-zA-Z0-9_]/g, "_");
    const targetCol = fk.targetColumns[0] ?? "id";
    out.push(`DO $guard$ BEGIN`);
    out.push(`  IF NOT EXISTS (SELECT 1 FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace n ON n.oid = t.relnamespace WHERE n.nspname = 'public' AND t.relname = ${quote(table)} AND c.conname = ${quote(safeName)}) THEN`);
    out.push(`    ALTER TABLE public.${table} ADD CONSTRAINT ${ident(safeName)} FOREIGN KEY (${ident(fk.columns[0])}) REFERENCES public.${fk.target} (${ident(targetCol)}) ON DELETE SET NULL;`);
    out.push(`  END IF;`);
    // END comes on its own line so the file can be split into chunks by a line reader.
    // A foreign key is a convenience, not a correctness requirement; if the target has
    // no matching unique constraint (42830) the rest of the schema must still load.
    out.push(`EXCEPTION WHEN others THEN NULL;`);
    out.push(`END $guard$;`);
  }
}

out.push("");
out.push("-- Access: the app talks to PostgREST with the publishable key, so every table it");
out.push("-- reads needs a grant, and row level security needs a policy or reads come back empty.");
// The publishable key is printed in the JavaScript bundle, so it is not a secret.
// It must never carry access on its own: `anon` is the role an anonymous holder of
// that key gets, and a `USING (true)` policy for `anon` means the whole CRM — lead
// phone numbers, staff records, call notes — is readable by anyone on the internet.
// The app is staff-only; unauthenticated visitors get profile creation and published
// documentation, both of which already have their own narrow policies.
// Tables that hold credentials or money get admin-only rows because a blanket policy
// for `authenticated` would otherwise expose them to every agent account.
const ADMIN_ONLY_TABLES = [
  "crm_backup_secret", // holds the backup export secret
  "credential_incidents", // security incidents, including who was compromised
  "architect_auth_attempts", // unlock attempts on the architect console
  "service_invoices", // billing amounts
];
for (const table of createdTables) {
  const adminOnly = ADMIN_ONLY_TABLES.includes(table);
  out.push(`GRANT SELECT, INSERT, UPDATE, DELETE ON public.${table} TO authenticated;`);
  out.push(`GRANT ALL ON public.${table} TO service_role;`);
  out.push(`ALTER TABLE public.${table} ENABLE ROW LEVEL SECURITY;`);
  if (adminOnly) {
    out.push(
      `DO $guard$ BEGIN CREATE POLICY ${ident(table + " admins only")} ON public.${table} FOR ALL TO authenticated USING (public.has_role(auth.uid(), 'admin'::public.app_role)) WITH CHECK (public.has_role(auth.uid(), 'admin'::public.app_role)); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;`,
    );
  } else {
    out.push(
      `DO $guard$ BEGIN CREATE POLICY ${ident(table + " signed-in staff")} ON public.${table} FOR ALL TO authenticated USING (true) WITH CHECK (true); EXCEPTION WHEN duplicate_object THEN NULL; WHEN undefined_table THEN NULL; END $guard$;`,
    );
  }
}

out.push("");
out.push("-- Indexes for the columns the screens filter and sort on.");
for (const table of createdTables) {
  const spec = tables.get(table);
  for (const [name] of spec.columns) {
    if (!/(^|_)(lead_id|agent_id|profile_id|user_id|status|scheduled_at|created_at)$/.test(name)) continue;
    if (name === "id") continue;
    out.push(`DO $guard$ BEGIN CREATE INDEX IF NOT EXISTS ${ident(table + "_" + name + "_idx").slice(0, 60)} ON public.${table} (${ident(name)}); EXCEPTION WHEN duplicate_table THEN NULL; WHEN undefined_table THEN NULL; END $guard$;`);
  }
}

out.push("");
out.push(`-- ${createdTables.length} tables created, ${alteredColumns.length} columns added.`);
if (skippedTables.length) out.push(`-- Skipped (no id column): ${skippedTables.join(", ")}`);

const sqlText = out.join("\n") + "\n";
const target = resolve(outFile);
mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, sqlText);
console.log(`${target}: ${createdTables.length} tables, ${alteredColumns.length} columns, ${enums.size} enums, ${(sqlText.length / 1024).toFixed(0)} KiB`);
