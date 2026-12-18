---
status: accepted
maturity: BASELINED
scope: runway
owner: product
last-reviewed: 2026-09-20
---

# Mobile Requirements Status

| Dimension | Status | Meaning |
|---|---|---|
| Product generation | ACCEPTED | Nexa Mobile V1 is the Mobile Product Generation planning envelope for all 73 canonical stories. |
| Historical planning bands | PROVENANCE | Old V1/V2/V3/V4_FUTURE counts remain 28/35/9/1 and are superseded as current Product release nomenclature. |
| Academic boundary | BASELINED | 97 PBIs / 426 SP across 4 academic Sprints; academic elements do not expand the Product catalog. |
| Research | RESEARCH EVIDENCE AVAILABLE | 9/9 Needfinding interviews and problem/task evidence are recorded; solution validation remains OPEN. |
| Operations client | PARTIAL AS-IS EVIDENCE | Operations Flutter is present in the active tree; ADR-0022 governs construction. The earlier Kotlin client was retired. |
| Buyer client | AS-IS LOCAL EVIDENCE | Buyer Flutter is present in the active tree; ADR-0019 governs construction and acceptance remains separate. |
| Client technology | ACCEPTED TARGET | Operations and Buyer = Flutter/Dart for Android+iOS. Technology assignment does not prove implementation, solution validation or Product Acceptance. |
| Backend | PARTIAL | Existing API evidence supports selected contracts; it does not prove Mobile Product Acceptance. |
| Production | OPEN | Product Acceptance, System Acceptance and Production Gate remain open. |

The canonical behavior/AC lives in [mobile-v1-catalog.md](mobile-v1-catalog.md);
release and lifecycle state lives in [master-mobile-backlog.md](master-mobile-backlog.md).
Research evidence and solution validation remain separate. Story-specific
research status remains in the master backlog and catalog; segment-level
Needfinding does not automatically close each solution story.
