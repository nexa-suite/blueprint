---
status: reference
maturity: BASELINED
scope: cross-cutting
owner: architecture
last-reviewed: 2026-11-26
---

# Arquitectura de implementación de la suite activa

**AS-IS local · Corte del 26 de noviembre de 2026.** La evidencia proviene de los
árboles de trabajo `api`, `web-clients` y `mobile-clients` de la suite activa.
Los tres son repositorios independientes sobre `main`, sin primer commit, SHA de
`HEAD`, remoto ni upstream en este corte. Las rutas en código se leen desde la
carpeta que contiene los repositorios de la suite. Describen archivos inspeccionados
en este corte y pueden cambiar en revisiones posteriores.

La topología aceptada parte de la [decisión de aislamiento físico del propietario](../../01-shared/product/owner-decisions-2026-10.md#physical-database-isolation-by-tenant).
Las [decisiones vigentes](../../01-shared/product/current-decisions.md) prevalecen
para Product, Domain y arquitectura. Las bases publicadas y las
[reconstrucciones anteriores](../../01-shared/data/as-is-reconstruction.md)
conservan valor histórico y de migración. Este corte registra la implementación
observable de la dirección vigente.

## Topología y superficies

| Lente | Lectura de la implementación |
| --- | --- |
| C4 L1 · Sistema | El personal opera desde Platform u Operations Mobile. El Buyer accede al proveedor autorizado desde Portal o Buyer Mobile. El Website público pertenece al alcance canónico de adquisición e inicio de incorporación. Las dos aplicaciones de `web-clients` evidencian Platform y Portal. |
| C4 L2 · Contenedores | Una API Java 25/Spring Boot 4.1.1 compartida y dos aplicaciones Angular independientes. Buyer Mobile y Operations Mobile son las dos aplicaciones Flutter para Android/iOS. El cliente anterior de Kotlin/Compose fue retirado del repositorio por decisión del Owner. PostgreSQL central atiende identidad y gobierno. Las capacidades enrutadas usan PostgreSQL comercial por Tenant y, en documentos locales configurados, almacenamiento de objetos privado. |
| C4 L3 · Componentes | La API agrupa presentación HTTP, casos de uso, dominio y adaptadores de persistencia e integración en un monolito modular. `edge` ordena autenticación y contexto. `bootstrap/runtime` compone rutas, conexiones y workers. Los clientes proyectan contratos HTTP, con transporte, sesión y presentación propios. |
| Despliegue | Los perfiles de Spring seleccionan capacidades. El perfil local contiene composiciones comerciales y workers específicos. `tenant-cloud` ofrece una composición explícita y acotada, deshabilitada de forma predeterminada. |

Consultar las [vistas y fuentes C4](../../01-shared/architecture/c4/README.md),
la [vista local AS-IS](../../01-shared/architecture/c4/exports/deployment/Nexa-Deployment-Local-ASIS.svg)
y la [vista de despliegue V1 TARGET](../../01-shared/architecture/c4/exports/deployment/Nexa-Deployment-V1-TARGET.svg).
En los árboles activos, la estructura se puede seguir en `api/pom.xml`,
`api/docs/architecture/logical-layering.md`, `web-clients/angular.json` y
`mobile-clients/README.md`. Los recorridos específicos de las aplicaciones se
documentan en `web-clients/README.md` y
`mobile-clients/apps/{buyer-mobile,operations-mobile}/README.md`.

La [propiedad estratégica de los once Bounded Contexts](../../01-shared/domain/bounded-contexts/README.md)
sigue el comportamiento de negocio. BC-01 decide identidad, membresía y
autorización. BC-02 a BC-11 conservan sus respectivos modelos y contratos
en la topología comercial. La base PostgreSQL de un Tenant puede contener
persistencia de varios contextos con propiedad lógica explícita. El
[ADR de contextos y módulos](../../01-shared/architecture/decisions/adr/adr-0010-strategic-contexts-vs-application-modules.md)
establece la relación con la implementación.

## Alta de un Tenant y de su base comercial

La activación aprobada registra en la base central el Tenant, su Workspace
inicial y las tareas de aprovisionamiento. El worker de Modern Compose crea
una instancia PostgreSQL con volumen, red y secretos propios. Flyway aplica
el mismo linaje comercial y carga las referencias versionadas. El tenant
recibe su identidad y ancla propias. Su catálogo, sus clientes, sus ventas y
sus existencias empiezan vacíos.

El binding central pasa a `READY` después de comprobar el esquema, los
privilegios, la identidad y la conexión de la API. El Workspace también debe
quedar habilitado. Los reintentos conservan la identidad y el volumen. Si
desaparece un volumen que ya se creó, el flujo queda cerrado hasta inspección o
restauración. El recorrido y sus límites operativos se mantienen en
`api/docs/architecture/tenant-isolation.md`.

## De la sesión a la base comercial

1. **Autenticación y acceso.** La API establece el contexto actual y comprueba
   la identidad, la membresía activa, el Tenant/Workspace y el permiso que
   requiere el caso de uso. Los identificadores remitidos por un cliente se
   evalúan contra esa autoridad. Las pistas de rol del cliente orientan la
   interfaz. Puntos de entrada en
   `api/src/main/java/com/nexa/api/edge/security/ApiSecurityConfiguration.java`
   y `api/src/main/java/com/nexa/api/edge/security/CurrentAccessContextFilter.java`.
2. **Registro central.** Para una capacidad comercial enrutada, la API
   revalida el contexto y exige un binding `READY` en
   `tenant_management.tenant_business_database_binding`. El registro relaciona
   el Tenant con el UUID de la base física, una referencia opaca a la credencial
   y el manifiesto verificado por aprovisionamiento. La composición exige el
   digest de manifiesto configurado. Referencias en el paquete
   `api/src/main/java/com/nexa/api/bootstrap/runtime/database/tenant/`:
   `JdbcTenantBusinessDatabaseAuthority.java` y
   `JdbcTenantBusinessDatabaseBindingRegistry.java`.
3. **Conexión del Tenant.** La credencial se resuelve en infraestructura de
   confianza y el pool se delimita por Tenant, identidad física y referencia
   de credencial. La conexión comprueba el par Tenant/base y el ancla
   Tenant/Workspace. Así se comprueba que la base física corresponde al
   contexto autorizado. Los pools tienen capacidad acotada y retiran
   conexiones al cambiar el binding. Evidencia en el mismo paquete:
   `TenantBusinessDatabaseRouter.java`,
   `TenantBusinessDatabasePoolRegistry.java` y
   `TenantBusinessDatabaseIdentityCheckingDataSource.java`.
4. **Transacción comercial.** El caso de uso opera en la base seleccionada
   con alcance RLS de Tenant/Workspace. El adaptador limpia el alcance al
   devolver la conexión. El router bloquea el acceso central desde el hilo
   enrutado y rechaza iniciar una ruta dentro de otra transacción. La autoridad
   ausente o revocada, el binding incompatible, una identidad o ancla incorrecta,
   o la falta de composición para una capacidad deniegan la operación. Los
   esquemas comerciales heredados del central quedan fuera de la ruta de
   respaldo. Ver `RlsScopedDataSource.java` en `bootstrap/runtime/database/`
   y `CentralTenantUseCaseFallbackGuardConfiguration.java` en
   `bootstrap/runtime/boundaries/`.

El aprovisionamiento verifica identidad, historial Flyway y permisos
efectivos antes de habilitar el binding. Runtime, migrador, escritor de
proyecciones y workers tienen funciones y credenciales separadas cuando se
habilitan esas composiciones. `TenantBusinessDatabaseReadinessVerifier.java`
comprueba, entre otros controles, que el runtime pueda leer la identidad
y el ancla con permisos de escritura reservados al aprovisionamiento.
RLS refuerza la autorización server-side. El [modelo de propagación de contexto](../../01-shared/security/multi-tenancy/context-propagation.md)
y la [clasificación de aislamiento TARGET](../../01-shared/data/target-isolation-classification.md)
detallan la separación de alcance y autoridad.

En BC-09, `api/src/main/java/com/nexa/api/businessdocuments/infrastructure/storage/LocalTenantDocumentStorageResolver.java`
resuelve un recurso de objetos registrado por Tenant. Usa la identidad del
recurso, su revisión y credenciales propias, y acota las claves al
Tenant/Workspace exacto. El preflight del proveedor precede a la transacción
y el adaptador valida el binding al abrir archivos. La concesión efectiva de
permisos en el proveedor, la migración de objetos existentes y la recuperación
de objetos requieren evidencia específica del entorno. Ver
`api/docs/architecture/tenant-isolation.md` y el
[ADR de almacenamiento de objetos](../../01-shared/architecture/decisions/adr/adr-0005-object-storage-for-binary-assets.md).

## Linaje de SQL y Flyway

| Artefacto inspeccionado | Papel en la implementación |
| --- | --- |
| `api/src/main/resources/db/migration/` | Linaje central e histórico, con SQL presente hasta **V189** en el árbol. **V146** incorpora el registro de bases de Tenant. **V169** separa los permisos del aprovisionador de las mutaciones de runtime. Los esquemas comerciales heredados aportan linaje al esquema del Tenant. |
| `api/src/main/resources/db/tenant-migration/` | Linaje comercial independiente, con SQL presente hasta **V46**. **V1** registra la identidad física, **V2** el ancla Tenant/Workspace y **V3** genera el esquema comercial desde el estado central V146. Excluye IAM, credenciales y membresías centrales. Las relaciones de alcance apuntan a identidad/ancla locales. **V11** amplía la capacidad técnica de anclaje a varios Workspaces y conserva la decisión Product V1 de Tenant 1:1 Workspace. |
| `tenant-business-baseline-v3.tsv` y `tenant-business-migration-requirements.properties`, en `db/tenant-migration/` | Selector de procedencia de V3 y manifiesto versionado por capacidad. **V44** limita el rol de retención de coordenadas de BC-06 a datos y operaciones necesarios para el borrado de filas vencidas. **V45** forma parte de la capacidad de documentos y concede al worker lectura de la identidad del recurso. **V46** permite vincular al insertar un pedido manual nuevo con su compromiso de venta directa y conserva las filas históricas. |

`api/scripts/generate-tenant-business-baseline-v3.sh` y
`api/docs/architecture/tenant-database-routing-foundation.md` permiten seguir
la generación de V3 y las exclusiones. Las versiones de la tabla identifican
archivos fuente. El estado de una base concreta se comprueba en su historial
Flyway, manifiesto y binding. El [SQL lógico TARGET](../../01-shared/data/master-target-relational-model.sql)
y el [modelo maestro](../../01-shared/data/master-data-model.md) documentan
propiedad, relaciones e invariantes. Flyway define la evolución ejecutable.

## Consistencia, reintentos y trabajo asíncrono

- **Edición y reintento de una Purchase Request.**
  `PurchaseRequestCommandController.java`, en
  `api/src/main/java/com/nexa/api/salescommitment/presentation/purchaserequest/`,
  expone comandos con `If-Match`/ETag e `Idempotency-Key` según la operación.
  La versión protege contra cambios simultáneos y la clave identifica el mismo
  reintento. En venta manual, `ManualSalesOrderPersistenceAdapter.java`, en
  `salescommitment/infrastructure/salesorder/`, delimita la clave por
  Tenant/Workspace/actor, serializa el acceso y conserva el hash de la petición.
  El [ADR de concurrencia](../../01-shared/architecture/decisions/adr/adr-0008-concurrency-control-by-invariant.md)
  y el [ADR de idempotencia](../../01-shared/architecture/decisions/adr/adr-0015-business-idempotency-and-duplicate-suppression.md)
  explican qué protección corresponde a cada invariante.
- **Política de expiración entre bases.** En los casos locales que la usan,
  el resolvedor de expiración lee la política de BC-01, proyecta una revisión
  local con un escritor separado y el trigger Tenant **V4** exige la revisión
  en la transacción comercial. Una revisión ausente o desactualizada bloquea
  la operación. La lectura central, la proyección y la transacción comercial
  tienen límites separados. Evidencia en
  `TenantBusinessDatabasePurchaseRequestExpiryPolicyResolver.java`, en
  `bootstrap/runtime/database/tenant/`, y en
  `api/src/main/resources/db/tenant-migration/V4__project_central_purchase_request_expiry_policy.sql`.
- **Hechos posteriores al commit.** El estado autoritativo y su hecho de
  outbox comparten la transacción de origen en los flujos que publican hechos.
  Los consumidores vuelven a operar con alcance, conservan deduplicación de
  inbox y reintentos, y el transporte se interpreta como **al menos una vez**.
  Por ejemplo, `TenantSalesOrderConfirmedInventoryReservationConsumer.java`
  lee la versión de la orden y llama al servicio de inventario bajo la ruta
  del Tenant. `JdbcTenantBusinessTraceabilityWorkerFactory.java` contiene el
  registro del consumo y la gestión de la cola por Tenant. El worker central
  heredado `CanonicalOutboxEventProcessor.java` conserva su propio mecanismo de
  reclamación, reintento y descarte. Ver
  [eventos publicados](../../01-shared/domain/events/published-events.md),
  [contrato de eventos](../../01-shared/architecture/decisions/adr/adr-0012-domain-and-published-event-contracts.md)
  y [ejecución en segundo plano](../../01-shared/architecture/decisions/adr/adr-0013-multi-tenant-background-execution.md).

## Límites de verificación y despliegue

- **Implementación AS-IS local.** El árbol incluye rutas comerciales selectivas,
  workers separados y pruebas de PostgreSQL como `TenantBusinessDatabaseRouterIT`
  y `TenantDatabaseRestoreIT`. La primera define casos con una base central y
  dos bases comerciales; la segunda, respaldo y restauración PostgreSQL de un
  Tenant en servidores desechables. La auditoría local ejecutó ambas y
  `OrganizationActivationProvisioningRoutingE2EIT`, que recorre una
  activación real, la preparación del Workspace y una escritura comercial.
- **Cloud disponible en código.** La composición `tenant-cloud` exige
  activación explícita y cubre lecturas acotadas de catálogo/SKU y cuentas,
  más operaciones de notificación HTTP bajo su propia bandera. Las mutaciones
  comerciales, workers y callbacks requieren sus composiciones correspondientes
  antes de habilitarse. La matriz de capacidades está en
  `api/ops/tenant-business-database-cloud.md`.
- **TARGET y OPEN.** Completar la composición para cada capacidad, verificar
  privilegios y aislamiento del entorno real, conciliar datos y objetos
  existentes y ensayar cambio de binding y recuperación. RTO/RPO y la
  reconciliación de efectos externos tras restaurar siguen abiertos. Este
  registro carece de evidencia de corte productivo, aceptación de la solución o
  paridad de Operations Flutter. Aplican los
  [gates de calidad](../../01-shared/engineering/quality/quality-gates.md) para
  registrar por separado verificación técnica, aceptación Product/UX,
  aceptación de sistema y preparación productiva.
