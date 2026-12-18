-- TARGET / BC-06 Fulfillment & Delivery / shared PostgreSQL
-- sales_order_id, physical_allocation_id, sku_id, customer_account_id and
-- buyer_relationship_id are stable non-owning references.

CREATE TABLE fulfillment (
    fulfillment_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    sales_order_id uuid NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('PLANNED','ALLOCATED','PICKING','PICKED','PACKED','STAGED','READY_FOR_DISPATCH','HANDED_OVER','COMPLETED','SHORTAGE','HOLD','CANCELLED')),
    planned_at timestamptz NOT NULL,
    started_at timestamptz,
    completed_at timestamptz,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (fulfillment_id, tenant_id, workspace_id)
);

CREATE TABLE fulfillment_line (
    line_id uuid PRIMARY KEY,
    fulfillment_id uuid NOT NULL REFERENCES fulfillment (fulfillment_id),
    sku_id uuid NOT NULL,
    physical_allocation_id uuid NOT NULL,
    planned_quantity numeric(19,6) NOT NULL CHECK (planned_quantity > 0),
    picked_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (picked_quantity >= 0 AND picked_quantity <= planned_quantity),
    UNIQUE (fulfillment_id, sku_id)
);

CREATE TABLE picking_result (
    picking_result_id uuid PRIMARY KEY,
    fulfillment_id uuid NOT NULL REFERENCES fulfillment (fulfillment_id),
    status varchar(32) NOT NULL CHECK (status IN ('STARTED','CONFIRMED','DISCREPANCY')),
    picker_identity_id uuid NOT NULL,
    started_at timestamptz NOT NULL,
    completed_at timestamptz
);

CREATE TABLE picking_discrepancy (
    discrepancy_id uuid PRIMARY KEY,
    picking_result_id uuid NOT NULL REFERENCES picking_result (picking_result_id),
    fulfillment_line_id uuid NOT NULL REFERENCES fulfillment_line (line_id),
    kind varchar(32) NOT NULL CHECK (kind IN ('SHORT','DAMAGED','WRONG_LOT','OTHER')),
    quantity numeric(19,6) NOT NULL CHECK (quantity > 0),
    resolution varchar(500),
    resolved_at timestamptz
);

CREATE TABLE delivery (
delivery_id uuid PRIMARY KEY,
    fulfillment_id uuid NOT NULL REFERENCES fulfillment (fulfillment_id),
    status varchar(32) NOT NULL CHECK (status IN ('PLANNED','SCHEDULED','DISPATCHED','IN_TRANSIT','ATTEMPTED','DELIVERED','PARTIALLY_DELIVERED','ATTEMPT_FAILED','RESCHEDULED','CANCELLED','FAILED_FINAL')),
    destination_snapshot jsonb NOT NULL,
    scheduled_at timestamptz,
    dispatched_at timestamptz,
    delivered_at timestamptz,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0)
);

CREATE TABLE delivery_assignment (
    assignment_id uuid PRIMARY KEY,
    delivery_id uuid NOT NULL REFERENCES delivery (delivery_id),
    operator_id uuid NOT NULL,
    vehicle_reference varchar(120),
    assigned_at timestamptz NOT NULL,
    unassigned_at timestamptz
);

CREATE TABLE delivery_attempt (
    attempt_id uuid PRIMARY KEY,
    delivery_id uuid NOT NULL REFERENCES delivery (delivery_id),
    attempt_number integer NOT NULL CHECK (attempt_number > 0),
    outcome varchar(32) NOT NULL CHECK (outcome IN ('PENDING','DELIVERED','PARTIALLY_DELIVERED','ATTEMPT_FAILED','REFUSED','ABSENT')),
    attempted_at timestamptz NOT NULL,
    notes varchar(1000),
    UNIQUE (delivery_id, attempt_number),
    UNIQUE (attempt_id, delivery_id)
);

CREATE TABLE delivery_attempt_line (
    line_id uuid PRIMARY KEY,
    attempt_id uuid NOT NULL REFERENCES delivery_attempt (attempt_id),
    fulfillment_line_id uuid NOT NULL REFERENCES fulfillment_line (line_id),
    sku_id uuid NOT NULL,
    attempted_quantity numeric(19,6) NOT NULL CHECK (attempted_quantity > 0),
    received_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (received_quantity >= 0 AND received_quantity <= attempted_quantity),
    UNIQUE (attempt_id, fulfillment_line_id)
);

CREATE TABLE delivery_quantity_outcome (
    outcome_id uuid PRIMARY KEY,
    attempt_id uuid NOT NULL REFERENCES delivery_attempt (attempt_id),
    sku_id uuid NOT NULL,
    fulfilled_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (fulfilled_quantity >= 0),
    short_quantity numeric(19,6) NOT NULL DEFAULT 0 CHECK (short_quantity >= 0),
    reason varchar(500),
    UNIQUE (attempt_id, sku_id)
);

CREATE TABLE delivery_handoff_token (
delivery_handoff_token_id uuid PRIMARY KEY,
    delivery_attempt_id uuid NOT NULL REFERENCES delivery_attempt (attempt_id),
    customer_account_id uuid NOT NULL,
    token_hash char(64) NOT NULL,
    issued_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('ACTIVE','REPLACED','EXPIRED','CONSUMED')),
    created_at timestamptz NOT NULL,
    UNIQUE (delivery_handoff_token_id, delivery_attempt_id),
    CHECK (expires_at > issued_at),
    CHECK (token_hash ~ '^[0-9a-f]{64}$')
);

CREATE TABLE delivery_handoff_command (
    delivery_handoff_token_id uuid PRIMARY KEY REFERENCES delivery_handoff_token (delivery_handoff_token_id),
    workspace_id uuid NOT NULL,
    issuer_operator_id uuid NOT NULL,
    idempotency_key varchar(160) NOT NULL,
    UNIQUE (workspace_id, issuer_operator_id, idempotency_key)
);

ALTER TABLE delivery_handoff_token
    ADD FOREIGN KEY (delivery_handoff_token_id)
        REFERENCES delivery_handoff_command (delivery_handoff_token_id) DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE buyer_receipt_fact (
buyer_receipt_fact_id uuid PRIMARY KEY,
    delivery_attempt_id uuid NOT NULL REFERENCES delivery_attempt (attempt_id),
    buyer_relationship_id uuid NOT NULL,
    handoff_token_id uuid NOT NULL,
    decision varchar(32) NOT NULL CHECK (decision IN ('ACCEPTED','DISPUTED')),
    driver_delivered_quantity numeric(19,6) NOT NULL CHECK (driver_delivered_quantity >= 0),
    accepted_quantity numeric(19,6) NOT NULL CHECK (accepted_quantity >= 0),
    reason varchar(2000),
    occurred_at timestamptz NOT NULL,
    idempotency_key varchar(160) NOT NULL,
    UNIQUE (delivery_attempt_id),
    UNIQUE (handoff_token_id),
    UNIQUE (buyer_relationship_id, idempotency_key),
    FOREIGN KEY (handoff_token_id,delivery_attempt_id)
        REFERENCES delivery_handoff_token (delivery_handoff_token_id,delivery_attempt_id),
    CHECK (accepted_quantity <= driver_delivered_quantity)
);

CREATE TABLE proof_of_delivery (
    pod_id uuid PRIMARY KEY,
    delivery_id uuid NOT NULL REFERENCES delivery (delivery_id),
    status varchar(32) NOT NULL CHECK (status IN ('CAPTURED','SEALED','REJECTED')),
    recipient_name varchar(200),
    signature_object_key varchar(500),
    captured_at timestamptz NOT NULL,
    sealed_at timestamptz,
    UNIQUE (delivery_id)
);

CREATE TABLE proof_of_delivery_addendum (
    addendum_id uuid PRIMARY KEY,
    pod_id uuid NOT NULL REFERENCES proof_of_delivery (pod_id),
    reason varchar(500) NOT NULL,
    evidence_object_key varchar(500),
    appended_by_identity_id uuid NOT NULL,
    appended_at timestamptz NOT NULL
);

CREATE TABLE temperature_evidence (
    evidence_id uuid PRIMARY KEY,
    delivery_id uuid NOT NULL REFERENCES delivery (delivery_id),
    captured_at timestamptz NOT NULL,
    temperature_celsius numeric(8,3) NOT NULL,
    source varchar(80) NOT NULL,
    evidence_metadata jsonb,
    UNIQUE (delivery_id, captured_at, source)
);

CREATE TABLE temperature_excursion (
    excursion_id uuid PRIMARY KEY,
    delivery_id uuid NOT NULL REFERENCES delivery (delivery_id),
    evidence_id uuid REFERENCES temperature_evidence (evidence_id),
    status varchar(32) NOT NULL CHECK (status IN ('OPEN','HOLD','DISPOSITIONED','CLOSED')),
    reason varchar(500) NOT NULL,
    opened_at timestamptz NOT NULL,
    closed_at timestamptz
);

CREATE TABLE continuation_delivery (
continuation_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    parent_delivery_id uuid NOT NULL REFERENCES delivery (delivery_id),
    child_delivery_id uuid NOT NULL REFERENCES delivery (delivery_id),
    remaining_snapshot jsonb NOT NULL,
    opened_at timestamptz NOT NULL,
    idempotency_key varchar(160) NOT NULL,
    UNIQUE (parent_delivery_id),
    UNIQUE (child_delivery_id),
    UNIQUE (workspace_id, idempotency_key),
    CHECK (parent_delivery_id <> child_delivery_id)
);

CREATE INDEX ix_fulfillment_scope_status ON fulfillment (tenant_id, workspace_id, status);
CREATE INDEX ix_delivery_fulfillment_status ON delivery (fulfillment_id, status);
CREATE INDEX ix_delivery_attempt_delivery ON delivery_attempt (delivery_id, attempt_number);
CREATE UNIQUE INDEX uq_delivery_assignment_active
    ON delivery_assignment (delivery_id)
    WHERE unassigned_at IS NULL;
CREATE UNIQUE INDEX uq_delivery_handoff_token_active
    ON delivery_handoff_token (delivery_attempt_id)
    WHERE status = 'ACTIVE';
CREATE INDEX ix_delivery_handoff_token_lookup ON delivery_handoff_token (delivery_attempt_id, status, expires_at);
CREATE INDEX ix_buyer_receipt_attempt ON buyer_receipt_fact (delivery_attempt_id, occurred_at);
CREATE INDEX ix_temperature_evidence_delivery_time ON temperature_evidence (delivery_id, captured_at);

CREATE FUNCTION validate_handoff_command_workspace()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM delivery_handoff_token t
        JOIN delivery_attempt a ON a.attempt_id=t.delivery_attempt_id
        JOIN delivery d ON d.delivery_id=a.delivery_id
        JOIN fulfillment f ON f.fulfillment_id=d.fulfillment_id
        WHERE t.delivery_handoff_token_id=NEW.delivery_handoff_token_id AND f.workspace_id=NEW.workspace_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Handoff command and attempt must share Workspace';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_handoff_command_workspace BEFORE INSERT OR UPDATE OF delivery_handoff_token_id, workspace_id ON delivery_handoff_command
FOR EACH ROW EXECUTE FUNCTION validate_handoff_command_workspace();

CREATE FUNCTION validate_continuation_workspace()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM delivery parent
        JOIN fulfillment pf ON pf.fulfillment_id=parent.fulfillment_id
        JOIN delivery child ON child.delivery_id=NEW.child_delivery_id
        JOIN fulfillment cf ON cf.fulfillment_id=child.fulfillment_id
            AND (cf.tenant_id,cf.workspace_id)=(pf.tenant_id,pf.workspace_id)
        WHERE parent.delivery_id=NEW.parent_delivery_id AND pf.workspace_id=NEW.workspace_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Continuation deliveries must share scope';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_continuation_workspace BEFORE INSERT OR UPDATE OF workspace_id,parent_delivery_id,child_delivery_id ON continuation_delivery
FOR EACH ROW EXECUTE FUNCTION validate_continuation_workspace();

CREATE FUNCTION reject_delivery_scope_move()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Authoritative scope and parent identity are immutable';
END;
$$;

CREATE TRIGGER keep_fulfillment_scope BEFORE UPDATE OF fulfillment_id, tenant_id, workspace_id ON fulfillment
FOR EACH ROW WHEN ((OLD.fulfillment_id, OLD.tenant_id, OLD.workspace_id) IS DISTINCT FROM (NEW.fulfillment_id, NEW.tenant_id, NEW.workspace_id))
EXECUTE FUNCTION reject_delivery_scope_move();

CREATE TRIGGER keep_delivery_scope BEFORE UPDATE OF delivery_id, fulfillment_id ON delivery
FOR EACH ROW WHEN ((OLD.delivery_id, OLD.fulfillment_id) IS DISTINCT FROM (NEW.delivery_id, NEW.fulfillment_id))
EXECUTE FUNCTION reject_delivery_scope_move();

CREATE TRIGGER keep_delivery_attempt_scope BEFORE UPDATE OF attempt_id, delivery_id ON delivery_attempt
FOR EACH ROW WHEN ((OLD.attempt_id, OLD.delivery_id) IS DISTINCT FROM (NEW.attempt_id, NEW.delivery_id))
EXECUTE FUNCTION reject_delivery_scope_move();

CREATE TRIGGER keep_delivery_handoff_token_scope BEFORE UPDATE OF delivery_handoff_token_id, delivery_attempt_id, customer_account_id ON delivery_handoff_token
FOR EACH ROW WHEN ((OLD.delivery_handoff_token_id, OLD.delivery_attempt_id, OLD.customer_account_id) IS DISTINCT FROM (NEW.delivery_handoff_token_id, NEW.delivery_attempt_id, NEW.customer_account_id))
EXECUTE FUNCTION reject_delivery_scope_move();

CREATE TRIGGER keep_delivery_handoff_command_identity BEFORE UPDATE ON delivery_handoff_command
FOR EACH ROW WHEN ((OLD.delivery_handoff_token_id,OLD.workspace_id,OLD.issuer_operator_id,OLD.idempotency_key)
                   IS DISTINCT FROM (NEW.delivery_handoff_token_id,NEW.workspace_id,NEW.issuer_operator_id,NEW.idempotency_key))
EXECUTE FUNCTION reject_delivery_scope_move();
