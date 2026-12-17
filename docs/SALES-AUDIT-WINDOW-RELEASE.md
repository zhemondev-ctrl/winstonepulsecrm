# WinFlux Sales Audit Window — release candidate

Scope: add a read-only 30-day sales audit panel to the existing authenticated HQ Audit tab. No new routes, secrets, customer contact details or duplicated CRM records. Management action sync is prepared, not activated.

## Source and semantics

* Call reports: submitted_at in the selected Dhaka calendar window using an exclusive next-day boundary (including sub-millisecond records); submitted records only; unique leads distinct across all agents.
* Not Interested: categorized submitted reports; optional agent note blank is not failure; required summary under two characters is a review signal.
* Agent roster: current eligible roster, reported-agent count separately. Historical agents not on current roster are not dropped.
* Assigned lead coverage: distinct agent/lead pairs in the historical assignment ledger; touched means a same-agent report submitted on or after the latest recorded assignment day in the window (Dhaka date only; not time-of-day proof). It does not establish independently verified contact.
* Site-visit proxy: distinct reported leads with completed site visit and the same agent within the window, divided by distinct reported leads; not generic meeting conversion or sales.
* Follow-up timing: scheduled-in-window follow-up rows, excluding rescheduled/cancelled; current status, not historical snapshot. Completed events without valid timestamps raise an unknown-timing review flag, not a late or on-time claim.
* Device discrepancy: paired report and device-reported duration differs by more than 5 seconds. No pair means unavailable; this is not independently verified call evidence.
* Grade: current CRM grade on ledger cohort; canonical 1–192 rank is not available. No inferred rank.
* Reads fail on source errors. Offset pagination is not a transactional snapshot; the UI discloses current-read data. Management CSV contains agent aggregates, no individual customer records.

* Lead and review-signal lists are paginated; no fixed 100-row display truncation.

## Release gates

- Review exact branch CI, typecheck and full build, plus tests.
- Verify server rejection for anonymous/agent sessions and allowed HQ/IT session in staging.
- Compare all source counts and date bounds on a known 30-day dataset.
- Confirm current database project before queries; do not apply migrations or change RLS.
- Check real Android viewport, native authenticated access and export; no APK or deployment claimed.
- Persistent action tracker uses an independent append-only management action event table and service-role-only invoker RPCs. Server resolves authority; HQ read-only can view, only writable authority can append. Request ID retries and revision conflicts preserve audit history. Owner labels are managerial responsibilities, not lead assignments. Apply the prepared SQL in docs/sales-audit-action-sync.sql only after authorized canonical database verification, isolated SQL/role tests and backup. Until then the panel explicitly reports unavailable storage; no local fallback or false saved status. Standalone Site remains browser-local.
- No production rollout until all gates are verified. Rollback: revert the feature commits. Prepared SQL is not applied; if later activated, disable the application UI and retain the append-only action history.
