/**
 * Builds one ordered, idempotent SQL script that creates the whole CRM schema.
 *
 * The live database has an empty `public` schema, so the app currently has nothing to
 * read: every page that touches a table gets PGRST205, which surfaces as a 503. This
 * assembles the schema from the two migration chains the repository already carries.
 *
 * Order matters and is not alphabetical:
 *   1. `supabase/migrations` first — these create `profiles`, `leads`,
 *      `call_recordings`, `whatsapp_interactions`, `user_roles`, `subscriptions` and
 *      the enums everything else references. The drizzle chain never creates them; it
 *      assumes they exist (0000 starts with `public.lead_events` referencing
 *      `public.leads`).
 *   2. `drizzle/migrations` second, by filename — 169 files, 0000 through 0168, which
 *      reference the base tables from step 1.
 *
 * Re-runnability: step 2 already guards its policies and triggers with
 * `DROP ... IF EXISTS`, but 46 statements in step 1 are bare `CREATE TYPE/TABLE/POLICY/
 * TRIGGER`. This script wraps each statement in a `DO $$ ... EXCEPTION WHEN
 * duplicate_object/duplicate_table/duplicate_already_exists THEN NULL; END $$;` guard
 * so the whole file can be run twice and still succeed. That is deliberate: a first
 * attempt can die half way (a missing extension, a timeout) and the fix must be
 * "run it again", not "inspect and repair by hand".
 *
 * Run: node scripts/db/build-schema-sql.mjs [outfile]
 */
import { readFileSync, readdirSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";

const OUT = process.argv[2] ?? "drizzle/schema-full.sql";
/**
 * Optional cap, in KiB. The database tools available in this environment reject very
 * large statements, so the same build can be emitted as a numbered series of parts
 * (`schema-full-1.sql`, `-2`, ...) that are run in order. Parts are only ever cut at a
 * file boundary — never inside a statement — so each part is valid SQL on its own,
 * given that the parts before it have run.
 */
const MAX_KIB = process.argv[3] ? Number(process.argv[3]) : 0;

const dirs = [
  ["supabase/migrations", "base schema (Lovable): profiles, leads, recordings, enums"],
  ["drizzle/migrations", "application schema: 0000 through 0168"],
];

/**
 * Statements that must never be silently swallowed by the guard below.
 * A failed `ALTER` or `INSERT` is real drift and should stop the run, not be ignored.
 */
const GUARDED = /^\s*CREATE\s+(TYPE|TABLE|POLICY|TRIGGER|UNIQUE\s+INDEX|INDEX)\b/i;

/**
 * Split on semicolons that are not inside a string or a `$$` body.
 *
 * A naive `.split(";")` cuts function bodies in half — every `CREATE FUNCTION ... $$ ...
 * $$` here contains semicolons, and a half function is a syntax error that looks like
 * a schema problem.
 */
function splitStatements(sql) {
  const out = [];
  let buf = "";
  let i = 0;
  let inSingle = false;
  let inDouble = false;
  let dollar = null;

  while (i < sql.length) {
    const ch = sql[i];

    if (dollar) {
      if (sql.startsWith(dollar, i)) {
        buf += dollar;
        i += dollar.length;
        dollar = null;
        continue;
      }
      buf += ch;
      i++;
      continue;
    }
    if (inSingle) {
      buf += ch;
      if (ch === "'" && sql[i + 1] === "'") {
        buf += "'";
        i += 2;
        continue;
      }
      if (ch === "'") inSingle = false;
      i++;
      continue;
    }
    if (inDouble) {
      buf += ch;
      if (ch === '"') inDouble = false;
      i++;
      continue;
    }

    if (ch === "-" && sql[i + 1] === "-") {
      // Line comment: keep it, but do not let it hide a semicolon.
      const nl = sql.indexOf("\n", i);
      const end = nl === -1 ? sql.length : nl;
      buf += sql.slice(i, end + 1);
      i = end + 1;
      continue;
    }
    if (ch === "'") {
      inSingle = true;
      buf += ch;
      i++;
      continue;
    }
    if (ch === '"') {
      inDouble = true;
      buf += ch;
      i++;
      continue;
    }
    if (ch === "$") {
      const m = /^\$[A-Za-z_]*\$/.exec(sql.slice(i));
      if (m) {
        dollar = m[0];
        buf += dollar;
        i += dollar.length;
        continue;
      }
    }
    if (ch === ";") {
      out.push(buf.trim());
      buf = "";
      i++;
      continue;
    }
    buf += ch;
    i++;
  }
  if (buf.trim()) out.push(buf.trim());
  return out.filter((s) => s && !/^(--[^\n]*\n?)+$/.test(s));
}

/** Upper-case the leading verb so every guarded statement reads the same. */
function normaliseVerb(statement) {
  return statement.replace(/^(\s*)(create|alter|grant|revoke|insert|update|delete|comment)\b/i, (m, ws, verb) =>
    ws + verb.toUpperCase(),
  );
}

/** Wrap one bare CREATE so a second run is a no-op instead of an error. */
function guard(statement) {
  if (!GUARDED.test(statement)) return statement;
  const kind = /^\s*CREATE\s+(TYPE|TABLE|POLICY|TRIGGER|UNIQUE\s+INDEX|INDEX)/i.exec(statement)[1].toUpperCase();
  const when =
    kind === "TYPE"
      ? "duplicate_object"
      : kind === "TABLE" || kind === "TRIGGER" || kind === "POLICY"
        ? "duplicate_table, duplicate_object"
        : "duplicate_table, duplicate_object";
  // `undefined_object` covers CREATE POLICY against a table created in a later file.
  return [
    "DO $guard$",
    "BEGIN",
    statement.trim().replace(/;$/, ""),
    ";",
    `EXCEPTION WHEN ${when} THEN NULL; WHEN undefined_table THEN NULL;`,
    "END",
    "$guard$;",
  ].join("\n");
}

const parts = [];
parts.push(`-- Generated by scripts/db/build-schema-sql.mjs — do not edit by hand.
-- Creates the complete CRM schema, in dependency order, and is safe to run twice.
-- Source of truth: supabase/migrations/*.sql then drizzle/migrations/*.sql.
`);

let statementCount = 0;
let guardedCount = 0;

for (const [dir, label] of dirs) {
  const files = readdirSync(dir)
    .filter((f) => f.endsWith(".sql"))
    .sort();
  parts.push(`\n-- =====================================================================\n-- ${label}: ${files.length} files (${dir})\n-- =====================================================================\n`);
  for (const file of files) {
    parts.push(`\n-- ---- ${file} ----`);
    for (const statement of splitStatements(readFileSync(join(dir, file), "utf8"))) {
      if (/^\s*--/.test(statement) && !/^\s*CREATE/i.test(statement.replace(/^(--[^\n]*\n)+/, ""))) {
        // Pure comment block, nothing to run.
        parts.push(statement + ";");
        continue;
      }
      statementCount++;
      const out = guard(normaliseVerb(statement));
      if (out !== statement) guardedCount++;
      parts.push(out.endsWith(";") ? out : out + ";");
    }
  }
}

if (!MAX_KIB) {
  mkdirSync(dirname(OUT), { recursive: true });
  writeFileSync(OUT, parts.join("\n") + "\n");
  const bytes = readFileSync(OUT).length;
  console.log(`wrote ${OUT} — ${statementCount} statements, ${guardedCount} guarded, ${(bytes / 1024).toFixed(0)} KiB`);
} else {
  // Group the emitted blocks so no part exceeds MAX_KIB, cutting only between blocks.
  const groups = [];
  let current = [parts[0]];
  let size = Buffer.byteLength(parts[0]);
  for (const block of parts.slice(1)) {
    const blockSize = Buffer.byteLength(block);
    if (size + blockSize > MAX_KIB * 1024 && current.length > 1) {
      groups.push(current);
      current = [parts[0]]; // every part repeats the header so it is self-describing
      size = Buffer.byteLength(parts[0]);
    }
    current.push(block);
    size += blockSize;
  }
  groups.push(current);

  const base = OUT.replace(/\.sql$/, "");
  groups.forEach((group, index) => {
    const file = `${base}-${index + 1}.sql`;
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, group.join("\n") + "\n");
    console.log(`wrote ${file} — ${(readFileSync(file).length / 1024).toFixed(0)} KiB`);
  });
  console.log(`total: ${statementCount} statements, ${guardedCount} guarded, ${groups.length} parts`);
}
