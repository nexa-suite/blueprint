---
status: reference
maturity: BASELINED
scope: cross-cutting
owner: engineering
last-reviewed: 2026-11-26
---

# Auditoría de mantenibilidad de Nexa

Revisión estática de los árboles activos de `api`, `web-clients` y
`mobile-clients` del espacio de trabajo `nueva-etapa`, con corte al
2026-11-26. Los tres estaban en `main` sin commits ni remotos configurados.
La evidencia de código corresponde a las copias de trabajo de ese corte.
Las rutas bajo cada hallazgo son relativas a su repositorio. [Arquitectura
observada del conjunto](current-suite-architecture.md) · [Criterios de
verificación](../../01-shared/engineering/quality/quality-gates.md)

## Seguimiento en el candidato local

- Web CI conserva su revisión automática de regresión e incorpora un disparo
  manual con SHA completo de la API candidata. El job comprueba el SHA del
  checkout y lo registra en el resumen. El ensayo hospedado requiere que el
  candidato esté disponible en el repositorio configurado. El selector pasó
  seis casos de ejecución local.
- La verificación Buyer ahora incluye un build iOS Simulator para cambios
  aplicables y exige su resultado junto al control existente de Android,
  análisis y pruebas. La habilitación de la tarea CI deja por separado los
  recorridos en dispositivo y la distribución. La compilación local de Buyer
  para iOS Simulator terminó correctamente.
- Los demás hallazgos conservan su prioridad y evidencia original.

## Prioridad alta

### La integración web verifica una revisión capturada de la API

**Evidencia.** `web-clients/.github/workflows/ci.yml:99` arranca una API real
desde el commit `b8d8bd0574c95631d472380804c1d1e4e33de62a` de
`nexa-suite/api`. El contrato OpenAPI de ese commit está disponible en la copia
Git de referencia. Al compararlo con `api/docs/openapi/openapi.json` de la
copia activa, el contrato activo tiene 27 pares método/ruta adicionales. Los
33 pares que siempre comprueba el preflight web y los 12 que añade según el
escenario están presentes en ambos contratos.
`web-clients/tooling/playwright/global-setup.mjs:40` comprueba presencia de
operaciones. La recepción por QR ilustra el alcance de la diferencia.
`POST /api/v1/delivery-handoff/receipts` aparece en el contrato activo y lo
consume Buyer Mobile en
`mobile-clients/apps/buyer-mobile/lib/contexts/fulfillment_delivery/infrastructure/buyer_handoff_receipt_repository_impl.dart:17`.

**Impacto.** Un resultado satisfactorio del trabajo web comprobaría los
flujos que se ejecuten contra la revisión capturada. Los cambios que se
entreguen juntos en API, web y móvil requieren evidencia del candidato
correspondiente. El contrato del QR correspondía a Buyer Mobile en la muestra
revisada.

**Corrección mínima.** Conservar la revisión fija para regresión y añadir un
modo de verificación que reciba una revisión inmutable de API candidata. Para
el árbol de trabajo actual, usar el fixture descartable existente. Registrar la
revisión o el contrato usado y ejecutar el recorrido conectado que consume
la operación modificada.

## Prioridad media

### Los recorridos conectados compuestos dependen de invocaciones manuales

**Evidencia.** `web-clients/README.md:39` documenta tres pasos para radicar una
solicitud desde Buyer Flutter y abrirla en Platform y Portal. La transición de
despacho usa otra secuencia en `web-clients/README.md:63` y
`mobile-clients/apps/operations-mobile/README.md:51`. Ambas comparten un
fixture descartable con API. En la revisión, el trabajo web de CI arrancaba
su propio fixture Compose y las verificaciones de los dos Flutter ejecutaban
sus pruebas por separado.
`web-clients/.github/workflows/ci.yml:144` ·
`mobile-clients/.github/workflows/operations-mobile-verify.yml:34` ·
`mobile-clients/.github/workflows/buyer-mobile-verify.yml:62`

**Impacto.** Para obtener evidencia del traspaso de un cliente a otro hay que
coordinar fixture, puertos, archivo de referencia y orden de pasos en
distintos repositorios. Verificar cada cliente por separado deja ese
traspaso fuera de la evidencia obtenida.

**Corrección mínima.** Encadenar los comandos documentados en una invocación
local por escenario, con limpieza del fixture y un único resultado técnico.
Empezar por la solicitud de Buyer, cuyo traspaso ya usa un identificador
explícito. Mantener las pruebas por repositorio para diagnóstico.

### La construcción de la imagen de API usa un contrato distinto al local

**Evidencia.** `api/Dockerfile:1` fija la imagen Maven y en las líneas 5–17
ejecuta `mvn package` después de copiar `pom.xml`, `src` y `docs`.
`api/.mvn/wrapper/maven-wrapper.properties:3` fija Maven 3.9.16 y tanto
`api/README.md:35` como `api/.github/workflows/ci.yml:75` usan `./mvnw`.
Surefire incluye `*Tests.java` y `*IT.java` en `api/pom.xml:171`.
`api/src/test/java/com/nexa/api/ModernPostgresMigrationTests.java:25` depende
de Docker y en la línea 81 lee archivos de `ops/database`, ruta que el
Dockerfile no copia a la etapa de compilación.

**Impacto.** Los dos caminos controlan Maven en lugares distintos. Si se
habilita Docker para esas pruebas dentro de la etapa de compilación, los
archivos de preparación que esperan quedarán fuera de su contexto. El build
de imagen tampoco aporta por sí solo la evidencia de integración del
comando documentado de CI.

**Corrección mínima.** Usar la misma versión de Maven mediante el wrapper o
alinear el pin de la imagen de forma verificable. Definir qué pruebas ejecuta
el empaquetado y mantener la integración con PostgreSQL como requisito de
CI con sus entradas completas.

### La preparación de migraciones centrales mantiene el orden en dos sitios

**Evidencia.** `api/ops/compose/scripts/modern-up.sh:693` aplica preámbulos
SQL según la versión Flyway alcanzada. Las unidades para V188 y V189 están en
las líneas 786–800.
`api/src/test/java/com/nexa/api/support/CentralMigrationTestBootstrap.java:280`
repite la secuencia por versión para pruebas y lee los mismos SQL de
preparación. V189 también se comprueba por repetición en la línea 324.

**Impacto.** La reutilización del SQL preserva el contenido de cada
preparación. Añadir una fase obliga a coordinar la secuencia de arranque
local y la de pruebas, con posibilidad de comprobar un orden que difiere
del que ejecuta Compose.

**Corrección mínima.** Agregar un control que compare las versiones y el
orden de sus preparaciones en ambos puntos de entrada. Mantener los límites
de privilegios por fase y conservar las migraciones publicadas.

### Operations Flutter acopla preparación con inventario en ambos sentidos

**Evidencia.** El repositorio de picking importa el mecanismo de recuperación
`LogisticsIntent` desde inventario
(`mobile-clients/apps/operations-mobile/lib/features/fulfillment/data/picking_repository.dart:5`).
El repositorio de sustituciones de inventario importa `PickingRepository`
para obtener la sesión y los tipos de picking
(`mobile-clients/apps/operations-mobile/lib/features/inventory/data/substitution_repository.dart:3`).
`LogisticsIntent` delega en el mecanismo de comandos con ámbito de
`core/storage` y usa la sesión activa
(`mobile-clients/apps/operations-mobile/lib/features/inventory/data/logistics_intent.dart:3`,
línea 63 para la ejecución). El flujo ya tiene pruebas de reintento y cambio
de autoridad en `test/features/inventory/substitution_test.dart:14` y
`test/features/inventory/presentation_authority_test.dart:227` de la misma app.

**Impacto.** Cambios en un transporte de comandos que usan varias
funcionalidades se revisan como si pertenecieran a inventario. Para probar
o modificar sustituciones es preciso cargar el contrato completo del
repositorio de preparación. El flujo de pantallas puede seguir coordinando
ambas funcionalidades.

**Corrección mínima.** Ubicar la ejecución reutilizada junto a los comandos
con ámbito de Operations. Pasar a sustitución el acceso y los datos de
asignación que consume a través de su punto de composición. Usar las pruebas
existentes para preservar clave de reintento, versión y rechazo tras un cambio
de ámbito.

### Buyer Flutter carece de una comprobación de compilación iOS en su flujo CI

**Evidencia.** `mobile-clients/README.md:13` declara Android e iOS para las
dos aplicaciones Flutter. Buyer conserva el proyecto iOS y documenta la
configuración de origen HTTPS en
`mobile-clients/apps/buyer-mobile/README.md:78`. El trabajo de calidad Buyer
en `mobile-clients/.github/workflows/buyer-mobile-verify.yml:36` usa Ubuntu y
termina con un APK de prueba. Operations tiene un trabajo de compilación para
simulador iOS en `mobile-clients/.github/workflows/operations-mobile-verify.yml:41`.

**Impacto.** La CI de Buyer comprueba el código Dart y el empaquetado Android.
Una regresión del proyecto Xcode o de un complemento nativo de Buyer podría
detectarse después, al compilar en macOS.

**Corrección mínima.** Añadir al flujo existente de Buyer una compilación de
simulador con su propio conjunto de dependencias bloqueadas y la variable
`NEXA_API_BASE_URL`. Registrar después la verificación de dispositivo como
evidencia independiente.

## Prioridad baja

### Versiones y etapas de construcción web repetidas

**Evidencia.** `web-clients/.nvmrc:1` fija Node y
`web-clients/package.json:6` declara el rango admitido. CI repite Node y npm
en cuatro trabajos de `web-clients/.github/workflows/ci.yml:23`, y Pages los
repite en `web-clients/.github/workflows/pages.yml:28`.
Los Dockerfiles de Platform y Portal comparten base, dependencias, NGINX,
generación de configuración y comprobación de salud. Las diferencias
observadas están en el comando de compilación, el identificador de superficie
y el directorio publicado.
`web-clients/apps/platform/Dockerfile:1` ·
`web-clients/apps/portal/Dockerfile:1`

**Impacto.** Un cambio del entorno de compilación o de una etapa común
requiere actualizaciones coordinadas. Una omisión puede dejar una imagen o
un trabajo con una versión distinta de la revisada.

**Corrección mínima.** Hacer que los trabajos Node lean `.nvmrc` y comprobar
la coherencia del pin de las imágenes. Mantener los dos artefactos y las
entradas operativas de Platform y Portal.

## Controles observados

| Repositorio | Control que conviene conservar | Verificación ejecutada en esta auditoría |
|---|---|---|
| API | Maven Wrapper, pruebas de Spring Modulith y ArchUnit, contrato OpenAPI y CI con bases de prueba. `api/src/test/java/com/nexa/api/architecture/ArchitectureConstitutionTests.java:38` | `python3 .github/scripts/test_check_openapi_compatibility.py` pasó 34 pruebas. `python3 .github/scripts/test_check_openapi_migration.py` pasó 22. |
| Web | Platform y Portal tienen entradas, compilaciones y pruebas propias. Los adaptadores de contrato comparten `libs/nexa-api`. El validador usa el analizador de TypeScript para comprobar imports. `web-clients/tooling/scripts/validate-import-boundaries.mjs:6` | `node tooling/scripts/validate-foundation.mjs` pasó. Comparación estática de pares OpenAPI del commit capturado y la copia activa, con los criterios de preflight web. |
| Móvil | Buyer verifica dependencias entre contextos. Operations Flutter y la referencia Android mantienen pruebas propias y documentan recorridos conectados. `mobile-clients/.github/workflows/buyer-mobile-verify.yml:46` · `mobile-clients/.github/workflows/android-verify.yml:61` | Desde `apps/buyer-mobile`, `python3 scripts/test-context-architecture.py` pasó 11 pruebas y `python3 scripts/verify-context-architecture.py` examinó 136 archivos Dart sin infracciones. |

Las ejecuciones Python usaron `PYTHONDONTWRITEBYTECODE=1`. La auditoría se
limitó a lectura de fuente y controles estáticos. Compilaciones, imágenes
Docker, integraciones con PostgreSQL o proveedor, navegadores, emuladores y
dispositivos quedan sin verificar en este corte.
