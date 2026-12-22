-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 6. Attendance, assessments, question bank, exams, assignments and results
-- ---------------------------------------------------------------------------

CREATE TABLE attendance_records (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    session_id      UUID NOT NULL,
    student_id      UUID NOT NULL,
    status          VARCHAR(20) NOT NULL
                    CHECK (status IN ('present','absent','late','excused')),
    recorded_by     UUID REFERENCES users(id),
    recorded_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    notes           TEXT,
    UNIQUE (session_id, student_id),
    FOREIGN KEY (tenant_id, session_id)
        REFERENCES teaching_sessions (tenant_id, id) ON DELETE CASCADE,
    FOREIGN KEY (tenant_id, student_id)
        REFERENCES student_profiles (tenant_id, id)
);

CREATE TABLE content_folders (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    parent_id       UUID REFERENCES content_folders(id) ON DELETE CASCADE,
    name            VARCHAR(160) NOT NULL,
    academic_year_id UUID REFERENCES academic_years(id),
    term_id         UUID REFERENCES terms(id),
    offering_id     UUID REFERENCES tenant_offerings(id),
    sort_order      INTEGER NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE files (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID REFERENCES tenants(id) ON DELETE CASCADE,
    uploaded_by     UUID REFERENCES users(id),
    storage_provider VARCHAR(40) NOT NULL DEFAULT 's3',
    storage_key     TEXT NOT NULL,
    original_name   VARCHAR(255) NOT NULL,
    mime_type       VARCHAR(150),
    size_bytes      BIGINT CHECK (size_bytes IS NULL OR size_bytes >= 0),
    checksum_sha256 CHAR(64),
    visibility      VARCHAR(20) NOT NULL DEFAULT 'private'
                    CHECK (visibility IN ('private','tenant','students','teachers_network','public')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (storage_provider, storage_key)
);
ALTER TABLE users ADD CONSTRAINT fk_users_avatar_file
    FOREIGN KEY (avatar_file_id) REFERENCES files(id) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE teacher_qualifications ADD CONSTRAINT fk_qualification_file
    FOREIGN KEY (proof_file_id) REFERENCES files(id) DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE learning_resources (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    folder_id       UUID REFERENCES content_folders(id) ON DELETE SET NULL,
    created_by      UUID NOT NULL REFERENCES users(id),
    title           VARCHAR(250) NOT NULL,
    description     TEXT,
    resource_type   VARCHAR(30) NOT NULL
                    CHECK (resource_type IN ('pdf','video','audio','image','link','document','presentation','worksheet','other')),
    file_id         UUID REFERENCES files(id),
    external_url    TEXT,
    visibility      VARCHAR(20) NOT NULL DEFAULT 'private'
                    CHECK (visibility IN ('private','students','teachers_network','public')),
    status          VARCHAR(20) NOT NULL DEFAULT 'draft'
                    CHECK (status IN ('draft','published','archived')),
    metadata        JSONB NOT NULL DEFAULT '{}'::jsonb,
    published_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (file_id IS NOT NULL OR external_url IS NOT NULL OR resource_type = 'other')
);

CREATE TABLE questions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    created_by      UUID NOT NULL REFERENCES users(id),
    subject_id      UUID REFERENCES subjects(id),
    question_type   VARCHAR(30) NOT NULL
                    CHECK (question_type IN ('mcq','multiple_select','true_false','short_text','long_text','numeric','equation','matching','ordering')),
    prompt_json     JSONB NOT NULL,
    explanation     TEXT,
    difficulty      SMALLINT CHECK (difficulty BETWEEN 1 AND 5),
    default_points  NUMERIC(8,2) NOT NULL DEFAULT 1 CHECK (default_points >= 0),
    visibility      VARCHAR(20) NOT NULL DEFAULT 'private'
                    CHECK (visibility IN ('private','students','teachers_network','public')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE question_options (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    question_id     UUID NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
    option_content  JSONB NOT NULL,
    sort_order      SMALLINT NOT NULL DEFAULT 0,
    is_correct      BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE assessments (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    created_by      UUID NOT NULL REFERENCES users(id),
    group_id        UUID REFERENCES teaching_groups(id),
    title           VARCHAR(250) NOT NULL,
    assessment_type VARCHAR(20) NOT NULL
                    CHECK (assessment_type IN ('exam','quiz','assignment','practice')),
    instructions    TEXT,
    duration_minutes INTEGER CHECK (duration_minutes IS NULL OR duration_minutes > 0),
    total_points    NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (total_points >= 0),
    starts_at       TIMESTAMPTZ,
    ends_at         TIMESTAMPTZ,
    status          VARCHAR(20) NOT NULL DEFAULT 'draft'
                    CHECK (status IN ('draft','published','closed','archived')),
    settings        JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE assessment_questions (
    assessment_id   UUID NOT NULL REFERENCES assessments(id) ON DELETE CASCADE,
    question_id     UUID NOT NULL REFERENCES questions(id),
    sort_order      INTEGER NOT NULL DEFAULT 0,
    points          NUMERIC(8,2) NOT NULL DEFAULT 1 CHECK (points >= 0),
    PRIMARY KEY (assessment_id, question_id)
);

CREATE TABLE assessment_attempts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assessment_id   UUID NOT NULL REFERENCES assessments(id),
    student_id      UUID NOT NULL REFERENCES student_profiles(id),
    attempt_number  SMALLINT NOT NULL DEFAULT 1,
    started_at      TIMESTAMPTZ,
    submitted_at    TIMESTAMPTZ,
    status          VARCHAR(20) NOT NULL DEFAULT 'in_progress'
                    CHECK (status IN ('in_progress','submitted','graded','expired')),
    score           NUMERIC(10,2),
    max_score       NUMERIC(10,2),
    feedback        TEXT,
    graded_by       UUID REFERENCES users(id),
    UNIQUE (assessment_id, student_id, attempt_number)
);

CREATE TABLE attempt_answers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    attempt_id      UUID NOT NULL REFERENCES assessment_attempts(id) ON DELETE CASCADE,
    question_id     UUID NOT NULL REFERENCES questions(id),
    answer_json     JSONB,
    is_correct      BOOLEAN,
    awarded_points  NUMERIC(8,2),
    feedback        TEXT,
    UNIQUE (attempt_id, question_id)
);

-- ---------------------------------------------------------------------------

COMMIT;
