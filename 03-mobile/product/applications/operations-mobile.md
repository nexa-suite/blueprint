# Nexa Operations Mobile

Operations Mobile serves workforce roles in the accepted two-app direction.
Flutter/Dart for Android+iOS is the accepted construction target under [ADR-0022](../../../01-shared/architecture/decisions/adr/adr-0022-operations-mobile-flutter.md).
The active Flutter client has local implementation evidence. The earlier Kotlin/Compose client was retired from the repository by Owner decision. Solution validation, device coverage and Product
Acceptance have separate evidence gates.

## Projection

Warehouse Operator receives product identification, lot/receiving, FEFO,
picking, discrepancy and temperature evidence work. Dispatch Coordinator
receives readiness, assignment, outgoing verification, handoff and dispatch
work. Driver / Delivery Operator receives assigned Delivery, Attempt, external
navigation, outcome, POD and bounded handoff-code work. The Master Mobile
Product Backlog remains the authority for lifecycle and historical planning
provenance; deferred Field Sales and coordination stories are not promoted by
this projection.

## Boundary

The app never owns Product/SKU, inventory, commitment, payment, Delivery or
traceability truth. Camera/scanner, external navigation, notification delivery
and secure storage are device or provider concerns. A handoff code is bounded
and is not Buyer acceptance. V1 does not store or continuously share Driver
location; permanent tracking, live maps and contact are deferred.
