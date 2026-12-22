-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 2. Teacher and organization profiles
-- ---------------------------------------------------------------------------

CREATE TABLE teacher_profiles (
    tenant_id           UUID PRIMARY KEY REFERENCES tenants(id) ON DELETE CASCADE,
    user_id             UUID NOT NULL REFERENCES users(id),
    display_name        VARCHAR(200) NOT NULL,
    bio                 TEXT,
    headline            VARCHAR(250),
    years_experience    SMALLINT CHECK (years_experience >= 0),
    profile_visibility  VARCHAR(20) NOT NULL DEFAULT 'private'
                        CHECK (profile_visibility IN ('private','unlisted','public')),
    verification_status VARCHAR(20) NOT NULL DEFAULT 'unverified'
                        CHECK (verification_status IN ('unverified','pending','verified','rejected')),
    public_contact      JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE organization_profiles (
    tenant_id       UUID PRIMARY KEY REFERENCES tenants(id) ON DELETE CASCADE,
    legal_name      VARCHAR(200),
    description     TEXT,
    address         TEXT,
    city            VARCHAR(100),
    governorate     VARCHAR(100),
    website_url     TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE teacher_qualifications (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    title           VARCHAR(200) NOT NULL,
    institution     VARCHAR(200),
    year_awarded    SMALLINT,
    proof_file_id   UUID,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------

COMMIT;
