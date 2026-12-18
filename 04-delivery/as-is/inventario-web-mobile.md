---
status: reference
maturity: BASELINED
scope: cross-cutting
owner: delivery
last-reviewed: 2026-12-10
---

# Inventario web y móvil

Inspección del código activo local al 10 de diciembre de 2026. Web, Mobile y
API están en `main` sin commit inicial. La presencia en código, las pruebas
conectadas, la aceptación de producto y la operación en producción se evalúan
por separado.

| Rol o experiencia | Web Angular | Móvil Flutter | Brecha prioritaria |
| --- | --- | --- | --- |
| Nexa Operations interna | Consola con altas recientes, aprovisionamiento, bases vinculadas por estado, métricas de incidencias, planes informativos, solicitudes de soporte y salud técnica por instancia de API. Registro y resolución de incidencias con atribución al operador. El soporte usa mTLS, consentimiento y aprobación separada. | · | Telemetría entre instancias y comunicaciones. |
| TA y Nexa Generic | Platform ofrece configuración técnica, invitaciones del equipo y su política de seguridad, roles, herramientas, permisos de almacén y vista previa por rol. Las plantillas iniciales de catálogo tienen vista previa editable. | · | Definir dependencias antes de habilitar más herramientas por rol. |
| CO | Perfil legal, región, actividad comercial, asignación Sales–BOM, auditoría de negocio, invitaciones operativas, clientes, alta de productos con SKU y fotos, crédito y consentimiento de soporte. | · | Revisión de cuentas estratégicas e historial de cambios. |
| BOM | Alta de productos con SKU y fotos, promociones, cartera de vendedores supervisados, pedidos, solicitudes e historial de esa cartera, crédito, resumen operativo y excepciones. | Operations orienta a Platform a los espacios con roles de gestión exclusivamente. | Ampliar el seguimiento comercial dentro de la cartera. |
| Sales | Cartera, conversación, catálogo, solicitudes, pedidos y conteos comerciales del API. La ficha del cliente asignado muestra el crédito vigente en modo consulta. | Clientes, catálogo, conversación, consulta de crédito por cliente y pedido directo con borrador local por cliente. | Completar tendencias y seguimiento histórico del crédito en cartera. |
| Warehouse | Inventario, lotes, preparación, control de existencias, guía de relevo hacia Dispatch y recarga automática ante conflicto de versión (`409`/`412`) conservando el borrador permitido. | Inventario, preparación, lecturas, evidencia y borrador de recepción con selecciones revalidadas de almacén, zona y producto. | Extender borradores a otros formularios. |
| Dispatch | Planificación, ventana, asignación, control de salida, guía de relevo, handoff, continuación de entregas parciales, prueba de entrega sellada e historial de intentos e incidencias del conductor por envío. | El rol exclusivo guía a Platform. Las membresías históricas de Logistics conservan su acceso de transición. | Vista consolidada de cuentas estratégicas con criterio de clasificación pendiente. |
| Driver | Dispatch monitoriza asignaciones y estado final de entrega/POD. | Entregas asignadas, permisos y estados pendientes de ubicación, borrador local por intento, recuperación idempotente ante corte de red y seguimiento parcial. | Validar GPS real, cámara y red celular/Wi-Fi intermitente en dispositivo físico. |
| Buyer | Catálogo con ficha y galería de producto, solicitudes, pedidos, seguimiento con recepciones y acceso al `POD_REPORT` autorizado, avisos, documentos y cartera según capacidad. | Catálogo con ficha y galería, favoritos, solicitudes, pedidos, entregas con estados de QR (no habilitado, vencido, parcial, confirmado), recepción con reintento idempotente, comprobante `POD_REPORT` autorizado, conversación, direcciones, crédito, documentos y cartera. Chat conserva texto local. | Validar lector QR con cámara física, red intermitente en dispositivo y aplicar habilitación efectiva del proveedor. |

## Puntos de entrada

- Platform y Portal declaran rutas en sus `app.routes.ts`. La consola
  está en `apps/console`. Operations Flutter define destinos desde
  `access_page.dart`, y Buyer desde `lib/main.dart`. Ambas apps usan la barra
  compartida de `packages/nexa_mobile_ui`.
- La consola distingue una consulta de aprovisionamiento fallida de una cola
  vacía. Si la lectura falla, retira los resultados y conserva la hora de la
  última consulta exitosa durante la sesión del mismo operador. El resumen de
  tareas de aprovisionamiento usa toda la cola y se consulta por separado de
  la lista de hasta 50 altas recientes. La prueba
  local con mTLS completó consentimiento, aprobación independiente, acceso a
  la lectura permitida y revocación. Las incidencias técnicas tienen su propio
  registro en la base central. El API verifica la apertura, la resolución y
  la atribución al operador sin consultar datos comerciales.
- El panel global de Nexa cuenta las bases vinculadas por su estado de registro
  y las incidencias técnicas que siguen abiertas. También muestra las aperturas
  y resoluciones de los últimos 30 días.
  La salud y el tráfico corresponden a la instancia de API consultada.
- El modo local `--staging` prepara una API de prueba, una base central y dos
  clusters PostgreSQL de tenant. El arranque exige comprobar que dos escrituras
  equivalentes por HTTP se guardan en sus bases respectivas con el mismo slug
  y sin una copia en la base central.
- `OrganizationInvitationController` y `OrganizationInvitationService`
  cubren el alta de personal. Si la identidad ya existe, la persona prueba
  su contraseña. Si es nueva, el API crea la identidad. Tras aceptar, crea
  la membresía, asigna roles y deja rastro de auditoría.
- TA entra por `/organization/access`. La API encola el correo. Platform
  confirma creación de la invitación y deja el envío como pendiente. El enlace
  abre `/accept-invitation` y la persona puede iniciar sesión después de aceptar.
- En `/organization/tools`, Tenant Admin puede elegir **Operación interna**
  o **Catálogo para compradores** y revisar, editar o descartar la propuesta.
  Al guardar aplica la política de publicación del catálogo Buyer. La
  configuración pertenece a gobierno central y usa la versión
  vigente. El API revalida los permisos en cada acceso. Las sesiones Buyer
  consultan la navegación al cargar su contexto. Chromium verificó que
  cambiar el control solo muestra una vista previa, que guardar retira el
  catálogo de una sesión Buyer existente y que esa sesión conserva sus pedidos.
  La publicación vuelve a habilitar el catálogo.
- El panel permite filtrar por rol, buscar una herramienta y revisar las
  desactivadas antes de confirmar cada cambio. La API limita la lista a
  permisos ya concedidos a roles activos en el workspace. La migración V202
  contempla 36 combinaciones en las plantillas internas.

  | Rol | Herramientas configurables |
  | --- | --- |
  | Dirección (13) | Productos, categorías, precios, promociones, direcciones, configuración y gestión de crédito, exportación de pedidos, descarga, generación y carga de documentos, conciliación y preferencias de avisos |
  | BOM (10) | Productos, categorías, precios, configuración de crédito, conciliación, pedidos y solicitudes del equipo, auditoría de temperaturas, coordinación de incidencias y preferencias de avisos |
  | Ventas (7) | Catálogo, exportación de pedidos, direcciones, configuración de crédito, pedidos manuales, descarga de documentos y consulta de pagos |
  | Almacén (5) | Catálogo, recepción, ajustes, mermas y carga de documentos |
  | Despacho (1) | Consulta de documentos |

  El alcance es el workspace activo. Retirar el catálogo de
  Sales retira también su consulta de promociones. El cambio conserva la
  definición original del rol y los permisos concedidos por otra asignación.
  El servidor valida la versión del conjunto mediante `If-Match` y registra
  los cambios en auditoría. Restablecer una herramienta solo devuelve permisos
  que ya tenía el rol. Las cuentas de Sales siguen limitadas a su cartera.
  Angular refleja el cambio al recargar la sesión. En Operations Flutter,
  una consulta de catálogo denegada permite revalidar el acceso.
  El recorrido de Sales en Android 37 verificó que, al retirar el catálogo,
  se limpian los productos y se conserva el acceso a clientes. Al restablecer
  el permiso y actualizar la sesión, vuelve el catálogo. En la web se probó
  el bloqueo y la restitución de PDF y CSV sobre el mismo pedido asignado.
- En Buyer Portal, el historial de Wallet enlaza los recibos del pago
  confirmado para una sesión con permiso de documentos. El recorrido
  conectado abrió y descargó el recibo del mismo pedido desde ese enlace.
- En `/catalog/manage`, CO y BOM pueden dar de alta una familia con marca y
  descripción, añadir sus SKU y gestionar las fotos. Buyer puede elegir las
  vistas desde la ficha en Web y Flutter. La API guarda las cargas en la base
  del tenant y las sirve según la oferta y la sesión vigentes.
- `/organization/setup` enlaza las pantallas de equipo y herramientas
  y proyecta el menú a partir de definiciones activas del espacio. La vista
  previa se limita a Platform y sus permisos de navegación.
- `/organization/roles` muestra tarjetas de roles y permite buscar permisos
  por herramienta o por acción al editar un rol personalizado. Las opciones
  vienen del catálogo del API y conservan los códigos del servidor.
- `/organization/regional` utiliza la configuración regional versionada del
  tenant. Permite cambiar país, idioma, variante, zona horaria y formato de
  fecha. La moneda operativa es visible y se conserva en esta edición.
- `/organization/sales-team` permite a Company Owner asignar, reasignar y
  retirar vendedores. Workspaces y membresías se validan en el API. La
  cartera de BOM consulta el equipo vigente y acepta filtro por vendedor.
  En la ficha del cliente, Company Owner asigna el vendedor inicial. BOM
  puede reasignar entre vendedores a su cargo. La bandeja supervisada permite
  a BOM leer las solicitudes enviadas, sus eventos y propuestas del equipo
  vigente. Los comandos de revisión mantienen sus permisos propios.
- En Buyer, el chat conserva un borrador por membresía y entorno, separado del
  intento de envío. Una prueba conectada confirmó el intercambio entre Buyer
  Flutter y su vendedor asignado, los avisos de ambos y la misma conversación
  en Platform. Buyer Portal exige que el API confirme la dirección, la fecha
  y la preferencia de pago seleccionadas antes de enviar la solicitud.
  El borrador de compra conserva durante 24 horas la selección
  de dirección, fecha y preferencia de pago en almacenamiento seguro. Al reabrir,
  exige que el API confirme el comprador, el espacio y la misma versión de la
  solicitud. Si la versión cambió, muestra los datos vigentes para revisarlos.
  Operations conserva la pantalla anterior al abrir una acción desde «Más».
- Para recepción en Warehouse, si queda un envío por resolver se recupera el
  intento original. Una confirmación correlacionada del API borra el borrador
  incluso si se cerró la pantalla durante el envío.
- El recorrido conectado completo sobre un mismo pedido (`Buyer Portal → Sales → Warehouse → Dispatch → Driver Flutter → Buyer Flutter → Buyer Portal y Platform`) quedó verificado en local contra el API desechable PostgreSQL/S3 (`real-fulfillment-dispatch-portal.spec.mjs` + `driver_buyer_disposable_probe_test.dart`):
  - En navegador real (Playwright Chromium): nacimiento de la solicitud en Buyer Portal, conversión a pedido en Sales, ciclo de almacén con conflicto real `412` que recarga la versión vigente preservando el borrador de control de salida, planificación y handoff en Dispatch, y coincidencia final en Buyer Portal (`/deliveries/:id`, `/documents/:podDocId`, `/orders/:id`) y Platform Dispatch (`Delivered`, `POD SEALED`).
  - En repositorios Flutter contra el mismo API HTTP desechable: denegación de accesos fuera de alcance (`403`/`404`), posición sintética compartida Driver → Buyer, rechazo previo al resultado (`400 DELIVERY_NOT_COMPLETED`), corte de red simulado tras commit en servidor con recuperación idempotente (`Idempotency-Key`) sin duplicar intentos ni recepciones/POD, y descarga verificada con SHA-256 (`%PDF-`) del `POD_REPORT` autogenerado vía `DeliveryCompleted.v1` + migración de tenant `V49`.
  - Rama operativa de entrega parcial (pedido de 2 unidades, 1 entregada y 1 pendiente): Driver registra `PARTIAL` con recuperación ante corte de red, el endpoint de POD final rechaza limpiamente (`409 POD_REQUIRES_FINAL_DELIVERY`), Buyer registra recepción parcial (`DISPUTED`, 1 aceptada) con reintento idempotente, y tanto Buyer Portal como Platform Dispatch muestran saldo abierto sin marcar el pedido como `COMPLETED`.
  - Driver registra una demora desde Flutter. Dispatch ve el tipo, la gravedad y la hora dentro del envío original. El API deniega esta lectura a Buyer y Warehouse. La continuación tiene su propio historial.
  - La continuación validada confirma primero una unidad recibida sin sellar el comprobante. Dispatch asigna y libera la segunda entrega del mismo pedido. La recepción final completa la cantidad acumulada, sella el comprobante y deja ambas entregas visibles en el historial de Buyer Portal. Una discrepancia conserva su tratamiento y requiere que se resuelva la cantidad correspondiente.
  - En dos emuladores Android de la Mac se verificaron el permiso de ubicación, el envío de un punto GPS simulado por Android, su lectura en Buyer y el estado de conexión interrumpida. Tras restablecer la red, Driver reanudó el envío desde la pantalla de ubicación. Buyer abrió su cámara y el adaptador nativo decodificó un QR de prueba desde una imagen en Android. Queda pendiente la validación en campo con cámara, GPS y red de un teléfono físico.

[Arquitectura activa](current-suite-architecture.md) ·
[Alcance objetivo por rol](../../01-shared/product/operacion-por-tenant.md)
