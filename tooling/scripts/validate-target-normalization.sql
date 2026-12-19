-- Synthetic negative and positive cases for the normalized TARGET keys.
BEGIN;
DO $$
DECLARE
    ta uuid := gen_random_uuid(); tb uuid := gen_random_uuid();
    wa uuid := gen_random_uuid(); wb uuid := gen_random_uuid();
    person uuid := gen_random_uuid(); membership uuid := gen_random_uuid();
    role_a uuid := gen_random_uuid(); role_b uuid := gen_random_uuid();
    account_a uuid := gen_random_uuid(); account_b uuid := gen_random_uuid();
    relationship_a uuid := gen_random_uuid();
    product_a uuid := gen_random_uuid(); product_b uuid := gen_random_uuid();
    family_a uuid := gen_random_uuid(); family_b uuid := gen_random_uuid();
    variant_a uuid := gen_random_uuid(); variant_b uuid := gen_random_uuid();
    sku_a uuid := gen_random_uuid(); sku_b uuid := gen_random_uuid();
    list_a uuid := gen_random_uuid(); promotion_a uuid := gen_random_uuid();
    warehouse_a uuid := gen_random_uuid(); warehouse_a2 uuid := gen_random_uuid(); warehouse_b uuid := gen_random_uuid();
    lot_a uuid := gen_random_uuid(); lot_b uuid := gen_random_uuid();
    backing_a uuid := gen_random_uuid(); allocation_a uuid := gen_random_uuid();
    fulfillment_a uuid := gen_random_uuid(); fulfillment_b uuid := gen_random_uuid();
    delivery_a uuid := gen_random_uuid(); delivery_a2 uuid := gen_random_uuid(); delivery_b uuid := gen_random_uuid();
    attempt_a uuid := gen_random_uuid(); attempt_b uuid := gen_random_uuid();
    token_a uuid := gen_random_uuid(); token_b uuid := gen_random_uuid();
    series_a uuid := gen_random_uuid(); series_a2 uuid := gen_random_uuid();
    doc_a uuid := gen_random_uuid(); doc_a2 uuid := gen_random_uuid();
BEGIN
    INSERT INTO tenant (tenant_id,legal_name,slug,status,created_at,updated_at) VALUES
        (ta,'Synthetic A','test-a','ACTIVE',now(),now()), (tb,'Synthetic B','test-b','ACTIVE',now(),now());
    INSERT INTO workspace (workspace_id,tenant_id,name,status,created_at,updated_at) VALUES
        (wa,ta,'Workspace A','ACTIVE',now(),now()), (wb,tb,'Workspace B','ACTIVE',now(),now());
    INSERT INTO human_identity (human_identity_id,email,normalized_email,status,created_at,updated_at)
        VALUES (person,'fixture@example.invalid','fixture@example.invalid','ACTIVE',now(),now());
    INSERT INTO workforce_membership (membership_id,workspace_id,human_identity_id,status,created_at,updated_at)
        VALUES (membership,wa,person,'ACTIVE',now(),now());
    INSERT INTO role_definition (role_id,workspace_id,code,name,status,created_at,updated_at) VALUES
        (role_a,wa,'SALES','Sales A','ACTIVE',now(),now()), (role_b,wb,'SALES','Sales B','ACTIVE',now(),now());
    INSERT INTO membership_role (assignment_id,membership_id,role_id,assigned_at)
        VALUES (gen_random_uuid(),membership,role_a,now());
    BEGIN
        INSERT INTO membership_role (assignment_id,membership_id,role_id,assigned_at)
            VALUES (gen_random_uuid(),membership,role_b,now());
        RAISE EXCEPTION 'Cross-Workspace membership role was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;

    INSERT INTO customer_account (customer_account_id,workspace_id,legal_name,status,created_at,updated_at) VALUES
        (account_a,wa,'Customer A','ACTIVE',now(),now()),(account_b,wb,'Customer B','ACTIVE',now(),now());
    INSERT INTO buyer_relationship (relationship_id,customer_account_id,human_identity_id,status,requested_at)
        VALUES (relationship_a,account_a,person,'ACTIVE',now());
    BEGIN
        INSERT INTO buyer_relationship (relationship_id,customer_account_id,human_identity_id,status,requested_at)
            VALUES (gen_random_uuid(),account_a,person,'ACTIVE',now());
        RAISE EXCEPTION 'Duplicate Buyer relationship was accepted';
    EXCEPTION WHEN unique_violation THEN NULL; END;

    INSERT INTO product (product_id,workspace_id,code,name,status,created_at,updated_at) VALUES
        (product_a,wa,'P','Product A','ACTIVE',now(),now()),(product_b,wb,'P','Product B','ACTIVE',now(),now());
    INSERT INTO product_family (product_family_id,workspace_id,family_code,name,category_id,brand_id,storage_family,status,created_at,updated_at) VALUES
        (family_a,wa,'F','Family A',gen_random_uuid(),gen_random_uuid(),'AMBIENT','ACTIVE',now(),now()),
        (family_b,wb,'F','Family B',gen_random_uuid(),gen_random_uuid(),'AMBIENT','ACTIVE',now(),now());
    INSERT INTO product_variant (variant_id,product_family_id,code,name,status,created_at,updated_at) VALUES
        (variant_a,family_a,'V','Variant A','ACTIVE',now(),now()),(variant_b,family_b,'V','Variant B','ACTIVE',now(),now());
    INSERT INTO sku (sku_id,product_id,product_family_id,code,name,unit_of_measure,temperature_band,status,created_at,updated_at) VALUES
        (sku_a,product_a,family_a,'SKU','SKU A','UNIT','AMBIENT','ACTIVE',now(),now()),
        (sku_b,product_b,family_b,'SKU','SKU B','UNIT','AMBIENT','ACTIVE',now(),now());
    INSERT INTO sku_variant_assignment (sku_id,variant_id) VALUES (sku_a,variant_a),(sku_b,variant_b);
    BEGIN
        INSERT INTO sku (sku_id,product_id,product_family_id,code,name,unit_of_measure,temperature_band,status,created_at,updated_at)
        VALUES (gen_random_uuid(),product_a,family_b,'BAD','Invalid','UNIT','AMBIENT','ACTIVE',now(),now());
        RAISE EXCEPTION 'Cross-scope SKU family was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    BEGIN
        UPDATE sku_variant_assignment SET variant_id=variant_b WHERE sku_id=sku_a;
        RAISE EXCEPTION 'Cross-family SKU variant was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    INSERT INTO price_list (price_list_id,workspace_id,code,name,currency,status,created_at,updated_at)
        VALUES (list_a,wa,'LIST','Price list','PEN','ACTIVE',now(),now());
    INSERT INTO price_list_item (item_id,price_list_id,sku_id,unit_price,currency)
        VALUES (gen_random_uuid(),list_a,sku_a,12.3456,'PEN');
    BEGIN
        INSERT INTO price_list_item (item_id,price_list_id,sku_id,unit_price,currency)
            VALUES (gen_random_uuid(),list_a,sku_b,12.3456,'PEN');
        RAISE EXCEPTION 'Cross-scope list price was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    INSERT INTO promotion (promotion_id,workspace_id,code,name,status,starts_at,ends_at,created_at,updated_at)
        VALUES (promotion_a,wa,'PROMO','Promotion','ACTIVE',now(),now()+interval '1 day',now(),now());
    INSERT INTO promotion_sku (promotion_sku_id,promotion_id,sku_id,discount_kind,discount_value)
        VALUES (gen_random_uuid(),promotion_a,sku_a,'PERCENT',5);
    BEGIN
        INSERT INTO promotion_sku (promotion_sku_id,promotion_id,sku_id,discount_kind,discount_value)
            VALUES (gen_random_uuid(),promotion_a,sku_b,'PERCENT',5);
        RAISE EXCEPTION 'Cross-scope promotion SKU was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;

    -- Optional commercial associations store only their two identities.
    INSERT INTO customer_terms (terms_id,workspace_id,customer_account_id,credit_days,currency,valid_from,created_at)
        VALUES (gen_random_uuid(),wa,account_a,0,'PEN',now(),now()),
               (gen_random_uuid(),wb,account_b,0,'PEN',now(),now());
    INSERT INTO customer_terms_price_list (terms_id,price_list_id)
        SELECT terms_id,list_a FROM customer_terms WHERE workspace_id=wa;
    BEGIN
        INSERT INTO customer_terms_price_list (terms_id,price_list_id)
            SELECT terms_id,list_a FROM customer_terms WHERE workspace_id=wb;
        RAISE EXCEPTION 'Cross-scope customer terms price list was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;

    INSERT INTO purchase_request (purchase_request_id,workspace_id,buyer_relationship_id,status,submitted_at,expires_at,created_at,updated_at)
        VALUES (gen_random_uuid(),wa,relationship_a,'SUBMITTED',now(),now()+interval '1 day',now(),now());
    INSERT INTO commercial_commitment (commitment_id,workspace_id,origin_type,buyer_relationship_id,status,committed_at)
        VALUES (gen_random_uuid(),wa,'PURCHASE_REQUEST',relationship_a,'ESTABLISHED',now()),
               (gen_random_uuid(),wa,'DIRECT_ORDER',relationship_a,'CONFIRMED',now());
    INSERT INTO commercial_commitment_purchase_request (commitment_id,purchase_request_id)
        SELECT c.commitment_id,r.purchase_request_id FROM commercial_commitment c CROSS JOIN purchase_request r
        WHERE c.origin_type='PURCHASE_REQUEST';
    BEGIN
        INSERT INTO commercial_commitment_purchase_request (commitment_id,purchase_request_id)
            SELECT c.commitment_id,r.purchase_request_id FROM commercial_commitment c CROSS JOIN purchase_request r
            WHERE c.origin_type='DIRECT_ORDER';
        RAISE EXCEPTION 'Direct Order accepted a Purchase Request association';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    BEGIN
        INSERT INTO commercial_commitment (commitment_id,workspace_id,origin_type,buyer_relationship_id,status,committed_at)
            VALUES (gen_random_uuid(),wa,'PURCHASE_REQUEST',relationship_a,'ESTABLISHED',now());
        SET CONSTRAINTS require_commitment_origin_root IMMEDIATE;
        RAISE EXCEPTION 'Approval-required commitment without a Purchase Request was accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    SET CONSTRAINTS require_commitment_origin_root DEFERRED;

    INSERT INTO notification_template (template_id,workspace_id,event_type,channel,version,content_snapshot,status,created_at)
        VALUES (gen_random_uuid(),wa,'ORDER_CONFIRMED','IN_APP',1,'{}','PUBLISHED',now());
    INSERT INTO notification (notification_id,workspace_id,event_id,event_type,status,scheduled_at)
        VALUES (gen_random_uuid(),wa,gen_random_uuid(),'ORDER_CONFIRMED','SCHEDULED',now()),
               (gen_random_uuid(),wb,gen_random_uuid(),'ORDER_CONFIRMED','SCHEDULED',now());
    INSERT INTO notification_template_binding (notification_id,template_id)
        SELECT n.notification_id,t.template_id FROM notification n CROSS JOIN notification_template t WHERE n.workspace_id=wa;
    BEGIN
        INSERT INTO notification_template_binding (notification_id,template_id)
            SELECT n.notification_id,t.template_id FROM notification n CROSS JOIN notification_template t WHERE n.workspace_id=wb;
        RAISE EXCEPTION 'Cross-scope notification template was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;

    INSERT INTO warehouse (warehouse_id,workspace_id,code,name,status,timezone,created_at,updated_at) VALUES
        (warehouse_a,wa,'W','Warehouse A','ACTIVE','UTC',now(),now()),
        (warehouse_a2,wa,'W2','Warehouse A2','ACTIVE','UTC',now(),now()),
        (warehouse_b,wb,'W','Warehouse B','ACTIVE','UTC',now(),now());
    INSERT INTO inventory_lot (lot_id,warehouse_id,sku_id,lot_code,on_hand_quantity,status,received_at) VALUES
        (lot_a,warehouse_a,sku_a,'BATCH',10,'AVAILABLE',now()),
        (lot_b,warehouse_b,sku_b,'BATCH',10,'AVAILABLE',now());
    INSERT INTO inventory_backing (backing_id,workspace_id,commercial_commitment_id,status,requested_at)
        VALUES (backing_a,wa,gen_random_uuid(),'BACKED',now());
    INSERT INTO inventory_backing_line (line_id,backing_id,warehouse_id,sku_id,requested_quantity,backed_quantity)
        VALUES (gen_random_uuid(),backing_a,warehouse_a,sku_a,5,5);
    BEGIN
        INSERT INTO inventory_backing_line (line_id,backing_id,warehouse_id,sku_id,requested_quantity,backed_quantity)
            VALUES (gen_random_uuid(),backing_a,warehouse_b,sku_b,5,5);
        RAISE EXCEPTION 'Cross-scope backing warehouse was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    INSERT INTO physical_allocation (allocation_id,backing_id,status,allocated_at)
        VALUES (allocation_a,backing_a,'ALLOCATED',now());
    INSERT INTO physical_allocation_line (line_id,allocation_id,lot_id,quantity)
        VALUES (gen_random_uuid(),allocation_a,lot_a,5);
    BEGIN
        INSERT INTO physical_allocation_line (line_id,allocation_id,lot_id,quantity)
            VALUES (gen_random_uuid(),allocation_a,lot_b,5);
        RAISE EXCEPTION 'Cross-scope allocation lot was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    INSERT INTO warehouse_transfer (transfer_id,source_warehouse_id,destination_warehouse_id,status,requested_at)
        VALUES (gen_random_uuid(),warehouse_a,warehouse_a2,'REQUESTED',now());
    BEGIN
        INSERT INTO warehouse_transfer (transfer_id,source_warehouse_id,destination_warehouse_id,status,requested_at)
            VALUES (gen_random_uuid(),warehouse_a,warehouse_b,'REQUESTED',now());
        RAISE EXCEPTION 'Cross-scope transfer was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;

    INSERT INTO fulfillment (fulfillment_id,workspace_id,sales_order_id,status,planned_at) VALUES
        (fulfillment_a,wa,gen_random_uuid(),'PLANNED',now()),(fulfillment_b,wb,gen_random_uuid(),'PLANNED',now());
    INSERT INTO delivery (delivery_id,fulfillment_id,status,destination_snapshot) VALUES
        (delivery_a,fulfillment_a,'PLANNED','{}'),(delivery_a2,fulfillment_a,'PLANNED','{}'),(delivery_b,fulfillment_b,'PLANNED','{}');
    INSERT INTO delivery_attempt (attempt_id,delivery_id,attempt_number,outcome,attempted_at) VALUES
        (attempt_a,delivery_a,1,'DELIVERED',now()),(attempt_b,delivery_b,1,'DELIVERED',now());
    INSERT INTO delivery_handoff_token (delivery_handoff_token_id,delivery_attempt_id,customer_account_id,token_hash,issued_at,expires_at,status,created_at) VALUES
        (token_a,attempt_a,account_a,repeat('a',64),now(),now()+interval '1 hour','ACTIVE',now()),
        (token_b,attempt_b,account_b,repeat('b',64),now(),now()+interval '1 hour','ACTIVE',now());
    INSERT INTO delivery_handoff_command (delivery_handoff_token_id,workspace_id,issuer_operator_id,idempotency_key)
        VALUES (token_a,wa,person,'test-key');
    BEGIN
        INSERT INTO delivery_handoff_command (delivery_handoff_token_id,workspace_id,issuer_operator_id,idempotency_key)
            VALUES (token_b,wa,person,'foreign-scope');
        RAISE EXCEPTION 'Cross-scope handoff command was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    INSERT INTO delivery_handoff_command (delivery_handoff_token_id,workspace_id,issuer_operator_id,idempotency_key)
        VALUES (token_b,wb,person,'test-key');
    BEGIN
        INSERT INTO buyer_receipt_fact (buyer_receipt_fact_id,delivery_attempt_id,buyer_relationship_id,handoff_token_id,decision,driver_delivered_quantity,accepted_quantity,occurred_at,idempotency_key)
            VALUES (gen_random_uuid(),attempt_a,relationship_a,token_b,'ACCEPTED',5,5,now(),'foreign-token');
        RAISE EXCEPTION 'Receipt accepted a token of another attempt';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    INSERT INTO buyer_receipt_fact (buyer_receipt_fact_id,delivery_attempt_id,buyer_relationship_id,handoff_token_id,decision,driver_delivered_quantity,accepted_quantity,occurred_at,idempotency_key)
        VALUES (gen_random_uuid(),attempt_a,relationship_a,token_a,'ACCEPTED',5,5,now(),'test-receipt');
    BEGIN
        INSERT INTO continuation_delivery (continuation_id,workspace_id,parent_delivery_id,child_delivery_id,remaining_snapshot,opened_at,idempotency_key)
            VALUES (gen_random_uuid(),wa,delivery_a,delivery_b,'{}',now(),'foreign-continuation');
        RAISE EXCEPTION 'Cross-scope continuation was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    INSERT INTO continuation_delivery (continuation_id,workspace_id,parent_delivery_id,child_delivery_id,remaining_snapshot,opened_at,idempotency_key)
        VALUES (gen_random_uuid(),wa,delivery_a,delivery_a2,'{}',now(),'test-continuation');

    INSERT INTO document_number_series (series_id,workspace_id,document_type,series_code,next_number) VALUES
        (series_a,wa,'RECEIPT','A',1),(series_a2,wa,'RECEIPT','B',1);
    INSERT INTO business_document (document_id,series_id,status) VALUES
        (doc_a,series_a,'ISSUED'),(doc_a2,series_a2,'ISSUED');
    INSERT INTO business_document_number_key (document_id,workspace_id,document_type,document_number)
        VALUES (doc_a,wa,'RECEIPT','0001');
    BEGIN
        INSERT INTO business_document_number_key (document_id,workspace_id,document_type,document_number)
            VALUES (doc_a2,wb,'RECEIPT','0002');
        RAISE EXCEPTION 'Cross-tenant document number was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    BEGIN
        INSERT INTO business_document_number_key (document_id,workspace_id,document_type,document_number)
            VALUES (doc_a2,wa,'RECEIPT','0001');
        RAISE EXCEPTION 'Duplicate tenant-wide document number was accepted';
    EXCEPTION WHEN unique_violation THEN NULL; END;
    INSERT INTO business_document_number_key (document_id,workspace_id,document_type,document_number)
        VALUES (doc_a2,wa,'RECEIPT','0002');

    INSERT INTO outbox_event (outbox_event_id,tenant_id,scope_kind,event_type,aggregate_type,aggregate_id,payload,occurred_at) VALUES
        (gen_random_uuid(),NULL,'SYSTEM','ADMIN','SYSTEM',gen_random_uuid(),'{}',now()),
        (gen_random_uuid(),ta,'TENANT','TENANT_EVENT','TENANT',ta,'{}',now()),
        (gen_random_uuid(),ta,'WORKSPACE','BUSINESS_EVENT','WORKSPACE',wa,'{}',now());
    BEGIN
        INSERT INTO outbox_event (outbox_event_id,tenant_id,scope_kind,event_type,aggregate_type,aggregate_id,payload,occurred_at)
            VALUES (gen_random_uuid(),NULL,'WORKSPACE','BAD','WORKSPACE',wa,'{}',now());
        RAISE EXCEPTION 'Workspace-scoped work without a Tenant was accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO outbox_event (outbox_event_id,tenant_id,scope_kind,event_type,aggregate_type,aggregate_id,payload,occurred_at)
            VALUES (gen_random_uuid(),ta,'SYSTEM','BAD','SYSTEM',gen_random_uuid(),'{}',now());
        RAISE EXCEPTION 'System work with an implicit Tenant was accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    INSERT INTO business_traceability_record
        (traceability_id,tenant_id,scope_kind,event_id,event_type,aggregate_type,aggregate_id,payload,occurred_at,recorded_at,payload_hash)
        VALUES (gen_random_uuid(),ta,'WORKSPACE',gen_random_uuid(),'RECORDED','WORKSPACE',wa,'{}',now(),now(),repeat('a',64));
    IF (SELECT w.workspace_id FROM workspace w JOIN business_traceability_record b ON b.tenant_id=w.tenant_id
        WHERE b.scope_kind='WORKSPACE') IS DISTINCT FROM wa THEN
        RAISE EXCEPTION 'Workspace scope could not be reconstructed from the authoritative binding';
    END IF;
    BEGIN
        INSERT INTO business_traceability_record
            (traceability_id,tenant_id,scope_kind,event_id,event_type,aggregate_type,aggregate_id,payload,occurred_at,recorded_at,payload_hash)
            VALUES (gen_random_uuid(),ta,'SYSTEM',gen_random_uuid(),'BAD','SYSTEM',ta,'{}',now(),now(),repeat('b',64));
        RAISE EXCEPTION 'Tenant business traceability accepted system scope';
    EXCEPTION WHEN check_violation THEN NULL; END;

    IF (SELECT sum(quantity) FROM physical_allocation_line WHERE allocation_id=allocation_a)<>5
        OR (SELECT unit_price FROM price_list_item WHERE price_list_id=list_a AND sku_id=sku_a)<>12.3456 THEN
        RAISE EXCEPTION 'Normalized facts failed quantity or price conservation';
    END IF;
END;
$$;
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;

-- Workspace is an independently identified authority and its tenant is unique.
-- Storing both scope identities duplicates that dependency even for nullable scope.
DO $$
DECLARE duplicate_scope text;
BEGIN
    SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO duplicate_scope
    FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    JOIN pg_attribute t ON t.attrelid=c.oid AND t.attname='tenant_id' AND NOT t.attisdropped
    JOIN pg_attribute w ON w.attrelid=c.oid AND w.attname='workspace_id' AND NOT w.attisdropped
    WHERE c.relkind='r' AND n.nspname='public' AND c.relname<>'workspace';
    IF duplicate_scope IS NOT NULL THEN
        RAISE EXCEPTION 'Workspace-to-Tenant dependency duplicated in: %',duplicate_scope;
    END IF;
END;
$$;

-- Mirror the catalog-only FK dependency check used by the API audit.
-- The TARGET has no non-superkey determinant implied by these constraints.
DO $$
DECLARE findings integer;
BEGIN
    SELECT count(*) INTO findings FROM (
        WITH relations AS (
            SELECT c.oid, n.nspname AS schema_name, c.relname AS relation_name
            FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
            WHERE c.relkind IN ('r','p') AND n.nspname NOT IN ('information_schema','pg_catalog')
              AND n.nspname NOT LIKE 'pg_%' AND c.relname <> 'flyway_schema_history'
        ), declared_keys AS (
            SELECT k.conrelid AS relation_id, k.conkey AS columns
            FROM pg_constraint k JOIN relations r ON r.oid=k.conrelid
            WHERE k.contype IN ('p','u') AND k.convalidated
              AND NOT EXISTS (
                  SELECT 1 FROM unnest(k.conkey) AS key_column(attnum)
                  JOIN pg_attribute a ON a.attrelid=k.conrelid AND a.attnum=key_column.attnum
                  WHERE NOT a.attnotnull
              )
        ), candidate_keys AS (
            SELECT k.relation_id,k.columns FROM declared_keys k
            WHERE NOT EXISTS (SELECT 1 FROM declared_keys smaller
                WHERE smaller.relation_id=k.relation_id AND smaller.columns <@ k.columns
                  AND cardinality(smaller.columns)<cardinality(k.columns))
        ), valid_foreign_keys AS (
            SELECT fk.* FROM pg_constraint fk JOIN relations r ON r.oid=fk.conrelid
            WHERE fk.contype='f' AND fk.convalidated
        ), dependencies AS (
            SELECT f.conrelid AS relation_id,
                   ARRAY(SELECT local_column FROM unnest(f.conkey,f.confkey) AS pairs(local_column,remote_column)
                         WHERE remote_column=ANY(k.columns) ORDER BY local_column) AS determinant,
                   ARRAY(SELECT local_column FROM unnest(f.conkey,f.confkey) AS pairs(local_column,remote_column)
                         WHERE NOT (remote_column=ANY(k.columns)) ORDER BY local_column) AS dependent
            FROM valid_foreign_keys f JOIN candidate_keys k ON k.relation_id=f.confrelid
            WHERE k.columns <@ f.confkey AND cardinality(k.columns)<cardinality(f.confkey)
        ), non_superkey_dependencies AS (
            SELECT DISTINCT d.relation_id,d.determinant,d.dependent FROM dependencies d
            WHERE cardinality(d.dependent)>0
              AND NOT EXISTS (SELECT 1 FROM candidate_keys k
                  WHERE k.relation_id=d.relation_id AND k.columns <@ d.determinant)
        )
        SELECT r.schema_name || '.' || r.relation_name AS relation_name,
               ARRAY(SELECT a.attname::text FROM pg_attribute a
                     WHERE a.attrelid=r.oid AND a.attnum=ANY(d.determinant) ORDER BY a.attname) AS determinant,
               ARRAY(SELECT a.attname::text FROM pg_attribute a
                     WHERE a.attrelid=r.oid AND a.attnum=ANY(d.dependent) ORDER BY a.attname) AS dependent
        FROM non_superkey_dependencies d JOIN relations r ON r.oid=d.relation_id
        ORDER BY relation_name,determinant,dependent

    ) AS redundant_dependencies;
    IF findings <> 0 THEN
        RAISE EXCEPTION 'TARGET contains % redundant FK-implied dependencies', findings;
    END IF;
END;
$$;
