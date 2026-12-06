import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";

/**
 * Every environment variable the code reads must be documented in .env.example.
 *
 * The failure this prevents is not theoretical: the repo read 55 variables while
 * .env.example did not exist at all, so a new deploy or a new developer had no
 * way to learn which ones a working install needs — and "why is this feature
 * dead?" took a read of the whole source tree to answer.
 */
function sourceFiles(dir: string, out: string[] = []): string[] {
  for (const entry of readdirSync(dir)) {
    const full = join(dir, entry);
    if (statSync(full).isDirectory()) sourceFiles(full, out);
    else if (/\.(ts|tsx)$/.test(entry)) out.push(full);
  }
  return out;
}

function envReadByCode(): Set<string> {
  const found = new Set<string>();
  for (const file of sourceFiles("src")) {
    const source = readFileSync(file, "utf8");
    for (const m of source.matchAll(/process\.env\["([A-Z0-9_]+)"\]/g)) found.add(m[1]!);
    for (const m of source.matchAll(/process\.env\.([A-Z0-9_]+)/g)) found.add(m[1]!);
    for (const m of source.matchAll(/import\.meta\.env\.(VITE_[A-Z0-9_]+)/g)) found.add(m[1]!);
  }
  return found;
}

function documentedInExample(): Set<string> {
  const example = readFileSync(".env.example", "utf8");
  return new Set([...example.matchAll(/^([A-Z][A-Z0-9_]*)=/gm)].map((m) => m[1]!));
}

describe(".env.example documents every variable the code reads", () => {
  it("has no undocumented variable", () => {
    const missing = [...envReadByCode()].filter((name) => !documentedInExample().has(name)).sort();
    expect(missing).toEqual([]);
  });

  it("never carries a real secret — placeholders only", () => {
    const example = readFileSync(".env.example", "utf8");
    for (const line of example.split("\n")) {
      const m = /^([A-Z][A-Z0-9_]*)=(.*)$/.exec(line);
      if (!m) continue;
      const [, name, value] = m as unknown as [string, string, string];
      // A value is a placeholder if it is a <...> token, an obviously fake
      // default, or a shape marker such as "sb_publishable_...".
      // Placeholder = a <token> anywhere, a trailing "...", or a safe default.
      const placeholder =
        /<[^>]+>/.test(value) ||
        /\.\.\.$/.test(value) ||
        ["0", "1", "development", "asia-south1"].includes(value);
      expect(placeholder, `${name} looks like a real value`).toBe(true);
    }
  });

  it("marks the variables a working install cannot start without", () => {
    const example = readFileSync(".env.example", "utf8");
    for (const required of [
      "SUPABASE_URL",
      "SUPABASE_PUBLISHABLE_KEY",
      "ADMIN_PIN",
      "ADMIN_TOKEN_SECRET",
    ]) {
      expect(example).toMatch(new RegExp(`# ★[^\\n]*\\n${required}=`));
    }
  });
});
