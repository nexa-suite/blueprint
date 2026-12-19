---
status: accepted
maturity: BASELINED
scope: v1
owner: data
last-reviewed: 2026-09-20
---

# BC-10 target relational model

TARGET. Import source: [target-relational-model.sql](target-relational-model.sql).
Visual ERD: [PlantUML](database-diagram.puml) · [SVG](database-diagram.svg) · [PNG](database-diagram.png).

| Table | PK / local FK | Integrity |
|---|---|---|
| `notification_template` | `template_id` | scoped candidate key; immutable content version |
| `notification` | `notification_id` | event ID external; delivery state/version |
| `notification_template_binding` | `notification_id`; template FK | optional association; template must match Workspace and event type |
| `notification_recipient` | `recipient_id`; notification FK | recipient pair unique; address/status checks |
| `notification_preference` | `preference_id` | scoped recipient/event/channel unique |
| `push_subscription` | `push_subscription_id` | installation-scoped provider-token hash and lifecycle |
| `notification_attempt` | `attempt_id`; notification/recipient FK | retry attempt history |

SQL defines tenant/workspace scope, PK/FK, NOT NULL, channel/status checks,
uniques and queue/retry indexes. RLS is required by deployment. Template
content is a versioned JSON snapshot; it does not own business truth.

V1 business notification channels remain exactly `IN_APP` and `EMAIL`.
`push_subscription` is the provider-neutral Mobile delivery foundation and
does not make provider tokens or devices business authority; it does not accept
an external Push provider or Product channel beyond in-app/email. Delivery retry,
claim fencing, invalid-token disablement and dead-letter handling remain
application/technical reliability behavior.

The current PostgreSQL TARGET persists only `provider_token_hash` for the
technical subscription identity and deduplication lifecycle. It has no
`provider_endpoint_reference`. Endpoint material is **FUTURE /
PROVIDER-ADAPTER INPUT** and is **NOT PERSISTED IN CURRENT POSTGRESQL TARGET**.

Compatibility caveat: the API v0.17.0 AS-IS migration currently constrains its
push surface values to `PLATFORM` and `PORTAL`. The target projection names
`OPERATIONS_MOBILE` and `BUYER_MOBILE` are Product-facing design values; their
API/client mapping remains PARTIAL / OPEN until Mobile client construction.

Event IDs and recipient identity keys are stable references. Delivery failure
does not rewrite the source event. `notification_recipient` and
`notification_attempt` are Notification-derived children; they do not duplicate
scope. AS-IS anchors: `notifications.inbox_item`
and `tenant_management.notification_preference`.
