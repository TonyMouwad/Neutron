-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 10. AI Studio: generation jobs, assets, usage and review
-- ---------------------------------------------------------------------------

CREATE TABLE ai_providers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code            VARCHAR(80) NOT NULL UNIQUE,
    name            VARCHAR(120) NOT NULL,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    config          JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE ai_generation_jobs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    requested_by    UUID NOT NULL REFERENCES users(id),
    provider_id     UUID REFERENCES ai_providers(id),
    job_type        VARCHAR(40) NOT NULL
                    CHECK (job_type IN ('summary','exam','worksheet','flashcards','presentation','video','lesson','other')),
    input_payload   JSONB NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'queued'
                    CHECK (status IN ('queued','processing','review','completed','failed','cancelled')),
    output_resource_id UUID,
    error_message   TEXT,
    started_at      TIMESTAMPTZ,
    completed_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE ai_usage_records (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    job_id          UUID REFERENCES ai_generation_jobs(id) ON DELETE SET NULL,
    provider_id     UUID REFERENCES ai_providers(id),
    model_name      VARCHAR(120),
    input_tokens    BIGINT NOT NULL DEFAULT 0,
    output_tokens   BIGINT NOT NULL DEFAULT 0,
    cost_minor      BIGINT NOT NULL DEFAULT 0,
    currency_code   CHAR(3) NOT NULL DEFAULT 'USD',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE ai_generation_jobs ADD CONSTRAINT fk_ai_output_resource
    FOREIGN KEY (output_resource_id) REFERENCES learning_resources(id) DEFERRABLE INITIALLY DEFERRED;

-- ---------------------------------------------------------------------------

COMMIT;
