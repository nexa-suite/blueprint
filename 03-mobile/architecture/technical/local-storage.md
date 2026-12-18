# Mobile local storage

Status: ACCEPTED TARGET BOUNDARY / NON-AUTHORITATIVE. Allowed device state is
a secure session reference, active context reference, safe cache, harmless
draft/evidence staging, freshness metadata and retry metadata. The Flutter
clients use secure platform-storage abstractions and scoped recovery metadata.
The retired Kotlin client used the Android Keystore boundary, DataStore, Room where
justified and WorkManager for safe background retry. Client-local data remains
non-authoritative in both generations.

Forbidden authority includes passwords, bearer tokens, provider secrets,
payment credentials, Inventory/Allocation/Pick/Dispatch/Delivery finalization,
Purchase Request, Sales Order, Credit, Payment and authorization state. A local
write is not business success until API confirms it. No generic synchronization
cursor, offline transaction engine or last-write-wins authority is V1.
