-- Staging
CREATE TABLE IF NOT EXISTS txn_stage (
    id           BIGINT,
    account_id   BIGINT,
    merchant_id  BIGINT,
    terminal_id  BIGINT,
    ts           TIMESTAMPTZ,
    amount       NUMERIC(12,2),
    status       TEXT,
    load_ts      TIMESTAMPTZ DEFAULT now()
);

-- Clean
CREATE TABLE IF NOT EXISTS txn_clean (
    id           BIGINT,
    account_id   BIGINT,
    merchant_id  BIGINT,
    terminal_id  BIGINT,
    ts           TIMESTAMPTZ,
    amount       NUMERIC(12,2),
    status       TEXT,
    load_ts      TIMESTAMPTZ DEFAULT now(),
    PRIMARY KEY (id, ts)
);

-- Aggregated
CREATE TABLE IF NOT EXISTS txn_agg_merchant_daily (
    merchant_id BIGINT,
    day         DATE,
    total_amount NUMERIC(18,2),
    txn_count   BIGINT,
    load_ts     TIMESTAMPTZ DEFAULT now(),
    PRIMARY KEY (merchant_id, day)
);
