import { afterEach, describe, expect, it } from "vitest";

import {
  missingSupabaseEnv,
  supabasePublicKey,
  supabaseServiceRoleKey,
  supabaseUrl,
} from "@/lib/supabase-env.server";

/**
 * One deployment configuration must serve both halves of the app.
 *
 * The browser needs `VITE_SUPABASE_*` (Vite inlines them at build time) while the
 * server reads `SUPABASE_*` from the process environment. A host that sets only the
 * VITE_ pair — the names the build documents — used to boot fine and then fail every
 * server function with "missing environment variable". These tests keep that fixed.
 */

const NAMES = [
  "SUPABASE_URL",
  "VITE_SUPABASE_URL",
  "SUPABASE_PUBLISHABLE_KEY",
  "VITE_SUPABASE_PUBLISHABLE_KEY",
  "SUPABASE_SERVICE_ROLE_KEY",
  "SUPABASE_ANON_KEY",
  "VITE_SUPABASE_ANON_KEY",
] as const;

const original = Object.fromEntries(NAMES.map((n) => [n, process.env[n]]));

function reset(values: Partial<Record<(typeof NAMES)[number], string>>) {
  for (const name of NAMES) delete process.env[name];
  Object.assign(process.env, values);
}

afterEach(() => {
  for (const name of NAMES) {
    if (original[name] === undefined) delete process.env[name];
    else process.env[name] = original[name];
  }
});

describe("supabase environment", () => {
  it("reads the plain names a Node host injects", () => {
    reset({
      SUPABASE_URL: "https://ref.supabase.co",
      SUPABASE_PUBLISHABLE_KEY: "sb_publishable_x",
      SUPABASE_SERVICE_ROLE_KEY: "service",
    });
    expect(supabaseUrl()).toBe("https://ref.supabase.co");
    expect(supabasePublicKey()).toBe("sb_publishable_x");
    expect(supabaseServiceRoleKey()).toBe("service");
    expect(missingSupabaseEnv(["url", "public", "service"])).toEqual([]);
  });

  it("falls back to the VITE_ pair, so one dashboard config is enough", () => {
    reset({
      VITE_SUPABASE_URL: "https://ref.supabase.co/",
      VITE_SUPABASE_PUBLISHABLE_KEY: "sb_publishable_x",
    });
    expect(supabaseUrl()).toBe("https://ref.supabase.co"); // trailing slash removed
    expect(supabasePublicKey()).toBe("sb_publishable_x");
    // The service role key has no VITE_ twin on purpose: it must never be inlined.
    expect(supabaseServiceRoleKey()).toBeUndefined();
    expect(missingSupabaseEnv(["url", "public"])).toEqual([]);
    expect(missingSupabaseEnv(["service"])).toEqual(["SUPABASE_SERVICE_ROLE_KEY"]);
  });

  it("still accepts the legacy anon key name", () => {
    reset({ SUPABASE_URL: "https://ref.supabase.co", SUPABASE_ANON_KEY: "eyJ.anon" });
    expect(supabasePublicKey()).toBe("eyJ.anon");
  });

  it("names what is missing instead of throwing an empty message", () => {
    reset({});
    expect(missingSupabaseEnv(["url", "public"])).toEqual([
      "SUPABASE_URL (or VITE_SUPABASE_URL)",
      "SUPABASE_PUBLISHABLE_KEY (or VITE_SUPABASE_PUBLISHABLE_KEY)",
    ]);
  });

  it("treats an empty string as missing", () => {
    reset({ SUPABASE_URL: "", SUPABASE_PUBLISHABLE_KEY: "" });
    expect(supabaseUrl()).toBeUndefined();
    expect(supabasePublicKey()).toBeUndefined();
  });
});
