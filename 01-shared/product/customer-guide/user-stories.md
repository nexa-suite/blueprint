---
status: reference
maturity: BASELINED
scope: v1
owner: product
last-reviewed: 2026-11-26
---

# Historias de usuario para evaluar Nexa

Esta selección vincula los [casos de uso](use-cases.md) con historias
existentes. Cada fila resume quién necesita qué, para qué y qué resultado
observar. Las historias web conservan su estado y alcance en el catálogo
aprobado. Sus condiciones de demostración se derivan de los contratos
funcionales mientras el refinamiento de criterios finales sigue pendiente.
En las historias móviles se resumen los criterios publicados para las
conductas descritas, sujetos a las decisiones vigentes y al estado de
construcción de la historia. [Catálogo web](../../../02-web/requirements/user-stories/README.md) ·
[Catálogo móvil](../../../03-mobile/requirements/mobile-v1-catalog.md) ·
[Contratos funcionales](../functional-contracts/README.md) ·
[Decisiones vigentes](../current-decisions.md)

## Incorporación y acceso

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-004](../../../02-web/requirements/user-stories/WEB-EPIC-01-website-acquisition-interest.md#web-us-004--contact-nexa-or-request-a-demonstration) | Como representante de una empresa interesada, quiero solicitar una demostración para evaluar el encaje de Nexa. | El sitio público ofrece una forma de contactar a Nexa o solicitar una demostración. |
| [WEB-US-013](../../../02-web/requirements/user-stories/WEB-EPIC-02-tenant-onboarding-lifecycle.md#web-us-013--bring-the-tenant-to-operational-state) | Como integrante autorizado del equipo de incorporación o propietario de la empresa, quiero activar la empresa para que pueda empezar a operar después de la revisión. | Solo una empresa que cumple las condiciones de incorporación queda operativa tras una acción autorizada. |
| [WEB-US-021](../../../02-web/requirements/user-stories/WEB-EPIC-03-workforce-access-governance.md#web-us-021--assign-roles-and-capabilities) | Como propietario o administrador autorizado, quiero otorgar a cada integrante los permisos necesarios para su función. | El acceso se limita a los permisos otorgados y al espacio correspondiente. Una operación fuera de ese alcance se rechaza. |

## Relación comercial y catálogo

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-029](../../../02-web/requirements/user-stories/WEB-EPIC-04-customer-buyer-relationships.md#web-us-029--approve-a-buyer-relationship) | Como responsable de operaciones autorizado, quiero aprobar una relación de compra para habilitar al comprador de la cuenta correspondiente. | El comprador autenticado accede cuando la relación pertinente está activa. Una relación pendiente, suspendida o revocada bloquea el acceso. |
| [WEB-US-032](../../../02-web/requirements/user-stories/WEB-EPIC-04-customer-buyer-relationships.md#web-us-032--switch-between-authorized-supplier-relationships) | Como comprador, quiero alternar entre proveedores autorizados para trabajar con cada uno en su propio contexto. | Al cambiar de proveedor, cambian los datos disponibles y el alcance de las acciones. |
| [WEB-US-044](../../../02-web/requirements/user-stories/WEB-EPIC-06-buyer-shopping-request-draft.md#web-us-044--review-sku-details-price-and-commercial-availability) | Como comprador, quiero consultar producto, precio y disponibilidad para decidir qué pedir. | La consulta devuelve los datos comerciales permitidos para la relación vigente. El precio y la disponibilidad exigibles se revalidan al confirmar la operación. |

## Compra con aprobación

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-050](../../../02-web/requirements/user-stories/WEB-EPIC-07-purchase-request.md#web-us-050--submit-a-purchase-request) | Como comprador, quiero enviar una solicitud para que ventas pueda revisarla con el inventario y el crédito exigidos protegidos. | Si todas las reglas se cumplen, queda una solicitud enviada. Si falta disponibilidad o crédito requerido, la operación termina sin compromisos parciales. |
| [WEB-US-056](../../../02-web/requirements/user-stories/WEB-EPIC-07-purchase-request.md#web-us-056--accept-or-reject-proposed-material-changes) | Como comprador, quiero aceptar o rechazar cambios materiales para conservar el control sobre las condiciones acordadas. | Una aceptación válida se reevalúa antes de ajustar compromisos. Si falla la reevaluación, se conserva el estado previo. |
| [WEB-US-060](../../../02-web/requirements/user-stories/WEB-EPIC-07-purchase-request.md#web-us-060--convert-an-accepted-purchase-request-into-a-sales-order) | Como representante de ventas, quiero convertir una solicitud elegible en orden para empezar a atenderla. | Una solicitud vigente y elegible se convierte en orden confirmada y mantiene su compromiso. Una solicitud vencida queda fuera de conversión. |

## Venta directa y asistida

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-061](../../../02-web/requirements/user-stories/WEB-EPIC-08-sales-orders-offline-sales.md#web-us-061--confirm-a-direct_order) | Como comprador, quiero confirmar una orden directa cuando el proveedor lo permite para atender mi compra según sus condiciones. | Con política, inventario y crédito aplicables satisfechos, la confirmación registra la orden y sus compromisos en conjunto. |
| [WEB-US-062](../../../02-web/requirements/user-stories/WEB-EPIC-08-sales-orders-offline-sales.md#web-us-062--capture-an-order-received-through-phone-whatsapp-or-another-external-channel) | Como representante de ventas, quiero registrar el pedido recibido por teléfono o WhatsApp para incorporarlo al flujo operativo. | El registro identifica la cuenta cliente, el personal que lo capturó y el origen comercial. |
| [MOB-US-009](../../../03-mobile/requirements/mobile-v1-catalog.md#mob-us-009--create-a-direct-order-from-field-work) | Como representante de ventas, quiero crear una orden directa en campo para ingresar el pedido con las reglas comerciales vigentes. | La respuesta distingue una orden confirmada de una pendiente de prepago. Una solicitud inválida deja intactos los compromisos. Reintentar la misma operación conserva un solo resultado. |

## Preparación de almacén

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-080](../../../02-web/requirements/user-stories/WEB-EPIC-09-inventory-warehouse.md#web-us-080--perform-physical-allocation-using-fefo) | Como operador de almacén, quiero seleccionar lotes por vencimiento para preparar las cantidades con stock apto. | Se prioriza el lote apto de vencimiento más próximo. Un lote vencido o en cuarentena queda excluido. |
| [WEB-US-087](../../../02-web/requirements/user-stories/WEB-EPIC-10-fulfillment.md#web-us-087--mark-fulfillment-ready-for-dispatch) | Como operador de almacén, quiero marcar la preparación como lista para que despacho tome el trabajo. | La preparación elegible aparece como lista para despacho, conservando las cantidades preparadas. |
| [MOB-US-016](../../../03-mobile/requirements/mobile-v1-catalog.md#mob-us-016--pick-the-correct-lot-and-quantity-for-prepared-work) | Como operador de almacén, quiero recoger el lote y la cantidad asignados para preparar la entrega con el stock correcto. | Nexa registra el lote y la cantidad válidos. Rechaza lotes no elegibles o excesos y conserva un solo resultado ante reintentos de la misma captura. |

## Despacho, entrega y recepción

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-094](../../../02-web/requirements/user-stories/WEB-EPIC-11-dispatch-delivery-cold-chain.md#web-us-094--confirm-dispatch-handoff) | Como coordinador de despacho, quiero dejar constancia del traspaso para identificar cuándo y a quién se transfirió la responsabilidad. | El traspaso autorizado queda registrado y vinculado a la entrega. |
| [WEB-US-098](../../../02-web/requirements/user-stories/WEB-EPIC-11-dispatch-delivery-cold-chain.md#web-us-098--create-a-continuation-delivery) | Como coordinador de despacho, quiero habilitar una entrega de continuación para atender lo que queda pendiente. | La entrega de continuación conserva el vínculo con la original y cubre solo la obligación restante. |
| [MOB-US-031](../../../03-mobile/requirements/mobile-v1-catalog.md#mob-us-031--record-the-delivery-attempt-outcome) | Como conductor, quiero registrar el resultado del intento asignado para informar lo ocurrido en destino. | Un intento activo y autorizado registra resultado, persona y hora. Si falta evidencia exigida, el resultado sigue sin confirmar. |
| [MOB-US-047](../../../03-mobile/requirements/mobile-v1-catalog.md#mob-us-047--verify-a-delivery-through-the-handoff-code), [MOB-US-048](../../../03-mobile/requirements/mobile-v1-catalog.md#mob-us-048--confirm-the-quantities-actually-received) | Como comprador, quiero identificar la entrega y dejar constancia de lo recibido para que el proveedor pueda seguir el resultado real. | Según la decisión QR vigente, un escaneo autenticado y validado en el intento activo registra una recepción y la prueba de entrega vinculada. Un código vencido, ajeno o reutilizado se rechaza o devuelve el resultado original según corresponda. Un resultado sin conexión permanece sin confirmar. |
| [MOB-US-049](../../../03-mobile/requirements/mobile-v1-catalog.md#mob-us-049--report-a-discrepancy-without-erasing-the-facts) | Como comprador, quiero informar una diferencia para que se pueda resolver preservando el historial. | La discrepancia registra cantidad afectada, motivo, actor, hora y evidencia exigida. El resultado del conductor y la recepción original conservan sus registros. |

Para la demostración de recepción, la [decisión del propietario sobre
QR](../owner-decisions-2026-10.md#buyer-qr-receipt-completes-the-delivery-handoff)
rige sobre la redacción previa del catálogo relativa a la confirmación por
QR. Resolver la identidad de un código por sí solo se distingue de procesar
el escaneo aceptado de un comprador autenticado.

## Cadena de frío

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-102](../../../02-web/requirements/user-stories/WEB-EPIC-11-dispatch-delivery-cold-chain.md#web-us-102--record-temperature-evidence) | Como integrante de almacén o despacho, quiero registrar la temperatura para respaldar las decisiones de manipulación. | La temperatura registrada manualmente se vincula a la operación que corresponde. |
| [WEB-US-103](../../../02-web/requirements/user-stories/WEB-EPIC-11-dispatch-delivery-cold-chain.md#web-us-103--resolve-a-temperature-excursion-and-disposition) | Como responsable de operaciones, quiero decidir el destino de la mercadería afectada para resolver una excursión de temperatura con evidencia. | La cantidad afectada queda retenida hasta una disposición explícita. El registro conserva la medición y el motivo. |

## Crédito, pagos, documentos y seguimiento

| Historia | Quién necesita qué y para qué | Resultado observable |
|---|---|---|
| [WEB-US-106](../../../02-web/requirements/user-stories/WEB-EPIC-12-credit-receivables-payments.md#web-us-106--review-supplier-specific-credit-position) | Como comprador, quiero conocer mi crédito disponible con el proveedor actual para evaluar una compra. | El saldo mostrado corresponde a la cuenta y al proveedor vigentes. El servidor valida el crédito en el momento del compromiso. |
| [WEB-US-110](../../../02-web/requirements/user-stories/WEB-EPIC-12-credit-receivables-payments.md#web-us-110--report-an-external-payment), [WEB-US-111](../../../02-web/requirements/user-stories/WEB-EPIC-12-credit-receivables-payments.md#web-us-111--confirm-or-reject-a-reported-payment) | Como comprador, quiero informar un pago externo. Como personal autorizado del proveedor, quiero revisarlo para confirmar o rechazarlo con evidencia. | El reporte y la confirmación quedan diferenciados. Solo un pago confirmado afecta la obligación correspondiente. |
| [WEB-US-121](../../../02-web/requirements/user-stories/WEB-EPIC-13-business-documents.md#web-us-121--access-authorized-business-documents) | Como comprador, quiero acceder a mis documentos para consultar la evidencia comercial. | La consulta o descarga entrega únicamente documentos permitidos y conserva el contenido original emitido. |
| [WEB-US-127](../../../02-web/requirements/user-stories/WEB-EPIC-15-traceability-operational-visibility.md#web-us-127--review-business-traceability), [WEB-US-128](../../../02-web/requirements/user-stories/WEB-EPIC-15-traceability-operational-visibility.md#web-us-128--review-a-reduced-timeline-of-their-own-business-operations) | Como personal autorizado, quiero investigar un cambio. Como comprador, quiero seguir mis operaciones. | El personal habilitado consulta los hechos y los datos de contexto permitidos. El comprador ve el historial reducido de su propia relación. |

El [inventario histórico de historias y criterios](../../../91-reference/legacy/legacy-ecosystem-report/historical-user-story-catalog.md)
conserva la procedencia de requisitos anteriores. El [índice de requisitos
web](../../../02-web/requirements/README.md) y el [índice de requisitos
móviles](../../../03-mobile/requirements/README.md) contienen la cobertura
completa vigente.
