import { describe, expect, it, vi } from "vitest";

// The Android client and every /api caller do `await res.json()` without checking
// content-type first. Before this guard, any crash inside an /api route returned the
// HTML error page, so the app crashed on JSON.parse instead of showing a retry — a
// handled server error became an unhandled client one. Pin the contract: /api must
// always answer JSON, pages must keep the HTML page.

vi.mock("@tanstack/react-start/server", () => ({}));
vi.mock("@tanstack/react-start/server-entry", () => ({
  default: {
    fetch: () => {
      throw new Error("supabase env missing");
    },
  },
}));

const { default: server } = await import("../src/server");

async function call(path: string, accept = "text/html") {
  const res = await server.fetch(new Request(`https://app.example${path}`, { headers: { accept } }), {}, {});
  return { status: res.status, type: res.headers.get("content-type") ?? "", body: await res.text() };
}

describe("server error shape", () => {
  it("answers JSON for a crashing /api route", async () => {
    // Any /api route that throws proves the shape; the health probe cannot throw, so
    // it is the wrong witness — this one hits the database through a client that has
    // no credentials in the test environment.
    const res = await call("/api/public/agent/sync");
    expect(res.status).toBe(500);
    expect(res.type).toContain("application/json");
    expect(() => JSON.parse(res.body)).not.toThrow();
    expect(JSON.parse(res.body)).toMatchObject({ code: "internal_error" });
  });

  it("keeps the JSON contract when the browser asks for html", async () => {
    const res = await call("/api/public/agent/sync", "text/html");
    expect(res.type).toContain("application/json");
  });

  it("still returns the HTML page for a crashing page route", async () => {
    const res = await call("/dashboard");
    expect(res.status).toBe(500);
    expect(res.type).toContain("text/html");
    expect(res.body).toContain("<!doctype html>");
  });

  it("treats a JSON-only accept header as an API caller", async () => {
    const res = await call("/some-page", "application/json");
    expect(res.type).toContain("application/json");
  });
});
