---
status: planned
maturity: DRAFT
scope: cross-cutting
owner: product
last-reviewed: 2026-12-01
---

# Operación por tenant

Nexa acompaña a la empresa desde la incorporación hasta el cobro y la recepción
del pedido. Cada empresa activa las herramientas que necesita y las asigna a
las personas que las usarán. Todas operan sobre el mismo producto y una sola
versión de software. Cada tenant dispone de su propio entorno de datos.

Este documento recoge la dirección del propietario del 1 de diciembre de 2026.
La matriz describe el **TARGET** de superficies y responsabilidades. Las
reglas de delegación, activación de módulos y evolución operativa detallan el
diseño propuesto. Las capacidades actuales están en el
[inventario AS-IS](../../04-delivery/as-is/inventario-web-mobile.md).
Para políticas vigentes, consultar [decisiones aceptadas](current-decisions.md)
y los [contratos funcionales](functional-contracts/README.md).

## Superficies y responsabilidades

| Alcance | Experiencia web | Trabajo principal | Experiencia móvil prioritaria |
| --- | --- | --- | --- |
| Nexa | Nexa Operations | Salud y aprovisionamiento de empresas, incidencias, comunicaciones de servicio y soporte temporal controlado. Analítica agregada de producto y operación. | · |
| Tenant | Nexa Generic · Tenant Admin (TA) | Configuración técnica guiada, invitaciones del equipo, roles, seguridad, herramientas y accesos operativos. | · |
| Tenant | Company Owner (CO) | Organizar el workspace, gobernar equipo y políticas, impulsar altas de personal, crear productos, revisar cuentas estratégicas y decidir el acceso de soporte. | · |
| Tenant | Business Operations Manager (BOM) | Supervisar Sales y sus cuentas asignadas, atender clientes, dar seguimiento a crédito, gestionar promociones y dar de alta SKU autorizados. | · |
| Tenant | Sales | Ver catálogo, atender y conversar con cuentas asignadas, consultar su crédito, registrar pedidos y seguir sus resultados comerciales. | Clientes asignados, catálogo, pedidos, crédito de consulta y conversación. |
| Tenant | Warehouse | Recibir mercancía, registrar lotes y fechas, ajustar stock con motivo y preparar pedidos para despacho. | Recepción, lote, evidencia, conteo y preparación en piso. |
| Tenant | Dispatch | Coordinar con almacén, confirmar salidas, asignar conductores y seguir entregas e incidencias, incluidas las de cuentas estratégicas. | · |
| Tenant | Buyer | Catálogo B2B del proveedor, búsqueda, solicitudes, pedidos, compras, direcciones, documentos, crédito/pagos autorizados, chat y seguimiento de entrega propia. | Catálogo, listas, solicitudes, pedidos, chat, ubicación y validación de recepción. |
| Tenant | · | Driver recibe las asignaciones de Dispatch. | Paradas asignadas, carga y dirección, GPS durante entrega, resultado y validación con Buyer. |

Nexa Generic es el estado inicial configurable de un tenant nuevo. Usa los
mismos módulos de Platform al concluir la configuración. Nexa Operations es
el nombre de producto para la consola interna de Nexa. Operations Mobile
identifica la app de trabajo de campo. Buyer puede cambiar de proveedor entre
sus relaciones autorizadas. Cada catálogo, saldo, pedido y conversación
pertenece al proveedor seleccionado.

## Configuración y gobierno

1. **Configuración guiada.** TA elige un preset inicial y revisa accesos y
   herramientas. Company Owner configura marca, perfil legal y preferencias
   regionales de la empresa. La vista previa enseña la navegación
   resultante para cada rol. Los datos operativos de la empresa empiezan vacíos.
2. **Habilitación.** El API calcula acceso efectivo como intersección de
   disponibilidad del producto, módulos habilitados, capacidad de la
   membresía activa y reglas sobre el recurso. El equipo puede ocultar un
   acceso rápido sin deshabilitar su herramienta. Ambos cambios tienen
   controles y consecuencias explícitos.
3. **Roles delegables.** Partir de plantillas como Sales, Warehouse o Dispatch.
   Una empresa pequeña puede combinar herramientas en un rol personalizado.
   Administrar roles exige una capacidad independiente para asignarlos y un
   límite de permisos delegables definido por el servidor. La aprobación de
   un cambio sensible puede requerir una segunda persona. Platform presenta
   al CO las invitaciones de Sales, Warehouse, Dispatch y Driver cuando cuenta
   con permiso de invitación. Los roles reservados y la administración de
   membresías se mantienen en la experiencia de TA. El API verifica la
   asignación permitida al enviar la invitación.
4. **Equipos y cuentas.** CO asigna, reasigna o retira la relación entre Sales
   y BOM en el workspace, con registro de auditoría. Las asignaciones
   supervisor–Sales y Sales–cliente tienen vigencia. BOM solo puede ver las cuentas a su
   cargo y Sales las suyas. Consultar o gestionar crédito exige los permisos
   específicos de BC-07. La gestión de promociones y la edición de catálogo
   tienen permisos separados. Ver una cuenta estratégica en Dispatch concede
   datos de entrega, según el envío y el alcance de su trabajo.
5. **Cambio seguro.** Si se deshabilita la creación en un módulo con
   obligaciones abiertas, sus responsables conservan el acceso necesario
   para consultarlas y resolverlas, sujeto a sus permisos. El API rechaza
   cambios que rompan dependencias, privilegios reservados o dejen al tenant
   sin administración. Las bajas revocan sesiones y acceso y conservan la
   atribución histórica de las operaciones.

Una plantilla sugiere un conjunto de funciones. La membresía y las relaciones
del recurso determinan qué acción puede ejecutar cada persona. Identidad,
autorización, auditoría y resolución de obligaciones vigentes forman el
núcleo de operación. Las decisiones comerciales de planes y la estrategia
de aprobación de privilegios siguen su propio registro.

## Casos de uso

| Caso | Inicio y resultado verificable | Excepción |
| --- | --- | --- |
| CU-TEN-01 · Configurar el tenant | TA entra después del aprovisionamiento, prepara accesos y publica herramientas válidas. CO configura la identidad de empresa. Los clientes consultan la configuración vigente. | Si el cambio deja un pedido sin vía de resolución, el servidor lo rechaza e indica la dependencia. |
| CU-TEN-02 · Incorporar a una persona | TA introduce correo, nombre y rol permitido. La persona acepta un enlace de un solo uso y entra con su identidad Nexa. | Un enlace vencido, revocado o de otra invitación no crea membresía. Una identidad existente prueba su contraseña. |
| CU-TEN-03 · Delegar responsabilidad | TA previsualiza el rol personalizado, asigna permisos delegables y consulta su auditoría. | Recursos reservados y aumentos fuera de su delegación se rechazan. |
| CU-TEN-04 · Venta a recepción | Buyer o Sales inicia la compra. Se revisan condiciones, Warehouse prepara, Dispatch asigna, Driver registra intento y Buyer valida recepción. Cada rol ve su parte. | Faltantes, discrepancias, cobros pendientes y entregas parciales conservan la obligación abierta. |
| CU-TEN-05 · Retomar trabajo móvil | Persona edita, vuelve atrás o pierde conexión y reabre el borrador del mismo contexto. Confirma el envío al restablecer acceso y conexión. | Cambiar de cuenta o espacio oculta datos previos. Los conflictos muestran el estado vigente y los campos que requieren nueva revisión. |
| CU-TEN-06 · Atender incidencia | Nexa consulta señales agregadas y abre una incidencia. Cuando necesita leer datos de un cliente, sigue el proceso de consentimiento y aprobación independiente. | El vencimiento o la revocación corta el acceso temporal. |
| CU-TEN-07 · Bajar un usuario | TA desactiva la membresía, comprueba responsables pendientes y reasigna lo necesario. | Impedir quitar la última administración operativa. Las referencias de auditoría se preservan. |

## Requisitos funcionales

| ID | Resultado |
| --- | --- |
| RF-TEN-01 | Ofrecer preset inicial editable, marca y activación por herramienta con vista previa por rol. |
| RF-TEN-02 | Invitar, reenviar, revocar, aceptar y consultar el estado de alta con permisos y trazabilidad. |
| RF-TEN-03 | Definir roles, asignarlos y ver el impacto de sus permisos por persona y módulo. |
| RF-TEN-04 | Delimitar ventas, crédito, conversaciones y entregas por membresía, cliente, equipo y asignación. |
| RF-TEN-05 | Conservar fecha, zona horaria, lote, cantidades y causa en recepciones, ajustes, traspasos y entregas. |
| RF-TEN-06 | Mantener historial de navegación y restaurar borradores seleccionados en Flutter. Siempre ofrecer una forma de volver. Usar «Más» para destinos secundarios del rol cuando haga falta. |
| RF-TEN-07 | Comunicar los cambios de pedido, cobro, almacén y entrega a sus destinatarios autorizados. Mostrar confirmación y actualización de datos por separado. |
| RF-TEN-08 | Consolidar estados de aprovisionamiento, salud y soporte para Nexa con auditoría y sin acceso comercial permanente. |
| RF-TEN-09 | Separar alta, suspensión y baja operativa. Mostrar impacto sobre responsables, asignaciones y sesiones activas. |

## Requisitos no funcionales

| ID | Criterio de aceptación |
| --- | --- |
| RNF-TEN-01 · Aislamiento | Pruebas con dos tenants impiden lecturas, escrituras, notificaciones y restauración de borradores fuera del alcance. Los comandos deniegan permisos o configuración ausente. |
| RNF-TEN-02 · Fluidez | Medir 100 sesiones concurrentes con mezcla de roles y dos tenants. Registrar p50/p95/p99, errores, saturación de pool y retraso de eventos. Umbrales y baseline siguen el [contrato de fiabilidad](../../04-delivery/reliability/runtime-reliability-target.md). |
| RNF-TEN-03 · Interacción móvil | Acciones frecuentes a un toque desde el módulo, controles de 48 dp como mínimo, escalado de texto y lector de pantalla. Validar gesto Atrás, botón visible, pérdida de red y reinicio. |
| RNF-TEN-04 · Integridad | Los reintentos tras una respuesta perdida producen un solo efecto comercial. Las versiones obsoletas piden revisión. Estados pendientes y confirmados deben distinguirse en cada superficie. |
| RNF-TEN-05 · Recuperación | Ensayar restauración de un tenant en un destino aislado, con secretos y binding verificados. Registrar RPO y RTO observados antes de prometer tiempos de recuperación. |
| RNF-TEN-06 · Privacidad | Limitar conservación de borradores y GPS. Omitir datos personales y secretos de alertas, métricas y exportaciones internas. Los accesos de soporte se auditan y vencen. |

## Historias de usuario

| Historia | Criterios mínimos |
| --- | --- |
| HU-TEN-01 · Como TA, quiero habilitar el conjunto de herramientas adecuado para mi empresa. | Una vista previa muestra cambios. Dependencias inválidas se explican antes de guardar. |
| HU-TEN-02 · Como TA, quiero incorporar a una persona con el acceso mínimo para su trabajo. | Puedo elegir roles autorizados y consultar aceptación, vencimiento y revocación. |
| HU-TEN-03 · Como CO, quiero revisar quién tiene acceso y cómo cambió. | Puedo consultar membresías, historial y acciones de soporte dentro de mi empresa. |
| HU-TEN-04 · Como BOM, quiero ver cartera y promociones de mi equipo. | Los cambios de reasignación actualizan el alcance. Las acciones de crédito y promoción se autorizan por separado. |
| HU-TEN-05 · Como Warehouse, quiero guardar mi trabajo si se pierde internet. | Un formulario habilitado recupera el borrador. El cambio de stock se aplica únicamente al confirmar desde la API. |
| HU-TEN-06 · Como Buyer, quiero saber cuándo llega mi pedido y confirmar lo que recibí. | Solo veo entregas de mi proveedor y relación autorizados. Una diferencia deja el pedido pendiente por la cantidad correspondiente. |
| HU-TEN-07 · Como Driver, quiero continuar una entrega tras perder señal. | Vuelvo al paso previo con la evidencia permitida. La UI muestra cuándo la posición quedó desactualizada y si el envío está pendiente. |
| HU-TEN-08 · Como operador Nexa, quiero separar fallos del servicio de incidencias comerciales. | Puedo detectar un fallo por estado y trazas operativas. Para ver datos comerciales necesito un caso autorizado y temporal. |

## Orden de construcción

1. Cerrar aceptación de invitaciones, sesión y gestión de membresías.
2. Incorporar catálogo de módulos, simulación de dependencias y política
   versionada en BC-01. Conectar navegación empezando por una herramienta
   optativa. Verificar acceso directo al API y revocación en una sesión previa.
3. Probar borradores por flujo de campo. Prioridad inicial a chat Buyer/Sales,
   entrada y preparación Warehouse y evidencia Driver. Revisar qué datos
   merece guardar cada operación antes de extenderla.
4. Validar el recorrido completo con dos tenants y carga mixta de 100 sesiones.
   Medir restauración, latencia y frescura de GPS antes de ampliar tráfico.

## Decisiones abiertas

- Si se amplía la invitación por CO a perfiles de gestión, roles personalizados
  o acciones sobre membresías ya activas.
- Retención de borradores, GPS y evidencia por flujo. Cuotas comerciales,
  empaquetado de planes y condiciones de soporte por nivel de servicio.
- Catálogo exacto de dependencias para las próximas herramientas. La primera
  disponible controla la exploración del catálogo Buyer con independencia
  del flujo de solicitudes y pedidos. Ver [inventario](../../04-delivery/as-is/inventario-web-mobile.md).

[Arquitectura y criterios de evolución](../architecture/evolucion-operativa.md) ·
[Casos de uso comerciales](customer-guide/use-cases.md) ·
[Matriz de capacidades](role-capability-matrix.md)
