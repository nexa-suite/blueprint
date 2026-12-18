---
status: accepted
maturity: BASELINED
scope: v1
owner: architecture
last-reviewed: 2026-12-18
---

# ADR-0022: Operations Mobile Flutter

## Status

Accepted TARGET. The suite consolidation records the Owner's direction to
continue Operations in Flutter and review Mobile design in the running
Flutter applications.

## Context

Operations and Buyer are distinct mobile projections of one Nexa system. The
earlier Operations Android allocation produced implementation and device
reference material. The active Operations Flutter code can reuse server
contracts and product workflows while providing one application codebase for
Android and iOS.

## Decision

Use Flutter/Dart for Android+iOS in Operations Mobile. On 2026-12-18, the Owner retired the Kotlin/Compose client from version control and retained a private local archive. Buyer continues under
[ADR-0019](adr-0019-buyer-mobile-flutter.md). Each mobile application retains its
own identity, navigation, device setup and verification.

Operations keeps `PLATFORM` as its business surface with `NATIVE` transport.
Sales, Warehouse, Dispatch and Driver capabilities are scoped by the server.
The existing [client layering](adr-0020-mobile-client-layering.md) and
[non-authoritative local persistence](adr-0021-mobile-local-persistence-boundary.md)
apply to both clients.

## Consequences

Verify each ported workflow against the current API and real Flutter screens.
Use emulators for design iteration. Physical scanner/camera, secure storage,
connectivity, accessibility and rugged-device behavior require platform-specific
evidence. Final application identity, signing, local credential migration and
distribution cutover remain explicit decisions.

## Alternatives

Retaining Kotlin as the primary target would require a separate iOS
implementation. The previous native implementation remains available only in the private local archive.

## Evidence

[Current decisions](../../../product/current-decisions.md) and
[active implementation baseline](../../../../04-delivery/as-is/current-suite-architecture.md).

## Supersedes / Superseded by

Supersedes the framework assignment in
[ADR-0018](adr-0018-operations-mobile-native-android.md). The older Android
record remains historical evidence for the retired client.
