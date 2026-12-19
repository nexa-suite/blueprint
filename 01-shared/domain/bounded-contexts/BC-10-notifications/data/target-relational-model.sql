-- TARGET / BC-10 Notifications / shared PostgreSQL
-- event_id and recipient identity references are stable IDs; source business truth stays upstream.

CREATE TABLE notification_template (
    template_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    event_type varchar(160) NOT NULL,
    channel varchar(32) NOT NULL CHECK (channel IN ('EMAIL','IN_APP')),
    version integer NOT NULL CHECK (version > 0),
    content_snapshot jsonb NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('DRAFT','PUBLISHED','RETIRED')),
    created_at timestamptz NOT NULL,
    UNIQUE (template_id, workspace_id),
    UNIQUE (workspace_id, event_type, channel, version)
);

CREATE TABLE notification (
    notification_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    event_id uuid NOT NULL,
    event_type varchar(160) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('SCHEDULED','PROCESSING','DELIVERED','PARTIAL','FAILED','CANCELLED')),
    scheduled_at timestamptz NOT NULL,
    delivered_at timestamptz,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0)
);

CREATE TABLE notification_template_binding (
    notification_id uuid PRIMARY KEY REFERENCES notification (notification_id) ON DELETE CASCADE,
    template_id uuid NOT NULL REFERENCES notification_template (template_id)
);

CREATE TABLE notification_recipient (
    recipient_id uuid PRIMARY KEY,
    notification_id uuid NOT NULL REFERENCES notification (notification_id),
    recipient_key varchar(240) NOT NULL,
    channel_address varchar(320) NOT NULL,
    status varchar(32) NOT NULL CHECK (status IN ('PENDING','SENT','FAILED','SUPPRESSED')),
    created_at timestamptz NOT NULL,
    UNIQUE (notification_id, recipient_key)
);

CREATE TABLE notification_preference (
    preference_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    recipient_key varchar(240) NOT NULL,
    event_type varchar(160) NOT NULL,
    channel varchar(32) NOT NULL CHECK (channel IN ('EMAIL','IN_APP')),
    enabled boolean NOT NULL,
    updated_at timestamptz NOT NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (workspace_id, recipient_key, event_type, channel)
);

CREATE TABLE push_subscription (
    push_subscription_id uuid PRIMARY KEY,
    workspace_id uuid NOT NULL,
    recipient_key varchar(240) NOT NULL,
    surface varchar(32) NOT NULL CHECK (surface IN ('OPERATIONS_MOBILE','BUYER_MOBILE')),
    installation_id varchar(160) NOT NULL,
    platform varchar(16) NOT NULL CHECK (platform IN ('IOS','ANDROID')),
    provider_token_hash char(64) NOT NULL CHECK (provider_token_hash ~ '^[0-9a-f]{64}$'),
    status varchar(32) NOT NULL CHECK (status IN ('ENABLED','DISABLED','UNREGISTERED')),
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    last_seen_at timestamptz NOT NULL,
    version bigint NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (workspace_id, recipient_key, installation_id)
);

CREATE TABLE notification_attempt (
    attempt_id uuid PRIMARY KEY,
    notification_id uuid NOT NULL REFERENCES notification (notification_id),
    recipient_id uuid NOT NULL REFERENCES notification_recipient (recipient_id),
    channel varchar(32) NOT NULL CHECK (channel IN ('EMAIL','IN_APP')),
    status varchar(32) NOT NULL CHECK (status IN ('STARTED','SUCCEEDED','FAILED')),
    provider_reference varchar(240),
    failure_reason varchar(500),
    attempted_at timestamptz NOT NULL
);

CREATE INDEX ix_notification_scope_status ON notification (workspace_id, status, scheduled_at);
CREATE INDEX ix_notification_recipient_status ON notification_recipient (notification_id, status);
CREATE INDEX ix_push_subscription_recipient ON push_subscription (workspace_id, recipient_key, status);
CREATE INDEX ix_notification_attempt_retry ON notification_attempt (notification_id, attempted_at);

CREATE FUNCTION validate_notification_template_scope()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM notification n JOIN notification_template t
        ON (t.workspace_id,t.event_type)=(n.workspace_id,n.event_type)
        WHERE n.notification_id=NEW.notification_id AND t.template_id=NEW.template_id) THEN
        RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Notification and template must share scope and event type';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER validate_notification_template_scope BEFORE INSERT OR UPDATE ON notification_template_binding
FOR EACH ROW EXECUTE FUNCTION validate_notification_template_scope();

CREATE FUNCTION reject_notification_scope_move()
RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public AS $$
BEGIN
    RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Notification scope and event type are immutable';
END;
$$;
CREATE TRIGGER keep_notification_scope BEFORE UPDATE OF notification_id, workspace_id, event_type ON notification
FOR EACH ROW WHEN ((OLD.notification_id, OLD.workspace_id, OLD.event_type) IS DISTINCT FROM (NEW.notification_id, NEW.workspace_id, NEW.event_type))
EXECUTE FUNCTION reject_notification_scope_move();
CREATE TRIGGER keep_notification_template_scope BEFORE UPDATE OF template_id, workspace_id, event_type ON notification_template
FOR EACH ROW WHEN ((OLD.template_id, OLD.workspace_id, OLD.event_type) IS DISTINCT FROM (NEW.template_id, NEW.workspace_id, NEW.event_type))
EXECUTE FUNCTION reject_notification_scope_move();
