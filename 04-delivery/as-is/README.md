# AS-IS evidence package

Maturity: **LOCAL BASELINE**. The current implementation map records the
working suite. Earlier snapshots remain evidence for their original cut.

This document describes AS-IS evidence and must not be interpreted as the TARGET domain or technical architecture.

Current modules are not automatically Subdomains, Bounded Contexts, Aggregates or C4 L3 components. This package is preparatory evidence only and does not perform Capability Mapping, EventStorming, Domain Storytelling, Strategic DDD, Context Mapping, Data Architecture, Security Architecture or Cloud/Deployment Architecture.

## Canonical records

- [Arquitectura y bases de datos de la suite activa](current-suite-architecture.md)
- [Auditoría DDD](domain-conformance-review.md)
- [Auditoría de mantenibilidad](maintainability-review.md)
- [Live repository baseline — 2026-09-18](live-repository-baseline-2026-09-18.md) — preserved earlier repository/evidence cut.
- [V1 Readiness Baseline — 2026-08-12](v1-readiness-baseline-2026-08-12.md) — preserved historical record.
- [V1 Implementation Baseline](v1-implementation-baseline.md) — historical implementation, SCM and validation evidence.
- [PRE-V1 Current-Ref Verification](pre-v1-current-ref-verification.md) — 2026-08-23 ref cut, current findings and explicit validation boundary.
- [Compatibility Baseline — 2026-08-29](../compatibility-baseline-2026-08-29.md) — historical published-ref cut; superseded as current inventory by the 2026-09-18 baseline.
- [Business Behavior Evidence](business-behavior-evidence.md) — observed behaviors without capability or context conclusions.
- [Current Terminology Evidence](current-terminology-evidence.md) — current terms and semantic collisions.
- [Architecture Readiness Gaps](architecture-readiness-gaps.md) — historical unresolved evidence questions; current gates are in canonical architecture/operations docs.

The historical readiness record preserves the condensed evidence and scores from the completed V1 Mega Audit. It is not silently rewritten to current values. Current corrections and provenance are recorded in the implementation baseline.

## Classification

- `HECHO`: directly observed in code, Git, tests, runtime or a cited document.
- `INFERENCIA`: explicitly non-authoritative interpretation.
- `BLOQUEO`: evidence or access required before a claim can be closed.
- `NO APLICA`: the requested check does not apply.
- `NO REALIZADO`: intentionally not run or not evidenced.
