---
status: draft
maturity: DRAFT
scope: cross-cutting
owner: product
last-reviewed: 2026-11-30
---

# Suscripciones de Nexa y crédito comercial de Buyer

## Suscripciones de Nexa

El producto tendrá un alta web para la empresa y una consola web separada para el equipo de Nexa. La empresa elige su plan, registra su identidad legal y comercial y completa los requisitos de aprovisionamiento. El Company Owner y el Tenant Administrator administran su organización. El personal de Nexa administra el servicio y consulta el progreso del alta según su autorización. El acceso temporal a datos comerciales sigue sujeto a consentimiento, aprobación independiente y auditoría.

| Plan | Alcance inicial |
| --- | --- |
| Base | Platform y Operations para equipo interno, productos, inventario, pedidos y despacho. |
| Estándar | Todo Base, más Buyer Portal y Buyer Mobile, catálogo para compradores, pedidos, seguimiento y opciones de pago habilitadas por la empresa. |
| Enterprise | Todo Estándar. Integraciones, inicio de sesión corporativo, niveles de soporte y capacidad adicional quedan sujetos a alcance y verificación. |

Base excluye las superficies Buyer. El servidor aplica el derecho de acceso y conserva los datos de Buyer si cambia el plan. Los precios, cupos, renovación, política de reducción de plan, impuestos y niveles de servicio están abiertos. Los límites se fijarán con costos medidos y un piloto. La comparación informativa puede mostrarse antes de publicar condiciones contractuales.

Zoho Inventory ofrece precios por organización y diferencia capacidad, portal y funciones avanzadas. Odoo agrupa aplicaciones en un plan y reserva API externa y opciones de personalización para otro. Para Nexa conviene diferenciar primero por flujo habilitado, con Buyer como el salto principal, y evaluar límites de capacidad como parte del piloto. [Zoho Inventory](https://www.zoho.com/us/inventory/pricing-comparison/) · [Odoo](https://www.odoo.com/pricing)

## Crédito comercial de Buyer

Al confirmar una venta a crédito, Nexa toma el plazo vigente de la cuenta. Por ejemplo, `CREDIT_15` vence al terminar el día calendario 15, contado desde la fecha de confirmación en `America/Lima`. La cuenta por cobrar conserva esa fecha si cambia la condición comercial para ventas futuras.

Propuesta para la primera versión de cobranza de ICISA. Una venta a crédito conserva el límite aprobado del comprador y pacta de una a tres cuotas mensuales en PEN. El cronograma fija montos y vencimientos al confirmar el acuerdo. Los pagos confirmados se aplican primero a la cuota vencida más antigua, luego a la próxima por vencer. La última cuota absorbe el residuo de redondeo y la suma coincide con el principal.

Al terminar el día de vencimiento en `America/Lima`, un saldo pendiente entra en mora y bloquea nuevas compras a crédito. Buyer conserva acceso a su deuda y a los métodos de pago habilitados. El crédito vuelve a evaluarse cuando se acreditan los pagos necesarios. El control de mora debe compartir la transacción de reserva de crédito. El comprobante de una transferencia queda pendiente hasta conciliación. Un retorno del proveedor de tarjetas no confirma por sí solo la aplicación a una cuota.

Sales solo opera la cartera que le asignó su empresa. BOM gestiona la cartera del tenant. El límite, el acuerdo y cada corrección requieren versión, actor y auditoría. Buyer ve su cronograma y saldo. Los recargos monetarios quedan abiertos hasta que se acepten las condiciones contractuales y se revisen los límites legales aplicables. [Circular 0008-2021-BCRP](https://www.bcrp.gob.pe/docs/Transparencia/Normas-Legales/Circulares/2021/circular-0008-2021-bcrp.pdf)

### Cobros en Perú (OPEN)

Stripe figura en el flujo implementado para cuentas de un país admitido. Perú no aparece en su lista de países para abrir una cuenta de cobro. Para un primer piloto peruano, Mercado Pago Checkout Pro es candidato para tarjetas y Yape con un checkout alojado. La selección queda abierta hasta validar la cuenta del comercio, liquidación en PEN, costos y reembolsos. La confirmación del pago debe verificarse en el servidor antes de aplicarlo a una deuda. [Disponibilidad de Stripe](https://stripe.com/global) · [Mercado Pago Checkout Pro Perú](https://www.mercadopago.com.pe/developers/es/docs/checkout-pro-preferences/overview) · [Notificaciones de Mercado Pago](https://www.mercadopago.com.pe/developers/es/docs/checkout-pro-preferences/payment-notifications)

## Prioridad de superficies

| Flujo | Superficie prioritaria | Superficie complementaria |
| --- | --- | --- |
| Suscripción, alta y consola de Nexa | Web | — |
| Administración, marca, roles y políticas | Platform web | Contexto activo en mobile |
| Catálogo y compra de Buyer | Buyer web y mobile | — |
| Crédito y cobranza interna | Platform web | Consulta y tareas de campo según permiso |
| Recepción, movimientos y escaneo de almacén | Operations Mobile | Platform para supervisión y conciliación |
| Planificación de despacho y coordinación con almacén y conductores | Platform web | Operations Mobile para verificación y entrega física |
| Ejecución de ruta, ubicación y POD | Operations Mobile, Driver | Platform para coordinación de Dispatch |
