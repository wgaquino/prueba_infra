#!/usr/bin/env bash
set -e

RABBIT_HOST=localhost
RABBIT_PORT=15672
RABBIT_USER=guest
RABBIT_PASS=guest
QUEUE=etl_jobs

echo "== Waiting for RabbitMQ =="
until curl -u $RABBIT_USER:$RABBIT_PASS \
  -s http://$RABBIT_HOST:$RABBIT_PORT/api/overview > /dev/null; do
  sleep 2
done

echo "== Enqueuing ETL jobs =="

for m in 2025-01 2025-02 2025-03; do
  curl -u $RABBIT_USER:$RABBIT_PASS \
    -H "content-type:application/json" \
    -X POST \
    http://$RABBIT_HOST:$RABBIT_PORT/api/exchanges/%2F/amq.default/publish \
    -d "{
      \"properties\": {},
      \"routing_key\": \"$QUEUE\",
      \"payload\": \"{\\\"step\\\": \\\"stage\\\", \\\"month\\\": \\\"$m\\\"}\",
      \"payload_encoding\": \"string\"
    }"
done

echo "== Queue kickoff DONE =="
