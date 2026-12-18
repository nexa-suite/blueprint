# Data

## Purpose

Separate observed AS-IS persistence evidence from the accepted current
V1/Post-AV1 TARGET Data Architecture and later physical migration work.

## Authoritative content

- [Data architecture readiness](data-architecture-readiness.md).
- [Logical target data architecture (PRE-V1 provenance)](data-architecture.md) and [transaction/concurrency matrix](transaction-concurrency-matrix.md).
- [AS-IS implementation baseline](../../04-delivery/as-is/v1-implementation-baseline.md).
- [Architecture readiness gaps](../../04-delivery/as-is/architecture-readiness-gaps.md).

## Current status

The [2026-10 Owner decision](../product/owner-decisions-2026-10.md#physical-database-isolation-by-tenant) supersedes the physical shared-database target: central identity/Tenant governance plus a physically independent business database per Tenant is now the construction TARGET. Existing shared PostgreSQL models below remain logical ownership and AS-IS/migration input; they do not prove the new topology is implemented. Database-per-Tenant does not mean database-per-Bounded-Context. Routing, provisioning, migration reconciliation, worker isolation and cutover verification remain required.

AS-IS database evidence is BASELINED as evidence. Current V1/Post-AV1 TARGET
data ownership, isolation, history and concurrency are ACCEPTED for
construction; physical schema evolution, retention and production operations
remain gated.

## Expected artifacts

This tactical wave supplies an import-ready logical TARGET model and explicit
AS-IS mapping. Physical PostgreSQL schema evolution, retention/classification
decisions and production rollout remain later gates; data ownership is already
baselined for the current V1/Post-AV1 baseline.

## Tactical data-model wave

This wave adds an import-ready logical TARGET model and explicit AS-IS mapping.
It describes one shared PostgreSQL topology through eleven ownership lenses;
it does not authorize eleven databases, schema-per-BC deployment or Flyway
migrations.

- [Master TARGET data model](master-data-model.md)
- [Master relational SQL](master-target-relational-model.sql)
- [Database diagram and render handoff](master-database-diagram-source.md)
- [AS-IS reconstruction](as-is-reconstruction.md)
- [AS-IS to TARGET mapping](as-is-to-target-mapping.md)
- [BC x Product participation](product-data-participation.md)
- [Tactical traceability matrix](tactical-traceability-matrix.md)

## What must not live here

Physical TARGET schemas derived from current PostgreSQL tables, copied database dumps, credentials or claims that current schemas are Bounded Contexts. The accepted logical target does not authorize migrations by itself.

## Related areas

[Domain discovery](../domain/README.md), [Security](../security/README.md), [Architecture](../architecture/README.md), [Operations](../../04-delivery/README.md).

## Historical evidence

- [Data requirements evidence](data-requirements-evidence.md) — superseded discovery input, retained as reference only.

## Tactical data-model wave

This section is canonical construction evidence for UPC Tactical-Level DDD and
database-design coverage. It models one shared PostgreSQL topology through
eleven logical ownership lenses; it does not create eleven databases or
schema-per-Bounded-Context.

- [Nexa Target PostgreSQL Master Data Model](master-data-model.md)
- [Target relational model SQL](master-target-relational-model.sql)
- [Master database-diagram source and import handoff](master-database-diagram-source.md)
- [AS-IS schema reconstruction evidence](as-is-reconstruction.md)
- [AS-IS to TARGET data mapping](as-is-to-target-mapping.md)
- [Product/data participation matrix](product-data-participation.md)
- [Requirement-to-persistence traceability](tactical-traceability-matrix.md)

Per-Bounded-Context SQL and data dictionaries live with each canonical context
under [bounded contexts](../domain/bounded-contexts/README.md). Mobile local
records remain under [Mobile projection data](../../03-mobile/architecture/data/README.md)
and never enter the PostgreSQL target SQL.

- [Auditoría de cuarta forma normal para V1](v1-normalization-audit.md)
