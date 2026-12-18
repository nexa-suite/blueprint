# Mobile UX

- [Discovery](discovery/README.md) — `RESEARCH EVIDENCE AVAILABLE (9/9)`;
  solution validation remains `OPEN`
- [Design](design/README.md)

Mobile-specific research covers offline, push, camera, QR, location, navigation
and field journeys after the closed AV1 Needfinding campaign. Shared foundations come from
[Design System](../../01-shared/design/README.md).

## Criterios recuperados para los flujos Flutter

- Identificación conserva lectura de cámara y búsqueda manual. Una
  coincidencia muestra el SKU que el usuario va a usar.
- Recepción y preparación distinguen borrador local, bloqueo, envío incierto
  y confirmación del servidor. La recuperación conserva la identidad de la
  acción original.
- Despacho y entrega distinguen permisos, carga, vacío confirmado, error de
  consulta y datos obsoletos. El dispositivo conserva evidencia del intento
  y solicita al servidor su resultado.
- Buyer distingue verificación del código, registro autenticado de recepción
  y discrepancia. Una etiqueta de seguimiento conserva el significado del
  estado de API.

La [conciliación del Mobile Report](../../91-reference/source-material/repository-snapshots/report-decisions-reconciliation.md)
vincula estos criterios con sus recorridos originales. Las comprobaciones
visuales se hacen sobre Buyer y Operations Flutter en ejecución. Registra la
versión, pantalla, contexto y estado observado.
