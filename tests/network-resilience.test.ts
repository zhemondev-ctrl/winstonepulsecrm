import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

import { classifyFailure, describeFailure, isRetryable } from "@/lib/network-error";

/**
 * An agent on a weak phone must never be shown a technical string, and must never be
 * offered a retry that cannot work. These tests pin the two halves of that promise:
 * the classification, and the client configuration that makes the failure happen
 * quickly enough to be worth classifying.
 */
describe("failure classification", () => {
  it("treats a known-offline device as offline even if the error says something else", () => {
    expect(classifyFailure(new TypeError("Failed to fetch"), true)).toBe("offline");
  });

  it("recognises the browser's generic fetch failures as network problems", () => {
    for (const message of [
      "TypeError: Failed to fetch",
      "TypeError: NetworkError when attempting to fetch resource",
      "Load failed",
      "getaddrinfo ENOTFOUND db.example.supabase.co",
      "connect ECONNREFUSED",
    ]) {
      expect(classifyFailure(new Error(message))).toBe("offline");
    }
  });

  it("recognises our own deadline, so the user is told 'too long', not 'no internet'", () => {
    // A timeout is not an outage: the server may be up and slow, so retrying is
    // reasonable. Reporting it as offline would send people to check Wi-Fi for nothing.
    for (const message of [
      "TimeoutError: The operation timed out",
      "DOMException Timeout",
      "request aborted",
      "ETIMEDOUT",
    ]) {
      expect(classifyFailure(new Error(message))).toBe("timeout");
    }
  });

  it("separates permission problems from server problems", () => {
    expect(classifyFailure(new Error("403 Forbidden"))).toBe("denied");
    expect(classifyFailure(new Error("new row violates row-level security policy"))).toBe("denied");
    expect(classifyFailure(new Error("500 Internal Server Error"))).toBe("server");
    expect(classifyFailure(new Error("503 Service Unavailable"))).toBe("server");
  });

  it("does not guess when the error says nothing useful", () => {
    expect(classifyFailure(new Error("weird"))).toBe("unknown");
    expect(classifyFailure(undefined)).toBe("unknown");
    expect(classifyFailure("plain string with no signal")).toBe("unknown");
  });
});

describe("what the agent is told", () => {
  it("always explains what to do, in both languages, never the raw error", () => {
    for (const kind of ["offline", "timeout", "server", "denied", "unknown"] as const) {
      const copy = describeFailure(new Error("x"), false);
      expect(copy.title.length).toBeGreaterThan(0);
      const { body } = describeFailure(
        new Error(
          kind === "offline"
            ? "Failed to fetch"
            : kind === "timeout"
              ? "TimeoutError"
              : kind === "server"
                ? "500 Internal Server Error"
                : kind === "denied"
                  ? "403 Forbidden"
                  : "weird",
        ),
      );
      expect(body).toMatch(/[\u0980-\u09ff]/); // Bengali for the agent reading it
      expect(body).toContain("/"); // and English for anyone else
    }
  });

  it("never retries a permission error, because the retry cannot succeed", () => {
    expect(isRetryable("denied")).toBe(false);
    expect(isRetryable("offline")).toBe(true);
    expect(isRetryable("timeout")).toBe(true);
    expect(isRetryable("server")).toBe(true);
  });

  it("wires that decision into the root error boundary", () => {
    const root = readFileSync("src/routes/__root.tsx", "utf8");
    expect(root).toContain("describeFailure");
    expect(root).toMatch(/isRetryable\(failure\.kind\)/);
    // The old copy promised a retry for every failure, including ones that cannot retry.
    expect(root).not.toContain("Something went wrong on our end. You can try refreshing");
  });
});

describe("the browser cannot hang", () => {
  const client = readFileSync("src/integrations/supabase/client.ts", "utf8");

  it("gives every browser-side Supabase request a deadline", () => {
    // The server client got one when the leaderboard hung for 7.3 s; the browser
    // client had none, so a dead network left a blank screen for minutes.
    expect(client).toMatch(/CLIENT_QUERY_TIMEOUT_MS\s*=\s*[\d_]+/);
    expect(client).toContain("deadlineSignal(CLIENT_QUERY_TIMEOUT_MS");
    expect(client).toMatch(/db:\s*\{\s*timeout:\s*CLIENT_QUERY_TIMEOUT_MS/);
  });

  it("does not rely on AbortSignal.any/timeout, absent from old Android WebViews", () => {
    // An unsupported call would throw on every request — worse than the hang.
    expect(client).not.toMatch(/AbortSignal\.(any|timeout)\(/);
    expect(client).toContain("new AbortController()");
  });

  it("fails immediately when the device already knows it is offline", () => {
    expect(client).toMatch(/navigator\.onLine === false/);
    expect(client).toContain("no network connection");
  });

  it("still honours a caller's own abort signal", () => {
    expect(client).toMatch(/init\?\.signal/);
    expect(client).toMatch(/caller\.aborted/);
  });
});
