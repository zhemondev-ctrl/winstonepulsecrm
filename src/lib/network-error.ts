/**
 * Turn a thrown value into words an agent can act on.
 *
 * Before this, every background failure surfaced as "Failed to fetch" or
 * "This page didn't load" — English, technical, and identical whether the cause was
 * a dead battery of a network, a 500, or a permission problem. An agent holding a
 * lead on the phone could not tell which of those meant "try again in a minute" and
 * which meant "call the office".
 *
 * Kept deliberately small and pure: no React, no network, no clock, so it can be
 * unit tested and reused by the error boundary, the API error page and the offline
 * strip.
 */

export type FailureKind = "offline" | "timeout" | "server" | "denied" | "unknown";

export type FailureCopy = {
  kind: FailureKind;
  /** Short heading. English first because that is the UI's default language. */
  title: string;
  /** One line of instruction — what the person should do, not what broke. */
  body: string;
};

const TIMEOUT = /timeout|timed out|aborted|ETIMEDOUT|TimeoutError/i;
const OFFLINE =
  /offline|no network|network ?error|failed to fetch|load failed|ENOTFOUND|ECONNREFUSED|UnknownHost/i;
const SERVER =
  /\b5\d\d\b|internal server error|service unavailable|bad gateway|something went wrong/i;
const DENIED =
  /\b401\b|\b403\b|forbidden|unauthori[sz]ed|permission|not allowed|\brls\b|row-level security|policy/i;

/**
 * Classify by message, then let an explicit `kind` win.
 *
 * Timeout is checked before offline because an aborted fetch and a refused socket
 * both say "network" in most browsers; the deadline is the more useful explanation
 * (it means the server may be up but slow, so retrying is reasonable).
 */
export function classifyFailure(error: unknown, isOffline?: boolean): FailureKind {
  if (isOffline) return "offline";
  const message = error instanceof Error ? `${error.name} ${error.message}` : String(error ?? "");
  if (TIMEOUT.test(message)) return "timeout";
  if (OFFLINE.test(message)) return "offline";
  if (DENIED.test(message)) return "denied";
  if (SERVER.test(message)) return "server";
  return "unknown";
}

const COPY: Record<FailureKind, FailureCopy> = {
  offline: {
    kind: "offline",
    title: "No internet",
    body: "ইন্টারনেট সংযোগ নেই। যা লিখেছেন তা ফোনে সংরক্ষিত আছে — সংযোগ ফিরলেই নিজে থেকেই পাঠানো হবে। / Your work is saved on the phone and will send itself when the connection is back.",
  },
  timeout: {
    kind: "timeout",
    title: "Taking too long",
    body: "সার্ভার সময়মতো উত্তর দিচ্ছে না। একটু পরে আবার চেষ্টা করুন — আপনার কাজ হারায়নি। / The server did not answer in time. Try again shortly; nothing you entered was lost.",
  },
  server: {
    kind: "server",
    title: "Server problem",
    body: "সার্ভারে সমস্যা হচ্ছে, আপনার দোষ নয়। এক মিনিট পরে আবার চেষ্টা করুন; না হলে অফিসে জানান। / This is on our side. Try again in a minute; if it keeps happening, tell the office.",
  },
  denied: {
    kind: "denied",
    title: "Not allowed",
    body: "এই কাজটি করার অনুমতি আপনার অ্যাকাউন্টে নেই। অনুমতি লাগলে টিম লিডকে জানান। / Your account does not have permission for this. Ask your team leader if you need it.",
  },
  unknown: {
    kind: "unknown",
    title: "Something went wrong",
    body: "কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন; বারবার হলে অফিসে জানান। / Something failed. Try again, and tell the office if it repeats.",
  },
};

export function failureCopy(kind: FailureKind): FailureCopy {
  return COPY[kind];
}

/** Convenience: classify and describe in one call. */
export function describeFailure(error: unknown, isOffline?: boolean): FailureCopy {
  return COPY[classifyFailure(error, isOffline)];
}

/**
 * Whether retrying could plausibly help.
 *
 * Used to decide between "Try again" and "Go home" as the primary action: offering
 * a retry for a permission error teaches people to tap a button that cannot work.
 */
export function isRetryable(kind: FailureKind): boolean {
  return kind !== "denied";
}
