-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 11. Audit, consent, integrations and webhook processing
-- ---------------------------------------------------------------------------

CREATE TABLE audit_logs (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tenant_id       UUID REFERENCES tenants(id) ON DELETE SET NULL,
    actor_user_id   UUID REFERENCES users(id) ON DELETE SET NULL,
    action          VARCHAR(120) NOT NULL,
    entity_type     VARCHAR(120) NOT NULL,
    entity_id       UUID,
    ip_address      INET,
    user_agent      TEXT,
    changes         JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE user_consents (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    consent_type    VARCHAR(100) NOT NULL,
    policy_version  VARCHAR(40) NOT NULL,
    granted         BOOLEAN NOT NULL,
    granted_at      TIMESTAMPTZ,
    revoked_at      TIMESTAMPTZ,
    metadata        JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE integrations (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    provider        VARCHAR(80) NOT NULL,
    display_name    VARCHAR(120),
    status          VARCHAR(20) NOT NULL DEFAULT 'disconnected'
                    CHECK (status IN ('connected','disconnected','error')),
    credentials_ref TEXT, -- reference to a secrets manager; never store raw secrets here
    settings        JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, provider)
);

CREATE TABLE webhook_events (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider        VARCHAR(80) NOT NULL,
    external_event_id VARCHAR(200) NOT NULL,
    event_type      VARCHAR(120) NOT NULL,
    payload         JSONB NOT NULL,
    processing_status VARCHAR(20) NOT NULL DEFAULT 'pending'
                    CHECK (processing_status IN ('pending','processed','failed','ignored')),
    received_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    processed_at    TIMESTAMPTZ,
    UNIQUE (provider, external_event_id)
);

-- ---------------------------------------------------------------------------

COMMIT;
