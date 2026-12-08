import { describe, expect, it } from "vitest";

/**
 * A PIN is not an account. Before this test existed, a master-PIN session reported
 * approval: "approved" with no profile behind it, so any check that trusted
 * `approval` would wave the PIN through as though an account had been approved.
 */
import { adminTokenScope } from "@/lib/admin-gate.server";
import type { Caller } from "@/lib/access.server";

describe("PIN sessions are not account sessions", () => {
  it("a made-up PIN token resolves to no authority scope", () => {
    // adminTokenScope returns null — not an AdminScope — for anything it minted
    // itself. A forged string must never come back as "full".
    expect(adminTokenScope(null)).toBeNull();
    expect(adminTokenScope("")).toBeNull();
    expect(adminTokenScope("not-a-real-token")).toBeNull();
    expect(adminTokenScope("not-a-real-token")).not.toBe("full");
  });

  it("the Caller type separates how you got in from approval", () => {
    // Compile-time contract: `via` is required and approval may be null.
    const pin: Caller = {
      scope: "authority",
      profile: null,
      userId: null,
      via: "pin",
      approval: null,
      readOnly: false,
    };
    const account: Caller = {
      scope: "agent",
      profile: null,
      userId: "u1",
      via: "account",
      approval: "approved",
      readOnly: false,
    };

    // The only honest way to ask "is this an approved account?" now mentions both.
    const isApprovedAccount = (c: Caller) => c.via === "account" && c.approval === "approved";

    expect(isApprovedAccount(pin)).toBe(false);
    expect(isApprovedAccount(account)).toBe(true);
  });
});
