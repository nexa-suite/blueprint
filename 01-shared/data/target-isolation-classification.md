---
status: accepted
maturity: BASELINED
scope: v1
owner: security
last-reviewed: 2026-08-29
---

# TARGET tenant and workspace isolation classification

This is canonical TARGET input for API RLS implementation. It classifies every
table in master-target-relational-model.sql. It does not add PostgreSQL
policies or authorize migrations.

## Policy vocabulary

| Classification | Policy intent |
|---|---|
| TENANT_SCOPED_RLS | Direct Tenant predicate; `scope_kind` distinguishes Tenant-wide and Workspace-specific facts where both are supported. |
| WORKSPACE_SCOPED_RLS | Direct Workspace predicate; the authenticated Tenant must match the authoritative Workspace binding. |
| TENANT_SYSTEM_QUEUE | Technical queue may contain system work; scoped rows retain Tenant and `scope_kind`; workers reconstruct and verify Workspace explicitly. |
| GLOBAL_IDENTITY | Deliberately global identity authority; tenant membership is stored elsewhere. |
| GLOBAL_REFERENCE | Shared immutable reference or policy metadata; no tenant ownership. |
| TECHNICAL_GLOBAL | Cross-tenant technical metadata with no business ownership; privileged access is explicit and audited. |
| NOT_APPLICABLE | No tenant policy because table is outside business persistence. |

## Exhaustive table classification

| Classification | Tables |
|---|---|
| TENANT_SCOPED_RLS | tenant, company_onboarding_request, business_traceability_record, security_audit_event |
| WORKSPACE_SCOPED_RLS | workspace, role_definition, customer_account, product, product_family, price_list, customer_terms, promotion, request_draft, purchase_request, commercial_commitment, sales_order, warehouse, inventory_backing, fulfillment, credit_account, receivable, payment, payment_reconciliation_case, document_number_series, notification_template, notification, notification_preference, push_subscription |
| WORKSPACE_SCOPED_RLS (parent-derived) | workforce_membership, buyer_relationship, warehouse_transfer, delivery, business_document, delivery_handoff_command, business_document_number_key, membership_role, role_capability, membership_capability_override, customer_contact, customer_address, buyer_relationship_history, product_variant, sku, sku_variant_assignment, catalog_media, price_list_item, base_price, customer_terms_price_list, promotion_sku, request_draft_line, purchase_request_line, material_change_proposal, commercial_commitment_purchase_request, commercial_commitment_line, commitment_owner_transfer, sales_commitment_adjustment, sales_order_line, inventory_lot, inventory_position, inventory_movement, safety_stock_policy, inventory_backing_line, physical_allocation, physical_allocation_line, inventory_adjustment, warehouse_transfer_line, lot_disposition, fulfillment_line, picking_result, picking_discrepancy, delivery_assignment, delivery_attempt, delivery_attempt_line, delivery_quantity_outcome, delivery_handoff_token, buyer_receipt_fact, proof_of_delivery, proof_of_delivery_addendum, temperature_evidence, temperature_excursion, continuation_delivery, credit_reservation, receivable_application, financial_adjustment, financial_ledger_entry, payment_attempt, payment_provider_event, payment_refund, payment_correction, document_snapshot_line, document_revision, object_storage_reference, document_generation_request, notification_template_binding, notification_recipient, notification_attempt, traceability_evidence_reference |
| TENANT_SYSTEM_QUEUE | outbox_event, inbox_deduplication, idempotency_record, worker_lease |
| GLOBAL_IDENTITY | human_identity |
| GLOBAL_REFERENCE | capability_definition; API reference tables remain AS-IS evidence until explicitly modeled. |
| TECHNICAL_GLOBAL | None; technical rows above retain scope or queue identity. |
| NOT_APPLICABLE | None. |

## Parent-derived policy

A Workspace-scoped root stores its Workspace key. The server resolves the Tenant
from the authoritative Workspace binding before applying its direct scope
predicate. Both identities retain their distinct authorization meaning.

Child tables without direct scope columns use the scope of their owner. Their policy
uses an EXISTS relationship to the nearest scoped owner. The normalized TARGET validates scope when linking roots and maintains any required workspace/tenant-wide uniqueness in separate key relations. Physical compatibility schemas may still contain repeated scope fields while their migration and policy equivalence are validated. API implementation must preserve owner and child scope consistency
with USING and WITH CHECK.

human_identity is global identity only. It never grants tenant access without
an active scoped membership or buyer relationship. capability_definition is
global reference-like policy metadata; its classification is GLOBAL_REFERENCE
and grants remain scoped through BC-01 rows.

For Tenant and system facts, `scope_kind` preserves the original semantic
scope. The V1 authority resolves the unique Workspace for `WORKSPACE`;
`SYSTEM` requires absence of implied Tenant scope.

System queues allow explicit system processing, never implicit cross-tenant
business reads. Worker paths set transaction-local scope for tenant work, clear
it on connection return and use separately audited maintenance access only for
queue inspection or repair.
