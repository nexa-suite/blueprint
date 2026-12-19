---
status: accepted
maturity: BASELINED
scope: v1
owner: data
last-reviewed: 2026-10-21
---

# BC-03 target relational model

TARGET. Import source: [target-relational-model.sql](target-relational-model.sql).
Visual ERD: [PlantUML](database-diagram.puml) · [SVG](database-diagram.svg) · [PNG](database-diagram.png).

| Table group | Tables | Local integrity |
|---|---|---|
| Catalog | `product`, `product_family`, `product_variant`, `sku`, `catalog_media` | Product/SKU and Family/Variant identity FKs and scope validation; SKU variant must belong to its Family; media is Product-derived |
| Price | `price_list`, `price_list_item`, `base_price` | PriceListItem native Price List/SKU FKs and same-scope trigger; non-negative money; validity windows |
| Terms | `customer_terms` | customer ID is BC-02 stable reference; optional local Price List composite scope FK |
| Promotion | `promotion`, `promotion_sku` | PromotionSku identity FKs and same-scope trigger; active window; discount checks |

Catalog roots carry scope; variants, SKU associations and price/promotion targets derive it from the owning roots. SQL carries PK,
NOT NULL, unique keys, validity/price checks and indexes for SKU, price and
promotion resolution. RLS must scope tenant/workspace at runtime. `jsonb` is
not used: product and commercial policy data remains relational.

`customer_account_id` is a non-owning BC-02 ID. `PriceListItem` and `PromotionSku` reference each owning root by its identifier and require same-scope parents through a trigger. `CustomerTerms` retains its own scope and optional local Price List relationship.
`CatalogMedia` and `BasePrice` are parent-derived simple children and do not
duplicate scope. Product is not SKU; SKU is the independently sellable identity.
`ProductFamily` holds controlled variety options through scoped `ProductVariant`
rows. SKU has a required family reference and an optional variant reference;
the native family/variant foreign key requires the variant to belong to the same family; the SKU root-link trigger checks Product and ProductFamily scope. Category remains separate from variety. AS-IS
anchors: `catalog_management.product`, family,
variant, sellable SKU, prices, visibility, promotion and asset tables. V40,
V48, V54 and V65 are historical evolution evidence, not target schema
authority. The v0.17 identifier contract resolves a known physical identifier
to exactly one active SKU, or returns explicit unknown/ambiguous outcomes; it
does not create a Scanner, QR or Device aggregate. See [product participation](../../../../data/product-data-participation.md).

**Owner decision, 2026-10-21:** category and variety are separate. Product
Family manages controlled Variant options; a sellable SKU may reference a
Variant in that family. This target relational lens encodes the relationship;
implementation and verification remain separate gates.

The optional SKU Variant and Customer Terms Price List are represented by
`sku_variant_assignment` and `customer_terms_price_list`, respectively. A row
links the two native identities and rejects a mismatched family or Workspace;
absence preserves the original optional association.
