-- TARGET / BC-03 Catalog & Commercial Policy / shared PostgreSQL
-- customer_account_id references another BC as a stable ID, not an FK.
-- Scoped local root pairs use composite FKs where a bridge can otherwise cross scope.

CREATE TABLE product (
    product_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    code varchar(80) NOT NULL,
    name varchar(200) NOT NULL,
    description text,
    status varchar(32) NOT NULL CHECK (status IN ('DRAFT','ACTIVE','RETIRED')),
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (product_id, workspace_id),
    UNIQUE (workspace_id, code)
);

CREATE TABLE product_family (
    product_family_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    family_code varchar(80) NOT NULL,
    name varchar(200) NOT NULL,
    description text,
    category_id uuid NOT NULL,
    brand_id uuid NOT NULL,
    storage_family varchar(32) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('DRAFT','ACTIVE','INACTIVE','ARCHIVED')),
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (product_family_id, workspace_id),
    UNIQUE (workspace_id, family_code),
    CHECK (storage_family IN ('AMBIENT','REFRIGERATED','FROZEN'))
);

CREATE TABLE product_variant (
variant_id uuid PRIMARY KEY,
    product_family_id uuid NOT NULL REFERENCES product_family (product_family_id),
    code varchar(80) NOT NULL,
    name varchar(200) NOT NULL,
    description text,
    status varchar(32) NOT NULL CHECK (status IN ('DRAFT','ACTIVE','INACTIVE','ARCHIVED')),
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (variant_id, product_family_id),
    UNIQUE (product_family_id, code),
    CHECK (length(btrim(name)) BETWEEN 1 AND 200)
);

CREATE TABLE sku (
sku_id uuid PRIMARY KEY,
    product_id uuid NOT NULL REFERENCES product (product_id),
    product_family_id uuid NOT NULL REFERENCES product_family (product_family_id),
    code varchar(80) NOT NULL,
    name varchar(200) NOT NULL,
    gtin varchar(14),
    unit_of_measure varchar(32) NOT NULL,
    temperature_band varchar(64) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('DRAFT','ACTIVE','RETIRED')),
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (product_id, code),
    CHECK (gtin IS NULL OR gtin ~ '^[0-9]{8,14}$')
);

CREATE TABLE sku_variant_assignment (
    sku_id uuid PRIMARY KEY REFERENCES sku (sku_id) ON DELETE CASCADE,
    variant_id uuid NOT NULL REFERENCES product_variant (variant_id)
);

CREATE TABLE catalog_media (
    media_id uuid PRIMARY KEY,
    product_id uuid NOT NULL REFERENCES product (product_id),
    object_key varchar(500) NOT NULL,
    media_kind varchar(32) NOT NULL CHECK (media_kind IN ('IMAGE','DATASHEET','CERTIFICATE','OTHER')),
    content_hash varchar(128),
    sort_order integer NOT NULL DEFAULT 0 CHECK (sort_order >= 0),
    created_at timestamptz NOT NULL
);

CREATE TABLE price_list (
    price_list_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    code varchar(80) NOT NULL,
    name varchar(160) NOT NULL,
    currency char(3) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('DRAFT','ACTIVE','RETIRED')),
    valid_from timestamptz,
    valid_to timestamptz,
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (price_list_id, workspace_id),
    UNIQUE (workspace_id, code),
    CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_to > valid_from)
);

CREATE TABLE price_list_item (
item_id uuid PRIMARY KEY,
    price_list_id uuid NOT NULL REFERENCES price_list (price_list_id),
    sku_id uuid NOT NULL REFERENCES sku (sku_id),
    unit_price numeric(19,4) NOT NULL CHECK (unit_price >= 0),
    currency char(3) NOT NULL,
    valid_from timestamptz,
    valid_to timestamptz,
    UNIQUE (price_list_id, sku_id),
    CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_to > valid_from)
);

CREATE TABLE base_price (
    base_price_id uuid PRIMARY KEY,
    sku_id uuid NOT NULL REFERENCES sku (sku_id),
    amount numeric(19,4) NOT NULL CHECK (amount >= 0),
    currency char(3) NOT NULL,
    valid_from timestamptz NOT NULL,
    valid_to timestamptz,
    created_at timestamptz NOT NULL,
    CHECK (valid_to IS NULL OR valid_to > valid_from)
);

CREATE TABLE customer_terms (
    terms_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    customer_account_id uuid NOT NULL,
    credit_days integer NOT NULL DEFAULT 0 CHECK (credit_days >= 0),
    currency char(3) NOT NULL,
    valid_from timestamptz NOT NULL,
    valid_to timestamptz,
    created_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    CHECK (valid_to IS NULL OR valid_to > valid_from)
);

CREATE TABLE customer_terms_price_list (
    terms_id uuid PRIMARY KEY REFERENCES customer_terms (terms_id) ON DELETE CASCADE,
    price_list_id uuid NOT NULL REFERENCES price_list (price_list_id)
);

CREATE TABLE promotion (
    promotion_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    code varchar(80) NOT NULL,
    name varchar(160) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('DRAFT','SCHEDULED','ACTIVE','EXPIRED','RETIRED')),
    starts_at timestamptz NOT NULL,
    ends_at timestamptz NOT NULL,
    max_stackable boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (promotion_id, workspace_id),
    UNIQUE (workspace_id, code),
    CHECK (ends_at > starts_at)
);

CREATE TABLE promotion_sku (
promotion_sku_id uuid PRIMARY KEY,
    promotion_id uuid NOT NULL REFERENCES promotion (promotion_id),
    sku_id uuid NOT NULL REFERENCES sku (sku_id),
    discount_kind varchar(32) NOT NULL CHECK (discount_kind IN ('PERCENT','FIXED')),
    discount_value numeric(19,4) NOT NULL CHECK (discount_value > 0),
    UNIQUE (promotion_id, sku_id)
);

CREATE INDEX ix_sku_product_status ON sku (product_id, status);
CREATE INDEX ix_product_variant_family ON product_variant (product_family_id, status, name, variant_id);
CREATE INDEX ix_sku_family_status ON sku (product_family_id, status, code, sku_id);
CREATE INDEX ix_sku_variant_assignment ON sku_variant_assignment (variant_id, sku_id);
CREATE INDEX ix_sku_gtin_resolution ON sku (gtin, sku_id) WHERE status = 'ACTIVE';
CREATE INDEX ix_price_list_item_sku ON price_list_item (sku_id);
CREATE INDEX ix_base_price_sku_validity ON base_price (sku_id, valid_from, valid_to);
CREATE INDEX ix_promotion_scope_status ON promotion (workspace_id, status, starts_at, ends_at);

CREATE FUNCTION validate_sku_family_scope()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM product p JOIN product_family f
        ON (f.workspace_id)=(p.workspace_id)
        WHERE p.product_id=NEW.product_id AND f.product_family_id=NEW.product_family_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='SKU product and family must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_sku_family_scope BEFORE INSERT OR UPDATE OF product_id, product_family_id ON sku
FOR EACH ROW EXECUTE FUNCTION validate_sku_family_scope();

CREATE FUNCTION validate_sku_variant_family()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sku s JOIN product_variant v ON v.product_family_id=s.product_family_id
        WHERE s.sku_id=NEW.sku_id AND v.variant_id=NEW.variant_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='SKU and variant must share a family';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_sku_variant_family BEFORE INSERT OR UPDATE ON sku_variant_assignment
FOR EACH ROW EXECUTE FUNCTION validate_sku_variant_family();

CREATE FUNCTION validate_customer_terms_price_list_scope()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM customer_terms t JOIN price_list p ON p.workspace_id=t.workspace_id
        WHERE t.terms_id=NEW.terms_id AND p.price_list_id=NEW.price_list_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Customer terms and price list must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_customer_terms_price_list_scope BEFORE INSERT OR UPDATE ON customer_terms_price_list
FOR EACH ROW EXECUTE FUNCTION validate_customer_terms_price_list_scope();

CREATE FUNCTION validate_price_list_item_scope()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM price_list p JOIN sku s ON s.sku_id=NEW.sku_id
        JOIN product_family f ON f.product_family_id=s.product_family_id
            AND (f.workspace_id)=(p.workspace_id)
        WHERE p.price_list_id=NEW.price_list_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Price list and SKU must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_price_list_item_scope BEFORE INSERT OR UPDATE OF price_list_id, sku_id ON price_list_item
FOR EACH ROW EXECUTE FUNCTION validate_price_list_item_scope();

CREATE FUNCTION validate_promotion_sku_scope()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM promotion p JOIN sku s ON s.sku_id=NEW.sku_id
        JOIN product_family f ON f.product_family_id=s.product_family_id
            AND (f.workspace_id)=(p.workspace_id)
        WHERE p.promotion_id=NEW.promotion_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Promotion and SKU must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_promotion_sku_scope BEFORE INSERT OR UPDATE OF promotion_id, sku_id ON promotion_sku
FOR EACH ROW EXECUTE FUNCTION validate_promotion_sku_scope();

CREATE FUNCTION reject_catalog_scope_move()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Authoritative scope and parent identity are immutable';
END;
$$;

CREATE TRIGGER keep_product_scope BEFORE UPDATE OF product_id, workspace_id ON product
FOR EACH ROW WHEN ((OLD.product_id, OLD.workspace_id) IS DISTINCT FROM (NEW.product_id, NEW.workspace_id))
EXECUTE FUNCTION reject_catalog_scope_move();

CREATE TRIGGER keep_product_family_scope BEFORE UPDATE OF product_family_id, workspace_id ON product_family
FOR EACH ROW WHEN ((OLD.product_family_id, OLD.workspace_id) IS DISTINCT FROM (NEW.product_family_id, NEW.workspace_id))
EXECUTE FUNCTION reject_catalog_scope_move();

CREATE TRIGGER keep_product_variant_scope BEFORE UPDATE OF variant_id, product_family_id ON product_variant
FOR EACH ROW WHEN ((OLD.variant_id, OLD.product_family_id) IS DISTINCT FROM (NEW.variant_id, NEW.product_family_id))
EXECUTE FUNCTION reject_catalog_scope_move();

CREATE TRIGGER keep_sku_scope BEFORE UPDATE OF sku_id, product_id, product_family_id ON sku
FOR EACH ROW WHEN ((OLD.sku_id, OLD.product_id, OLD.product_family_id) IS DISTINCT FROM (NEW.sku_id, NEW.product_id, NEW.product_family_id))
EXECUTE FUNCTION reject_catalog_scope_move();

CREATE TRIGGER keep_price_list_scope BEFORE UPDATE OF price_list_id, workspace_id ON price_list
FOR EACH ROW WHEN ((OLD.price_list_id, OLD.workspace_id) IS DISTINCT FROM (NEW.price_list_id, NEW.workspace_id))
EXECUTE FUNCTION reject_catalog_scope_move();

CREATE TRIGGER keep_promotion_scope BEFORE UPDATE OF promotion_id, workspace_id ON promotion
FOR EACH ROW WHEN ((OLD.promotion_id, OLD.workspace_id) IS DISTINCT FROM (NEW.promotion_id, NEW.workspace_id))
EXECUTE FUNCTION reject_catalog_scope_move();

CREATE TRIGGER keep_customer_terms_scope BEFORE UPDATE OF terms_id, workspace_id ON customer_terms
FOR EACH ROW WHEN ((OLD.terms_id, OLD.workspace_id) IS DISTINCT FROM (NEW.terms_id, NEW.workspace_id))
EXECUTE FUNCTION reject_catalog_scope_move();
