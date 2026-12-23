---
status: reference
maturity: BASELINED
scope: v1
owner: data
last-reviewed: 2026-12-18
---

# Auditoría de cuarta forma normal para V1

El DDL canónico se cargó completo en PostgreSQL 18.4 desechable. La revisión cubre los once Bounded Contexts y las relaciones técnicas compartidas. Para el esquema físico se consultaron los catálogos de la base central y de las dos bases comerciales independientes creadas por la fixture local. Los modelos y las reglas de alcance se rigen por la [decisión del propietario](../product/owner-decisions-2026-10.md#physical-database-isolation-by-tenant) y el [modelo relacional canónico](master-data-model.md).

| Modelo observado | Relaciones | Relaciones con al menos una dependencia funcional demostrada de determinante que no es superclave | Dependencias detectadas |
| --- | ---: | ---: | ---: |
| TARGET canónico anterior | 97 | 15 | 24 |
| TARGET normalizado | 103 | 0 | 0 |
| Base central de la fixture | 223 | 161 | 316 |
| Cada base comercial de la fixture | 187 | 159 | 286 |

**Resultado.** El esquema físico conserva relaciones fuera de 4FN estricta. En el TARGET se eliminaron las 24 dependencias demostradas por el método de claves foráneas obligatorias. El resultado de cero hallazgos por ese método no prueba todas las dependencias de dominio ni certifica 4FN estricta. Las relaciones del linaje central incluyen tablas de compatibilidad y gobierno. Los totales cuentan dependencias demostrables y pueden incluir varias por relación o hechos equivalentes impuestos por restricciones distintas. El resultado de la auditoría se mantiene separado de la remediación.

## Método y límites

- Se tomaron PK y restricciones UNIQUE con todas sus columnas obligatorias. Se retiraron de la lista las combinaciones que contienen una clave mínima declarada.
- Para una FK no anulable que lleva más columnas que una clave declarada del padre, se trasladó al hijo la dependencia que esa clave impone sobre las restantes columnas de la FK. Si el determinante trasladado no contiene una clave declarada del hijo, el resultado es un hallazgo de normalización dentro del conjunto de claves documentadas. Una dependencia funcional también implica una multivaluada.
- Se inspeccionaron los conjuntos independientes y los snapshots por contexto. Las FK anulables, los índices únicos parciales, las políticas, los triggers y las dependencias que solo expresa el dominio requieren prueba adicional. La columna vacía de la matriz indica ausencia de evidencia por este método.
- Los recuentos físicos se obtuvieron del catálogo de la fixture, sin leer datos comerciales. Son la línea base anterior a las correcciones documentadas en esta auditoría.

## Revisión de dependencias multivaluadas por contexto

| Contexto | Hechos con ciclos independientes o restricciones de reconstrucción |
| --- | --- |
| BC-01 · Acceso | Asignaciones de roles a membresías, capacidades del rol y excepciones directas se registran por separado. El alcance de la membresía y del rol se materializa en la asignación. |
| BC-02 · Clientes y compradores | Contactos, direcciones, relaciones Buyer y su historial tienen relaciones propias. Un contacto y una dirección pueden cambiar con independencia. El alcance repetido de la relación Buyer se verifica contra la cuenta. |
| BC-03 · Catálogo | Medios, artículos de lista y SKU participantes en promociones tienen relaciones propias. Familia, variante y SKU mantienen su vínculo explícito. Los precios base y los términos comerciales tienen granos diferentes. |
| BC-04 · Compromiso comercial | Líneas de borrador, solicitud, compromiso y pedido dependen de su raíz. Las líneas de una solicitud y sus propuestas de cambio se registran en relaciones distintas. El precio aceptado es evidencia del momento comercial. |
| BC-05 · Inventario | Posición, movimientos, políticas, backing y asignación conservan sus propios granos. Backing por almacén/SKU y asignación física por lote son hechos distintos. La ubicación determina parte del alcance duplicado del lote físico. |
| BC-06 · Entrega | Asignaciones, intentos, resultados por cantidad, evidencia térmica y anexos POD conservan su propia identidad. El intento determina la entrega y esta determina su alcance. Los enlaces de recibo/token preservan la integridad de ese par. |
| BC-07 · Crédito | Reservas, aplicaciones, ajustes y asientos tienen relaciones propias. La aplicación conecta una cuenta por cobrar y un pago con un importe, que es un hecho conjunto. |
| BC-08 · Pagos | Intentos, eventos, reembolsos, correcciones y casos de conciliación se registran por separado. El payload del proveedor es evidencia histórica con interpretación controlada. |
| BC-09 · Documentos | Líneas congeladas, revisiones y referencias a objetos conservan sus propios granos. La serie determina el alcance copiado a la emisión. |
| BC-10 · Notificaciones | Destinatarios, preferencias, suscripciones e intentos tienen ciclos independientes. La plantilla aporta el alcance copiado al registro de la notificación. |
| BC-11 · Trazabilidad | El hecho y las referencias de evidencia viven en relaciones distintas. Las referencias conservan clase y origen. |
| Infraestructura técnica | Outbox, inbox, claves de idempotencia, leases y auditoría tienen contratos separados de vigencia y reconstrucción. Se retienen identidad de mensaje y contexto para repetición y verificación. |

## Hallazgos prioritarios y condiciones de remediación

| Hallazgo | Evidencia | Prueba de conservación antes de migrar |
| --- | --- | --- |
| Asignaciones de roles | En TARGET, membresía y rol determinan el Workspace. En la base central, la membresía determina el Workspace y este determina el Tenant en la asignación física. | La unión de asignaciones por membresía y rol con sus raíces debe recuperar el mismo alcance. Rechazar roles de otro Workspace y comprobar paridad de autorización y RLS. |
| Inventario y devoluciones | En la base comercial, la zona determina almacén y alcance del lote. En V51, la asignación determina Tenant y Workspace de la expectativa de devolución. | Probar que un lote o expectativa conserva su identidad y custodia. Rechazar alcance incompatible para zona, asignación y recepción sin introducir acceso cruzado por el pool. |
| Ejecución y evidencia | En TARGET, el intento determina la entrega en el token y recibo Buyer. La entrega determina el alcance de ambos. | Probar unión sin pérdida en datos válidos, unicidad de token y recibo, preservación de snapshots y denegación cuando se combinan identificadores de intentos, entregas o relaciones Buyer diferentes. |
| Catálogo y documentos | En TARGET, lista y SKU determinan alcance en artículos de lista. La serie determina el alcance de una emisión documental. | Probar misma política de precio, numeración y visibilidad. Mantener snapshots inmutables al comparar el resultado antes y después. |

La descomposición por una dependencia `X → S` puede recuperar la información mediante la unión de la relación que conserva el hecho con la proyección identificada por `X`, siempre que se preserve la integridad del enlace. La aceptación para V1 exige mantener las restricciones de RLS, las garantías de concurrencia y las migraciones históricas. La opción física para el alcance debe quedar ratificada antes de certificar 4FN estricta. Toda corrección se prueba sobre una base desechable con escrituras y denegaciones equivalentes.

## Cambios comprobados en la base central

V204 conserva la asignación física `tenant_management.membership_role` con clave
`(membership_id, role_id)` y sus metadatos de actor y fecha. El alcance se
reconstruye desde la membresía y se verifica mediante RLS forzado. Los roles
personalizados requieren alcance compatible. Los roles reservados y las
plantillas globales conservan las reglas de la implementación vigente.
La proyección privada de Company Owner tiene claves únicas de Workspace y
membresía, con unicidad por Tenant a través de la relación 1:1 entre Tenant
y Workspace. La vista invocadora conserva las consultas SQL de asignaciones.

La prueba de actualización desde V203 reconstruyó las filas con los mismos
metadatos y comparó los permisos efectivos y las versiones de autorización en
dos tenants. La base rechazó accesos sin alcance, asignaciones cruzadas y una
segunda reclamación concurrente de Company Owner. Una asignación histórica
fuera de alcance abortó la migración. La prueba corrigió el dato sintético y
confirmó que Flyway completó el reintento. La auditoría conserva los recuentos del TARGET original como línea base; el inventario actual documenta el TARGET normalizado.

## Cambios comprobados en el esquema comercial

| Migración | Relación y clave después del cambio | Evidencia en PostgreSQL desechable |
| --- | --- | --- |
| V52 | `warehouse.delivery_return_expectation` usa `(attempt_id, sku_id)` y guarda la cantidad esperada. Alcance, asignación y snapshot del número de pedido viven en `warehouse.delivery_return_attempt`, con clave `attempt_id`. | La unión reconstruyó todas las expectativas de V51 y conservó las recepciones. Un intento con dos números de pedido incompatibles abortó la migración y restituyó el esquema y FORCE RLS. El rol de runtime quedó sin acceso fuera del alcance; la FK de recepción denegó enlazar un intento de otro Workspace. |
| V53 | `catalog_management.product_family_image` obtiene el alcance de la familia. Conserva `(family_id, id)` y las claves por posición y digest de comando dentro de la familia. | La unión reconstruyó el alcance, los bytes, el orden y los registros de retirada de V51. La política de la familia denegó lectura e inserción fuera del alcance. |
| V54 | `warehouse.inventory_lot_record` conserva `id`, zona, existencias, reservas, versión y evidencia de recepción. Recupera almacén y alcance desde la zona. `warehouse.inventory_lot_batch_key` mantiene la clave por lote y las dos claves de lote por almacén, una para SKU y otra para código de catálogo. | El ensayo comparó las filas antes y después de Flyway, con stock y reservas existentes. Las pruebas comprobaron bloqueo de fila, actualización por versión, recepción, transferencias y aislamiento. Las referencias conservan su FK por ID y comprueban alcance y ubicación al escribir. En dos bases físicas, el worker liberó únicamente las reservas del tenant seleccionado y conservó el stock físico de ambos. |
| V55 | `logistics.delivery_handoff_token_record` obtiene la entrega y su alcance del intento activo o final. `logistics.delivery_handoff_command` conserva la unicidad de emisión por Workspace, emisor y clave. `logistics.buyer_receipt_record` conserva un recibo por intento final y obtiene la cuenta desde el token. | La migración V54 a V55 reconstruyó los tokens, los recibos con cantidades históricas y los enlaces a POD sellados. Se rechazaron tokens, membresías y recibos fuera de alcance. En dos bases físicas, expirar un token de un tenant conservó el token activo y el recibo del otro. |
| V56 | `catalog_management.price_list_item_record` y `catalog_management.promotion_sku_record` obtienen el alcance de la lista o promoción propietaria. Conservan precio, moneda, vigencia y SKU. | La migración valida la compatibilidad de alcance de la lista o promoción con el SKU y aplica RLS desde la raíz. El ensayo de V55 a V57 comparó las listas, precios con cuatro decimales, moneda, vigencia y asociaciones de dos Workspaces. La política denegó lecturas sin alcance o con Tenant incorrecto y la validación rechazó SKU ajenos. El conjunto inicial de catálogo, ventas, documentos, arquitectura y aislamiento superó 108 pruebas. |
| V57 | `business_documents.business_document_record` deriva Tenant del ancla de Workspace. Conserva el número existente, la versión y los enlaces a cliente, objeto privado, reemplazo y solicitud de generación. | Las claves nativas mantienen las referencias dentro del Workspace. Las pruebas de generación, reemplazo, autorización y aislamiento comprueban el contrato de documentos. Los workers de pagos y generación conservan sus permisos por columna. Las filas históricas de documentos, solicitudes y metadatos de objetos coincidieron antes y después de Flyway. Las referencias cruzadas a otro Workspace fueron rechazadas; el ensayo histórico final y la propiedad SQL superaron seis pruebas. |
| V58 | `catalog_management.product_variant_record` deriva el alcance de ProductFamily; `product_variant_code_key` conserva la unicidad de código por Workspace. | El ensayo histórico conservó los SKU asociados, sus variantes, códigos y versiones. Se rechazó un SKU de otra familia y un código duplicado o fuera de alcance. |
| V59 | `warehouse.inventory_backing_line_record` obtiene el alcance del respaldo; `inventory_backing_position_record` lo obtiene de la línea. | Se conservaron cantidades solicitadas, respaldadas y ubicadas. Las claves y las políticas denegaron referencias cruzadas a SKU y almacenes. Los casos de wallet, catálogo, solicitudes y resolución de lotes pasaron. |
| V60 | `catalog_management.sku_price_record` obtiene su alcance del SKU. | El ensayo conservó precio con cuatro decimales, moneda, vigencia, cancelación, versión y metadatos históricos. PostgreSQL rechazó vigencias solapadas y escrituras de otro Workspace. |
| V61 | `catalog_management.promotion_category_record`, `promotion_product_record`, `promotion_client_account_record` y `promotion_rule_record` obtienen alcance de Promotion. | La migración reconstruyó las categorías, productos, clientes y reglas históricas. Se denegaron referencias y consultas fuera de alcance. El conjunto final de catálogo y aprovisionamiento superó 56 pruebas. |

| V62 | Siete registros de eventos e historiales derivan su alcance de la solicitud de compra, orden, asignación, despacho, fulfillment, transferencia o carga propietaria. | Se preservaron eventos históricos, secuencias e idempotencia. Pasaron 74 pruebas de migración, aprovisionamiento, ventas, inventario, entrega, reversión transaccional y propiedad SQL. |

| V63 | `logistics.delivery_attempt_line_record`, `continuation_delivery_line_record` y `delivery_event_record` derivan el alcance de su propietario. | El ensayo histórico reconstruyó cantidades intentadas y recibidas, continuaciones, referencias de fulfillment y eventos. Las claves e inserciones rechazaron vínculos cruzados y duplicación de ítems. Superó 76 pruebas de migración, arquitectura, operaciones móviles, entrega y MinIO. |

| V64 | `payments.payment_attempt_record` y `payment_event_record` derivan el alcance de Payment. | Se conservaron los intentos y los eventos históricos. Las claves mantienen la secuencia por pago y la idempotencia de los eventos. Se verificaron los permisos restringidos del worker, el rechazo de accesos cruzados, la concurrencia y la emisión de recibos. Pasaron 51 pruebas. |

| V65 (candidata publicada) | `notifications.push_delivery_claim_record` y `push_delivery_attempt_record` derivan el alcance de la suscripción. | El ensayo histórico conservó las reclamaciones e intentos, las claves por suscripción, evento y secuencia, la deduplicación y los permisos restringidos del worker. Pasaron 53 pruebas de migración, permisos, propiedad SQL, reintentos concurrentes, dead letter, registro push móvil y aprovisionamiento. |

| V66 (candidata publicada) | `catalog_management.product_price_record` deriva el alcance de Product. | El ensayo histórico comparó precios vigentes y cancelados, moneda, vigencias, fuente y versión. PostgreSQL rechazó solapamientos y vínculos cruzados y conservó la cancelación y sustitución de precios. Pasaron 64 pruebas de catálogo, concurrencia, migración, propiedad SQL y aprovisionamiento. |

| V67 (candidata publicada) | `catalog_management.product_asset_reference_record` deriva el alcance de Product. | Se preservaron rutas, nombres, texto alternativo y orden. Se rechazó una ruta duplicada por producto y una inscripción fuera del Workspace. Tras corregir la validación de la FK en la transacción, pasaron las integraciones históricas y de aprovisionamiento. El conjunto de 65 pruebas dirigidas también cubrió importación, catálogo y concurrencia. |

| V68 (candidata publicada) | `sales.commercial_commitment_line_record` deriva el alcance del compromiso comercial. | Se reconstruyeron cantidades, precios, monedas y referencias históricas. PostgreSQL rechazó SKU y compromisos fuera de alcance y duplicados por compromiso y SKU. Pasaron 55 pruebas de aprovisionamiento, propiedad SQL, venta y solicitudes de compra. |

| V69 (candidata publicada) | `sales.manual_sales_order_draft_line_record` y `purchase_request_draft_line_record` derivan el alcance del borrador propietario. | Se conservaron cantidades, precios base y efectivos, descuentos, promociones, moneda, disponibilidad y demás snapshots; se denegaron enlaces cruzados a familias y SKU. Pasaron 57 pruebas de borradores, conversión, migración y propiedad SQL; 27 verificaciones adicionales de aprovisionamiento, notificaciones, catálogo y permisos pasaron sobre el mismo conjunto V69. |

El linaje comercial actual utiliza `document_number` y versionado por sujeto, tipo y formato. La serie fiscal `document_number_series` que aparece en TARGET sigue siendo un diseño pendiente. La variante y sus códigos ya se normalizaron en V58 y la pertenencia a la familia conserva integridad. El alcance duplicado en la raíz SKU y las dependencias restantes mantienen abierta la certificación estricta del modelo.

## Revisión posterior a las migraciones de la candidata

En la base central desechable V204, se observaron 223 relaciones físicas,
160 con al menos una dependencia funcional demostrada y 314 dependencias
distintas. Las asignaciones y la protección de Company Owner quedaron
fuera de ese conjunto.

En una base comercial desechable que alcanzó V64, la auditoría reproducible
de PostgreSQL encontró 190 relaciones físicas, 132 con al menos una
dependencia funcional demostrada y 228 dependencias distintas. La consulta
de catálogo verificó también que las 29 relaciones normalizadas seleccionadas
carecen de tales dependencias. El [SQL de auditoría de API](https://github.com/nexa-suite/api/blob/main/ops/database/audit-normalization.sql)
permite repetir el análisis sin leer filas comerciales. La medición anterior
de 187 relaciones y 286 dependencias corresponde al corte histórico previo.
En la candidata V65 se observaron nuevamente 190 relaciones comerciales,
130 con dependencias funcionales demostradas y 224 dependencias distintas.
Las dos relaciones push normalizadas pasaron la consulta de catálogo, junto
con las 29 relaciones seleccionadas anteriormente.
En la candidata V66, las 190 relaciones comerciales incluyen 129
con dependencias funcionales demostradas y 223 dependencias distintas.
V67 conserva 190 relaciones comerciales; 128 tienen dependencias funcionales
demostradas y se contabilizan 222 dependencias distintas.
En V68 se observaron 190 relaciones comerciales, 127 con dependencias
funcionales demostradas y 219 dependencias distintas.
En V69 se observaron 190 relaciones comerciales, 125 con dependencias
funcionales demostradas y 214 dependencias distintas.
Esta medición no certifica todas las dependencias de dominio.

### Inventario físico pendiente por esquema

La consulta de catálogo permite identificar las relaciones y cada determinante
pendiente. El corte V204/V64 se distribuye así; las celdas cuentan las relaciones
con hallazgos, seguidas del número de dependencias demostradas.

| Esquema | Central V204 | Comercial V64 |
| --- | ---: | ---: |
| `audit` | 1 / 1 | 1 / 1 |
| `business_documents` | 3 / 4 | 2 / 2 |
| `catalog_management` | 20 / 31 | 12 / 17 |
| `iam` | 2 / 2 | 0 / 0 |
| `integration` | 3 / 3 | 3 / 3 |
| `logistics` | 53 / 107 | 45 / 86 |
| `nexa_platform` | 0 / 0 | 1 / 1 |
| `notifications` | 5 / 9 | 5 / 7 |
| `payments` | 17 / 31 | 21 / 35 |
| `reference_data` | 0 / 0 | 1 / 1 |
| `sales` | 20 / 38 | 21 / 36 |
| `tenant_management` | 13 / 25 | 0 / 0 |
| `warehouse` | 23 / 63 | 20 / 39 |
| Total | 160 / 314 | 132 / 228 |

Los esquemas centrales incluyen las relaciones de compatibilidad comercial.
La revisión de esas relaciones debe conservar su información histórica.

El ensayo adicional de nueve pruebas confirmó también el aprovisionamiento
integral, la propiedad SQL, la actualización de membresías y la recuperación
del alcance después de la corrección de V54. La corrección de V54 fue
autorizada por el propietario para la candidata y conserva el control
FORCE RLS al finalizar la transacción. Las migraciones no se ejecutaron
sobre ningún tenant persistente.

Los próximos cambios físicos deben preservar la identidad y las claves de
los vínculos Buyer, pedidos y entregas, las restricciones de pagos y las
políticas y permisos de los workers. La propagación repetida del alcance en
las tablas técnicas, idempotencia y evidencia histórica requiere comprobar
cada determinante antes de descomponerlo. Los recuentos actuales impiden
declarar 4FN estricta para la suite.

La cabecera y la recepción de devoluciones conservan columnas de alcance para las claves foráneas compuestas de custodia y la política directa. La revisión mantiene abiertos esos determinantes, las demás relaciones físicas y los hallazgos del modelo TARGET. Estas migraciones cambian el esquema comercial AS-IS.

## Normalización del TARGET lógico

El DDL de 103 relaciones se cargó completo en PostgreSQL 18.4 desechable.
La auditoría de claves no anulables y FK validadas devolvió cero hallazgos.
Las nuevas relaciones de clave de numeración documental y comando de
entrega conservan las unicidades originales. Las validaciones de identidad,
ámbito, cantidades, vigencia y deduplicación del modelo se ejecutan sobre
datos sintéticos en el verificador TARGET.

El modelo conserva las raíces de agregado y las autoridades de cada BC. La
revisión de la dependencia de dominio `Workspace → Tenant` detectó 22 raíces
comerciales que almacenaban ambos identificadores obligatorios. Esa
dependencia de dominio quedaba fuera de la consulta inicial de FK. El TARGET conserva el
Workspace en esas raíces, deriva Tenant de la relación autoritativa de BC-01
y comprueba por catálogo que la duplicación obligatoria no reaparezca.
La unicidad por Tenant se mantiene por Workspace bajo la cardinalidad 1:1 de V1.
Seis relaciones técnicas y de trazabilidad que admitían Workspace opcional
conservan ahora Tenant y `scope_kind`, con reconstrucción de Workspace cuando
corresponde y comprobaciones que rechazan alcance de sistema implícito o
alcance comercial sin Tenant. La auditoría ampliada a FK anulables identificó cuatro dependencias
condicionales adicionales. Las asociaciones `sku_variant_assignment`,
`customer_terms_price_list`, `commercial_commitment_purchase_request` y
`notification_template_binding` conservan la relación opcional sin copiar el
alcance ni la familia del otro agregado. Se comprobaron sus enlaces nativos,
la denegación de combinaciones cruzadas y el origen obligatorio de compromiso.
La consulta ampliada de claves foráneas devolvió cero hallazgos.
Las relaciones dependientes obtienen scope por su raíz y la integridad
entre raíces se verifica por claves nativas y comprobaciones de scope.
Los snapshots históricos conservan los atributos que documentan un hecho
del momento y no hay certificación de 4FN para las dependencias de dominio
que no se expresan mediante las claves revisadas.

## Inventario de claves y dependencias TARGET

| Propietario | Relación TARGET | Claves mínimas declaradas | Dependencias de alcance demostradas |
| --- | --- | --- | --- |
| BC-01 | `capability_definition` | `capability_id` / `code` | — |
| BC-01 | `company_onboarding_request` | `request_id` | — |
| BC-01 | `human_identity` | `human_identity_id` / `normalized_email` | — |
| BC-01 | `membership_capability_override` | `override_id` / `capability_id, membership_id` | — |
| BC-01 | `membership_role` | `assignment_id` / `membership_id, role_id` | — |
| BC-01 | `role_capability` | `role_capability_id` / `capability_id, role_id` | — |
| BC-01 | `role_definition` | `role_id` / `code, workspace_id` | — |
| BC-01 | `tenant` | `slug` / `tenant_id` | — |
| BC-01 | `workforce_membership` | `membership_id` / `human_identity_id, workspace_id` | — |
| BC-01 | `workspace` | `tenant_id` / `workspace_id` | — |
| BC-02 | `buyer_relationship` | `relationship_id` / `customer_account_id, human_identity_id` | — |
| BC-02 | `buyer_relationship_history` | `history_id` | — |
| BC-02 | `customer_account` | `customer_account_id` | — |
| BC-02 | `customer_address` | `address_id` | — |
| BC-02 | `customer_contact` | `contact_id` / `customer_account_id, human_identity_id, role` | — |
| BC-03 | `base_price` | `base_price_id` | — |
| BC-03 | `catalog_media` | `media_id` | — |
| BC-03 | `customer_terms` | `terms_id` | — |
| BC-03 | `price_list` | `price_list_id` / `code, workspace_id` | — |
| BC-03 | `price_list_item` | `item_id` / `price_list_id, sku_id` | — |
| BC-03 | `product` | `product_id` / `code, workspace_id` | — |
| BC-03 | `product_family` | `product_family_id` / `family_code, workspace_id` | — |
| BC-03 | `product_variant` | `variant_id` / `code, product_family_id` | — |
| BC-03 | `promotion` | `promotion_id` / `code, workspace_id` | — |
| BC-03 | `promotion_sku` | `promotion_sku_id` / `promotion_id, sku_id` | — |
| BC-03 | `sku` | `sku_id` / `code, product_id` | — |
| BC-03 | `sku_variant_assignment` | `sku_id` | — |
| BC-03 | `customer_terms_price_list` | `terms_id` | — |
| BC-04 | `commercial_commitment` | `commitment_id` | — |
| BC-04 | `commercial_commitment_purchase_request` | `commitment_id` / `purchase_request_id` | — |
| BC-04 | `commercial_commitment_line` | `line_id` / `commitment_id, sku_id` | — |
| BC-04 | `commitment_owner_transfer` | `transfer_id` | — |
| BC-04 | `material_change_proposal` | `proposal_id` | — |
| BC-04 | `purchase_request` | `purchase_request_id` | — |
| BC-04 | `purchase_request_line` | `line_id` / `purchase_request_id, sku_id` | — |
| BC-04 | `request_draft` | `draft_id` | — |
| BC-04 | `request_draft_line` | `line_id` / `draft_id, sku_id` | — |
| BC-04 | `sales_commitment_adjustment` | `adjustment_id` | — |
| BC-04 | `sales_order` | `commitment_id` / `sales_order_id` | — |
| BC-04 | `sales_order_line` | `line_id` / `sales_order_id, sku_id` | — |
| BC-05 | `inventory_adjustment` | `adjustment_id` | — |
| BC-05 | `inventory_backing` | `backing_id` / `commercial_commitment_id` | — |
| BC-05 | `inventory_backing_line` | `line_id` / `backing_id, sku_id, warehouse_id` | — |
| BC-05 | `inventory_lot` | `lot_id` / `lot_code, warehouse_id` | — |
| BC-05 | `inventory_movement` | `movement_id` | — |
| BC-05 | `inventory_position` | `position_id` / `sku_id, warehouse_id` | — |
| BC-05 | `lot_disposition` | `disposition_id` | — |
| BC-05 | `physical_allocation` | `allocation_id` | — |
| BC-05 | `physical_allocation_line` | `line_id` / `allocation_id, lot_id` | — |
| BC-05 | `safety_stock_policy` | `policy_id` / `sku_id, valid_from, warehouse_id` | — |
| BC-05 | `warehouse` | `warehouse_id` / `code, workspace_id` | — |
| BC-05 | `warehouse_transfer` | `transfer_id` | — |
| BC-05 | `warehouse_transfer_line` | `line_id` / `sku_id, transfer_id` | — |
| BC-06 | `buyer_receipt_fact` | `buyer_receipt_fact_id` / `delivery_attempt_id` / `handoff_token_id` / `buyer_relationship_id, idempotency_key` | — |
| BC-06 | `continuation_delivery` | `child_delivery_id` / `continuation_id` / `parent_delivery_id` / `idempotency_key, workspace_id` | — |
| BC-06 | `delivery` | `delivery_id` | — |
| BC-06 | `delivery_assignment` | `assignment_id` | — |
| BC-06 | `delivery_attempt` | `attempt_id` / `attempt_number, delivery_id` | — |
| BC-06 | `delivery_attempt_line` | `line_id` / `attempt_id, fulfillment_line_id` | — |
| BC-06 | `delivery_handoff_command` | `delivery_handoff_token_id` / `idempotency_key, issuer_operator_id, workspace_id` | — |
| BC-06 | `delivery_handoff_token` | `delivery_handoff_token_id` | — |
| BC-06 | `delivery_quantity_outcome` | `outcome_id` / `attempt_id, sku_id` | — |
| BC-06 | `fulfillment` | `fulfillment_id` | — |
| BC-06 | `fulfillment_line` | `line_id` / `fulfillment_id, sku_id` | — |
| BC-06 | `picking_discrepancy` | `discrepancy_id` | — |
| BC-06 | `picking_result` | `picking_result_id` | — |
| BC-06 | `proof_of_delivery` | `delivery_id` / `pod_id` | — |
| BC-06 | `proof_of_delivery_addendum` | `addendum_id` | — |
| BC-06 | `temperature_evidence` | `evidence_id` / `captured_at, delivery_id, source` | — |
| BC-06 | `temperature_excursion` | `excursion_id` | — |
| BC-07 | `credit_account` | `credit_account_id` / `customer_account_id, workspace_id` | — |
| BC-07 | `credit_reservation` | `reservation_id` / `commercial_commitment_id, credit_account_id` | — |
| BC-07 | `financial_adjustment` | `adjustment_id` | — |
| BC-07 | `financial_ledger_entry` | `entry_id` | — |
| BC-07 | `receivable` | `receivable_id` / `sales_order_id, workspace_id` | — |
| BC-07 | `receivable_application` | `application_id` / `payment_id, receivable_id` | — |
| BC-08 | `payment` | `payment_id` | — |
| BC-08 | `payment_attempt` | `attempt_id` | — |
| BC-08 | `payment_correction` | `correction_id` | — |
| BC-08 | `payment_provider_event` | `event_id` / `provider_code, provider_event_id` | — |
| BC-08 | `payment_reconciliation_case` | `case_id` | — |
| BC-08 | `payment_refund` | `refund_id` | — |
| BC-09 | `business_document` | `document_id` | — |
| BC-09 | `business_document_number_key` | `document_id` / `document_number, document_type, workspace_id` | — |
| BC-09 | `document_generation_request` | `generation_request_id` | — |
| BC-09 | `document_number_series` | `series_id` / `document_type, series_code, workspace_id` | — |
| BC-09 | `document_revision` | `revision_id` / `document_id, revision_number` / `document_id, snapshot_hash` | — |
| BC-09 | `document_snapshot_line` | `line_id` | — |
| BC-09 | `object_storage_reference` | `object_key` / `object_reference_id` / `content_hash, document_id` | — |
| BC-10 | `notification` | `notification_id` | — |
| BC-10 | `notification_template_binding` | `notification_id` | — |
| BC-10 | `notification_attempt` | `attempt_id` | — |
| BC-10 | `notification_preference` | `preference_id` / `channel, event_type, recipient_key, workspace_id` | — |
| BC-10 | `notification_recipient` | `recipient_id` / `notification_id, recipient_key` | — |
| BC-10 | `notification_template` | `template_id` / `channel, event_type, version, workspace_id` | — |
| BC-10 | `push_subscription` | `push_subscription_id` / `installation_id, recipient_key, workspace_id` | — |
| BC-11 | `business_traceability_record` | `traceability_id` / `event_id, tenant_id` | — |
| BC-11 | `traceability_evidence_reference` | `evidence_reference_id` | — |
| Técnico | `idempotency_record` | `idempotency_id` / `idempotency_key, operation_name, scope_key` | — |
| Técnico | `inbox_deduplication` | `inbox_id` / `consumer_name, message_id` | — |
| Técnico | `outbox_event` | `outbox_event_id` | — |
| Técnico | `security_audit_event` | `security_audit_event_id` | — |
| Técnico | `worker_lease` | `lease_id` / `item_id, queue_name` | — |
