-- SEED BASE: merchant, account, terminal

-- 1,000 merchants
INSERT INTO merchant(name)
SELECT 'merchant_' || gs
FROM generate_series(1, 1000) gs;

-- 50,000 accounts
INSERT INTO account(owner_name)
SELECT 'owner_' || gs
FROM generate_series(1, 50000) gs;

-- 10,000 terminals (10 por merchant aprox)
INSERT INTO terminal(merchant_id, location)
SELECT
  ((gs - 1) % 1000) + 1 AS merchant_id,
  'loc_' || gs
FROM generate_series(1, 10000) gs;

-- SEED TXNS: 300,000 transacciones en 3 meses

-- Enero 2025
INSERT INTO txn(account_id, merchant_id, terminal_id, ts, amount, status)
SELECT
  (1 + floor(random()*50000))::bigint AS account_id,
  (1 + floor(random()*1000))::bigint AS merchant_id,
  (1 + floor(random()*10000))::bigint AS terminal_id,
  timestamp with time zone '2025-01-01' + (random() * interval '30 days') AS ts,
  round((random()*5000)::numeric, 2) AS amount,
  (ARRAY['APPROVED','DECLINED','REVERSED'])[1 + floor(random()*3)] AS status
FROM generate_series(1, 333334);

-- Febrero 2025
INSERT INTO txn(account_id, merchant_id, terminal_id, ts, amount, status)
SELECT
  (1 + floor(random()*50000))::bigint AS account_id,
  (1 + floor(random()*1000))::bigint AS merchant_id,
  (1 + floor(random()*10000))::bigint AS terminal_id,
  timestamp with time zone '2025-02-01' + (random() * interval '27 days') AS ts,
  round((random()*5000)::numeric, 2) AS amount,
  (ARRAY['APPROVED','DECLINED','REVERSED'])[1 + floor(random()*3)] AS status
FROM generate_series(1, 333333);

-- Marzo 2025
INSERT INTO txn(account_id, merchant_id, terminal_id, ts, amount, status)
SELECT
  (1 + floor(random()*50000))::bigint AS account_id,
  (1 + floor(random()*1000))::bigint AS merchant_id,
  (1 + floor(random()*10000))::bigint AS terminal_id,
  timestamp with time zone '2025-03-01' + (random() * interval '30 days') AS ts,
  round((random()*5000)::numeric, 2) AS amount,
  (ARRAY['APPROVED','DECLINED','REVERSED'])[1 + floor(random()*3)] AS status
FROM generate_series(1, 333333);
