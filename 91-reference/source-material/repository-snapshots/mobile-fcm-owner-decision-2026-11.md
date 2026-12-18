---
status: reference
maturity: BASELINED
scope: cross-cutting
owner: product
last-reviewed: 2026-11-16
---

# November 2026 Owner decisions

Recovered source from the local Blueprint branch `docs/mobile-fcm-owner-decision`
at commit `21e9f2d80c13e60db95ac0df341b1cebfa25751a`. This source records the Owner decision for the Mobile
generation described in the branch. The current platform cutover and C4 view
membership require reconciliation with the Operations Flutter decision.


## Mobile Firebase push delivery and protected destination storage

On 2026-11-16 the Owner explicitly selected Firebase Cloud Messaging for
Operations Android and Buyer Flutter, and authorized storing the recoverable
push destination encrypted in each Tenant business database, with the key
outside that database and without exposing destinations through responses or
logs. This is accepted construction TARGET. Implementation, provider/device
verification and Product Acceptance remain separate gates.

This narrowly supersedes the prior BC-10 hash-only PostgreSQL TARGET and the
external Push provider FUTURE/OPEN classification for these two Mobile clients.
The existing hash may remain for subscription identity/deduplication. Recoverable
material is a protected technical delivery record owned by BC-10, not a new
Bounded Context, business Aggregate Root, cross-Tenant identity store or source
of business authority. Authentication credentials, provider service-account
secrets and encryption keys remain outside subscription records.

Destination registration, rotation, disable, unregister and invalidation must
retain verified Tenant/Workspace/recipient scope, stable idempotency and
concurrency controls. Worker access is limited to the protected material needed
for scoped delivery; missing or untrusted scope fails closed. Encryption must
bind ciphertext to its subscription and Tenant/Workspace so records cannot be
swapped between recipients. Key versioning and rotation remain explicit.

Notifications disclose only a generic update on the lock screen. Opening a
notification requires current authentication, context and an authorized API
read. Delivery uses the existing durable outbox/retry path, with at-least-once
semantics and deduplication; no notification creates or changes business success.
This decision does not introduce new recipient grants, event audiences, marketing
campaigns or financial authority.

Firebase App Distribution is the chosen academic distribution path. Provider
setup, platform permission, APNs/signing, physical-device proof, distribution,
Product Acceptance and production readiness require their own evidence.

The offline boundary remains unchanged: safe cached projections, harmless
drafts/evidence staging and retry metadata are non-authoritative. Orders,
payments, inventory, Buyer receipt and Delivery finalization cannot be confirmed
offline. No generic offline transaction or reconciliation engine is authorized.
