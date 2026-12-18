# Status

## Current baseline

| Dimension | Current state |
|---|---|
| Product decision | ACCEPTED; product scope documented by capability, role and functional contract |
| Problem Foundation | CURRENT PRODUCT PROBLEM BASELINE; historical Web discovery recovered with provenance |
| Strategic DDD decision | ACCEPTED; post-AV1 canonical reconciliation preserves exactly 11 Bounded Contexts |
| Published integration events | ACCEPTED; 14 preserved |
| ADRs | 22 records, including [Operations Flutter](../01-shared/architecture/decisions/adr/adr-0022-operations-mobile-flutter.md) |
| C4 | L1/L2 and selective L3 with explicit AS-IS and TARGET deployment lenses; L4 outside Structurizr |
| Web | ACCEPTED product definition; 133-story catalog frozen |
| Web requirements | CONFIRMED / V1; 15 Epics; 133 stories; Product Acceptance separate |
| Mobile Product | ACCEPTED two-app direction; 73 canonical functional stories in the Mobile V1 Product Generation planning envelope |
| Mobile research | NEEDFINDING COMPLETE 9/9; problem/task evidence available; solution validation OPEN |
| Mobile requirements | BASELINED master backlog; 12 outcome-based Epics; historical 28/35/9/1 bands retained only as provenance |
| Mobile implementation | Operations Flutter and Buyer Flutter present in the active local tree; Android build evidence; parity and device gates open |
| Academic Mobile | AV1 COMPLETE; `mobile-report` v1.0.1; 97 PBIs / 426 SP; four academic Sprints |
| Shared technical stories | SHARED / DELIVERY; 20 stories |
| Spike stories | RESEARCH / ENABLER; 6 stories |
| Total requirement items | 232 (133 Web + 73 Mobile + 20 Technical + 6 Spikes); catalog baselined; acceptance gates open |
| Product Acceptance | OPEN; no Product behavior acceptance is claimed by this reconciliation |
| System Acceptance | OPEN |
| Blueprint release line | Suite working version `0.2.0`; stable tag/publication requires separate evidence |
| Design System | ACCEPTED shared governance; Design Lab executable source |
| Production | OPEN; Production Gate not closed |

## Evidence rule

AS-IS evidence records what exists. TARGET records accepted intent. Legacy and
academic material remain historical or derived unless a semantic delta is
explicitly promoted with provenance. C4 retains the generic Push Delivery
Service in its Future/OPEN view. The [recovered November decision](../91-reference/source-material/repository-snapshots/mobile-fcm-owner-decision-2026-11.md)
records scoped provider direction for the prior Mobile generation and leaves
Flutter cutover and provider verification open.

Requirements catalog baseline does not claim V1 implementation completion,
Mobile validation, production readiness or a semantic Blueprint release.
Publication has a separate review gate. The [local architecture baseline](../04-delivery/as-is/current-suite-architecture.md) records current evidence.
