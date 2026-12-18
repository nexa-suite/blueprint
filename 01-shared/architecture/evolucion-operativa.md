---
status: draft
maturity: DRAFT
scope: cross-cutting
owner: architecture
last-reviewed: 2026-12-01
---

# Evolución operativa de Nexa

Diseño propuesto para la [operación por tenant](../product/operacion-por-tenant.md).
Se apoya en el monolito modular, el [mapa de contextos](../domain/README.md)
y el [aprovisionamiento actual](../../04-delivery/as-is/current-suite-architecture.md).

| Capa | Responsabilidad | Límite |
| --- | --- | --- |
| Operación de Nexa | Estado del servicio, aprovisionamiento, señales agregadas, incidencias y soporte autorizado. | Identidad propia de operador. El acceso comercial excepcional conserva consentimiento del CO, aprobación independiente y vencimiento. |
| Identidad y gobierno central | Identidades, membresías, estado de tenants, configuración y referencias a credenciales. | BC-01 evalúa la política por Tenant/Workspace. Una identidad puede tener varias relaciones independientes. |
| Recursos por tenant | Base comercial, credencial, almacenamiento y permisos de servicio. | El router verifica identidad de base y ancla. Los recursos privados y la restauración quedan delimitados por tenant. |
| Casos de negocio | Clientes, SKU, stock/lotes, pedido, entrega, crédito, pago, documentos y avisos. | Cada contexto aplica sus invariantes. Los cambios entre contextos usan contratos explícitos y eventos confiables. |
| Experiencia | Platform y Portal Angular, consola interna Angular y dos apps Flutter. | Menú, accesos y datos locales reflejan decisiones del API. V1 conserva un Workspace por Tenant. |

## Política de módulos

- Mantener políticas distintas para disponibilidad de producto y configuración
  del tenant. Versionar cada publicación con responsable, motivo y cambios.
  Guardar el catálogo y las dependencias en código. Persistir configuración,
  versiones e historial en el gobierno central.
- Distinguir herramienta habilitada de acceso directo visible. Al retirar
  una capacidad ligada a obligaciones abiertas, restringir altas y preservar
  la resolución autorizada de lo que sigue vigente.
- Entregar al cliente una proyección de capacidades efectivas. Cada comando
  evalúa también su recurso. Aplicar la política vigente a sesiones ya abiertas.
  Rechazar escrituras sobre una versión obsoleta y auditar cambios de acceso.
- Delimitar los permisos delegables y las reglas de cuenta, equipo, almacén
  y asignación. Un rol reúne permisos. Las relaciones permanecen en su
  contexto de negocio.

## Operación cloud

- Mantener el ciclo de un tenant idempotente desde alta hasta restauración.
  Verificar Flyway, credenciales, binding y compatibilidad antes de habilitar
  tráfico. Usar migraciones aditivas, lotes pequeños y pausa ante errores.
- Evaluar PostgreSQL administrado por costo por tenant, límites de conexión,
  rotación y restauración individual. Si PITR recupera el clúster, restaurar
  en un destino aislado y extraer la base afectada. Validar ancla, secuencias,
  roles, documentos y conciliación antes de mover el binding. Medir RPO/RTO
  en el simulacro. [PITR de PostgreSQL](https://www.postgresql.org/docs/18/continuous-archiving.html) ·
  [Exportación individual con pg_dump](https://www.postgresql.org/docs/18/app-pgdump.html)
- Acotar pools y colas por tenant. Medir latencia, saturación, antigüedad de
  eventos y GPS, errores y duplicados. Usar trazas por incidente y métricas
  con cardinalidad limitada. [OpenTelemetry](https://opentelemetry.io/docs/concepts/signals/) ·
  [Cardinalidad de métricas](https://opentelemetry.io/docs/concepts/signals/metrics/)
- Separar suspensión, exportación y borrado del tenant. Definir plazos y
  excepciones de retención antes de automatizar la eliminación.

## Tecnologías y criterios de adopción

| Frente | Recomendación | Cuándo revisar |
| --- | --- | --- |
| Java 25 y Spring Boot | Mantener monolito modular y pruebas de fronteras. Extender outboxes y reintentos idempotentes. Evaluar Spring Modulith si simplifica los eventos y respeta la transacción de la base de origen. [Registro de eventos](https://docs.spring.io/spring-modulith/reference/events.html) | Cuando aparezca una necesidad medible de escala, despliegue o aislamiento independiente. |
| Angular | Seguir en la línea Angular 22 del repo. Signals para estado de vista, carga por ruta y Design Lab para componentes. [Signals](https://angular.dev/guide/signals) | Tras verificar accesibilidad, tamaño de bundle y compatibilidad de dependencias. |
| Flutter | Mantener repositorios por flujo y almacenamiento seguro para borradores pequeños. Evaluar SQLite y protección de datos para caché voluminoso y consultable. [Offline-first](https://docs.flutter.dev/app-architecture/design-patterns/offline-first) · [Persistencia](https://docs.flutter.dev/data-and-backend/persistence/choose-a-database) | Cuando se conozcan volumen, caducidad y condiciones de borrado. |
| Actualizaciones en vivo | Medir polling durante pantallas visibles. Evaluar SSE autenticado con reconexión y cursor para lecturas frecuentes. Confirmar comandos por HTTP. [SSE en Spring MVC](https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-ann-async.html) | Si frescura, batería, CPU o peticiones por cliente incumplen objetivos. |
| PostgreSQL, Flyway y OpenTelemetry | Medir índices y pools con carga, practicar restauración y añadir telemetría de forma incremental. | Cuando recuperación, carga o costos justifiquen una actualización o separación de recursos. |

## Opciones para un piloto cloud

| Opción | Encaje a verificar |
| --- | --- |
| Render | Despliegue sencillo del monolito y worker. Para datos reales, exigir una modalidad con recuperación y ensayar respaldo por tenant. [Recuperación de Render Postgres](https://render.com/docs/postgresql-backups) |
| Neon | Candidato para entornos de prueba con datos sintéticos y ramas de corta vida. En piloto, medir reanudación de cómputo, permisos de aprovisionamiento, cuotas y costo por proyecto/tenant. [Ramas de Neon](https://neon.com/docs/introduction/branching) · [Suspensión y reanudación de cómputo](https://neon.com/docs/introduction/scale-to-zero) |
| Amazon RDS PostgreSQL | Candidato para una operación con requisitos de recuperación y red administrada. Comparar costo y automatización con Render y Neon usando la misma prueba. [Restauración a un punto en el tiempo en RDS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_PIT.html) |

La decisión de plataforma queda abierta hasta probar alta, dos tenants
simultáneos, rotación y restauración individual con la arquitectura real.

## Continuidad móvil

Delimitar almacenamiento con identidad, tenant, workspace, membresía, entorno,
flujo y recurso. Atrás o cambiar de sección permite recuperar datos. Distinguir
borrador, intento sin confirmación y operación confirmada. Limpiar memoria al
cambiar de acceso y aplicar las reglas de autorización y caducidad del flujo.
Un dispositivo revocado exige acceso válido antes de mostrar datos privados.
Las evidencias voluminosas requieren protección y limpieza separadas.

Reintentar el mismo comando con su clave persistida cuando el contrato lo
permita. Al volver la red, revalidar crédito, stock, precio, versiones y
asignaciones. El GPS muestra la hora de última ubicación. Pago, aceptación
de mercancía y cierre de envío requieren confirmación del API.
