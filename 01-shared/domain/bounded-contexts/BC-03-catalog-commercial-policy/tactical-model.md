---
status: accepted
maturity: BASELINED
scope: v1
owner: domain
last-reviewed: 2026-10-21
---

# BC-03 Catalog & Commercial Policy — Tactical Model

**State:** TARGET construction model. Product, SKU, price and commercial policy
remain distinct; downstream contexts reference SKU identity, not a Product
aggregate graph.

The Owner accepted on 2026-10-21 that Product Family manages controlled
`Variant` options and a sellable SKU may reference a Variant from its own
family. Category remains a separate classification. This refines the existing
Product/SKU language; it does not make Variant a new Bounded Context or authorize
client-side catalog authority. The target relational SQL records controlled
family options and validates SKU-to-Variant membership with a scoped composite
foreign key.

## Purpose and product participation

Own authoritative offer inputs: Product, Product Family, Variant, SKU, visibility,
media metadata, Base Price, Price List, Customer Terms, Promotion and SKU
cold-chain requirement.
Platform manages catalog; Portal and both OWNER-ACCEPTED Mobile target surfaces
consume safe projections. API resolves the authoritative offer; Operations has
partial unmerged evidence and Buyer Mobile is not implemented.

## Aggregate boundaries

| Aggregate Root | Boundary and invariant | External references |
|---|---|---|
| `Product` | merchandising identity and lifecycle; media and SKU references remain bounded | none to Sales/Inventory |
| `ProductFamily` | family classification and controlled Variant options; each option belongs to one family | category and brand IDs within BC |
| `SKU` | sellable identity, packaging and cold-chain policy; independently addressable; selected Variant must belong to its family | Product, ProductFamily and optional Variant IDs within BC |
| `PriceList` | effective price items and time validity | SKU IDs within BC |
| `CustomerTerms` | permitted terms for one Customer Account reference | CustomerAccount ID from BC-02 |
| `Promotion` | one transformation eligibility/rule; promotions do not stack | SKU and CustomerAccount IDs |

`AuthoritativePriceResolver` is a Domain Service because precedence spans
multiple policy roots without owning any one root.

## Domain Layer class dictionary

| Class | Category | Key attributes | Business behavior | Relationships / status |
|---|---|---|---|---|
| `Product` | Aggregate Root | product ID, tenant/workspace, name, status, category/brand IDs, version | `publish()`, `changeDescription()`, `archive()` | references SKU IDs; TARGET, AS-IS partial |
| `ProductFamily` | Aggregate Root | family ID/code, scope, category/brand IDs, storage family, lifecycle, version | `addVariant()`, `changeVariant()`, `retireVariant()` | owns controlled Variant options; TARGET, AS-IS family table |
| `ProductVariant` | Entity | variant ID/code, family ID, name, lifecycle, version | `rename()`, `retire()` | belongs to one ProductFamily; not a category or free-text SKU attribute |
| `SKU` | Aggregate Root | SKU ID/code, product/family ID, optional Variant ID, presentation, UOM, lifecycle, version | `activate()`, `changePackaging()`, `setColdChainRequirement()`, `discontinue()` | independent downstream identity; selected Variant must belong to its family |
| `CatalogMedia` | Entity | media ID, storage ref, alt text, hash, sort order | `replaceReference()` | composed by Product; Object Storage bytes external |
| `PriceList` | Aggregate Root | ID/code, scope, validity, status, version | `activate()`, `addPrice()`, `close()` | composes PriceListItem; TARGET |
| `PriceListItem` | Entity | SKU ID, amount, currency, validity | `changeAmount()`, `expire()` | composed by PriceList; TARGET |
| `CustomerTerms` | Aggregate Root | customer account ID, eligibility, payment mode, credit flags, version | `permit()`, `suspend()`, `changeTerms()` | references BC-02 ID; TARGET |
| `Promotion` | Aggregate Root | ID, eligibility window, transformation, status, version | `activate()`, `applyOnce()`, `deactivate()` | one transformation; TARGET |
| `Money` | Value Object | amount, currency | `add()`, `multiply()`, `isNonNegative()` | used by prices/snapshots |
| `ColdChainRequirement` | Value Object | required flag, min/max temperature, shelf life | `accepts(reading)` | used by SKU; TARGET |
| `PriceResolver` | Domain Service | none | `resolve(base, list, terms, promotion, instant)` | deterministic precedence; TARGET |
| `ResolvedOfferSnapshot` | Value Object / Published Language contract | `skuId`, `unitPrice`, `termsSnapshot`, `promotionId` [0..1], `effectiveAt` | `freeze()` | authoritative BC-03 output consumed by BC-04; immutable after resolution; not a Published Integration Event or shared aggregate |
| `ProductRepository` / `ProductFamilyRepository` / `SkuRepository` | Repository interfaces | none | `save()`, `byId()`, `search()` | roots only; TARGET |
| `OfferPublished` | Domain Event | SKU/product IDs, effectiveAt | immutable fact | no new published event; TARGET |

## Application Layer dictionary

| Class | Capability | Orchestration |
|---|---|---|
| `ManageProductHandler` | create/publish/archive Product | coordinates product and media ports; checks tenant capability |
| `ManageProductFamilyHandler` | create family and maintain controlled Variant options | validates family scope and applies variant membership rules |
| `ManageSkuHandler` | register/maintain SKU | validates independent SKU identity and cold-chain policy |
| `ResolveCatalogPriceHandler` | preview or authoritative resolution | invokes `PriceResolver`; returns `ResolvedOfferSnapshot` and marks preview as non-commitment |
| `ManagePriceListHandler` | maintain effective list | versioned interval mutation; no overlapping active price |
| `ManagePromotionHandler` | maintain eligibility | prevents stacked transformation and applies policy scope |

## Interface / Presentation Layer dictionary

| Class | Role | AS-IS / TARGET |
|---|---|---|
| `CatalogManagementController` | Platform product, family, Variant and taxonomy mutation | AS-IS; KEEP/REFINE |
| `CatalogQueryController` | Portal/Platform catalog projection | AS-IS; KEEP |
| `CatalogPricingController` | price/terms view | AS-IS; REFINE toward policy language |
| `CatalogSkuController` | SKU lifecycle boundary | AS-IS; KEEP |
| `CatalogProjectionConsumer` | Mobile safe catalog/price read projection | TARGET interface for owner-accepted surfaces; server remains authority |

## Infrastructure Layer dictionary

| Class | Role | Status |
|---|---|---|
| `CatalogProductRepositoryAdapter` | PostgreSQL Product/media persistence | AS-IS `JdbcCatalogProductAdapter`; KEEP |
| `CatalogSkuRepositoryAdapter` | PostgreSQL SKU/family/variant persistence | AS-IS; REFINE legacy Product/SKU naming |
| `CatalogPricingAdapter` | effective price query | AS-IS `JdbcCatalogPricingAdapter`; KEEP/REFINE |
| `ObjectStorageMediaPort` | media reference/metadata boundary | TARGET; bytes never in PostgreSQL |
| `CatalogAuthorizationPort` | tenant/capability check | AS-IS; KEEP |

## Invariants and transactions

- Product != SKU; SKU is independently referenced by downstream BCs.
- Price precedence is Base Price, applicable Price List, permitted Customer
  Terms, then at most one Promotion transformation.
- Prices and terms are revalidated at authoritative PR/SO decision; previews
  never reserve inventory or credit.
- SKU cold-chain requirement is explicit; no IoT implication.
- Price-list effective intervals do not overlap for same tenant/workspace/SKU.

## Persistence concurrency guards

`product`, `product_family`, `sku`, `price_list`, `customer_terms` and `promotion` use SQL
`version` CAS: each mutable update includes
`WHERE <root_id> = :id AND version = :expectedVersion` and increments
`version`. ProductVariant membership changes use the ProductFamily guard.
`PriceListItem`, `BasePrice`, `CatalogMedia` and `PromotionSku`
mutate through their owning root guard; the scope-bearing bridge FKs prevent a
Price List or Promotion item from linking to a SKU in another scope.

## Events, persistence and evidence

Internal `OfferPublished` and `PricePolicyChanged` remain distinct from frozen
published events. See [BC-03 data model](data/data-model.md), [target SQL](data/target-relational-model.sql)
and [domain UML](diagrams/domain-model.puml).

AS-IS evidence at API main: `catalogmanagement` domain Product/SKU/family,
pricing/promotion services and `catalog_management` V30–V67. Classification:
catalog query and persistence **KEEP**, Product-family/SKU consolidation
**REFINE**, full Customer Terms/Promotion precedence as one target policy
**PARTIAL / NOT IMPLEMENTED**. Java package remains AS-IS evidence.

## Mobile v0.17 reconciliation

`PhysicalIdentifier`/GTIN is a BC-03-owned identifier value/lookup concern. The
application query resolves an identifier to exactly one SKU or returns an
explicit unknown/ambiguous result. It is not a Scanner, QR or Device
aggregate, and it does not mutate inventory. API v0.17.0 provides the
resolution contract and indexes over existing SKU identifier fields; no new
Published Integration Event is introduced. Persistence representation remains
an implementation detail of the SKU/catalog model and is not a new Bounded
Context.
