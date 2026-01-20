INSERT INTO txn_agg_merchant_daily (merchant_id, day, total_amount, txn_count)
SELECT
  merchant_id,
  (date_trunc('day', ts))::date AS day,
  SUM(amount) AS total_amount,
  COUNT(*) AS txn_count
FROM txn_clean
WHERE ts >= %s::timestamptz AND ts < %s::timestamptz
GROUP BY merchant_id, (date_trunc('day', ts))::date
ON CONFLICT (merchant_id, day)
DO UPDATE SET
  total_amount = EXCLUDED.total_amount,
  txn_count = EXCLUDED.txn_count,
  load_ts = now();
