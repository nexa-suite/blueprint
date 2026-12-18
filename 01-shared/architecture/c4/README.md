---
status: accepted
maturity: BASELINED
scope: cross-cutting
owner: architecture
last-reviewed: 2026-11-26
---

# Canonical C4 model

## Question answered

**¿Quién usa Nexa, de qué sistemas externos depende y qué aplicaciones o almacenes ejecutables componen el producto?**

Este documento fija la semántica C4 L1/L2 de Nexa independiente de los límites estratégicos. Modela el sistema real; no modela el árbol de carpetas, el número de servicios Docker ni módulos Java como si fueran contenedores C4 o Bounded Contexts.

## Fuente canónica

- [Structurizr DSL](structurizr/workspace.dsl) es la fuente semántica.
- [README de Structurizr](structurizr/README.md) documenta las vistas y su validación. El runtime Docker local vive fuera de Blueprint en `nexa-suite/complementary/structurizr/` y no es fuente semántica.
- [Level 4 code views](l4/README.md) use repository-derived or TARGET Mermaid views; they do not fake C4 Components or production classes.
- [L3/L4 technical views](l4/technical-lenses.md) index the requested API, Platform and Portal responsibility lenses and canonical workflows.
- `structurizr/generated/workspace.json` es representación generada; no debe editarse manualmente.
- `structurizr/workspace.json` es el espejo generado para revisión; debe ser byte/semánticamente igual a la representación generada y no una segunda fuente.

Source authority: `structurizr/workspace.dsl` and its included files. Level and
deployment files are direct and unique: `structurizr/l1/l1.dsl`,
`structurizr/l2/l2.dsl`, `structurizr/l3/*.dsl`,
`structurizr/model/deployment.dsl` and `structurizr/deployment/deployment.dsl`.

Vistas canónicas:

- `Nexa-SystemContext-ASIS`
- `Nexa-SystemContext-V1-TARGET`
- `Nexa-SystemContext-Future-Runway`
- `Nexa-Containers-ASIS`
- `Nexa-Containers-V1-TARGET`
- `Nexa-Deployment-Local-ASIS`
- `Nexa-Deployment-V1-TARGET`

Las vistas L3 son selectivas AS-IS/TARGET donde explican ownership técnico e invariantes útiles:

- `Nexa-API-Overall-ASIS`
- `Nexa-API-TechnicalArchitecture-TARGET`
- `Nexa-API-DomainOwnershipMapping-TARGET`
- `Nexa-API-IdentityTenantCustomer-TARGET`
- `Nexa-API-CommercialInventory-TARGET`
- `Nexa-API-FulfillmentDelivery-TARGET`
- `Nexa-API-CreditPaymentDocuments-TARGET`
- `Nexa-API-IntegrationReliability-ASIS`
- `Nexa-Platform-Frontend-TARGET`
- `Nexa-Portal-Frontend-TARGET`
- `Nexa-Website-Frontend-ASIS`
- `Nexa-Operations-Mobile-TARGET`
- `Nexa-Buyer-Mobile-TARGET`

Las siete vistas dinámicas canónicas modelan Submit Purchase Request, Confirm
Direct Order, Convert Purchase Request to Sales Order, Fulfillment/Pick/
Dispatch/Handoff, Delivery partial/continuation, Buyer handoff/receipt/
discrepancy y Payment/Receivable application. Sus claves estables están en el
[DSL de dinámicas](structurizr/l3/dynamic.dsl); muestran el límite atómico
antes de la publicación durable asíncrona.

No se crea una vista de componentes del Website: su implementación estática y frontera pública son simples y no agregan una decisión arquitectónica útil en este corte. Las vistas de deployment se mantienen separadas del modelo de containers.

## L1 System Context

El sistema primario es **Nexa**: una plataforma B2B SaaS multi-tenant que coordina operaciones comerciales, catálogo, relaciones con clientes, inventario, fulfillment, entrega y autoservicio Buyer para importadores, distribuidores y mayoristas, con soporte especializado para cadena de frío.

El L1 representa individualmente los actores aceptados:

| Actor C4 | Responsabilidad conservada |
|---|---|
| Interested Company / Prospect | Descubrimiento, contacto y solicitud de demo |
| Nexa Commercial & Onboarding Staff | Intake comercial asistido y onboarding |
| Company Owner | Gobierno de compañía y workforce |
| Business Operations Manager | Supervisión autorizada de operaciones y excepciones |
| Tenant Administrator | Gobierno técnico de acceso y capabilities |
| Sales Representative | Relaciones de clientes y trabajo comercial |
| Warehouse Operator | Receiving, inventario y trabajo físico autorizado |
| Dispatch Coordinator | Preparación de despacho y coordinación de entrega |
| Driver / Delivery Operator | Intentos de entrega y evidencia desde Operations Mobile |
| Customer Buyer | Catálogo, compra, entrega y documentos por relación autorizada |

El L1 muestra únicamente Nexa y los sistemas externos V1:

- Payment Provider.
- Email Delivery Service.
- Maps & Geolocation Provider.

`Push Delivery Service` es sólo una frontera Future/OPEN: no aparece en L1
AS-IS ni TARGET V1, L2 TARGET V1 o deployment V1. La selección de provider y
la aceptación de canales más allá de in-app/email permanecen abiertas.

No muestra PostgreSQL, Angular, Spring Boot, Docker, Workspace, módulos Java, esquemas, RLS, colas, ClamAV o MinIO: todos pertenecen a niveles inferiores o a vistas de runtime.

## L2 Container model

Un C4 Container es una aplicación ejecutable/desplegable o un almacén de datos dentro de Nexa. No equivale automáticamente a un Docker container.

La vista AS-IS combina los clientes implementados con la línea de integración de base compartida:

| C4 Container | Tecnología observada | Responsabilidad |
|---|---|---|
| Nexa Website | HTML/CSS/JavaScript estático servido por Nginx | Descubrimiento público, intake y entrada. |
| Nexa Platform | Angular 22 SPA servido por Nginx | Workforce interna y operaciones. |
| Nexa Buyer Portal | Angular 22 SPA servido por Nginx | Autoservicio B2B por relación autorizada. |
| Nexa API | Java 25, Spring Boot 4.1, Spring Modulith modular monolith | API compartida y autoridad de dominio, Tenant/Workspace, workflows, integraciones y enrutamiento de recursos. |
| PostgreSQL (Shared AS-IS) | PostgreSQL | Base de la integración compartida para identidad, gobierno Tenant y datos de negocio con aislamiento lógico. |
| Object Storage | Frontera S3-compatible; MinIO local | Bytes de documentos/media tenant-owned; la API conserva la autorización y metadatos asociados. |
| Nexa Operations Mobile | Flutter/Dart, Android e iOS | Implementación activa para trabajo comercial, almacén, despacho y entrega. Flutter/Dart es la implementación mantenida. |
| Nexa Buyer Mobile | Flutter/Dart, Android e iOS | Implementación activa para autoservicio Buyer, compra, pagos y seguimiento/recepción de entregas. |

El TARGET V1 conserva los clientes, la API compartida y Object Storage. La persistencia
relacional se distribuye entre dos tipos de almacén:

| C4 Container | Estado y tecnología | Responsabilidad |
|---|---|---|
| Central Identity and Tenant Governance Database | TARGET V1 / PostgreSQL | Identidad, membership, autorización, registro y bindings de recursos del Tenant. |
| Tenant Business Database (one per Tenant) | TARGET V1 / PostgreSQL | Una base física independiente por Tenant para sus datos de negocio, con credenciales y pools de alcance propio. |

El servidor verifica Tenant/Workspace y el binding aprovisionado antes de abrir
la transacción de negocio. La operación se deniega si el binding falta, está
suspendido o presenta discrepancias. La vista de deployment agrupa en cada
Tenant su base de negocio y su recurso de objetos registrado, con credenciales
y permisos efectivos propios. El C4 AS-IS presenta ocho containers y el TARGET
V1 presenta nueve.

La implementación activa del API documenta un perfil aislado con enrutamiento
verificado, una base central y dos bases comerciales independientes en las
pruebas del router, y almacenamiento de documentos registrado por Tenant en la
composición local. En `tenant-cloud` las lecturas y notificaciones habilitadas
son acotadas. La migración y restauración de objetos, la cobertura completa de
capacidades y la preparación para cutover requieren evidencia propia. La vista
`Nexa-Deployment-Local-ASIS` describe la línea de integración Docker de base
compartida. La autoridad y las condiciones de cutover se documentan en las
[decisiones de octubre](../../product/owner-decisions-2026-10.md). El estado por
perfil está en `api/docs/architecture/tenant-isolation.md` del repositorio activo.

### Por qué las superficies están separadas

- **Platform y Portal** tienen actores, permisos, navegación, workflows y ritmo de UX diferentes. Separarlos permite una experiencia interna orientada a operaciones y una experiencia Buyer orientada a autoservicio sin convertirlas en dos backends ni afirmar dos Bounded Contexts.
- **Website** es público, anónimo y de contenido/marketing; tiene ciclo de cache, seguridad y publicación distinto de las SPA autenticadas. Su formulario estructurado sí llama al API cuando está configurado; no contiene catálogo ni datos tenant.
- **API modular monolith** concentra la autoridad transaccional, la seguridad multi-tenant y los handoffs actuales en un despliegue coherente. Spring Modulith y los puertos permiten modularidad interna; accepted Strategic DDD ownership does not require one deployment per context.
- **Persistencia relacional** conserva el alcance Tenant/Workspace y RLS como defensa adicional. El modelo de aislamiento asigna una base física de negocio a cada Tenant. Los once Bounded Contexts conservan su ownership.
- **Object Storage** conserva el ciclo de vida de objetos, streaming, autorización de descarga y scanning. PostgreSQL conserva referencias y metadatos. El TARGET requiere recursos, permisos y credenciales de almacenamiento propios por Tenant.

## Dependencias externas y adapters

Payment, email y maps/geolocation aparecen como sistemas externos abstractos, no como marcas o proveedores productivos concretos. El API es el dueño actual de las fronteras de integración observadas:

- Payment: Payment es concepto de negocio; Stripe y WireMock son evidencia de adapter/test double, no una selección canónica de provider C4. El contrato productivo y decisiones técnicas siguen abiertos.
- Email: SMTP y entrega son infraestructura; Mailpit es un sink local.
- Maps/geolocation: el API contiene `GoogleMapsRoutingAdapter` y `LocalDeterministicMapAdapter`. El navegador puede obtener geolocalización del dispositivo, pero no se observó una integración client-side directa con Google/Apple/LinkedIn Maps.

Las decisiones de proveedor, credenciales, SLA y deployment productivo siguen abiertas en [Unresolved product decisions](../../product/rules/future-scope.md).

## Mobile projection

AS-IS incluye el código activo de ambos clientes y el flujo de Driver en
Operations Mobile. V1 TARGET conserva las dos superficies aceptadas por el
Owner y proyecta Android e iOS para cada aplicación. La construcción, la
paridad en dispositivo y Product Acceptance requieren evidencias independientes.
La proyección y el mapeo a BCs están en [Mobile domain projection](../../domain/strategic-ddd/mobile-projection.md).

- Nexa Operations Mobile usa Flutter/Dart para Android e iOS en `mobile-clients/apps/operations-mobile`. El cliente anterior Kotlin/Jetpack Compose se retiró del repositorio. [ADR de Operations Flutter](../decisions/adr/adr-0022-operations-mobile-flutter.md).
- Nexa Buyer Mobile usa Flutter/Dart para Android e iOS en `mobile-clients/apps/buyer-mobile`. [ADR de Buyer Flutter](../decisions/adr/adr-0019-buyer-mobile-flutter.md).

Future/Runway conserva Push Delivery Service, Google, Apple, LinkedIn e IoT /
Telemetry como sistemas externos explícitamente diferidos/OPEN; no se inventa
ningún container futuro.

Los elementos Future/Runway no están presentes en AS-IS ni en V1 TARGET y no
deben describirse como implementados V1. Las dos apps Mobile aparecen en
TARGET V1 bajo autoridad de producto, son online-first, no tienen sincronización
offline genérica ni verdad de negocio local, y no introducen microservicios.

## Exclusiones deliberadas

- **Workspace** es un concepto operativo/domain de la relación Tenant 1:1 V1, no un proceso desplegable ni un C4 Container independiente.
- Los módulos Java (`catalogmanagement`, `sales`, `warehouse`, `logistics`, etc.) son evidencia de organización de implementación. No son Bounded Contexts ni containers C4.
- ClamAV, Mailpit, Stripe mock, OTEL Collector y Jaeger son infraestructura/adapters locales; se documentan en la [evidencia de runtime](../../../04-delivery/as-is/compose-runtime-architecture-evidence.md) y en la vista `Nexa-Deployment-Local-ASIS`, no en el L1 ni en la lista primaria L2.
- Docker Compose es runtime local AS-IS, no Cloud Deployment Architecture.
- C4 L3/L4 aquí son vistas técnicas derivadas de `Capability Mapping -> EventStorming -> Domain Storytelling -> Strategic DDD` aceptado; no convierten nombres de paquetes en Bounded Contexts ni autorizan refactor.

## Preguntas críticas resueltas por esta baseline

La respuesta defendible es: **Nexa es el producto; las superficies web son experiencias separadas; el API modular monolith es la autoridad; PostgreSQL y Object Storage son almacenes C4; los providers son dependencias externas abstractas; el runtime local se mapea aparte; Workspace y módulos no se convierten en containers por nombre**.

La semántica de identidad global, membership workforce, Buyer relationship, propagación de contexto y RLS se detalla separadamente en [Multi-tenant context propagation](../../security/multi-tenancy/context-propagation.md). La organización lógica se detalla en [Logical system layering](../layering/logical-system-layering.md).

## Tactical rubric coverage

[Component-level rubric coverage](component-rubric-coverage.md) maps los once
Bounded Contexts a vistas Structurizr existentes y selectivas. La reutilización
es deliberada: las vistas son seams lógicos dentro de containers aceptados, no
un container ni una vista L3 canónica por contexto. Los SVG/PNG versionados en
[exports](exports/README.md) son artefactos generados de revisión; el DSL sigue
siendo la fuente semántica.
