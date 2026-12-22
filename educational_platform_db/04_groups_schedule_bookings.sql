-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 5. Locations, rooms, teaching groups, sessions, availability and booking
-- ---------------------------------------------------------------------------

CREATE TABLE locations (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id   UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    name        VARCHAR(150) NOT NULL,
    address     TEXT,
    city        VARCHAR(100),
    governorate VARCHAR(100),
    latitude    NUMERIC(9,6),
    longitude   NUMERIC(9,6),
    is_online   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rooms (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    location_id UUID NOT NULL REFERENCES locations(id) ON DELETE CASCADE,
    name        VARCHAR(100) NOT NULL,
    capacity    INTEGER CHECK (capacity IS NULL OR capacity > 0),
    UNIQUE (location_id, name)
);

CREATE TABLE teaching_groups (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    offering_id     UUID,
    academic_year_id UUID,
    term_id         UUID,
    name            VARCHAR(160) NOT NULL,
    description     TEXT,
    delivery_mode   VARCHAR(20) NOT NULL DEFAULT 'in_person'
                    CHECK (delivery_mode IN ('in_person','online','hybrid')),
    capacity        INTEGER CHECK (capacity IS NULL OR capacity > 0),
    enrollment_open BOOLEAN NOT NULL DEFAULT TRUE,
    status          VARCHAR(20) NOT NULL DEFAULT 'draft'
                    CHECK (status IN ('draft','open','full','in_progress','completed','cancelled')),
    price_minor     BIGINT CHECK (price_minor IS NULL OR price_minor >= 0),
    currency_code   CHAR(3) NOT NULL DEFAULT 'EGP',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, id),
    FOREIGN KEY (tenant_id, offering_id)
        REFERENCES tenant_offerings (tenant_id, id),
    FOREIGN KEY (tenant_id, academic_year_id)
        REFERENCES academic_years (tenant_id, id),
    FOREIGN KEY (academic_year_id, term_id)
        REFERENCES terms (academic_year_id, id),
    CHECK (term_id IS NULL OR academic_year_id IS NOT NULL)
);

CREATE TABLE group_instructors (
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    group_id        UUID NOT NULL,
    membership_id  UUID NOT NULL,
    instructor_role VARCHAR(30) NOT NULL DEFAULT 'primary',
    PRIMARY KEY (group_id, membership_id),
    FOREIGN KEY (tenant_id, group_id)
        REFERENCES teaching_groups (tenant_id, id) ON DELETE CASCADE,
    FOREIGN KEY (tenant_id, membership_id)
        REFERENCES tenant_memberships (tenant_id, id)
);

CREATE TABLE group_enrollments (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    group_id        UUID NOT NULL,
    student_id      UUID NOT NULL,
    enrolled_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    status          VARCHAR(20) NOT NULL DEFAULT 'active'
                    CHECK (status IN ('pending','active','waitlisted','completed','cancelled')),
    enrollment_source VARCHAR(20) NOT NULL DEFAULT 'manual'
                    CHECK (enrollment_source IN ('manual','booking','import','admin')),
    FOREIGN KEY (tenant_id, group_id)
        REFERENCES teaching_groups (tenant_id, id),
    FOREIGN KEY (tenant_id, student_id)
        REFERENCES student_profiles (tenant_id, id)
);
CREATE UNIQUE INDEX uq_enrollments_active_group_student
    ON group_enrollments (tenant_id, group_id, student_id)
    WHERE status IN ('pending','active','waitlisted');

CREATE TABLE availability_rules (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    membership_id   UUID NOT NULL REFERENCES tenant_memberships(id),
    weekday         SMALLINT NOT NULL CHECK (weekday BETWEEN 0 AND 6),
    starts_at       TIME NOT NULL,
    ends_at         TIME NOT NULL,
    location_id     UUID REFERENCES locations(id),
    valid_from      DATE,
    valid_until     DATE,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (ends_at > starts_at)
);

CREATE TABLE availability_exceptions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    membership_id   UUID NOT NULL REFERENCES tenant_memberships(id),
    exception_date  DATE NOT NULL,
    is_available    BOOLEAN NOT NULL DEFAULT FALSE,
    starts_at       TIME,
    ends_at         TIME,
    reason          TEXT,
    CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at)
);

CREATE TABLE teaching_sessions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    group_id        UUID NOT NULL,
    room_id         UUID REFERENCES rooms(id),
    starts_at       TIMESTAMPTZ NOT NULL,
    ends_at         TIMESTAMPTZ NOT NULL,
    meeting_url     TEXT,
    status          VARCHAR(20) NOT NULL DEFAULT 'scheduled'
                    CHECK (status IN ('scheduled','completed','cancelled')),
    notes           TEXT,
    UNIQUE (tenant_id, id),
    FOREIGN KEY (tenant_id, group_id)
        REFERENCES teaching_groups (tenant_id, id),
    CHECK (ends_at > starts_at)
);

CREATE TABLE bookings (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    group_id        UUID,
    session_id      UUID,
    student_id      UUID NOT NULL,
    booked_by_user_id UUID REFERENCES users(id),
    status          VARCHAR(20) NOT NULL DEFAULT 'pending'
                    CHECK (status IN ('pending','confirmed','waitlisted','cancelled','rejected','expired')),
    booking_source  VARCHAR(20) NOT NULL DEFAULT 'portal'
                    CHECK (booking_source IN ('portal','admin','import')),
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK ((group_id IS NOT NULL) <> (session_id IS NOT NULL)),
    FOREIGN KEY (tenant_id, group_id)
        REFERENCES teaching_groups (tenant_id, id),
    FOREIGN KEY (tenant_id, session_id)
        REFERENCES teaching_sessions (tenant_id, id),
    FOREIGN KEY (tenant_id, student_id)
        REFERENCES student_profiles (tenant_id, id)
);
CREATE UNIQUE INDEX uq_bookings_active_group_student
    ON bookings (tenant_id, group_id, student_id)
    WHERE group_id IS NOT NULL
      AND status IN ('pending','confirmed','waitlisted');
CREATE UNIQUE INDEX uq_bookings_active_session_student
    ON bookings (tenant_id, session_id, student_id)
    WHERE session_id IS NOT NULL
      AND status IN ('pending','confirmed','waitlisted');

-- ---------------------------------------------------------------------------

COMMIT;
