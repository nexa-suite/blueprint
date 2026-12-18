---
status: accepted
maturity: BASELINED
scope: v1
owner: product
last-reviewed: 2026-08-29
---

# BC-04 — Sales Commitment functional contract

**Purpose:** own the lifecycle from Request Draft to Purchase Request (PR) and
Sales Order (SO), including material change decisions and commitment history.

| Contract element | Definition |
|---|---|
| Concepts / roots | Request Draft, Purchase Request, Sales Order, Commercial Commitment, Material Change |
| Value objects | CommitmentId, OrderLine, Quantity, CommercialSnapshot, DeliveryWindow, IdempotencyKey |
| Boundary | Owns commitment state; it does not own catalog policy, stock, credit ledger or delivery execution. |
| Commands | CreateDraft, AddDraftLine, SubmitPurchaseRequest, ConfirmDirectOrder, AcceptMaterialChange, RejectMaterialChange, CancelAllowedCommitment |
| Queries | ReadDraft, ReadPurchaseRequest, ReadSalesOrder, ReadCommitmentHistory |
| Invariants | Draft != PR != SO; Direct Order is not a fake PR; no V1 backorder; submit/confirm revalidates price, availability and credit; duplicate command is idempotent. |
| Actors / surfaces | Company Owner, Business Operations Manager, Sales Representative, Customer Buyer; Platform, Buyer Portal, Operations Mobile, Buyer Mobile. |
| Synchronous dependencies | BC-01 workforce and Sales supervision, BC-02 relationship, BC-03 commercial snapshot, BC-05 availability/allocation decision, BC-07 credit reservation. |
| Events / consumers | `CommercialCommitmentEstablished.v1`, `SalesOrderConfirmed.v1`, `CreditReservationEstablished.v1` and existing catalog only. |
| Trace / idempotency / concurrency | Idempotency-Key and command result; version/CAS for stale draft; trace actor, source and reason; outbox same transaction. |
| Scope | V1: PR, Direct Order, SO, change and immutable commitment snapshot. V2/Future: richer reorder/returns and advanced commerce. |
| AS-IS evidence | The [active suite](../../../04-delivery/as-is/current-suite-architecture.md) includes scoped Web and Flutter consumers. Earlier API versions record historical contract evidence. |

## Consulta comercial por BOM

En Platform, BOM consulta los pedidos y el historial de las cuentas activas
asignadas a sus vendedores supervisados en el workspace actual. La API
requiere el permiso `sales.order.supervised.read` y verifica la asignación
vigente en BC-01 antes de consultar la cartera de BC-02 y el pedido de BC-04
en la base del tenant. Una asignación retirada impide volver a consultar
el detalle y el historial mediante la misma URL.

Con `sales.purchase_request.supervised.read`, BOM consulta las solicitudes
enviadas por esa misma cartera, sus eventos y las propuestas de cambio. La
lista, el detalle y el historial verifican el tenant, el workspace y la
asignación vigente. La consulta supervisada excluye los borradores del
comprador. Las decisiones comerciales siguen requiriendo sus permisos de
revisión y conversión.

## Compatibilidad de pedidos manuales

La entrada manual y el envío de su borrador conservan el formato de respuesta,
el origen registrado y la identidad del comando. Una orden nueva se vincula a
un compromiso de venta directa al insertar su snapshot. La transacción incluye
el respaldo de BC-05, la reserva de BC-07 cuando aplica crédito y el evento
de confirmación. La modalidad prepaga conserva su estado pendiente hasta
confirmar el pago. El historial anterior sigue legible. Un pedido manual
pendiente del historial requiere reconciliar su compromiso antes de confirmarse.
