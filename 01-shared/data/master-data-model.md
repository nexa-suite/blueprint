---
status: accepted
maturity: BASELINED
scope: v1
owner: data
last-reviewed: 2026-09-20
---

# Nexa Target PostgreSQL Master Data Model

## Scope and ownership

This is the complete V1 relational landscape for accepted shared PostgreSQL.
Logical owner is strategic Bounded Context authority; physical table placement
remains an implementation/migration gate. Cross-BC references use stable IDs,
snapshots or contracts. Same-owner foreign keys protect local lifecycle
integrity.

| Owner | Target table inventory |
|---|---|
| BC-01 | `tenant`, `workspace`, `human_identity`, `company_onboarding_request`, `workforce_membership`, `role_definition`, `capability_definition`, `membership_role`, `role_capability`, `membership_capability_override` |
| BC-02 | `customer_account`, `customer_contact`, `customer_address`, `buyer_relationship`, `buyer_relationship_history` |
| BC-03 | `product`, `product_family`, `product_variant`, `sku` (optional GTIN), `sku_variant_assignment`, `catalog_media`, `price_list`, `price_list_item`, `base_price`, `customer_terms`, `customer_terms_price_list`, `promotion`, `promotion_sku` |
| BC-04 | `request_draft`, `request_draft_line`, `purchase_request`, `purchase_request_line`, `material_change_proposal`, `commercial_commitment`, `commercial_commitment_purchase_request`, `commercial_commitment_line`, `sales_order`, `sales_order_line`, `commitment_owner_transfer`, `sales_commitment_adjustment` |
| BC-05 | `warehouse`, `inventory_lot`, `inventory_position`, `inventory_movement`, `safety_stock_policy`, `inventory_backing`, `inventory_backing_line`, `physical_allocation`, `physical_allocation_line`, `inventory_adjustment`, `warehouse_transfer`, `warehouse_transfer_line`, `lot_disposition` |
| BC-06 | `fulfillment`, `fulfillment_line`, `picking_result`, `picking_discrepancy`, `delivery`, `delivery_assignment`, `delivery_attempt`, `delivery_attempt_line`, `delivery_quantity_outcome`, `delivery_handoff_token`, `delivery_handoff_command`, `buyer_receipt_fact`, `proof_of_delivery`, `proof_of_delivery_addendum`, `temperature_evidence`, `temperature_excursion`, `continuation_delivery` |
| BC-07 | `credit_account`, `credit_reservation`, `receivable`, `receivable_application`, `financial_adjustment`, `financial_ledger_entry` |
| BC-08 | `payment`, `payment_attempt`, `payment_provider_event`, `payment_refund`, `payment_correction`, `payment_reconciliation_case` |
| BC-09 | `document_number_series`, `business_document`, `business_document_number_key`, `document_snapshot_line`, `document_revision`, `object_storage_reference`, `document_generation_request` |
| BC-10 | `notification_template`, `notification`, `notification_template_binding`, `notification_recipient`, `notification_preference`, `push_subscription`, `notification_attempt` |
| BC-11 | `business_traceability_record`, `traceability_evidence_reference` |
| Shared Technical Infrastructure | `outbox_event`, `inbox_deduplication`, `idempotency_record`, `worker_lease`, `security_audit_event` |

## Cross-BC reference policy

BC-04 stores `customer_account_id`, `buyer_relationship_id` and `sku_id` as
references, but does not own those records. BC-05 stores
`commercial_commitment_id` and `sku_id`, but owns Inventory Backing and
Physical Allocation. `inventory_position.reserved_quantity` is the projection
of active protected commercial demand: Warehouse Backing distributes that
protection and is not a second availability subtraction. BC-06 stores
`sales_order_id` and `physical_allocation_id`, owns execution and Delivery,
and records Buyer facts through a stable BC-02 `buyer_relationship_id`.
Continuation links reference a real child Delivery. BC-07 posts Receivables
from a non-null `sales_order_id`; an optional Business Document is evidence,
not financial authority. BC-07 stores `payment_id` on financial application
records without owning Payment.

BC-04 `commercial_commitment.origin_type` is either `PURCHASE_REQUEST` or
`DIRECT_ORDER`. Only the approval-required origin has a row in `commercial_commitment_purchase_request`;
a deferred constraint requires that association at commit. Direct Order
has no association and persists its confirmed `sales_order` through the
same Commitment boundary; no polymorphic FK or synthetic Purchase Request is
needed.

## Shared relational rules

- Workspace-scoped aggregate roots retain the Workspace key and derive Tenant from the authoritative binding. The V1 TARGET has one Workspace per Tenant. Tenant-wide uniqueness is equivalent to Workspace-wide uniqueness under that cardinality. The API verifies both identities. Dependent relations derive scope through their owning key. Tenant-wide and system facts retain Tenant identity where applicable and the explicit `scope_kind` (`SYSTEM`, `TENANT`, or `WORKSPACE`). For `WORKSPACE`, the authority reconstructs the unique Workspace from Tenant before applying the policy. Bounds and queue claims must include that verified scope.
- Global `human_identity` and `capability_definition` are deliberate
  exceptions. Membership rows provide their tenant relationships.
- Mutable roots use `version`/`revision` only where concurrent mutation is
  meaningful; each tactical model names its concrete SQL CAS or expected-state
  guard.
- A relation between independently scoped local roots preserves native identity FKs and validates that their scopes match. Parent scope and referenced identities are immutable while links remain. Optional associations with independent parent authority are represented by a row containing the two native keys; their absence represents an unassigned relationship. Where a scoped key spans roots, a separate key relation preserves its uniqueness. Cross-BC IDs remain stable references.
- Immutable facts use `occurred_at`, `created_at` or `issued_at`; no meaningless
  update timestamp is added to append-only records.
- `jsonb` appears only for immutable snapshots, provider payload preservation or
  variable evidence metadata, documented in per-BC models.
- Object Storage bytes never become PostgreSQL BLOBs. PostgreSQL stores object
  key, content type, size and hash metadata.

## Shared technical reliability invariants

- `outbox_event_id` is durable event identity. Repeated occurrences of same
  aggregate lifecycle event use new UUIDs; timestamp-based uniqueness does not
  suppress legitimate occurrences.
- `inbox_deduplication` stores consumer/message uniqueness, tenant/workspace
  reconstruction, claim lease, attempt, retry and dead-letter state. Consumers
  assume at-least-once delivery and remain idempotent.
- `idempotency_record` stores deterministic scope, operation, key, request
  fingerprint, state, replayable result, expiry and safe failure metadata.
- `worker_lease` is item claim with queue identity, tenant/workspace scope,
  lease token and fencing version. Queue workers reject stale completion.

## Current API v0.17 reconciliation

API v0.17.0 adds additive evidence for existing target ownership: optional GTIN
resolution on BC-03 SKU; FEFO and physical-allocation-aware picking in BC-05;
ephemeral handoff tokens plus immutable Buyer receipt/discrepancy facts in
BC-06; provider-neutral Push Subscription lifecycle in BC-10; and retry/claim/
dead-letter hardening in shared technical delivery. These are refinements of
accepted contexts, not new Bounded Contexts or Published Integration Events.

Full import-ready SQL: [master-target-relational-model.sql](master-target-relational-model.sql).
Visual ERD projection: [PlantUML](master-database-diagram.puml) · [SVG](master-database-diagram.svg) · [PNG](master-database-diagram.png).
