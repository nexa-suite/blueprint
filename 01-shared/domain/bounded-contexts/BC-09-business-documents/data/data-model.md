---
status: accepted
maturity: BASELINED
scope: v1
owner: data
last-reviewed: 2026-09-20
---

# BC-09 target relational model

TARGET. Import source: [target-relational-model.sql](target-relational-model.sql).
Visual ERD: [PlantUML](database-diagram.puml) · [SVG](database-diagram.svg) · [PNG](database-diagram.png).

| Table | PK / local FK | Integrity |
|---|---|---|
| `document_number_series` | `series_id` | scoped candidate key; monotonic number and version |
| `business_document` | `document_id`; series ID FK | derives Tenant/Workspace and type from the series |
| `business_document_number_key` | `document_id`; document FK | immutable tenant/type/number uniqueness; series check |
| `document_snapshot_line` | `line_id`; document FK | frozen description/price/quantity snapshot |
| `document_revision` | `revision_id`; document FK | revision/hash unique; append-only |
| `object_storage_reference` | `object_reference_id`; document FK | object key/hash unique; metadata only |
| `document_generation_request` | `generation_request_id`; document/object refs | generation retry lifecycle |

SQL defines PK/FK, NOT NULL, non-negative/positive checks, uniques and issue,
revision and generation indexes. RLS scopes tenant/workspace. Object Storage
holds bytes; PostgreSQL carries key, content type, size and hash—never BLOB.

Sales order, payment, receivable and SKU IDs are stable non-owning references.
`BusinessDocument -> DocumentNumberSeries` uses its native ID FK. The number-key relation preserves tenant/type/number uniqueness across series and is validated against the owning series. Snapshot, revision, object and generation rows derive scope from their parent. Issued documents and snapshots are immutable; correction means revision or
void. Mobile evidence is an authorized `EvidenceReference` value backed by
Object Storage metadata and content hash; it does not move document authority
to a client. AS-IS anchors: `business_documents.business_document`, generation,
evidence and object storage tables.
