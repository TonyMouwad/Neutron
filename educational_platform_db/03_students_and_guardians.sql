-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 4. Student, parent, guardian relationships
-- ---------------------------------------------------------------------------

CREATE TABLE student_profiles (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    user_id             UUID REFERENCES users(id),
    student_code        VARCHAR(80),
    full_name           VARCHAR(200) NOT NULL,
    date_of_birth       DATE,
    gender              VARCHAR(20),
    school_name         VARCHAR(200),
    grade_level_id      UUID REFERENCES grade_levels(id),
    notes               TEXT,
    status              VARCHAR(20) NOT NULL DEFAULT 'active'
                        CHECK (status IN ('active','inactive','graduated','archived')),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, student_code),
    UNIQUE (tenant_id, id)
);

CREATE TABLE parent_profiles (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES users(id),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id)
);

CREATE TABLE student_guardians (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    student_id      UUID NOT NULL,
    parent_id       UUID NOT NULL REFERENCES parent_profiles(id),
    relationship   VARCHAR(40),
    is_primary      BOOLEAN NOT NULL DEFAULT FALSE,
    can_book        BOOLEAN NOT NULL DEFAULT TRUE,
    can_view_reports BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (student_id, parent_id),
    FOREIGN KEY (tenant_id, student_id)
        REFERENCES student_profiles (tenant_id, id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------

COMMIT;
