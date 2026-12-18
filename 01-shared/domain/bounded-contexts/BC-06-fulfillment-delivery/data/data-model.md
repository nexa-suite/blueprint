---
status: accepted
maturity: BASELINED
scope: v1
owner: data
last-reviewed: 2026-09-20
---

# BC-06 target relational model

TARGET. Import source: [target-relational-model.sql](target-relational-model.sql).
Visual ERD: [PlantUML](database-diagram.puml) · [SVG](database-diagram.svg) · [PNG](database-diagram.png).

| Aggregate/group | Tables | Integrity |
|---|---|---|
| Fulfillment | `fulfillment`, `fulfillment_line`, `picking_result`, `picking_discrepancy` | local FKs; pick/discrepancy quantities bounded |
| Delivery | `delivery`, `delivery_assignment`, `delivery_attempt`, `delivery_attempt_line`, `delivery_quantity_outcome`, `delivery_handoff_token`, `delivery_handoff_command`, `buyer_receipt_fact` | one active assignment; attempt number unique; partial outcomes preserved; handoff/Buyer facts immutable |
| POD | `proof_of_delivery`, `proof_of_delivery_addendum` | one POD/delivery; addendum append-only |
| Temperature | `temperature_evidence`, `temperature_excursion` | evidence/exception FKs; HOLD/disposition lifecycle |
| Continuation | `continuation_delivery` | parent and child Delivery identity FKs and same-scope trigger; one continuation per parent/child; idempotency and remaining snapshot immutable |

Delivery obtains scope from Fulfillment; token and receipt obtain it from Attempt. The Handoff command relation preserves one scoped issuance key per token. Buyer receipt references the exact token/attempt and recovers the account from the token. Continuation verifies both deliveries. PK/FK, NOT NULL and status/quantity checks are in SQL.
Indexes cover execution queues, attempts and time evidence. Destination and
continuation snapshots use JSONB because they freeze variable evidence, not
because they replace delivery relations. RLS remains a deployment obligation.

Fulfillment status preserves the accepted progression `PLANNED`,
`ALLOCATED`, `PICKING`, `PICKED`, `PACKED`, `STAGED`,
`READY_FOR_DISPATCH`, `HANDED_OVER`, `COMPLETED` plus explicit
`SHORTAGE`, `HOLD` and `CANCELLED` exceptions.

Delivery has exactly the canonical V1 lifecycle `PLANNED`, `SCHEDULED`,
`DISPATCHED`, `IN_TRANSIT`, `ATTEMPTED`, `DELIVERED`,
`PARTIALLY_DELIVERED`, `ATTEMPT_FAILED`, `RESCHEDULED`, `CANCELLED` and
`FAILED_FINAL`. Assignment is a time-bounded fact, not a Delivery state. A
partial result preserves the attempt and creates an idempotent relationship to
a child Delivery; `continuation_delivery` is not a second lifecycle record.

`sales_order_id`, `physical_allocation_id`, SKU, operator and Buyer
Relationship IDs are stable
non-owning references. POD success, temperature disposition and completion are
server-authoritative. AS-IS anchors: logistics dispatch, attempts, POD,
temperature and continuation tables. Accepted V1 has no tracking persistence:
location is external navigation handoff only. v0.17 adds a bounded hashed
one-time Delivery Handoff Token and immutable Buyer receipt/discrepancy facts.
Buyer acceptance never overwrites Driver Outcome/Attempt/POD history; QR
validation is not acceptance.
