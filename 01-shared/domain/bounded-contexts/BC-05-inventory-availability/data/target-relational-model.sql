-- TARGET / BC-05 Inventory Availability / shared PostgreSQL
-- commitment_id and sku_id are stable non-owning references; local FKs are warehouse-owned.
-- Scope is carried on root bridges only; simple warehouse-owned children derive it from parent.

CREATE TABLE warehouse (
    warehouse_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    code varchar(80) NOT NULL,
    name varchar(160) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('ACTIVE','INACTIVE')),
    timezone varchar(80) NOT NULL,
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (warehouse_id, tenant_id, workspace_id),
    UNIQUE (tenant_id, code)
);

CREATE TABLE inventory_lot (
lot_id uuid PRIMARY KEY,
    warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    sku_id uuid NOT NULL,
    lot_code varchar(120) NOT NULL,
    expires_at timestamptz,
    on_hand_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (on_hand_quantity >= 0),
    held_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (held_quantity >= 0),
    status varchar(32) NOT NULL CHECK (status IN ('AVAILABLE','HOLD','QUARANTINE','DAMAGED','WASTE','EXPIRED','IN_TRANSIT')),
    received_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (warehouse_id, lot_code)
);

CREATE TABLE inventory_position (
    position_id uuid PRIMARY KEY,
    warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    sku_id uuid NOT NULL,
    on_hand_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (on_hand_quantity >= 0),
    reserved_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (reserved_quantity >= 0),
    held_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (held_quantity >= 0),
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (warehouse_id, sku_id),
    CHECK (reserved_quantity <= on_hand_quantity),
    CHECK (held_quantity <= on_hand_quantity),
    CHECK (reserved_quantity + held_quantity <= on_hand_quantity)
);

CREATE TABLE inventory_movement (
    movement_id uuid PRIMARY KEY,
    warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    lot_id uuid REFERENCES inventory_lot (lot_id),
    sku_id uuid NOT NULL,
    kind varchar(32) NOT NULL CHECK (kind IN ('RECEIPT','RESERVATION','RELEASE','PICK','ADJUSTMENT','TRANSFER_OUT','TRANSFER_IN','DISPOSAL')),
    quantity numeric(19,6) NOT NULL CHECK (quantity > 0),
    reference_type varchar(80),
    reference_id uuid,
    occurred_at timestamptz NOT NULL
);

CREATE TABLE safety_stock_policy (
    policy_id uuid PRIMARY KEY,
    warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    sku_id uuid NOT NULL,
    minimum_quantity numeric(19,6) NOT NULL CHECK (minimum_quantity >= 0),
    valid_from timestamptz NOT NULL,
    valid_to timestamptz,
    UNIQUE (warehouse_id, sku_id, valid_from),
    CHECK (valid_to IS NULL OR valid_to > valid_from)
);

CREATE TABLE inventory_backing (
    backing_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    commercial_commitment_id uuid NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('REQUESTED','BACKED','RELEASED','CONSUMED','FAILED')),
    requested_at timestamptz NOT NULL,
    completed_at timestamptz,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (backing_id, tenant_id, workspace_id),
    UNIQUE (commercial_commitment_id)
);

CREATE TABLE inventory_backing_line (
line_id uuid PRIMARY KEY,
    backing_id uuid NOT NULL REFERENCES inventory_backing (backing_id),
    warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    sku_id uuid NOT NULL,
    requested_quantity numeric(19,6) NOT NULL CHECK (requested_quantity > 0),
    backed_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (backed_quantity >= 0 AND backed_quantity <= requested_quantity),
    UNIQUE (backing_id, warehouse_id, sku_id)
);

CREATE TABLE physical_allocation (
allocation_id uuid PRIMARY KEY,
    backing_id uuid NOT NULL REFERENCES inventory_backing (backing_id),
    status varchar(32) NOT NULL CHECK (status IN ('ALLOCATED','RELEASED','CONSUMED')),
    allocated_at timestamptz NOT NULL,
    released_at timestamptz,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0)
);

CREATE TABLE physical_allocation_line (
line_id uuid PRIMARY KEY,
    allocation_id uuid NOT NULL REFERENCES physical_allocation (allocation_id),
    lot_id uuid NOT NULL REFERENCES inventory_lot (lot_id),
    quantity numeric(19,6) NOT NULL CHECK (quantity > 0),
    consumed_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (consumed_quantity >= 0 AND consumed_quantity <= quantity),
    UNIQUE (allocation_id, lot_id)
);

CREATE TABLE inventory_adjustment (
    adjustment_id uuid PRIMARY KEY,
    warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    lot_id uuid REFERENCES inventory_lot (lot_id),
    sku_id uuid NOT NULL,
    quantity_delta numeric(19,6) NOT NULL CHECK (quantity_delta <> 0),
    reason varchar(500) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('PENDING','APPROVED','APPLIED','REJECTED')),
    requested_by_identity_id uuid NOT NULL,
    approved_at timestamptz,
    applied_at timestamptz
);

CREATE TABLE warehouse_transfer (
transfer_id uuid PRIMARY KEY,
    source_warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    destination_warehouse_id uuid NOT NULL REFERENCES warehouse (warehouse_id),
    status varchar(32) NOT NULL CHECK (status IN ('REQUESTED','IN_TRANSIT','RECEIVED')),
    requested_at timestamptz NOT NULL,
    in_transit_at timestamptz,
    received_at timestamptz,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    CHECK (source_warehouse_id <> destination_warehouse_id)
);

CREATE TABLE warehouse_transfer_line (
    line_id uuid PRIMARY KEY,
    transfer_id uuid NOT NULL REFERENCES warehouse_transfer (transfer_id),
    sku_id uuid NOT NULL,
    quantity numeric(19,6) NOT NULL CHECK (quantity > 0),
    received_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (received_quantity >= 0 AND received_quantity <= quantity),
    UNIQUE (transfer_id, sku_id)
);

CREATE TABLE lot_disposition (
    disposition_id uuid PRIMARY KEY,
    lot_id uuid NOT NULL REFERENCES inventory_lot (lot_id),
    kind varchar(32) NOT NULL CHECK (kind IN ('HOLD','RELEASE','DISPOSE','RETURN')),
    reason varchar(500) NOT NULL,
    quantity numeric(19,6) NOT NULL CHECK (quantity > 0),
    created_by_identity_id uuid NOT NULL,
    created_at timestamptz NOT NULL
);

CREATE INDEX ix_inventory_lot_fefo ON inventory_lot (warehouse_id, sku_id, expires_at, status);
CREATE INDEX ix_inventory_position_sku ON inventory_position (warehouse_id, sku_id);
CREATE INDEX ix_inventory_movement_reference ON inventory_movement (reference_type, reference_id);
CREATE INDEX ix_backing_commitment_status ON inventory_backing (commercial_commitment_id, status);
CREATE INDEX ix_transfer_source_status ON warehouse_transfer (source_warehouse_id, status);

COMMENT ON COLUMN inventory_position.reserved_quantity IS
    'Projection of active InventoryReservation protection. inventory_backing and its lines establish this amount; do not subtract both.';
COMMENT ON COLUMN inventory_position.held_quantity IS
    'Physical non-sellable quantity. Sellable availability subtracts it once before reservation and safety-stock protection.';

CREATE FUNCTION validate_inventory_backing_warehouse()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM inventory_backing b JOIN warehouse w
        ON (b.tenant_id,b.workspace_id)=(w.tenant_id,w.workspace_id)
        WHERE b.backing_id=NEW.backing_id AND w.warehouse_id=NEW.warehouse_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Backing and warehouse must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_inventory_backing_warehouse BEFORE INSERT OR UPDATE OF backing_id, warehouse_id ON inventory_backing_line
FOR EACH ROW EXECUTE FUNCTION validate_inventory_backing_warehouse();

CREATE FUNCTION validate_allocation_lot_scope()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM physical_allocation a
        JOIN inventory_backing b ON b.backing_id=a.backing_id
        JOIN inventory_lot l ON l.lot_id=NEW.lot_id
        JOIN warehouse w ON w.warehouse_id=l.warehouse_id
            AND (w.tenant_id,w.workspace_id)=(b.tenant_id,b.workspace_id)
        WHERE a.allocation_id=NEW.allocation_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Allocation and lot must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_allocation_lot_scope BEFORE INSERT OR UPDATE OF allocation_id, lot_id ON physical_allocation_line
FOR EACH ROW EXECUTE FUNCTION validate_allocation_lot_scope();

CREATE FUNCTION validate_warehouse_transfer_scope()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM warehouse source JOIN warehouse target
        ON (source.tenant_id,source.workspace_id)=(target.tenant_id,target.workspace_id)
        WHERE source.warehouse_id=NEW.source_warehouse_id AND target.warehouse_id=NEW.destination_warehouse_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Transfer warehouses must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_warehouse_transfer_scope BEFORE INSERT OR UPDATE OF source_warehouse_id, destination_warehouse_id ON warehouse_transfer
FOR EACH ROW EXECUTE FUNCTION validate_warehouse_transfer_scope();

CREATE FUNCTION reject_inventory_scope_move()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Authoritative scope and parent identity are immutable';
END;
$$;

CREATE TRIGGER keep_warehouse_scope BEFORE UPDATE OF warehouse_id, tenant_id, workspace_id ON warehouse
FOR EACH ROW WHEN ((OLD.warehouse_id, OLD.tenant_id, OLD.workspace_id) IS DISTINCT FROM (NEW.warehouse_id, NEW.tenant_id, NEW.workspace_id))
EXECUTE FUNCTION reject_inventory_scope_move();

CREATE TRIGGER keep_inventory_backing_scope BEFORE UPDATE OF backing_id, tenant_id, workspace_id ON inventory_backing
FOR EACH ROW WHEN ((OLD.backing_id, OLD.tenant_id, OLD.workspace_id) IS DISTINCT FROM (NEW.backing_id, NEW.tenant_id, NEW.workspace_id))
EXECUTE FUNCTION reject_inventory_scope_move();

CREATE TRIGGER keep_inventory_lot_scope BEFORE UPDATE OF lot_id, warehouse_id, sku_id ON inventory_lot
FOR EACH ROW WHEN ((OLD.lot_id, OLD.warehouse_id, OLD.sku_id) IS DISTINCT FROM (NEW.lot_id, NEW.warehouse_id, NEW.sku_id))
EXECUTE FUNCTION reject_inventory_scope_move();

CREATE TRIGGER keep_physical_allocation_scope BEFORE UPDATE OF allocation_id, backing_id ON physical_allocation
FOR EACH ROW WHEN ((OLD.allocation_id, OLD.backing_id) IS DISTINCT FROM (NEW.allocation_id, NEW.backing_id))
EXECUTE FUNCTION reject_inventory_scope_move();
