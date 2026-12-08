import { createClient } from "@supabase/supabase-js";
import { supabasePublicKey, supabaseUrl } from "@/lib/supabase-env.server";
import { getRequest } from "@tanstack/react-start/server";

import type { Database } from "@/integrations/supabase/types";
import { PROFILE_SAFE_COLUMNS, type SafeProfile } from "@/lib/profile-columns";

export type Profile = SafeProfile;
/**
 * Account scope. `"coordinator"` was removed: resolveCallerInner could never
 * produce it (team leaders sign in as "agent"), so every branch on it was dead.
 * "Coordinator Deck" still exists as a screen name, unlocked by PIN = "authority".
 */
export type Scope = "authority" | "agent" | "none";

export type Caller = {
  /** authority = HQ / IT master PIN or an admin account; agent = approved agent. */
  scope: Scope;
  profile: Profile | null;
  userId: string | null;
  /**
   * How this session was established. Kept separate from `approval` so no code
   * can mistake "entered the master PIN" for "an approved account". A PIN session
   * has no profile and has never been through account approval.
   */
  via: "pin" | "account" | "anonymous";
  /**
   * Approval state of a signed-in account. Always null for `via: "pin"` — a PIN
   * is not an account, so there is nothing to approve.
   */
  approval: "pending" | "approved" | "rejected" | null;
  /** True for HQ viewing sessions and unapproved accounts: reads only. */
  readOnly: boolean;
  /** Actor label for audit rows when there is no profile (Coordinator Deck PIN). */
  label?: string;
};

const ANON: Caller = {
  scope: "none",
  profile: null,
  userId: null,
  via: "anonymous",
  approval: null,
  readOnly: true,
};

function isNewKey(value: string) {
  return value.startsWith("sb_publishable_") || value.startsWith("sb_secret_");
}

/** Reads the Supabase user id from the bearer token on the current request, if any. */
async function userIdFromRequest(): Promise<{ userId: string; executiveHq: boolean } | null> {
  const request = getRequest();
  const header = request?.headers?.get("authorization");
  if (!header?.startsWith("Bearer ")) return null;
  const token = header.slice("Bearer ".length).trim();
  if (token.split(".").length !== 3) return null;

  const url = supabaseUrl();
  const key = supabasePublicKey();
  if (!url || !key) return null;

  const client = createClient<Database>(url, key, {
    auth: { storage: undefined, persistSession: false, autoRefreshToken: false },
    global: {
      headers: { Authorization: `Bearer ${token}` },
      fetch: (input, init) => {
        const headers = new Headers(init?.headers);
        if (isNewKey(key) && headers.get("Authorization") === `Bearer ${key}`) {
          headers.delete("Authorization");
        }
        headers.set("apikey", key);
        return fetch(input, { ...init, headers });
      },
    },
  });

  const { data, error } = await client.auth.getClaims(token);
  if (error || !data?.claims?.sub) return null;
  const userId = String(data.claims.sub);
  const { data: grant, error: grantError } = await client
    .from("workspace_role_grants")
    .select("role")
    .eq("user_id", userId)
    .eq("role", "executive_hq")
    .maybeSingle();
  if (grantError) throw new Error("Account permissions unavailable");
  return { userId, executiveHq: Boolean(grant) };
}

/**
 * Single resolver for both ways in: the master/IT PIN token (authority) and a
 * signed-in agent or coordinator account. Everything else is anonymous.
 */
export async function resolveCaller(
  adminToken?: string | null,
  options: { skipMaintenance?: boolean } = {},
): Promise<Caller> {
  const caller = await resolveCallerInner(adminToken);
  if (options.skipMaintenance) return caller;
  // Maintenance lock: only writing authority (IT Console / admin) passes while locked.
  const exempt = caller.scope === "authority" && !caller.readOnly;
  if (!exempt && caller.scope !== "none") {
    const m = await import("@/lib/maintenance.server");
    if (await m.isLockedForOrdinaryUsers()) throw new Error(m.LOCKED_MESSAGE);
  }
  return caller;
}

async function resolveCallerInner(adminToken?: string | null): Promise<Caller> {
  // Loaded on demand so a hot reload of the PIN module never leaves a stale binding.
  const gate = await import("@/lib/admin-gate.server");
  const pinScope = gate.adminTokenScope(adminToken ?? null);
  if (pinScope === "full" || pinScope === "hq") {
    return {
      scope: "authority",
      profile: null,
      userId: null,
      via: "pin",
      // Was hardcoded "approved", which read as though a PIN had been through
      // account approval. It had not: there is no profile behind it at all.
      approval: null,
      // Executive HQ unlock is a viewing session: reads pass, mutations do not.
      readOnly: pinScope === "hq",
    };
  }

  const identity = await userIdFromRequest();
  if (!identity) return ANON;
  const { userId } = identity;

  const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
  const { data: profile } = await supabaseAdmin
    .from("profiles")
    .select(PROFILE_SAFE_COLUMNS)
    .eq("user_id", userId)
    .maybeSingle();

  const approval = (profile?.approval_status ?? "pending") as Caller["approval"];
  const approved = Boolean(profile) && approval === "approved" && Boolean(profile?.is_active);

  // Signed in, but no roster profile yet: an account session, not anonymous.
  if (!profile) return { ...ANON, userId, via: "account" };
  if (!approved) {
    return { scope: "none", profile, userId, via: "account", approval, readOnly: true };
  }

  const { data: adminRole, error: roleError } = await supabaseAdmin
    .from("user_roles")
    .select("role")
    .eq("user_id", userId)
    .eq("role", "admin")
    .maybeSingle();
  if (roleError) throw new Error("Account permissions unavailable");
  const isAdmin = Boolean(adminRole);

  return {
    via: "account",
    scope: isAdmin || identity.executiveHq ? "authority" : "agent",
    profile: {
      ...profile,
      role: isAdmin ? "admin" : profile.role === "admin" ? "agent" : profile.role,
    },
    userId,
    approval,
    readOnly: identity.executiveHq && !isAdmin,
  };
}

/** Authority or coordinator may dispatch leads. */
/**
 * Dispatch = assigning leads to agents.
 *
 * Today this is IT/admin authority only, because no account-based coordinator
 * scope is ever produced (deckAccess returns "none"). The `"coordinator"` member
 * of Scope is therefore never true at runtime — kept in the type until the
 * coordinator account path is trusted, so no caller has to be rewritten later.
 */
export function canDispatch(caller: Caller) {
  return caller.scope === "authority" && !caller.readOnly;
}

/** Sell Team Admin desks (Abu Haidar). Agent scope + Coordinator Deck intake only. */
export const SELL_TEAM_ADMIN_IDS = ["WIN2607"] as const;

export function isSellTeamAdmin(caller: Pick<Caller, "scope" | "profile" | "readOnly">) {
  const id = (caller.profile?.employee_id ?? "").toUpperCase().replace(/\s+/g, "");
  return (
    caller.scope === "agent" &&
    !caller.readOnly &&
    (SELL_TEAM_ADMIN_IDS as readonly string[]).includes(id)
  );
}

/**
 * Coordinator Deck access level. "full" = dispatch powers, "intake" = Sell Team
 * Admin: may read pool readiness and add leads to the head database — never
 * distribute, change quotas, or touch IT/account/device settings.
 *
 * CURRENTLY DISABLED. This returns "none" for everyone until account sign-in is
 * trusted again (see isCallLogConfirmed for the same reasoning). The practical
 * effect is that the Coordinator Deck is reachable only with the master/IT PIN,
 * which arrives as scope "authority". The `"full" | "intake"` branches below and
 * the `coordinator` scope they imply are therefore unreachable.
 */
export function deckAccess(caller: Caller): "full" | "intake" | "none" {
  return "none";
}

export function requireDeck(caller: Caller) {
  if (deckAccess(caller) === "none") throw new Error("Coordinator Deck access required");
}

export function requireDispatch(caller: Caller) {
  // The old message said "Coordinator access required", but no coordinator
  // account can ever satisfy this — only a writable IT/admin session can. Telling
  // an IT reader to find a coordinator sent them looking for the wrong person.
  if (!canDispatch(caller))
    throw new Error("IT Console (writable) access required to dispatch leads");
}

export function requireAuthority(caller: Caller) {
  if (caller.scope !== "authority") throw new Error("Master PIN required");
}

/** LeadHub has its own PIN scope; ordinary HQ/IT/Coordinator sessions do not inherit it. */
export async function requireLeadHub(token: string | null | undefined) {
  const { adminTokenScope } = await import("@/lib/admin-gate.server");
  if (adminTokenScope(token) !== "leadhub") throw new Error("LeadHub PIN required");
}

export const HQ_READ_ONLY =
  "Executive HQ is view-only — use the coordinator or IT console for this change";

/**
 * Gate for every coordinator/IT mutation. HQ sessions read the whole floor but
 * may never change assignments, classifications, follow-ups or system settings.
 */
export function requireWrite(caller: Caller) {
  if (caller.readOnly) throw new Error(HQ_READ_ONLY);
}

/** Own-work endpoints retain original agent rights; PIN sessions never impersonate staff. */
export async function resolveWorkCaller(adminToken?: string | null): Promise<Caller> {
  // Own work belongs to the verified session, never to a cached workspace PIN.
  // Keep rejected/inactive identities denied rather than falling back to a PIN.
  const sessionCaller = await resolveCaller(null);
  const caller = sessionCaller.userId ? sessionCaller : await resolveCaller(adminToken);
  if (
    caller.scope === "authority" &&
    caller.readOnly &&
    caller.userId &&
    caller.profile?.role === "agent"
  ) {
    const ownCaller = { ...caller, scope: "agent" as const, readOnly: false };
    await requireMorningFeedback(ownCaller);
    return ownCaller;
  }
  await requireMorningFeedback(caller);
  return caller;
}

async function requireMorningFeedback(caller: Caller) {
  if (
    !caller.userId ||
    caller.scope === "none" ||
    caller.profile?.role !== "agent" ||
    !caller.profile.is_active ||
    caller.via !== "account" ||
    caller.approval !== "approved"
  )
    return;
  const { feedbackRequired } = await import("@/lib/agent-feedback.server");
  if (await feedbackRequired(caller.profile.id))
    throw new Error("আজকের সিস্টেম সমস্যা ও চাহিদার ফর্ম জমা দিন — সকাল ৯:৩০ ঢাকা পর্যন্ত বাধ্যতামূলক");
}

/** Genuine HQ PIN booking review is an existing exception, unlike supplemental oversight. */
export async function requireBookingReviewer(caller: Caller, token?: string | null) {
  requireAuthority(caller);
  const { adminTokenScope } = await import("@/lib/admin-gate.server");
  if (caller.readOnly && adminTokenScope(token) !== "hq") throw new Error(HQ_READ_ONLY);
}
