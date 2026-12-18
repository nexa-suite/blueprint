# Repository map

Nexa is a coordinated set of independent Git repositories. This Blueprint
documents boundaries; it does not contain application source or a monorepo
checkout. Repository URLs are stable references. Branches, local SHAs and
working-tree state belong to each repository's own audit.

## Suite repositories

| Repository | Role |
|---|---|
| `blueprint` | Product, Domain, design governance, C4, relational models and evidence |
| `api` | Shared business authority, tenancy and integration contracts |
| `web-clients` | Separate Angular apps for Platform and Buyer Portal |
| `mobile-clients` | Operations and Buyer Flutter/Dart applications for Android and iOS |
| `design-lab` | General, Web and Landing visual evidence and token sources |

The [implementation baseline](../04-delivery/as-is/current-suite-architecture.md)
records the refs and evidence for the application repositories. Historical
Website, standalone Platform/Portal and research/report repositories remain
provenance for prior delivery cuts and design work.

## Authority order

1. Explicit accepted Owner decisions.
2. Current canonical `nexa-suite/blueprint` documentation.
3. Verified modern implementation evidence as AS-IS.
4. Current Design Lab evidence for UX/UI.
5. Current research/academic evidence after classification and provenance
   review.
6. Historical evidence.
7. Legacy repositories.
8. Previous summaries, generated reports or assumptions only after independent
   verification.

Legacy is evidence, not authority. AS-IS is evidence, not TARGET; OPEN and
FUTURE/RUNWAY remain distinct from accepted Product and Architecture decisions.

Applications are not modified by Blueprint documentation work. Application
repositories must be audited independently for branch, release and local
working-tree state.

## Local checkout convention

The working layout has one independent checkout per repository:

```text
suite/
├── blueprint/
├── api/
├── web-clients/
├── mobile-clients/
└── design-lab/
```

These are independent Git roots. Do not initialize a parent repository, nest
`.git` metadata, copy application source into Blueprint, or treat an old
`10-repositories/` path as canonical. Local legacy material stays evidence and
must not silently enter Product, Domain or requirements truth.

## Reference links

- [Source of Truth](../01-shared/engineering/governance/source-of-truth.md)
- [Shared Design source relationship](../01-shared/design/design-system/source-of-truth.md)
- [Academic Mobile projection](../90-academic/mobile/course-1acc0238/README.md)
- [Academic evidence map](../90-academic/web-applications/evidence-map.md)
