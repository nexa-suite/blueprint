---
status: reference
maturity: BASELINED
scope: v1
owner: product
last-reviewed: 2026-11-26
---

# Casos de uso de Nexa

Estos recorridos describen el alcance funcional aprobado para una empresa
proveedora y sus compradores. Cada operación privada parte de la identidad
autenticada y de un permiso para actuar en la empresa y el espacio operativo
vigentes. El comprador necesita una relación activa con el proveedor. El
servidor deniega acciones fuera de ese alcance y confirma los resultados de
negocio que muestran los clientes web y móvil. [Actores](../actors.md) ·
[Decisiones vigentes](../current-decisions.md)

## Incorporar una empresa y configurar el acceso

**Participan** el representante de la empresa interesada, el equipo de
incorporación de Nexa, el propietario de la empresa y el administrador técnico.

1. La persona interesada solicita una demostración o inicia la incorporación
   desde el sitio público.
2. El equipo de Nexa revisa la solicitud y toma la decisión de incorporación.
3. Con la empresa aprobada, se establece su propietario, se configura su
   espacio operativo y se activa la empresa tras revisión.
4. El personal autorizado invita a los integrantes del equipo y les asigna
   los roles y permisos que necesitan.

**Resultado esperado** la empresa aprobada cuenta con un espacio operativo y
accesos definidos. Una solicitud sin aprobación permanece fuera de la
operación. [Historias relacionadas](user-stories.md#incorporación-y-acceso) ·
[Contrato de gobierno y acceso](../functional-contracts/BC-01-tenant-access-governance.md)

## Habilitar a un comprador para un proveedor

**Participan** el personal comercial autorizado del proveedor y el comprador.

1. El equipo comercial crea o localiza la cuenta empresarial del cliente y
   tramita la relación de compra.
2. La persona responsable de operaciones aprueba la relación si cuenta con
   autorización.
3. El comprador entra en el contexto de un proveedor con el que tiene una
   relación activa. Allí consulta el catálogo y las condiciones visibles
   para su cuenta.

**Resultado esperado** el comprador accede a su información comercial
autorizada. Una cuenta cliente puede existir sin acceso al portal. Cuando
una relación se suspende o revoca, ese acceso queda bloqueado. [Historias
relacionadas](user-stories.md#relación-comercial-y-catálogo) · [Contrato de
relaciones](../functional-contracts/BC-02-customer-buyer-relationships.md) ·
[Contrato de catálogo](../functional-contracts/BC-03-catalog-commercial-policy.md)

## Comprar con aprobación previa

**Participan** el comprador y el representante de ventas.

1. El comprador revisa productos, precio y disponibilidad y prepara un
   borrador con la información de entrega y pago aplicable.
2. Al enviarlo, Nexa valida las condiciones comerciales y la disponibilidad.
   Si corresponde crédito, lo comprueba junto con el inventario. El envío
   exitoso formaliza la solicitud y protege en conjunto los recursos exigidos.
3. Ventas revisa la solicitud. Si propone un cambio material, el comprador
   decide sobre la propuesta. La aceptación del cambio exige una nueva
   validación antes de ajustar los compromisos.
4. Ventas convierte la solicitud vigente y elegible en una orden confirmada,
   preservando la protección de inventario durante la transición.

**Resultado esperado** una solicitud válida puede convertirse en una orden
de venta. Un borrador queda libre de compromiso. La disponibilidad o el
crédito insuficientes impiden registrar un compromiso parcial. Si la
solicitud vence, se impide su conversión y se liberan las protecciones
aplicables. [Historias relacionadas](user-stories.md#compra-con-aprobación) ·
[Contrato comercial](../functional-contracts/BC-04-sales-commitment.md)

## Registrar una venta directa o asistida

**Participan** el comprador autorizado o el representante de ventas,
según el canal y la política del proveedor.

1. Cuando la política habilita la orden directa, el comprador utiliza ese
   recorrido. Ventas también puede capturar la demanda recibida por un canal
   externo, identificando al cliente, al representante y el origen.
2. Nexa comprueba el precio, el inventario y las condiciones de crédito o
   de pago antes de confirmar.
3. La confirmación registra la orden y los compromisos exigidos como una sola
   decisión. Si la condición es prepago, se presenta el estado pendiente
   hasta que se confirme el pago.

**Resultado esperado** queda una orden confirmada cuando se cumplen las
condiciones. Una solicitud de compra conserva su recorrido de aprobación
cuando la política lo exige. En el recorrido móvil planificado, ante una
respuesta incierta, el reintento de la misma operación recupera el resultado
sin duplicar la orden. [Historias relacionadas](user-stories.md#venta-directa-y-asistida) ·
[Contrato comercial](../functional-contracts/BC-04-sales-commitment.md) ·
[Decisión sobre venta directa móvil](../owner-decisions-2026-10.md)

## Preparar un pedido con inventario por lote

**Participan** el operador de almacén y el coordinador de despacho.

1. Almacén registra los ingresos y los lotes con sus cantidades, estado y
   vencimiento cuando corresponda.
2. Para un pedido confirmado, Nexa asigna físicamente los lotes elegibles.
   Cuando el producto tiene vencimiento, se prioriza el lote apto que vence
   primero (FEFO).
3. Almacén recoge, empaca y acondiciona las cantidades asignadas para que
   despacho pueda asumir el trabajo.
4. Si se detecta un faltante o un lote no apto, el equipo documenta la
   discrepancia. Cualquier sustitución admitida requiere un motivo.

**Resultado esperado** despacho recibe un pedido preparado con cantidades y
lotes identificables. Un lote vencido o en cuarentena queda fuera de la
selección. [Historias relacionadas](user-stories.md#preparación-de-almacén) ·
[Contrato de inventario](../functional-contracts/BC-05-inventory-availability.md) ·
[Contrato de preparación y entrega](../functional-contracts/BC-06-fulfillment-delivery.md)

## Despachar, entregar y registrar la recepción

**Participan** el coordinador de despacho, el conductor y el comprador
autorizado.

1. Despacho asigna la entrega y registra la transferencia de responsabilidad.
2. El conductor ejecuta el intento asignado desde Operations Mobile y
   registra lo ocurrido con la evidencia que exige la política.
3. En el flujo QR aprobado, el conductor presenta un código de un solo uso.
   Al escanearlo el comprador autenticado, Nexa valida la empresa, el espacio,
   el intento activo, la vigencia del código y la relación con el proveedor.
   El escaneo aceptado registra la recepción y finaliza la prueba de entrega
   vinculada en el servidor.
4. El comprador puede dejar constancia de una discrepancia. El resultado
   del conductor y la recepción del comprador conservan su propio historial.

**Resultado esperado** la venta se completa al quedar resueltas todas las
cantidades comprometidas. Una entrega parcial preserva el saldo por entregar
y da lugar a una entrega de continuación. Una recepción disputada queda
abierta. Un código inválido se rechaza y un intento fallido conserva su
vínculo con la entrega original. [Historias relacionadas](user-stories.md#despacho-entrega-y-recepción) ·
[Contrato de preparación y entrega](../functional-contracts/BC-06-fulfillment-delivery.md) ·
[Decisión de recepción QR](../owner-decisions-2026-10.md#buyer-qr-receipt-completes-the-delivery-handoff)

## Gestionar una temperatura fuera de rango

**Participan** los operadores de almacén y despacho y la persona responsable
de operaciones con autorización para decidir la disposición.

1. Cuando el producto y la política requieren control de frío, el operador
   registra la temperatura y vincula la medición a la operación pertinente.
2. Una temperatura fuera de rango deja la cantidad afectada en retención
   (HOLD), pendiente de evaluación.
3. Operaciones registra la disposición y su motivo. El equipo conserva la
   evidencia suficiente para explicar la decisión.

**Resultado esperado** la cantidad retenida queda fuera de la disponibilidad
vendible mientras se resuelve la incidencia. Un rechazo y una eventual
devolución al proveedor se registran como decisiones y acciones diferenciadas.
[Historias relacionadas](user-stories.md#cadena-de-frío) · [Contrato de
preparación y entrega](../functional-contracts/BC-06-fulfillment-delivery.md) ·
[Decisiones vigentes](../current-decisions.md)

## Consultar crédito, pagos, documentos e historial

**Participan** el comprador y el personal del proveedor con las capacidades
de crédito, cobro, documentos o seguimiento que correspondan.

1. El comprador consulta el crédito disponible con el proveedor actual y
   revisa los documentos de sus operaciones.
2. Para un pago externo, comunica la referencia. El personal autorizado
   revisa la evidencia y confirma o rechaza el pago.
3. Un pago confirmado se aplica a la obligación correspondiente. El
   comprador y el proveedor consultan el estado, los documentos emitidos y
   el historial permitido por sus permisos.
4. Ante una discrepancia, el personal autorizado consulta actor, momento y
   motivo y usa los mecanismos de corrección vinculados al hecho original.

**Resultado esperado** el pago informado permanece pendiente hasta su
confirmación. Los documentos emitidos y los hechos históricos conservan
el original al corregirse. Una notificación puede comunicar el cambio sin
alterar el estado de la operación. [Historias relacionadas](user-stories.md#crédito-pagos-documentos-y-seguimiento) ·
[Contrato de crédito](../functional-contracts/BC-07-credit-receivables.md) ·
[Contrato de pagos](../functional-contracts/BC-08-payments.md) ·
[Contrato de documentos](../functional-contracts/BC-09-business-documents.md) ·
[Contrato de notificaciones](../functional-contracts/BC-10-notifications.md) ·
[Contrato de trazabilidad](../functional-contracts/BC-11-business-traceability.md)
