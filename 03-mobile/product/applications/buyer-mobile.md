# Nexa Buyer Mobile

Buyer Mobile serves the Customer Buyer where the supplier relationship is active.
[ADR-0019](../../../01-shared/architecture/decisions/adr/adr-0019-buyer-mobile-flutter.md)
records Flutter/Dart for Android+iOS. The active repository contains a Flutter
implementation. Framework selection does not prove implementation completeness,
solution validation or Product Acceptance.

## Projection

Customer Buyer receives critical Delivery updates, bounded handoff
verification, receipt and discrepancy work in the accepted Mobile Product
projection. Catalog, price/availability, drafts, commitments, material
changes, history, finance, payments, documents, reorder, maps and contact
are addressed by the shared product and API contracts. Per-flow evidence and
remaining gates are recorded in the delivery baseline.

## Boundary

Buyer Portal serves broader commerce. Buyer Mobile solution validation remains open. Buyer Relationship authorization remains
authoritative. A Buyer receipt is a
separate immutable fact from Driver outcome and POD. Handoff-code verification
does not equal acceptance. Full returns/RMA, rich dispute handling, permanent
tracking and uncontrolled Driver contact are deferred.
