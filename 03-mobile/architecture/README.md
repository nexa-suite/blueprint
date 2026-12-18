# Mobile Architecture

Operations Mobile and Buyer Mobile use Flutter/Dart for Android and iOS.
[ADR-0022](../../01-shared/architecture/decisions/adr/adr-0022-operations-mobile-flutter.md)
records the Operations change. The
[technology baseline](../../01-shared/architecture/technology-baseline.md)
records the active Flutter toolchains and historical build evidence.

Each client is a C4 Container in one Nexa Software System. The clients use the
shared API and domain. Local caches, drafts and evidence staging remain device
concerns with explicit authoritative confirmation and recovery boundaries.

- [Technical architecture](technical/README.md)
- [Client-local data boundary](data/README.md)
- [Operations local persistence](data/operations-mobile-local-persistence.md)
- [Buyer local persistence](data/buyer-mobile-local-persistence.md)

Client local models are device-scoped, non-authoritative projections. The API
remains authority for protected business decisions.
