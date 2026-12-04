# Installable Android test APK — how to get one, and what it is not

Recorded 2026-12-04 (Dhaka). This describes the handset-trial build path. It is **not** an
APK, not a device acceptance result and not a release certificate.

## What changed

`android-tests.yml` proves the agent app compiles but deliberately keeps every APK off its
upload path (`tests/android-ci-cache.test.ts` pins that). As a result there was no workflow
that produced a file anyone could install. `.github/workflows/android-test-apk.yml` fills
that gap and nothing else.

| Property | Test APK workflow | Official release |
|---|---|---|
| Trigger | manual (`workflow_dispatch`) | manual (`workflow_dispatch`) |
| Version gate | none — builds current source | must be exactly `2.22` / code `33` |
| Signing | Android **debug** key, generated on the runner | company key, fingerprint pinned |
| Package id | `com.winstone.connect.test` or `com.winstone.connect.sandbox` | `com.winstone.connect` |
| Install behaviour | side by side with the agent release | in-place update of the agent app |
| Secrets | none (workflow has no `secrets.*` reference) | four signing secrets |
| Retention | 7 days | 7 days |

`tests/android-test-apk-workflow.test.ts` enforces the separation: the test workflow may
never reference signing secrets, keystores, `keytool` or the official release script, and it
refuses to publish if the APK it just built carries the release package id.

## How to build one

1. GitHub → **Actions** → **Android test APK** → **Run workflow**.
2. Choose `debug` (normal agent app, "Winstone Pulse TEST") or `sandbox` (no network, no
   permissions, synthetic data only).
3. Download the `winstone-pulse-<variant>-apk-<run>` artifact (7 days) — it contains the
   APK, its `.sha256` and `build-info.md` with package, version and the **public** signer
   digest.
4. Verify locally if you want: `sha256sum -c <file>.apk.sha256`, then
   `apksigner verify --print-certs <file>.apk`. Never paste a keystore or password anywhere.

The debug variant still needs the CRM's own sign-in; it talks to the same API as the release
app, so use a test account or a handset that is allowed to sync.

## What it does not prove

- It is not the company-signed build; `docs/ANDROID_RELEASE_READINESS.md` still requires the
  custodian's signed APK and real-device evidence for every gate row.
- A green CI build is not handset proof. Real call-log matching, recording pickup and
  offline replay still need `docs/ANDROID_DEVICE_ACCEPTANCE.md` rows filled in per device.
- No production data, dispatch or publication is involved.

## Sync visibility added in the same change

The Desk "সিঙ্ক / Sync" card now lists **what** is stuck on the phone instead of only a
count, reusing the redacted log that `SyncFailureReporter` already sends to IT:

- `data/sync/SyncProblemView.kt` — pure mapping from `SyncFailureEntry` to a bilingual row
  (kind of work, short action, attempt count, last try in Asia/Dhaka). Permanent problems
  sort first and are labelled as needing a person; transient ones state they will retry.
- `SyncFailureReporter.entries(context)` exposes that log read-only.
- `ui/DeskScreen.kt` renders it under the existing counters.
- `SyncProblemViewTest.kt` pins ordering, wording (no line may claim delivery) and the
  bounded list.

No phone numbers, names, audio or tokens are read, stored or shown by this view.

## First verified builds (this change)

| Run | Ref | Result |
|---|---|---|
| [47369141271](https://github.com/zhemondev-ctrl/winstonepulsecrm/actions/runs/47369141271) | `main` | Gradle build ✓, verification step exited 127 — `aapt2`/`apksigner` were not on `PATH`. No artifact published. Fixed by resolving both from `$ANDROID_SDK_ROOT/build-tools/*`. |
| [47370215041](https://github.com/zhemondev-ctrl/winstonepulsecrm/actions/runs/47370215041) | `arena/fbdec316-winstonepulsecrm` | **All steps ✓** — unit tests, debug build, package/version/signer check, `winstone-pulse-debug-apk-2` (19 MB, expires 2026-12-11), plus the Kotlin unit suite including `SyncProblemViewTest`. |
| [47371581464](https://github.com/zhemondev-ctrl/winstonepulsecrm/actions/runs/47371581464) | `main` | **debug**: all steps ✓, `winstone-pulse-debug-apk-3` (19 MB, expires 2026-12-11). |
| [47372014652](https://github.com/zhemondev-ctrl/winstonepulsecrm/actions/runs/47372014652) | `main` | **sandbox**: all steps ✓, `winstone-pulse-sandbox-apk-4` (19 MB) — offline, no network permissions, synthetic data only. |

The artifact stores: `winstone-pulse-debug-2.apk`, its `.sha256`, and `build-info.md`. The job only
publishes after `aapt2 dump badging` shows the test package id and `apksigner verify` passes, and it
fails outright if the release package `com.winstone.connect` is ever found.

Still **not** done: installing on a real handset, sign-in, call-log matching, recording pickup and
offline replay — those rows in `docs/ANDROID_DEVICE_ACCEPTANCE.md` remain empty on purpose.
