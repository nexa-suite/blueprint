---
status: reference
maturity: BASELINED
scope: cross-cutting
owner: governance
last-reviewed: 2026-11-26
---

# Conciliación de decisiones y reportes Nexa

## Fuentes

| Fuente | Corte inspeccionado | Material recuperado |
| --- | --- | --- |
| `nexa-suite/mobile-report` | Ref local `origin/develop`, `4acb6809c58f08cad1d4619f9830d926aaeb6e8d` | Capítulo 2 de requisitos y DDD, flujos del capítulo 3, evidencia de entrega del capítulo 4 y conclusiones |
| `nexa-suite/mobile-report` | Checkout local `feature/mobile-av2-sprint3`, `8cc4d3c7d4f12fb71d6d34587ec728aef67712a1` | Antecedente de Sprint 3 conservado en Git |
| `nexa-suite/web-report` | `main`, `8b9549999b394f7dec26939fbe05f09a82ac366a` | Problema, tareas, historias Web y proyección DDD de los capítulos 2 a 4 |
| Nexa Ecosystem Report | [Inventario histórico recuperado](../../legacy/legacy-ecosystem-report/README.md) | Investigación Web, inventario de eventos, catálogo y divergencias con la suite actual |
| Blueprint y suite activa | [Decisiones vigentes](../../../01-shared/product/current-decisions.md) y [evidencia local](../../../04-delivery/as-is/current-suite-architecture.md) | Mandato vigente y comprobaciones sobre los repositorios activos |

Los códigos `OP-*` y `BY-*` son identificadores de recorridos del capítulo
3.1.4.4 de Mobile Report. Los catálogos
[Web](../../../02-web/requirements/README.md) y
[Mobile](../../../03-mobile/requirements/README.md) conservan la identidad
de las historias de producto. Las referencias al capítulo 2 usan el esquema
de procedencia de `mobile-report/docs/architecture-source.md`, cuyo Blueprint
de origen es `01325138b5c6206d0ab3ab47b57b238fadf21dfb`.

## Decisiones aplicables y procedencia

| Capa y asunto | Criterio vigente | Qué aporta el reporte |
| --- | --- | --- |
| Negocio · Segmentos y propuesta de valor | Comprador, Almacén/Despacho y Conductor tienen tareas distintas dentro del mismo flujo comercial. Usar la [guía de producto](../../../01-shared/product/customer-guide/README.md) para presentar cada recorrido. | Needfinding y conclusiones de Mobile Report sustentan la existencia del problema. Sus porcentajes son objetivos de evaluación y la disposición de pago sigue abierta. Web Report aporta evidencia histórica sobre las tareas y la plataforma operativa. |
| Negocio · Pedido, crédito y plazo | Borrador, Purchase Request y Sales Order conservan identidades y transiciones distintas. Pedido directo requiere decisión comercial del servidor. El mínimo global se cuenta en cinco días hábiles desde el siguiente día hábil con referencia `America/Lima`. Consultar [Owner decisions de octubre](../../../01-shared/product/owner-decisions-2026-10.md). | `BY-03` conserva intención, fallo y recuperación. No acredita envío ni confirmación desde una captura. Web Report aporta la procedencia de las historias de compra y venta. |
| Negocio · Fondos y crédito | El saldo recargable PEN se delimita por proveedor y es distinto de la línea de crédito. Reserva, consumo, liberación y reembolso siguen el [contrato del propietario](../../../01-shared/product/owner-decisions-2026-10.md#buyer-wallet--supplier-balance-and-separate-commercial-credit). | Las pantallas y recorridos financieros constituyen evidencia de su corte. Un pago reportado, una reserva y un pago confirmado conservan estados distintos. |
| Negocio y seguridad · Administración | Platform usa una composición por capacidades con contexto del Tenant. La consola interna conserva una entrada separada. El soporte consulta datos autorizados con consentimiento, aprobación independiente, alcance acotado, revocación y auditoría. | Los reportes distinguen organización, Buyer y personal. La sesión de operador para navegador continúa abierta como condición técnica. Consultar el [contrato de soporte](../../../01-shared/product/owner-decisions-2026-10.md#internal-nexa-console--onboarding-health-and-authorized-support). |
| Dominio · Familia, variante y SKU | La familia administra la variedad. La variante se vincula al SKU vendible y la categoría conserva otra función. Aplicar el [contrato BC-03](../../../01-shared/product/functional-contracts/BC-03-catalog-commercial-policy.md). | `OP-02` y `BY-02` aportan tareas de identificación y exploración. La taxonomía y el precio se deciden en el servidor. |
| Diseño · Identificación y recepción | La cámara permite identificar; selección manual disponible; registrar la recepción requiere contexto y confirmación del servidor. | `OP-02` y `OP-03` distinguen coincidencia, vacío, cámara indisponible, bloqueo de almacén y borrador. |
| Diseño · Preparación y despacho | Se muestra la asignación autorizada, el lote, la cantidad y el estado vigente. Un resultado incierto conserva la misma identidad de acción. | `OP-04` y `OP-09` describen recuperación y bloqueo antes de salida. La interacción documentada aporta criterios de diseño; FEFO, elegibilidad e idempotencia se prueban con API. |
| Diseño · Entregas y seguimiento | Loading, vacío real, no autorizado e indisponible tienen estados distintos. Una etiqueta visual de revisión conserva el estado persistido que devuelve la API. | `OP-10`, `OP-11` y `BY-11` documentan errores y decisiones. No prueban asignación activa, ubicación continua, recepción ni entrega completa. |
| Dominio · Handoff y POD | Presentar o resolver el código no confirma recepción. El registro autenticado por el Buyer vinculado a entrega e intento finaliza el POD asociado según la [decisión de octubre](../../../01-shared/product/owner-decisions-2026-10.md#buyer-qr-receipt-completes-the-delivery-handoff). Resultado del conductor, recepción y diferencias conservan hechos separados. | `OP-12` y `BY-11` conservan ambos lados del traspaso. El texto anterior de verificación del QR se interpreta junto a la decisión posterior sobre recepción autenticada. |
| Dominio y datos · Propiedad | Los once contextos y sus contratos se consultan en el [dominio](../../../01-shared/domain/README.md). La base central conserva gobierno y las bases comerciales se aíslan por Tenant. | Los capítulos DDD y datos de Mobile Report reproducen una versión anterior de Blueprint. Web Report aporta el proceso de descubrimiento. Los diagramas vigentes proceden del [modelo C4 actual](../../../01-shared/architecture/c4/README.md) y de los [modelos de datos](../../../01-shared/data/README.md). |
| Tecnología y Diseño · Mobile | Buyer y Operations usan Flutter. Operations Kotlin conserva evidencia de paridad. Los recorridos móvil se revisan en apps ejecutables. Design Lab se ocupa de General, Web y Landing. | Configuración y evidencia de APK del capítulo 4 corresponden a cortes anteriores. El [ADR Flutter](../../../01-shared/architecture/decisions/adr/adr-0022-operations-mobile-flutter.md) y la [fuente del Design System](../../../01-shared/design/design-system/source-of-truth.md) guían el trabajo actual. |
| Entrega · Notificaciones y distribución | La [decisión Firebase recuperada](mobile-fcm-owner-decision-2026-11.md) documenta FCM acotado y destinos cifrados por Tenant para la generación de entonces. La adaptación a Operations Flutter, verificación en dispositivo y distribución siguen abiertas. | Capítulo 4 registra App Distribution, escenarios y una respuesta 200 en validación de FCM. Esa respuesta acredita el chequeo del proveedor en ese corte. La recepción en dispositivo se verifica por separado. |
| Entrega · Plataforma y versión | `0.2.0` es la versión de trabajo. La liberación estable del conjunto habilita `1.0.0`. La API sigue como monolito modular, con Platform y Portal Angular como aplicaciones independientes. | Releases, PDFs, aprobaciones de curso y servicios documentados corresponden a su versión y entorno. Los resultados no se trasladan automáticamente a la suite activa. |

## Referencia para replantear la landing

El sitio histórico `website`, etiqueta `v3.0.0` y revisión
`d6ad146b168700329a305026f4a482b4055cb926`, queda como referencia editorial.
Sus páginas `pages/solutions/{importers,distributors,cold-storage}.html` organizan
las necesidades por audiencia. Para la nueva landing sirven tres recorridos:

- **Importación mayorista** · consultar disponibilidad antes de comprometer
  cantidades y coordinar pedidos con clientes.
- **Distribución comercial** · conectar pedido confirmado, picking por lotes,
  despacho y seguimiento del comprador.
- **Operación refrigerada** · mostrar trazabilidad por lote y el tratamiento de
  excepciones cuando la empresa use controles de cadena de frío.

`pages/faq.html` aporta preguntas para discovery. Usar los
[casos de uso vigentes](../../../01-shared/product/customer-guide/use-cases.md)
y la [visión de producto](../../../01-shared/product/vision/product-vision.md)
para decidir qué recorridos mostrar y qué estado comunicar. Precios, promesas,
términos y datos de los videos históricos requieren revisión antes de publicar.
El punto de partida visual es Landing Design en Design Lab.

## Pendientes de decisión y evidencia

- Producto debe decidir precios, paquetes y criterios comerciales de piloto
  con evidencia propia. Los objetivos de Lean UX del reporte sirven para
  diseñar mediciones.
- La conciliación de FCM para ambos Flutter requiere decidir la matriz
  Android/iOS, los permisos, la protección de destinos y el método de
  distribución. La constancia de una petición validada se conserva como
  evidencia histórica del proveedor.
- Los recorridos conectados, las pruebas físicas y los límites de
  almacenamiento y recuperación se registran en los
  [gates de entrega](../../../04-delivery/README.md).
- La [política de publicación](../../../01-shared/engineering/governance/publication-policy.md)
  orienta qué extraer del material original. Las referencias a entrevistas,
  capturas de trabajo y registros privados se conservan en su origen.
