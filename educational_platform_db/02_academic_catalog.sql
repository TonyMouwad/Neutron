-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 3. Academic catalog (global reference data, tenant-specific offerings)
-- ---------------------------------------------------------------------------

CREATE TABLE education_systems (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code        VARCHAR(50) NOT NULL UNIQUE,
    name        VARCHAR(120) NOT NULL,
    country_code CHAR(2) DEFAULT 'EG',
    is_active   BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE academic_stages (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    system_id   UUID NOT NULL REFERENCES education_systems(id),
    code        VARCHAR(50) NOT NULL,
    name        VARCHAR(120) NOT NULL,
    sort_order  INTEGER NOT NULL DEFAULT 0,
    UNIQUE (system_id, code),
    UNIQUE (id, system_id)
);

CREATE TABLE grade_levels (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    stage_id    UUID NOT NULL,
    system_id   UUID NOT NULL,
    code        VARCHAR(50) NOT NULL,
    name        VARCHAR(120) NOT NULL,
    sort_order  INTEGER NOT NULL DEFAULT 0,
    UNIQUE (stage_id, code),
    UNIQUE (system_id, id),
    FOREIGN KEY (stage_id, system_id)
        REFERENCES academic_stages (id, system_id)
);

CREATE TABLE subjects (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code        VARCHAR(60) UNIQUE,
    name        VARCHAR(150) NOT NULL,
    parent_subject_id UUID REFERENCES subjects(id),
    is_active   BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE tenant_offerings (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    system_id       UUID NOT NULL REFERENCES education_systems(id),
    grade_level_id  UUID NOT NULL,
    subject_id      UUID NOT NULL REFERENCES subjects(id),
    language_code   VARCHAR(10) DEFAULT 'ar',
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (tenant_id, system_id, grade_level_id, subject_id, language_code),
    UNIQUE (tenant_id, id),
    FOREIGN KEY (system_id, grade_level_id)
        REFERENCES grade_levels (system_id, id)
);

CREATE TABLE academic_years (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id   UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    name        VARCHAR(40) NOT NULL,
    starts_on   DATE,
    ends_on     DATE,
    status      VARCHAR(20) NOT NULL DEFAULT 'planned'
                CHECK (status IN ('planned','active','completed','archived')),
    UNIQUE (tenant_id, name),
    UNIQUE (tenant_id, id),
    CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on)
);

CREATE TABLE terms (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    academic_year_id UUID NOT NULL REFERENCES academic_years(id) ON DELETE CASCADE,
    name            VARCHAR(80) NOT NULL,
    starts_on       DATE,
    ends_on         DATE,
    sort_order      SMALLINT NOT NULL DEFAULT 0,
    UNIQUE (academic_year_id, name),
    UNIQUE (academic_year_id, id)
);

-- ---------------------------------------------------------------------------

COMMIT;
