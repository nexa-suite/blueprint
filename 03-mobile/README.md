# Mobile

Nexa Operations Mobile and Nexa Buyer Mobile are implemented in Flutter/Dart
with Android and iOS targets. [ADR-0022](../01-shared/architecture/decisions/adr/adr-0022-operations-mobile-flutter.md)
records the Operations transition and the retirement of the earlier Android client.
See the [local evidence baseline](../04-delivery/as-is/current-suite-architecture.md)
for what has been observed and the open delivery gates.

- [Product](product/README.md)
- [Status](product/status.md)
- [Actors](actors/README.md) — projection of the [shared actor catalog](../01-shared/product/actors.md)
- [Segments](segments/README.md)
- [Capabilities](capabilities/README.md)
- [Requirements](requirements/README.md) — 73-story Mobile V1 Product Generation envelope; old 28/35/9/1 bands remain historical provenance
- [UX and discovery](ux/README.md)
- [Architecture](architecture/README.md)

UPC academic projection:
[1ACC0238 AV1 projection](../90-academic/mobile/course-1acc0238/README.md).
It records the final `mobile-report` v1.0.1 academic boundary of 97 PBIs / 426
SP across four Sprints without promoting academic evidence to Product authority.

Mobile consumes the shared [Product](../01-shared/product/README.md), [Domain](../01-shared/domain/README.md),
[Design](../01-shared/design/README.md) and [C4](../01-shared/architecture/c4/README.md).
No Mobile, Scanner, QR, Device, Cold Chain or Analytics Bounded Context exists.
