-- TARGET / BC-02 Customer & Buyer Relationships / shared PostgreSQL
-- human_identity_id, tenant_id and workspace_id are stable non-owning references.

CREATE TABLE customer_account (
    customer_account_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    legal_name varchar(200) NOT NULL,
    tax_identifier varchar(80),
    status varchar(32) NOT NULL CHECK (status IN ('PROSPECT','ACTIVE','SUSPENDED','CLOSED')),
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (customer_account_id, tenant_id, workspace_id),
    UNIQUE (tenant_id, tax_identifier)
);

CREATE TABLE customer_contact (
    contact_id uuid PRIMARY KEY,
    customer_account_id uuid NOT NULL,
    human_identity_id uuid NOT NULL,
    role varchar(32) NOT NULL CHECK (role IN ('BUYER','BILLING','RECEIVING','ADMIN','OTHER')),
    status varchar(32) NOT NULL CHECK (status IN ('ACTIVE','REMOVED')),
    created_at timestamptz NOT NULL,
    UNIQUE (customer_account_id, human_identity_id, role)
);

CREATE TABLE customer_address (
    address_id uuid PRIMARY KEY,
    customer_account_id uuid NOT NULL REFERENCES customer_account (customer_account_id),
    kind varchar(32) NOT NULL CHECK (kind IN ('BILLING','SHIPPING','REGISTERED','OTHER')),
    line1 varchar(240) NOT NULL,
    line2 varchar(240),
    district_code varchar(32),
    province_code varchar(32),
    department_code varchar(32),
    postal_code varchar(32),
    recipient_name varchar(200),
    is_default boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL
);

CREATE TABLE buyer_relationship (
relationship_id uuid PRIMARY KEY,
    customer_account_id uuid NOT NULL REFERENCES customer_account (customer_account_id),
    human_identity_id uuid NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('PENDING','ACTIVE','SUSPENDED','REVOKED')),
    requested_at timestamptz NOT NULL,
    approved_at timestamptz,
    revoked_at timestamptz,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (customer_account_id, human_identity_id)
);

CREATE TABLE buyer_relationship_history (
    history_id uuid PRIMARY KEY,
    relationship_id uuid NOT NULL REFERENCES buyer_relationship (relationship_id),
    from_status varchar(32),
    to_status varchar(32) NOT NULL,
    reason varchar(500),
    changed_by_identity_id uuid,
    changed_at timestamptz NOT NULL
);

CREATE INDEX ix_customer_account_scope_status ON customer_account (tenant_id, workspace_id, status);
CREATE INDEX ix_buyer_relationship_customer ON buyer_relationship (customer_account_id, status);
CREATE INDEX ix_customer_address_account_kind ON customer_address (customer_account_id, kind);

CREATE FUNCTION reject_customer_scope_move()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Authoritative scope and parent identity are immutable';
END;
$$;

CREATE TRIGGER keep_customer_account_scope BEFORE UPDATE OF customer_account_id, tenant_id, workspace_id ON customer_account
FOR EACH ROW WHEN ((OLD.customer_account_id, OLD.tenant_id, OLD.workspace_id) IS DISTINCT FROM (NEW.customer_account_id, NEW.tenant_id, NEW.workspace_id))
EXECUTE FUNCTION reject_customer_scope_move();

CREATE TRIGGER keep_buyer_relationship_identity BEFORE UPDATE OF relationship_id,customer_account_id,human_identity_id ON buyer_relationship
FOR EACH ROW WHEN ((OLD.relationship_id,OLD.customer_account_id,OLD.human_identity_id)
                   IS DISTINCT FROM (NEW.relationship_id,NEW.customer_account_id,NEW.human_identity_id))
EXECUTE FUNCTION reject_customer_scope_move();
