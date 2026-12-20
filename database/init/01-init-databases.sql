CREATE DATABASE lion_source;
CREATE DATABASE lion_dwh;

\connect lion_source

CREATE TABLE retail_transactions (
    id              VARCHAR(30) PRIMARY KEY,
    customer_id     VARCHAR(30) NOT NULL,
    last_status     VARCHAR(50),
    pos_origin      VARCHAR(100),
    pos_destination VARCHAR(100),
    created_at      TIMESTAMPTZ NOT NULL,
    updated_at      TIMESTAMPTZ NOT NULL,
    deleted_at      TIMESTAMPTZ
);

\connect lion_dwh

CREATE TABLE fact_retail_transactions (
    id              VARCHAR(30) PRIMARY KEY,
    customer_id     VARCHAR(30) NOT NULL,
    last_status     VARCHAR(50),
    pos_origin      VARCHAR(100),
    pos_destination VARCHAR(100),
    created_at      TIMESTAMPTZ NOT NULL,
    updated_at      TIMESTAMPTZ NOT NULL,
    deleted_at      TIMESTAMPTZ,
    dw_loaded_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
