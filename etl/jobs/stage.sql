INSERT INTO txn_stage (id, account_id, merchant_id, terminal_id, ts, amount, status)
SELECT id, account_id, merchant_id, terminal_id, ts, amount, status
FROM txn
WHERE ts >= %s::timestamptz AND ts < %s::timestamptz;
