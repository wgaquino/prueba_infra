INSERT INTO txn_clean (id, account_id, merchant_id, terminal_id, ts, amount, status)
SELECT
  id, account_id, merchant_id, terminal_id, ts,
  amount,
  upper(status) AS status
FROM txn_stage
WHERE ts >= %s::timestamptz AND ts < %s::timestamptz
ON CONFLICT (id, ts) DO NOTHING;
