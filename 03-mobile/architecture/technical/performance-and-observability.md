---
status: accepted
maturity: BASELINED
scope: v1
owner: architecture
last-reviewed: 2026-09-20
---

# Mobile performance and observability

Performance work is evidence-driven: measure baseline, establish budget, then
enforce a gate. No numeric startup, jank or SLO target is accepted before a
measured baseline exists. Do not optimize by weakening authorization,
freshness, idempotency or evidence integrity.

The retired Operations Kotlin client used Baseline Profiles and Macrobenchmark for
representative critical journeys. Operations and Buyer Flutter use
profile/release mode and Flutter DevTools for frame, startup and runtime
metrics. Performance acceptance uses physical devices in representative
conditions.
Measure startup, authorized API flow, network recovery, camera/manual fallback
and background retry as applicable.

Client telemetry is optional construction instrumentation. It may use safe
correlation IDs, route/feature outcome, latency class, retry category and
non-sensitive device/app version. It must exclude raw tokens, endpoint
material, customer/payment data, unnecessary PII and authoritative tenant
state. Backend observability remains the shared API concern.

Background work has bounded retries, network/battery constraints where the
platform supports them, and explicit unknown-result recovery. It does not
create generic offline authority or continuous location tracking.
