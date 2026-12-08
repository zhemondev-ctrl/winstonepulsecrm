# Calls: what is possible, what is not, and where the real logs come from

You asked two things:

1. **WebRTC + SIP + recording + webhook — how much of the "Android problem" can be avoided?**
2. **Real logs — that is why this is so hard.**

Both have a precise answer. Neither is a promise; both are measured against this
repository and the live database on 2026-12-08.

---

## 1. Part A — WebRTC calling is the one thing that removes every Android problem

**Status: not built. Zero percent of it exists in this codebase.** I checked, and there is
no SIP stack, no WebRTC signalling, no TURN server, no media server and no Twilio: `grep`
for `RTCPeerConnection`, `getUserMedia`, `sip`, `asterisk`, `livekit`, `mediaserver`,
`twilio` across `src/` and the Android sources returns **no code** — only an old Lovable
plan document describing Twilio as unbuilt.

Why Part A is different from everything else in this project: **when the call itself is a
WebRTC session, there is no SIM, no call log, no OEM recorder and no microphone
permission trick.** The audio already flows through the browser, so the server can record
it directly — two-sided, by construction, on any device. The three obstacles you named
(Restrictions / background sync / device recording) **disappear entirely.**

What it costs, honestly:

| Requirement | Why it is not optional |
| --- | --- |
| A **TURN server** (`coturn`) or a paid SFU (LiveKit / Twilio / Daily) | Bangladeshi mobile and office networks use carrier-grade NAT. Without TURN, calls fail for a large share of agents. |
| **Public HTTPS** | `getUserMedia` (microphone in the browser) only works on HTTPS or localhost. The app must already be live — see `LAUNCH.md`. |
| **Bangladesh DID numbers** | A customer must be able to dial a normal phone. Web-only calling can only call other web users. |
| **Recording consent** | Bangladesh telecom rules generally require all-party consent for recorded calls. The CRM already models consent; a WebRTC recorder must use it too. |

**Verdict: 100% avoidance of the Android problems is possible — but only by replacing the
phoned-call model, and it is a new subsystem (weeks), not a fix.** It also changes the
business fact: calls would no longer come from the agent's own SIM, which is the thing this
CRM was built around.

## Part B — the SIM-based app: how much of the problem can be avoided? **Partly, and the code already does that part.**

| Problem | Can it be avoided? | What this codebase already does |
| --- | --- | --- |
| **Recording blocked by Android** | **No — not by an app.** Since Android 10, `VOICE_COMMUNICATION`/`VOICE_CALL` capture of the far side is blocked for ordinary apps; the exemptions are system apps, accessibility abuse, or root. No permission, no trick, no API fixes it. | Probes the device once per call (`RecordingCapability.kt`) and reports `two_sided` / `mic_only` / `unavailable` in Bengali. Falls back to the phone's **built-in recorder file** when one exists and matches a call uniquely, and **refuses the upload** when it cannot bind the audio to a call (`recording_unbound`, `RECORDING_AMBIGUOUS`) instead of attaching the wrong audio to a customer. |
| **Background sync killed by battery optimisation** | **Yes — and already done.** | `FOREGROUND_SERVICE_MICROPHONE` + `WAKE_LOCK`; offline queue with idempotency keys (`client_upload_id`); `sync-failures` endpoint with 14 classified error kinds and a bilingual "what to do next" per kind. |
| **Varying permissions per device** | **Yes — visible instead of guessed.** | `RecordingCapability` reports mic permission, call-log access and notification state; the phone posts them to `device-capability`, and the IT console shows the real state of every handset. |

## Part C — Recording + webhook: **the phone already posts to a real endpoint**

`POST /api/public/ingest/recording` (multipart) accepts `is_two_sided`,
`recorder_source`, `call_uid`, `client_upload_id`, and writes a `call_recordings` row with
`recording_status`, `sync_status`, `stt_status`. This is the webhook — it exists and is
typed end to end. There is no missing piece in the code; the missing piece is *audio*,
which Part B explains.

---

## 2. Real logs — exactly what I can and cannot give you

You are right to demand logs. Here is the honest split.

### Logs that exist in the database (queryable, real)

The schema already carries the evidence: `call_recordings.recorder_source`,
`is_two_sided`, `recording_status`, `sync_status`, `stt_status`/`stt_error_code`,
`device_reported_duration_seconds`; `agent_devices` (per-phone capability);
`device_call_tests` (manual test history); `sync_events` (classified failures).

### What they say **right now** — the live database, today

```
call_recordings: 11 rows     agent_devices: 0 rows     device_call_tests: 0 rows
sync_events: 0 rows          call_reports: 0 rows      leads: 24
```

- **11 rows, all `recording_status = pending`, every one `audio_url IS NULL`.**
- Their ids (`33333333-3333-4333-8333-0000000000xx`) show they are **seeded fixture rows,
  not real calls.** The timestamps are pinned to 2026-12-08 16:26–18:06 UTC.
- `recorder_source` is `NULL` on all 11 — because the insert path that creates them
  never sets it (`call-intel.server.ts` sets `recording_status = "available"`; these rows
  say `pending`). So **nobody has ever posted real audio here.**
- **0 devices, 0 manual tests, 0 sync failures, 0 call reports.**

**That is the real log: nobody has run this on a phone yet.** Not one handset has
registered, not one recording has been uploaded, not one failure has been classified.
There is no log to be had because the events have not happened — and no amount of code
can manufacture them.

### The logs I cannot produce, and why

- **`*.supabase.co` is unreachable from this sandbox.** Confirmed with a direct `fetch`:
  `ECONNRESET` on the TLS handshake. So I cannot run the app against the live database
  from here; I reach it only through the Supabase management API (SQL), which is how every
  number above was obtained.
- **No Android device and no emulator here**, and no host network to download one. I
  cannot dial a number, deny a permission, or kill a background service.
- **No storage bucket contents**: the three buckets exist and are **empty** — the old
  audio files were never migrated.

### Real logs in 5 minutes — this is the fastest real evidence you can get

1. Deploy (see `LAUNCH.md`), set `CRM_BASE_URL` in `local.properties`.
2. Install the test APK: **Actions → Android test APK → Run workflow → debug**, then
   install `winstone-pulse-debug-apk-<n>` on one agent phone.
3. On that phone: sign in → open the phone test page → run the checklist → **make one real
   call and submit the report.**
4. The rows appear within seconds. Then this query *is* the log:

```sql
-- per-phone truth: what recorders actually did on real handsets
select recorder_source, is_two_sided, sync_status, recording_status, count(*)
  from public.call_recordings group by 1,2,3,4 order by 4 desc;

-- why uploads failed, in the phone's own classification
select created_at, payload->>'item_kind' as item, payload->>'error_kind' as error
  from public.sync_events where event_type = 'android_sync_failure'
 order by created_at desc limit 50;

-- what each handset can actually do
select * from public.agent_devices order by updated_at desc;
select * from public.device_call_tests order by created_at desc limit 20;
```

Every one of those tables is already populated by the app — no new code needed. The
moment one phone runs, the log is real. Until then, any "real log" I showed you would be
invented, and that is the one thing I will not do.

---

## 3. The straight answer to "is it possible?"

| Question | Answer |
| --- | --- |
| Can WebRTC calling avoid 100% of the Android restrictions? | **Yes — and it does not exist here yet.** It is the only path that does. |
| Can the current SIM app avoid them? | **No for recording** (OS-level block), **yes for sync and permissions** (already implemented and honest). |
| Can I give you real production logs today? | **No.** Zero devices have ever connected to this database; the only rows are seeded fixtures with no audio. |
| What is the shortest path to real logs? | One deployed URL + one APK on one phone + one real call. Then the queries above return real data. |

If you want, I will start **Part A** (WebRTC + a TURN configuration + recording that
writes to the same `call_recordings` contract) — but it needs a decision from you first:
an app that calls over the internet needs phone numbers, and that costs money per month.
