---
status: reference
maturity: BASELINED
scope: v1
owner: product
last-reviewed: 2026-11-26
---

# Nexa para importadores, distribuidores y mayoristas

Nexa es una plataforma de operaciones B2B que conecta la venta con la
disponibilidad de inventario, la preparación en almacén, el despacho y la
recepción. Está orientada a empresas que venden a otras empresas y necesitan
coordinar sus pedidos entre áreas, con atención especial a productos que
requieren cadena de frío.

Cuando un pedido llega por teléfono o por mensajería, ventas puede registrarlo
en nombre de la empresa proveedora e identificar el canal de origen. Un
comprador autorizado también puede iniciar su compra en el portal del
proveedor. En ambos recorridos, la decisión comercial pasa por las reglas de
precio, inventario y crédito que correspondan. Después, almacén, despacho y
comprador pueden consultar los datos de ese pedido que les corresponden. [Visión
del producto](../vision/product-vision.md) · [Alcance de producto](../vision/v1-scope.md)

## Qué puede evaluar cada equipo

| Equipo | Pregunta que ayuda a resolver Nexa |
|---|---|
| Dirección y administración | ¿Quién puede ingresar al espacio de la empresa y qué operaciones puede realizar? |
| Ventas | ¿Puedo confirmar este pedido con el precio, la disponibilidad y las condiciones del cliente? |
| Almacén | ¿Qué lote corresponde preparar y qué cantidades tienen alguna restricción? |
| Despacho y reparto | ¿Qué salió de almacén, quién lo recibió y qué queda por entregar? |
| Gestión de crédito y cobros | ¿Qué crédito tiene este cliente y qué pagos se han confirmado? |
| Compradores empresariales | ¿Qué puedo comprar a este proveedor y dónde consulto mis pedidos y documentos? |

El sitio público permite conocer Nexa, solicitar una demostración e iniciar
la incorporación asistida. Platform es el espacio web de los equipos
internos. Buyer Portal se dirige al comprador autorizado de un proveedor.
Operations Mobile y Buyer Mobile extienden esas operaciones a los roles de
campo y al comprador, respectivamente, dentro del alcance móvil aprobado.
La ejecución del conductor corresponde a Operations Mobile. [Actores y
superficies](../surface-role-matrix.md) · [Decisiones vigentes](../current-decisions.md)

## Un recorrido para la demostración

Un distribuidor recibe una solicitud de un cliente empresarial, confirma los
productos disponibles según sus condiciones comerciales y asigna la preparación
al almacén. Demuestre qué ocurre cuando solo se entrega parte del pedido. La
cantidad recibida queda registrada y el equipo puede seguir lo que falta.
Si el producto requiere cadena de frío, incluya cómo una temperatura fuera
de rango afecta la disponibilidad y quién decide la disposición de la
mercadería. [Casos de uso](use-cases.md)

## Alcance y disponibilidad

Esta guía describe el alcance funcional aprobado de Nexa V1. Para acordar qué
se puede incluir en una demostración o una propuesta comercial, consulte la
evidencia de la versión y el entorno que se utilizarán. Los resultados de
implementación, verificación, aceptación de producto, aceptación del sistema
y preparación para producción se registran por separado. [Evidencia de
implementación](../../../04-delivery/as-is/README.md) · [Aceptación de
producto](../../../04-delivery/product-acceptance-gate.md) · [Aceptación del
sistema](../../../04-delivery/system-acceptance/README.md) · [Preparación para
producción](../../../04-delivery/production-gate/README.md)

El alcance considera el registro manual de temperatura y documentos comerciales
propios de Nexa. La telemetría IoT, la integración fiscal con SUNAT, la
multimoneda y el proceso integral de devoluciones se reservan para etapas
futuras. Los fondos recargables por proveedor tienen una decisión de producto
aprobada y condiciones operativas y regulatorias de salida pendientes. [Alcance
de producto](../vision/v1-scope.md) · [Decisiones vigentes](../current-decisions.md)

Para preparar una sesión por rol, use los [casos de uso](use-cases.md).
Para identificar el requisito y su condición observable, consulte las
[historias de usuario](user-stories.md).
