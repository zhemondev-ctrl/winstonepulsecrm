# WinFlux Sales Audit Window — release candidate

Scope: add a read-only 30-day sales audit panel to the existing authenticated HQ Audit tab. No new routes, write APIs, secrets, migrations, customer contact details or duplicated CRM records.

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
- Persisted action ownership, audit notes and remediation require a reviewed, immutable server-side design, not the unrelated production-readiness finding tables. Standalone Site remains browser-local.
- No production rollout until all gates are verified. Rollback: revert this bounded commit; no schema/data changes.
