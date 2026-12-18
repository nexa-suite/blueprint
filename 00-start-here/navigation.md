# Blueprint por capas

La organización sigue las preguntas que hay que resolver para cambiar,
mantener o presentar Nexa. Cada documento tiene un hogar y las superficies
Web y Mobile proyectan esas decisiones con sus propios recorridos.

| Capa | Qué decide o registra | Dónde empezar |
| --- | --- | --- |
| **Negocio y producto** | Problema, clientes, actores, reglas, capacidades, casos de uso, historias y aceptación | [Guía para clientes](../01-shared/product/customer-guide/README.md) · [Producto](../01-shared/product/README.md) · [Decisiones vigentes](../01-shared/product/current-decisions.md) |
| **Diseño y experiencia** | Tareas por actor, navegación, estados, accesibilidad, fundamentos y evidencia visual | [Diseño compartido](../01-shared/design/README.md) · [UX Web](../02-web/ux/README.md) · [UX Mobile](../03-mobile/ux/README.md) |
| **Dominio** | Lenguaje de negocio, Bounded Contexts, propiedad, agregados, invariantes y contratos de eventos | [Modelo de dominio](../01-shared/domain/README.md) · [Strategic DDD](../01-shared/domain/strategic-ddd/README.md) · [Contratos funcionales](../01-shared/product/functional-contracts/README.md) |
| **Arquitectura** | Límites de aplicación, integraciones, contenedores, flujos, despliegue y razones de las decisiones | [Arquitectura](../01-shared/architecture/README.md) · [C4](../01-shared/architecture/c4/README.md) · [ADR](../01-shared/architecture/decisions/adr/README.md) |
| **Datos y seguridad** | Propiedad de datos, modelo relacional, aislamiento físico, identidad, permisos y recuperación | [Datos](../01-shared/data/README.md) · [Seguridad](../01-shared/security/README.md) · [Arquitectura de implementación](../04-delivery/as-is/current-suite-architecture.md) |
| **Tecnologías** | Familias y versiones de construcción, compatibilidad, adaptadores y decisiones de proveedor | [Baseline de tecnologías](../01-shared/architecture/technology-baseline.md) · [Arquitectura Mobile](../03-mobile/architecture/technical/README.md) · [Decisiones de producción](../04-delivery/production-gate/open-decisions.md) |
| **Ingeniería y herramientas** | Organización del código, validadores, generación de diagramas y controles de calidad | [Ingeniería](../01-shared/engineering/README.md) · [Tooling](../tooling/README.md) · [Fitness functions](../01-shared/engineering/quality/fitness-functions.md) |
| **Entrega y operación** | Estado real de implementación, confiabilidad, CI, runbooks y criterios de entrega | [Entrega](../04-delivery/README.md) · [Evidencia AS-IS](../04-delivery/as-is/README.md) · [Producción](../04-delivery/production-gate/README.md) |
| **Historia y procedencia** | Informes recuperados, investigación, decisiones desplazadas y material de referencia | [Conciliación de reportes](../91-reference/source-material/repository-snapshots/report-decisions-reconciliation.md) · [Archivo de referencia](../91-reference/README.md) · [Académico](../90-academic/README.md) |

## Lecturas según la tarea

- Para evaluar el producto, empieza por la guía para clientes y los casos de
  uso. Luego revisa el alcance y los criterios de evidencia.
- Para diseñar un flujo, abre la historia y el contrato funcional. Usa los
  estados de diseño de la superficie y valida la interacción en la aplicación.
- Para implementar una regla, identifica su contexto dueño, los contratos de
  los colaboradores y el límite transaccional. Consulta la API y el esquema
  que ejecutan actualmente ese recorrido.
- Para incorporar una herramienta o proveedor, registra el motivo, la
  compatibilidad, las alternativas y la evidencia requerida para adoptarlo.
- Para cambiar un criterio vigente, usa la
  [fuente de autoridad](../01-shared/engineering/governance/source-of-truth.md)
  y registra el dato que cierra la decisión, su alcance y la evidencia de
  aplicación. La [taxonomía de estados](status-taxonomy.md) distingue decisión,
  implementación, verificación y aceptación.

## Proyecciones por superficie

[Platform y Buyer Portal](../02-web/README.md) documentan tareas en navegador.
[Operations y Buyer Flutter](../03-mobile/README.md) documentan tareas en
dispositivos. Ambas superficies enlazan las reglas, historias y modelos del
mismo producto.
