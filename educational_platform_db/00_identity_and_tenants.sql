-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Identity, authentication, tenants, memberships, permissions
-- ---------------------------------------------------------------------------

CREATE TABLE users (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email               VARCHAR(320),
    phone               VARCHAR(32),
    password_hash       TEXT,
    full_name           VARCHAR(200) NOT NULL,
    avatar_file_id      UUID,
    preferred_locale    VARCHAR(10) NOT NULL DEFAULT 'ar-EG',
    timezone            VARCHAR(64) NOT NULL DEFAULT 'Africa/Cairo',
    status              VARCHAR(20) NOT NULL DEFAULT 'active'
                        CHECK (status IN ('active','invited','suspended','deleted')),
    email_verified_at   TIMESTAMPTZ,
    phone_verified_at   TIMESTAMPTZ,
    last_login_at       TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at          TIMESTAMPTZ,
    CHECK (email IS NOT NULL OR phone IS NOT NULL)
);
CREATE UNIQUE INDEX uq_users_email_lower ON users (lower(email)) WHERE email IS NOT NULL AND deleted_at IS NULL;
CREATE UNIQUE INDEX uq_users_phone ON users (phone) WHERE phone IS NOT NULL AND deleted_at IS NULL;

CREATE TABLE tenants (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(200) NOT NULL,
    slug            VARCHAR(120) NOT NULL UNIQUE,
    tenant_type     VARCHAR(20) NOT NULL DEFAULT 'teacher'
                    CHECK (tenant_type IN ('teacher','center','school','organization')),
    owner_user_id   UUID NOT NULL REFERENCES users(id),
    status          VARCHAR(20) NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active','trial','suspended','closed')),
    country_code    CHAR(2) NOT NULL DEFAULT 'EG',
    currency_code   CHAR(3) NOT NULL DEFAULT 'EGP',
    timezone        VARCHAR(64) NOT NULL DEFAULT 'Africa/Cairo',
    settings        JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE tenant_memberships (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES users(id),
    member_type     VARCHAR(20) NOT NULL
                    CHECK (member_type IN ('owner','teacher','admin','staff','student','parent')),
    status          VARCHAR(20) NOT NULL DEFAULT 'active'
                    CHECK (status IN ('invited','active','suspended','left')),
    joined_at       TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, user_id),
    UNIQUE (tenant_id, id)
);

CREATE TABLE roles (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id   UUID REFERENCES tenants(id) ON DELETE CASCADE,
    code        VARCHAR(80) NOT NULL,
    name        VARCHAR(120) NOT NULL,
    is_system   BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE UNIQUE INDEX uq_roles_tenant_code ON roles (tenant_id, code)
    WHERE tenant_id IS NOT NULL;
CREATE UNIQUE INDEX uq_roles_global_code ON roles (code)
    WHERE tenant_id IS NULL;

CREATE TABLE permissions (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code        VARCHAR(120) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE role_permissions (
    role_id        UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    permission_id  UUID NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE membership_roles (
    membership_id UUID NOT NULL REFERENCES tenant_memberships(id) ON DELETE CASCADE,
    role_id       UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    PRIMARY KEY (membership_id, role_id)
);

-- ---------------------------------------------------------------------------

COMMIT;
