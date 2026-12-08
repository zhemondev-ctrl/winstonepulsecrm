/**
 * Was the call actually a conversation, or just a dial with a "connected" tick?
 *
 * The daily audit counts a lead as "actioned" when the agent submits a report
 * with `connected: true`. `hasProvenTalkTime` asks the phone whether a real
 * talk happened. Neither one looks at the audio we claim to keep.
 *
 * That leaves a gap the agent can walk through without meaning to:
 *
 *   - the phone reports 45 seconds of talk time (true — the call log says so),
 *   - the agent marks the lead connected and moves on,
 *   - the recording never uploads (no storage, permission refused mid-call,
 *     upload queue stuck),
 *   - and the daily audit still counts it as a healthy, phone-verified call.
 *
 * Nothing here ever blocks work. A missing recording is a *finding to review*,
 * not a failure — plenty of phones genuinely cannot record call audio and the
 * app already says so. The point is that HQ gets to see which calls have audio
 * to listen to and which only have a number typed by a phone.
 */
import { isMismatch, type EvidenceKind } from "@/lib/call-evidence";
import { hasProvenTalkTime, type CallEvidenceRow } from "@/lib/lead-verification";

/**
 * IMPORTANT — read before changing the rules below.
 *
 * `hasProvenTalkTime` is currently hardwired to false: `isPhoneMeasuredCall` and
 * `isCallLogConfirmed` both return false unconditionally, because nothing in this
 * system can yet witness a call independently — every call source, id and
 * duration is self-attested by the agent's own phone.
 *
 * That is a deliberate, documented choice (see call-log-confirmed.ts), not a bug
 * to "fix" by trusting the device. The real consequence is that NO call can
 * currently reach "phone_verified", so today the honest signal for a connected
 * call is `unproven_claim`. Once a genuine witness exists, the same code below
 * starts classifying verified calls with no change here.
 */

/** What the recorder actually produced for one call. */
export type AudioState =
  /** Audio is in storage and playable. */
  | "present"
  /** The phone cannot record on this device — checked and reported honestly. */
  | "unsupported"
  /** The phone should have recorded, but no audio arrived. */
  | "missing"
  /** Audio arrived but transcription failed, so nobody can read the call. */
  | "unreadable";

export type AuditableCall = CallEvidenceRow & {
  connection_verified?: boolean | null;
  duration_source?: string | null;
  /** Row exists in call_recordings for this call. */
  recording_id?: string | null;
  storage_path?: string | null;
  upload_status?: string | null;
  transcription_text?: string | null;
  /** Phone told us this device cannot capture call audio. */
  recording_supported?: boolean | null;
};

export function audioState(
  call: AuditableCall,
  opts: { talkSeconds: number } = { talkSeconds: 0 },
): AudioState {
  const stored =
    Boolean(call.storage_path) &&
    (call.upload_status === "uploaded" || call.upload_status === null);
  if (stored) {
    const transcript = (call.transcription_text ?? "").trim();
    // A short call can legitimately have an empty transcript, so only treat a
    // long call with no words as unreadable.
    if (!transcript && opts.talkSeconds >= 20) return "unreadable";
    return "present";
  }
  if (call.recording_supported === false) return "unsupported";
  return "missing";
}

export type AuditSignal =
  /** Real talk time proved by the phone, and we hold the audio. */
  | "verified_with_audio"
  /** Real talk time proved by the phone, but no audio to check the content. */
  | "verified_audio_missing"
  /** Real talk time proved by the phone, audio stored but not transcribed. */
  | "verified_audio_unreadable"
  /** The device cannot record; only the call log proves the call. */
  | "verified_no_device_recording"
  /** Agent says connected but the phone shows no talk time, or the reverse. */
  | "evidence_mismatch"
  /** Connected claim with nothing behind it but the agent's word. */
  | "unproven_claim"
  | "not_connected";

export type CallAuditFinding = {
  signal: AuditSignal;
  evidence: EvidenceKind;
  audio: AudioState;
  /** One short line for a reviewer. Bengali first, English second. */
  label: { bn: string; en: string };
  /** True when a human should look at this call before accepting it. */
  review: boolean;
};

const LABEL: Record<AuditSignal, { bn: string; en: string }> = {
  verified_with_audio: {
    bn: "কথা হয়েছে · ফোনে প্রমাণিত · অডিও আছে",
    en: "Connected · phone-verified · audio kept",
  },
  verified_audio_missing: {
    bn: "কথা হয়েছে · ফোনে প্রমাণিত · তবে অডিও নেই",
    en: "Connected · phone-verified · but no audio",
  },
  verified_audio_unreadable: {
    bn: "কথা হয়েছে · অডিও আছে কিন্তু লেখা হয়নি",
    en: "Connected · audio kept but not transcribed",
  },
  verified_no_device_recording: {
    bn: "কথা হয়েছে · এই ফোনে রেকর্ডিং সম্ভব নয়",
    en: "Connected · this phone cannot record",
  },
  evidence_mismatch: {
    bn: "মেলেনি · রিপোর্ট ও ফোনের হিসাব আলাদা",
    en: "Mismatch · report and phone disagree",
  },
  unproven_claim: {
    bn: "কথা হয়েছে — শুধু এজেন্টের কথায়, ফোনে প্রমাণ নেই",
    en: "Connected — agent's word only, no phone proof",
  },
  not_connected: { bn: "কথা হয়নি", en: "Not connected" },
};

/**
 * Decide what we can honestly say about one call.
 *
 * Deliberately conservative: `review` is true whenever a human cannot confirm
 * the conversation from the evidence we hold. It never throws and never
 * assumes — an unknown recording state is treated as missing, not present.
 */
export function auditCall(call: AuditableCall, evidence: EvidenceKind): CallAuditFinding {
  const talkSeconds =
    typeof call.duration_seconds === "number" && Number.isFinite(call.duration_seconds)
      ? Math.max(0, call.duration_seconds)
      : 0;
  const audio = audioState(call, { talkSeconds });
  const proven = hasProvenTalkTime(call);

  const make = (signal: AuditSignal, review: boolean): CallAuditFinding => ({
    signal,
    evidence,
    audio,
    label: LABEL[signal],
    review,
  });

  // Ordered by what can be proven, not by what the agent claimed.
  if (isMismatch(evidence)) return make("evidence_mismatch", true);
  if (evidence === "not_connected") return make("not_connected", false);
  if (!proven) return make("unproven_claim", true);

  switch (audio) {
    case "present":
      return make("verified_with_audio", false);
    case "unsupported":
      return make("verified_no_device_recording", false);
    case "unreadable":
      return make("verified_audio_unreadable", true);
    case "missing":
      return make("verified_audio_missing", true);
  }
}

/**
 * True while the system has no independent witness for a call, so every
 * "connected" claim is only the agent's word. Kept as a function (not a
 * constant) so the day a witness exists this flips and the UI wording follows.
 */
export function isEvidenceWitnessMissing(): boolean {
  return !hasProvenTalkTime({
    agent_id: "probe",
    lead_id: "probe",
    call_status: "completed",
    duration_seconds: 60,
    talk_time_source: "call_log",
    external_call_id: "probe",
  });
}

export type CallAuditSummary = {
  calls: number;
  /** Calls a reviewer should open before accepting the day. */
  reviews: number;
  withAudio: number;
  /** Proved by the phone but no audio to listen to. */
  audioMissing: number;
  mismatches: number;
  unprovenClaims: number;
  notConnected: number;
  /** Percentage (1 decimal) of reviewed calls that lacked audio, out of proved calls. */
  audioMissingPercent: number;
};

export function summarizeCallAudit(findings: CallAuditFinding[]): CallAuditSummary {
  const count = (s: AuditSignal) => findings.filter((f) => f.signal === s).length;
  const proved = findings.filter((f) => f.signal.startsWith("verified_")).length;
  const audioMissing = count("verified_audio_missing");
  return {
    calls: findings.length,
    reviews: findings.filter((f) => f.review).length,
    withAudio: findings.filter((f) => f.audio === "present").length,
    audioMissing,
    mismatches: count("evidence_mismatch"),
    unprovenClaims: count("unproven_claim"),
    notConnected: count("not_connected"),
    audioMissingPercent: proved === 0 ? 0 : Math.round((audioMissing / proved) * 1000) / 10,
  };
}
