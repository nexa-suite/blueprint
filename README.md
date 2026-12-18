<div align="center">

<img src="./01-shared/engineering/docs/assets/nexa.svg" alt="Nexa" width="240" />

# Nexa Blueprint

**Canonical Product, Domain and Architecture documentation authority.**

![Authority](https://img.shields.io/badge/authority-canonical-0F766E?style=flat-square) ![Format](https://img.shields.io/badge/docs-Markdown-000000?style=flat-square&logo=markdown&logoColor=white)

[Orientation](./00-start-here/README.md) · [Product](./01-shared/product/README.md) · [Architecture](./01-shared/architecture/README.md) · [Delivery](./04-delivery/README.md) · [Validation](./tooling/scripts/validate-blueprint.sh)

</div>

Blueprint reúne la documentación canónica de producto, dominio, arquitectura y
operación de Nexa. La guía comercial describe los recorridos por rol y la
referencia técnica permite evaluarlos contra contratos y evidencia.

## Authority boundary

This repository is the documentation authority for accepted Product, Domain, Architecture, and technical data decisions. It is not a runtime application, a deployed service, or a substitute for verified implementation evidence. AS-IS evidence and TARGET design remain explicitly separated; planned or accepted decisions are not presented as implemented or production-ready without supporting evidence.

La suite trabaja en `0.2.0`. Nexa es un sistema con once Bounded Contexts.
La API compartida gobierna el negocio. Platform y Buyer Portal se mantienen en
`web-clients`. Operations y Buyer se construyen en Flutter dentro de
`mobile-clients`. Design Lab mantiene las referencias visuales General, Web y
Landing. La distribución estable de las tres superficies condiciona `1.0.0`.

## Start here

- [Blueprint por capas](00-start-here/navigation.md)
- [Guía para clientes: casos de uso e historias](01-shared/product/customer-guide/README.md)
- [Arquitectura y bases de datos de la suite activa](04-delivery/as-is/current-suite-architecture.md)
- [Orientation and current status](00-start-here/README.md)
- [Shared product](01-shared/product/README.md)
- [Operación por tenant, casos de uso y alcance por rol](01-shared/product/operacion-por-tenant.md)
- [Inventario actual de Web y Mobile](04-delivery/as-is/inventario-web-mobile.md)
- [Evolución de arquitectura y tecnologías](01-shared/architecture/evolucion-operativa.md)
- [Problem foundation](01-shared/product/vision/problem.md)
- [Shared domain](01-shared/domain/README.md)
- [Shared architecture](01-shared/architecture/README.md)
- [Web](02-web/README.md) — Website, Platform, and Portal experience contracts.
- [Mobile](03-mobile/README.md) — the accepted 73-story Mobile V1 Product Generation envelope and its implementation boundaries.
- [Delivery](04-delivery/README.md) — implementación local, calidad y criterios de puesta en producción.
- [Academic projections](90-academic/README.md)
- [Reference material](91-reference/README.md)

## Mobile boundary

Operations Mobile y Buyer Mobile tienen implementaciones Flutter para Android e iOS. El repositorio móvil contiene únicamente estas dos aplicaciones. Los resultados
locales de compilación, las verificaciones en emulador y la aceptación de
producto se registran por separado en [Mobile](03-mobile/README.md) y
[Entrega](04-delivery/README.md).

## Documentation and validation stack

| Concern | Current basis |
| --- | --- |
| Documentation | Markdown with repository-local navigation and evidence references |
| Architecture | C4 and related architecture records maintained in this repository |
| Data design | TARGET SQL and model records, explicitly separated from runtime schema evidence |
| Academic evidence | Isolated projections under `90-academic/` with their own status boundary |
| Validation | Repository validators and narrow documentation checks |

Run the repository validator from this directory:

```bash
bash tooling/scripts/validate-blueprint.sh
```

## Repository structure

```text
00-start-here/       orientation and current status
01-shared/           product, domain, architecture, data, security
02-web/              web experience contracts
03-mobile/           mobile requirements and architecture
04-delivery/         AS-IS evidence, quality, security, and release gates
90-academic/         isolated academic projections
91-reference/        historical and external reference material
tooling/             repository validation utilities
```

## Ownership and contribution boundary

Blueprint owns canonical documentation and accepted architecture records. It does not own application runtime behavior, deployment state, or repository implementation details. Changes to implementation repositories should be reflected here only when supported by current authority records and verified evidence.

Before changing canonical material, read the relevant local guidance and current decision records. Preserve the distinction between accepted, implemented, verified, and production-ready states. Use the repository validator and review the generated diff before opening a pull request.

## Further reading

- [Current decisions](01-shared/product/current-decisions.md)
- [Owner decisions](01-shared/product/owner-decisions-2026-09.md)
- [Model authority](01-shared/architecture/model-authority.md)
- [Engineering guidance](01-shared/engineering/README.md)
- [Security guidance](01-shared/security/README.md)
- [Delivery guidance](04-delivery/README.md)

## Legal

Nexa Blueprint is maintained for the Nexa project. Consult the repository license and local policy files for permitted use and contribution requirements.
