-- ENTIDADES BASE

CREATE TABLE merchant (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL
);

CREATE TABLE account (
    id          BIGSERIAL PRIMARY KEY,
    owner_name TEXT NOT NULL
);

CREATE TABLE terminal (
    id          BIGSERIAL PRIMARY KEY,
    merchant_id BIGINT NOT NULL,
    location    TEXT,
    CONSTRAINT fk_terminal_merchant
        FOREIGN KEY (merchant_id)
        REFERENCES merchant(id)
        ON DELETE CASCADE
);

-- TABLA DE TRANSACCIONES PARTICIONADA POR RANGO EN BASE A TIMESTAMP

CREATE TABLE txn (
    id           BIGSERIAL,
    account_id   BIGINT NOT NULL,
    merchant_id  BIGINT NOT NULL,
    terminal_id  BIGINT NOT NULL,
    ts           TIMESTAMPTZ NOT NULL,
    amount       NUMERIC(12,2) NOT NULL,
    status       TEXT NOT NULL,
    PRIMARY KEY (id, ts),
    CONSTRAINT fk_txn_account
        FOREIGN KEY (account_id)
        REFERENCES account(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_txn_merchant
        FOREIGN KEY (merchant_id)
        REFERENCES merchant(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_txn_terminal
        FOREIGN KEY (terminal_id)
        REFERENCES terminal(id)
        ON DELETE CASCADE
) PARTITION BY RANGE (ts);

-- PARTICIONES MENSUALES

CREATE TABLE txn_2025_01 PARTITION OF txn
    FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE txn_2025_02 PARTITION OF txn
    FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');

CREATE TABLE txn_2025_03 PARTITION OF txn
    FOR VALUES FROM ('2025-03-01') TO ('2025-04-01');

-- INDICES CLAVE

CREATE INDEX idx_txn_2025_01_merchant_ts ON txn_2025_01 (merchant_id, ts);
CREATE INDEX idx_txn_2025_02_merchant_ts ON txn_2025_02 (merchant_id, ts);
CREATE INDEX idx_txn_2025_03_merchant_ts ON txn_2025_03 (merchant_id, ts);
