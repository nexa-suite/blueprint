---
status: reference
maturity: BASELINED
scope: cross-cutting
owner: domain
last-reviewed: 2026-11-26
---

# Revisión de conformidad DDD de la suite activa

**AS-IS local · Corte del 26 de noviembre de 2026.** La revisión cubre límites
y recorridos representativos de API, Platform, Buyer Portal, Operations Mobile
y Buyer Mobile. Operations Android se consultó como referencia de paridad.
Las fuentes son los árboles de trabajo `main` sin primer commit ni SHA en
`api`, `web-clients` y `mobile-clients`. Las rutas de código parten de la
carpeta que los contiene. El [corte de arquitectura](current-suite-architecture.md)
documenta la topología y su procedencia.

La conformidad se evaluó contra el [mapa de contextos](../../01-shared/domain/strategic-ddd/context-map.md),
la [matriz de propiedad](../../01-shared/domain/ownership/business-ownership-matrix.md),
el [límite de confirmación atómica](../../01-shared/architecture/decisions/adr/adr-0006-atomic-commercial-confirmation-boundary.md)
y la [separación entre compromiso y reservas](../../01-shared/architecture/decisions/adr/adr-0007-commercial-commitment-reservation-ownership.md).
Se inspeccionó código y definiciones de pruebas. Los resultados son estáticos.

## Seguimiento en el candidato local

El pedido manual y el envío del borrador pasan por el respaldo de inventario,
establecen el compromiso al escribir el snapshot y aplican crédito y
confirmación en la misma transacción del Tenant. La migración comercial V46
conserva el origen MANUAL como procedencia y permite asociarlo al compromiso de
venta directa. El registro de idempotencia sigue devolviendo el pedido ya
creado. La confirmación de un pedido manual pendiente sin compromiso queda
bloqueada. Los casos históricos requieren reconciliación de sus hechos y reservas.

Verificación local con PostgreSQL desechable. Pasaron 49 pruebas de ventas,
arquitectura y preparación de Tenant. `ManualSalesOrderConcurrencyIT`
comprobó una sola orden y compromiso ante solicitudes concurrentes, además
del rollback de orden y clave idempotente cuando falta stock.
`ManualSalesOrderDraftIT` comprobó el envío y su reintento.
`TenantBoundDirectOrderIT` comprobó que la ruta directa conserva la base
correcta y falla cerrada si falta el binding.

## Hallazgo original de conformidad

**Prioridad alta · La creación manual puede confirmar sin protección comercial.**
En la composición local de ventas, `TenantBoundManualSalesOrderConfiguration`
habilita `POST /api/v1/sales-orders/manual` en la base comercial del Tenant.
La entrega de un borrador manual también llama a esa implementación.
`ManualSalesOrderService.create` obtiene snapshots y persiste
`ManualSalesOrder.create`. El modelo asigna `CONFIRMED` al crear para medios
distintos de `PREPAID`. `ManualSalesOrderPersistenceAdapter.save` escribe la
orden, las líneas, el evento interno y la clave idempotente. Esa ruta carece de
la decisión de BC-04 que vincula el compromiso y orquesta el respaldo de BC-05
y la reserva de crédito de BC-07 cuando corresponde. Por tanto, el estado
confirmado puede quedar visible aunque el stock o el crédito sean insuficientes.
La ruta de transición genérica solo confirma el compromiso cuando ya existe
y el origen es `DIRECT_ORDER`. El consumidor local de
`SALES_ORDER_CONFIRMED` contempla reservar inventario después del commit para
órdenes heredadas sin compromiso. Ese trabajo tardío carece de la garantía
atómica exigida por el canon.

La corrección de menor alcance es hacer que las entradas manuales que producen
una orden confirmada pasen por la misma decisión comercial que
`DirectOrderService`, conservando los contratos HTTP y de reintento que
siguen teniendo consumidores. Si una entrada heredada debe sobrevivir como
borrador o pendiente, su resultado debe reflejar el estado real hasta aplicar la
decisión protegida. Verificar stock insuficiente, carrera por la última unidad y
límite de crédito, junto con el reintento del mismo comando. Cada rechazo
debe dejar sin cambios el compromiso, las reservas, la orden y el outbox de
confirmación.

Rutas para reproducir la inspección, desde
`api/src/main/java/com/nexa/api/`:

- `bootstrap/runtime/boundaries/TenantBoundManualSalesOrderConfiguration.java:13`
  y `salescommitment/presentation/salesorder/ManualSalesOrderController.java:31`
  componen y exponen la entrada.
- `salescommitment/application/salesorder/service/ManualSalesOrderService.java:68`,
  `salescommitment/domain/model/salesorder/ManualSalesOrder.java:51` y
  `salescommitment/infrastructure/salesorder/ManualSalesOrderPersistenceAdapter.java:78`
  muestran la creación y persistencia. El borrador usa la misma entrada en
  `salescommitment/application/salesorder/service/ManualSalesOrderDraftService.java:150`.
- `salescommitment/infrastructure/salesorder/SalesOrderPersistenceAdapter.java:196`
  condiciona la transición del compromiso y
  `bootstrap/runtime/events/TenantSalesOrderConfirmedInventoryReservationConsumer.java:75`
  selecciona el trabajo heredado posterior al commit.

## Conformidad observada en los recorridos revisados

| Borde de dominio | Evidencia AS-IS |
| --- | --- |
| BC-04 → BC-05 y BC-07 | En la entrada canónica `POST /api/v1/direct-orders`, `DirectOrderService` invoca `CommercialCommitmentPort.establishDirectOrder`. `CommercialCommitmentPersistenceAdapter` usa los contratos de los propietarios `InventoryBackingCommands` y `CreditReservationCommands`. `WarehouseCommercialBackingAdapter` planifica respaldo y bloquea por el orden establecido; el compromiso conserva demanda SKU/cantidad y el detalle físico queda con BC-05. |
| Solicitud, orden y ejecución física | La entrega de una Purchase Request invoca el compromiso antes de completar la transición en `PurchaseRequestService`. La conversión aprobada pasa por `ConvertApprovedPurchaseRequestToSalesOrderService`; el adaptador transfiere el compromiso y enlaza la reserva de crédito. En BC-06, `JdbcMobileDeliveryContractAdapter` vincula la recepción al intento activo y protege el registro mediante alcance, bloqueo e idempotencia. |
| BC-08 → BC-07 | Los cambios de crédito y cuentas por cobrar corresponden a BC-07. `ArchitectureConstitutionTests.paymentsDelegatesCreditReceivableWritesToBc07Contracts` expresa ese borde como prueba estática. `PaymentTransactionBoundaryArchitectureTests` inspecciona dónde quedan las llamadas al proveedor y las escrituras locales. |
| API → Web | `web-clients/libs/nexa-api/src/lib/contexts/sales-commitment/infrastructure/sales-commitment-api.ts` transporta versión y clave de reintento en las transiciones sensibles. Los stores `platform-session.store.ts` y `portal-session.store.ts`, dentro de Tenant & Access Governance de cada app, comprueban la generación y el alcance de la sesión. El código revisado aplica decisiones y estados recibidos de la API. |
| API → Mobile | `mobile-clients/apps/operations-mobile/lib/features/sales/data/direct_order_repository.dart` usa la ruta canónica y valida el estado y contexto de la respuesta. `mobile-clients/apps/buyer-mobile/lib/core/network/nexa_api_client.dart` transporta precondiciones e idempotencia al servidor. Los clientes revisados mantienen intención, presentación y sesión como estado local. |

## Prioridades de verificación y evolución

1. **Cerrar primero el borde BC-04/05/07.** Ejecutar casos de integración sobre
   la ruta HTTP local con base física por Tenant tanto para la confirmación
   canónica como para cada entrada manual conservada. Usar
   `TenantBoundDirectOrderIT` y `CommercialInventoryConcurrencyIT` como
   punto de partida. Cubrir simultaneidad, rollback íntegro, conservación
   de la identidad de comando después de una respuesta incierta y un único
   hecho de confirmación por transición.
2. **Conservar límites físicos y contratos de propietario.** Cada capacidad
   debe demostrar que el binding `READY` abre la base exacta, que un
   Tenant/Workspace distinto no puede operar ni bloquear a los demás y que
   el worker usa sus propios permisos. Ejercitar `TenantBusinessDatabaseRouterIT`
   para rutas y `TenantDatabaseRestoreIT` para recuperación. La composición
   cloud limitada y la recuperación de objetos son pendientes de despliegue
   y evidencia. La separación física por Tenant mantiene los once contextos
   de negocio dentro del monolito modular.
3. **Hacer verificable la entrega asíncrona.** Mantener el outbox en la
   transacción del propietario, el inbox por consumidor y el trabajo repetible
   dentro del alcance del Tenant. Verificar duplicado, abandono de lease,
   reintento y restauración con eventos pendientes. Medir por separado los
   efectos externos ya producidos y exigir reconciliación antes de reanudar.
4. **Verificar las proyecciones conectadas.** Usar la misma matriz de estados
   del servidor para Platform, Buyer Portal y móviles cuando compartan caso
   de uso. Cubrir cambio de contexto con solicitudes en curso, conflicto de
   versión y reintento con la identidad original. Para Operations Flutter,
   incluir confirmación frente a pago pendiente y validar la transición
   hacia almacén y entrega. La paridad, las pruebas conectadas de estos
   recorridos y la aceptación requieren registros independientes.

La [constitución de arquitectura](../../01-shared/engineering/quality/fitness-functions.md)
y los [gates de calidad](../../01-shared/engineering/quality/quality-gates.md)
distinguen controles estáticos, pruebas de integración, aceptación y estado
operativo. Esta revisión aporta evidencia de código. Las pruebas citadas
requieren ejecución para registrar un resultado.
