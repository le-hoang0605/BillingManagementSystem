CREATE TABLE users
(
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    email         VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    display_name  VARCHAR(150) NOT NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'DISABLED'))
);

CREATE TABLE roles
(
    code VARCHAR(30) PRIMARY KEY
);

CREATE TABLE permissions
(
    code VARCHAR(60) PRIMARY KEY
);

CREATE TABLE user_roles
(
    user_id   BIGINT      NOT NULL,
    role_code VARCHAR(30) NOT NULL,
    PRIMARY KEY (user_id, role_code),
    FOREIGN KEY (user_id) REFERENCES users (id),
    FOREIGN KEY (role_code) REFERENCES roles (code)
);

CREATE TABLE role_permissions
(
    role_code       VARCHAR(30) NOT NULL,
    permission_code VARCHAR(60) NOT NULL,
    PRIMARY KEY (role_code, permission_code),
    FOREIGN KEY (role_code) REFERENCES roles (code),
    FOREIGN KEY (permission_code) REFERENCES permissions (code)
);

CREATE TABLE refresh_tokens
(
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id    BIGINT      NOT NULL,
    family_id  VARCHAR(36) NOT NULL,
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    expires_at DATETIME(6) NOT NULL,
    revoked_at DATETIME(6)NULL,
    INDEX (family_id),
    FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE customers
(
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    legal_name    VARCHAR(200) NOT NULL,
    billing_email VARCHAR(254) NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE' CHECK ( status in ('ACTIVE', 'INACTIVE') ),
);

CREATE TABLE customer_user_access
(
    customer_id BIGINT      NOT NULL,
    user_id     BIGINT      NOT NULL,
    status      VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    PRIMARY KEY (customer_id, user_id),
    FOREIGN KEY (customer_id) REFERENCES customers (id),
    FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE number_sequences
(
    sequence_key VARCHAR(30) NOT NULL,
    period_key   VARCHAR(10) NOT NULL,
    next_value   BIGINT      NOT NULL,
    PRIMARY KEY (sequence_key, period_key)
);

CREATE TABLE invoices
(
    id                  BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_number      VARCHAR(40) NULL UNIQUE,
    customer_id         BIGINT         NOT NULL,
    status              VARCHAR(24)    NOT NULL,
    currency_code       VARCHAR(3)     NOT NULL,
    issue_date          DATE           NOT NULL,
    due_date            DATE           NOT NULL,
    subtotal            DECIMAL(18, 2) NOT NULL DEFAULT 0,
    discount_amount     DECIMAL(18, 2) NOT NULL DEFAULT 0,
    tax_amount          DECIMAL(18, 2) NOT NULL DEFAULT 0,
    total_amount        DECIMAL(18, 2) NOT NULL DEFAULT 0,
    amount_paid         DECIMAL(18, 2) NOT NULL DEFAULT 0,
    cancellation_reason VARCHAR(500) NULL,
    version             BIGINT         NOT NULL DEFAULT 0,
    event_version       BIGINT         NOT NULL DEFAULT 0,
    CHECK ( status IN ('DRAFT', 'ISSUED', 'PARTIALLY_PAID', 'PAID', 'CANCELLED') ),
    CHECK ( currency_code IN ('VND', 'USD') ),
    CHECK ( total_amount = subtotal - discount_amount + tax_amount ),
    CHECK ( tax_amount >= 0 ),
    CHECK ( amount_paid >= 0 AND amount_paid <= total_amount),
    CHECK ( discount_amount >= 0 AND amount_paid <= subtotal),
    INDEX (customer_id,status,issue_date),
    INDEX (status, due_date),
    FOREIGN KEY (customer_id) REFERENCES customers (id)
);

CREATE TABLE invoice_items
(
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_id    BIGINT         NOT NULL,
    product_id    BIGINT         NOT NULL,
    product_code  VARCHAR(60)    NOT NULL,
    description   VARCHAR(200)   NOT NULL,
    unit_name     VARCHAR(40)    NOT NULL,
    quantity      DECIMAL(18, 4) NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(18, 2) NOT NULL,
    line_subtotal DECIMAL(18, 2) NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES invoices (id),
    FOREIGN KEY (product_id) REFERENCES products (id)
);

CREATE TABLE payments
(
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    payment_reference VARCHAR(50)    NOT NULL UNIQUE,
    invoice_id        BIGINT         NOT NULL,
    amount            DECIMAL(18, 2) NOT NULL CHECK (amount > 0),
    payment_method    VARCHAR(30)    NOT NULL,
    payment_date      DATE           NOT NULL,
    status            VARCHAR(20)    NOT NULL CHECK (status IN ('RECORDED', 'REVERSED')),
    recorded_by       BIGINT         NOT NULL,
    INDEX (invoice_id, payment_date),
    FOREIGN KEY (invoice_id) REFERENCES invoices (id)
);

CREATE TABLE payment_reversals
(
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    payment_id  BIGINT       NOT NULL UNIQUE,
    reason      VARCHAR(500) NOT NULL,
    reversed_by BIGINT       NOT NULL,
    reversed_at DATETIME(6) NOT NULL,
    FOREIGN KEY (payment_id) REFERENCES payments (id)
);

CREATE TABLE financial_events
(
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    event_id          VARCHAR(36)  NOT NULL UNIQUE,
    invoice_id        BIGINT       NOT NULL,
    event_type        VARCHAR(100) NOT NULL,
    aggregate_version BIGINT       NOT NULL,
    actor_id          BIGINT       NOT NULL,
    payload           JSON         NOT NULL,
    occurred_at       DATETIME(6) NOT NULL,
    UNIQUE (invoice_id, aggregate_version),
    FOREIGN KEY (invoice_id) REFERENCES invoices (id)
);

CREATE TABLE outbox_messages
(
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    event_id      VARCHAR(36)  NOT NULL UNIQUE,
    routing_key   VARCHAR(180) NOT NULL,
    payload       JSON         NOT NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
    attempt_count INT          NOT NULL DEFAULT 0,
    available_at  DATETIME(6) NOT NULL,
    INDEX (status, available_at, id)
);

CREATE TABLE idempotency_records
(
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    actor_id        BIGINT      NOT NULL,
    idempotency_key VARCHAR(36) NOT NULL,
    request_hash    VARCHAR(64) NOT NULL,
    response_body   TEXT NULL,
    UNIQUE (actor_id, idempotency_key)
);

CREATE TABLE processed_messages
(
    event_id VARCHAR(36) PRIMARY KEY
);

CREATE TABLE notification_deliveries
(
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    event_id        VARCHAR(36)  NOT NULL UNIQUE,
    recipient       VARCHAR(254) NOT NULL,
    subject         VARCHAR(200) NOT NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
    attempt_count   INT          NOT NULL DEFAULT 0,
    next_attempt_at DATETIME(6) NOT NULL,
    INDEX (status, next_attempt_at)
);

CREATE TABLE audit_logs
(
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    actor_id   BIGINT      NOT NULL,
    action     VARCHAR(60) NOT NULL,
    entity_id  BIGINT      NOT NULL,
    created_at DATETIME(6) NOT NULL,
    INDEX (action, entity_id)
);