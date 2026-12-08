import { describe, expect, it } from "vitest";

import {
  auditCall,
  isEvidenceWitnessMissing,
  summarizeCallAudit,
  type AuditableCall,
} from "@/lib/call-audit-signal";

const base: AuditableCall = {
  agent_id: "a1",
  lead_id: "l1",
  call_status: "completed",
  duration_seconds: 95,
  talk_time_source: "call_log",
  connection_verified: true,
  storage_path: "call-audio/a1/1.m4a",
  upload_status: "uploaded",
  transcription_text: "গ্রাহক আগ্রহী, আগামীকাল দেখা করবেন",
};

describe("no independent witness yet — the audit must say so", () => {
  it("reports that no witness exists, rather than pretending", () => {
    // This is the whole point: isPhoneMeasuredCall/isCallLogConfirmed return
    // false unconditionally today, so nothing can be "phone-verified".
    expect(isEvidenceWitnessMissing()).toBe(true);
  });

  it("never awards a verified signal to a connected claim", () => {
    const f = auditCall(base, "phone_verified");
    expect(f.signal).toBe("unproven_claim");
    expect(f.review).toBe(true);
    expect(f.signal.startsWith("verified_")).toBe(false);
  });

  it("still keeps the audio facts it can check", () => {
    expect(auditCall(base, "phone_verified").audio).toBe("present");
    expect(
      auditCall({ ...base, storage_path: null, upload_status: null }, "phone_verified").audio,
    ).toBe("missing");
    expect(
      auditCall(
        { ...base, storage_path: null, upload_status: null, recording_supported: false },
        "phone_verified",
      ).audio,
    ).toBe("unsupported");
    expect(auditCall({ ...base, transcription_text: null }, "phone_verified").audio).toBe(
      "unreadable",
    );
  });

  it("tolerates an empty transcript on a short call", () => {
    expect(
      auditCall({ ...base, duration_seconds: 12, transcription_text: "" }, "phone_verified").audio,
    ).toBe("present");
  });

  it("treats an unknown upload state as missing, never as present", () => {
    expect(auditCall({ ...base, upload_status: "pending" }, "phone_verified").audio).toBe(
      "missing",
    );
  });
});

describe("mismatch and non-connection", () => {
  it("surfaces a report/phone disagreement as a mismatch", () => {
    expect(auditCall(base, "phone_no_talk").signal).toBe("evidence_mismatch");
    expect(auditCall(base, "phone_talk_unreported").signal).toBe("evidence_mismatch");
    expect(auditCall(base, "phone_no_talk").review).toBe(true);
  });

  it("never reviews a call that did not connect", () => {
    const f = auditCall(
      { ...base, call_status: "no_answer", duration_seconds: 0 },
      "not_connected",
    );
    expect(f.signal).toBe("not_connected");
    expect(f.review).toBe(false);
  });
});

describe("day summary", () => {
  it("counts every connected call as needing review while no witness exists", () => {
    const findings = [
      auditCall(base, "phone_verified"),
      auditCall({ ...base, storage_path: null, upload_status: null }, "phone_verified"),
      auditCall({ ...base, talk_time_source: null, connection_verified: false }, "reported_only"),
      auditCall(base, "phone_no_talk"),
      auditCall({ ...base, call_status: "no_answer" }, "not_connected"),
    ];
    const s = summarizeCallAudit(findings);
    expect(s.calls).toBe(5);
    // 4 of the 5 rows carry a storage_path; only the "not connected" one does not matter.
    expect(s.withAudio).toBe(4);
    expect(s.mismatches).toBe(1);
    // base (phone_verified) + missing-audio row + reported_only + phone_no_talk
    // all collapse to the same honest "no witness" verdict — 3 distinct claims
    // minus the mismatch, which is reported separately.
    expect(s.unprovenClaims).toBe(3);
    expect(s.notConnected).toBe(1);
    expect(s.reviews).toBe(4); // everything except the call that never connected
  });
});
