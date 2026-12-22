-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 7. Finance: invoices, payments, allocations, refunds, expenses
-- ---------------------------------------------------------------------------

CREATE TABLE fee_items (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    name            VARCHAR(150) NOT NULL,
    description     TEXT,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE invoices (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    student_id      UUID NOT NULL,
    group_id        UUID,
    invoice_number  VARCHAR(80) NOT NULL,
    issue_date      DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date        DATE,
    currency_code   CHAR(3) NOT NULL DEFAULT 'EGP',
    subtotal_minor  BIGINT NOT NULL DEFAULT 0 CHECK (subtotal_minor >= 0),
    discount_minor  BIGINT NOT NULL DEFAULT 0 CHECK (discount_minor >= 0),
    tax_minor       BIGINT NOT NULL DEFAULT 0 CHECK (tax_minor >= 0),
    total_minor     BIGINT NOT NULL DEFAULT 0 CHECK (total_minor >= 0),
    status          VARCHAR(20) NOT NULL DEFAULT 'issued'
                    CHECK (status IN ('draft','issued','partially_paid','paid','void','overdue')),
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, invoice_number),
    UNIQUE (tenant_id, id),
    FOREIGN KEY (tenant_id, student_id)
        REFERENCES student_profiles (tenant_id, id),
    FOREIGN KEY (tenant_id, group_id)
        REFERENCES teaching_groups (tenant_id, id)
);

CREATE TABLE invoice_lines (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    invoice_id      UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
    fee_item_id     UUID REFERENCES fee_items(id),
    description     VARCHAR(250) NOT NULL,
    quantity        NUMERIC(10,2) NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_amount_minor BIGINT NOT NULL CHECK (unit_amount_minor >= 0),
    line_total_minor BIGINT NOT NULL CHECK (line_total_minor >= 0)
);

CREATE TABLE payments (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    student_id      UUID NOT NULL,
    amount_minor    BIGINT NOT NULL CHECK (amount_minor > 0),
    currency_code   CHAR(3) NOT NULL DEFAULT 'EGP',
    payment_method  VARCHAR(20) NOT NULL
                    CHECK (payment_method IN ('cash','card','wallet','bank_transfer','online_gateway','other')),
    payment_status  VARCHAR(20) NOT NULL DEFAULT 'pending'
                    CHECK (payment_status IN ('pending','succeeded','failed','refunded','cancelled')),
    gateway_name    VARCHAR(80),
    gateway_reference VARCHAR(180),
    received_by     UUID REFERENCES users(id),
    paid_at         TIMESTAMPTZ,
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, id),
    FOREIGN KEY (tenant_id, student_id)
        REFERENCES student_profiles (tenant_id, id)
);

CREATE TABLE payment_allocations (
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    payment_id      UUID NOT NULL,
    invoice_id      UUID NOT NULL,
    amount_minor    BIGINT NOT NULL CHECK (amount_minor > 0),
    PRIMARY KEY (payment_id, invoice_id),
    FOREIGN KEY (tenant_id, payment_id)
        REFERENCES payments (tenant_id, id) ON DELETE CASCADE,
    FOREIGN KEY (tenant_id, invoice_id)
        REFERENCES invoices (tenant_id, id)
);

CREATE TABLE refunds (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_id      UUID NOT NULL REFERENCES payments(id),
    amount_minor    BIGINT NOT NULL CHECK (amount_minor > 0),
    reason          TEXT,
    status          VARCHAR(20) NOT NULL DEFAULT 'requested'
                    CHECK (status IN ('requested','approved','processed','rejected')),
    processed_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE expenses (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    category        VARCHAR(120) NOT NULL,
    description     TEXT,
    amount_minor    BIGINT NOT NULL CHECK (amount_minor >= 0),
    currency_code   CHAR(3) NOT NULL DEFAULT 'EGP',
    expense_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    paid_by         UUID REFERENCES users(id),
    receipt_file_id UUID REFERENCES files(id),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE subscription_plans (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code            VARCHAR(60) NOT NULL UNIQUE,
    name            VARCHAR(120) NOT NULL,
    billing_period  VARCHAR(20) NOT NULL CHECK (billing_period IN ('monthly','quarterly','yearly')),
    price_minor     BIGINT NOT NULL CHECK (price_minor >= 0),
    currency_code   CHAR(3) NOT NULL DEFAULT 'EGP',
    limits_json     JSONB NOT NULL DEFAULT '{}'::jsonb,
    features_json   JSONB NOT NULL DEFAULT '{}'::jsonb,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE tenant_subscriptions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    plan_id         UUID NOT NULL REFERENCES subscription_plans(id),
    status          VARCHAR(20) NOT NULL DEFAULT 'trial'
                    CHECK (status IN ('trial','active','past_due','cancelled','expired')),
    starts_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    ends_at         TIMESTAMPTZ,
    external_reference VARCHAR(180),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------------

COMMIT;
