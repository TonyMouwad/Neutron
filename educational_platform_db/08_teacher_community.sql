-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 9. Teacher community, sharing and collaboration
-- ---------------------------------------------------------------------------

CREATE TABLE community_posts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_user_id  UUID NOT NULL REFERENCES users(id),
    tenant_id       UUID REFERENCES tenants(id) ON DELETE SET NULL,
    post_type       VARCHAR(20) NOT NULL DEFAULT 'discussion'
                    CHECK (post_type IN ('discussion','resource','question','announcement')),
    title           VARCHAR(250),
    body            TEXT,
    visibility      VARCHAR(20) NOT NULL DEFAULT 'teachers_network'
                    CHECK (visibility IN ('private','teachers_network','public')),
    status          VARCHAR(20) NOT NULL DEFAULT 'published'
                    CHECK (status IN ('draft','published','hidden','deleted')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE community_post_resources (
    post_id         UUID NOT NULL REFERENCES community_posts(id) ON DELETE CASCADE,
    resource_id     UUID NOT NULL REFERENCES learning_resources(id),
    PRIMARY KEY (post_id, resource_id)
);

CREATE TABLE community_comments (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id         UUID NOT NULL REFERENCES community_posts(id) ON DELETE CASCADE,
    author_user_id  UUID NOT NULL REFERENCES users(id),
    parent_comment_id UUID REFERENCES community_comments(id),
    body            TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE community_reactions (
    post_id         UUID NOT NULL REFERENCES community_posts(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES users(id),
    reaction        VARCHAR(30) NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (post_id, user_id, reaction)
);

-- ---------------------------------------------------------------------------

COMMIT;
