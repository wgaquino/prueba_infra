import json
import os
import time
import pika
import psycopg2



RABBIT_HOST = os.getenv("RABBIT_HOST", "rabbitmq")
QUEUE_NAME = os.getenv("QUEUE_NAME", "etl_jobs")

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "payments")
DB_USER = os.getenv("DB_USER", "app")
DB_PASSWORD = os.getenv("DB_PASSWORD", "app")

from datetime import datetime, timezone

def month_range(month_str: str):
    # month_str: "2025-01"
    y, m = month_str.split("-")
    y = int(y); m = int(m)
    start = datetime(y, m, 1, tzinfo=timezone.utc)
    if m == 12:
        end = datetime(y+1, 1, 1, tzinfo=timezone.utc)
    else:
        end = datetime(y, m+1, 1, tzinfo=timezone.utc)
    return start, end


def pg_conn():
    return psycopg2.connect(
        host=DB_HOST, dbname=DB_NAME, user=DB_USER , password=DB_PASSWORD , port =DB_PORT
    )

def run_sql(file_path, params=None):
    conn = pg_conn()
    cur = conn.cursor()
    with open(file_path, "r", encoding="utf-8") as f:
        sql = f.read()
    cur.execute(sql, params) if params else cur.execute(sql)
    conn.commit()
    cur.close()
    conn.close()


def publish_next(channel, msg: dict):
    channel.basic_publish(
        exchange="",
        routing_key=QUEUE_NAME,
        body=json.dumps(msg).encode("utf-8"),
        properties=pika.BasicProperties(delivery_mode=2),  # persistent
    )

def handle_stage(month: str):
    start, end = month_range(month)
    run_sql("/app/jobs/stage.sql", [start, end])

def handle_clean(month: str):
    start, end = month_range(month)
    run_sql("/app/jobs/clean.sql", [start, end])

def handle_agg(month: str):
    start, end = month_range(month)
    run_sql("/app/jobs/agg.sql", [start, end])


def main():
    # Esperar a RabbitMQ
    while True:
        try:
            conn_params = pika.ConnectionParameters(host=RABBIT_HOST)
            connection = pika.BlockingConnection(conn_params)
            break
        except Exception as e:
            print(f"[worker] waiting for rabbitmq... {e}")
            time.sleep(2)

    channel = connection.channel()
    channel.queue_declare(queue=QUEUE_NAME, durable=True)

    print("[worker] ready, waiting for messages...")

    def callback(ch, method, properties, body):
        raw = body.decode("utf-8", errors="replace")
        try:
            msg = json.loads(raw)
        except json.JSONDecodeError:
            print(f"[worker] INVALID JSON, skipping: {raw!r}")
            ch.basic_ack(delivery_tag=method.delivery_tag)
            return

        step = msg.get("step")
        month = msg.get("month")
        print(f"[worker] received: {msg}")

        try:
            if step == "stage":
                print(f"[worker] executing stage for {month}")
                handle_stage(month)
                print(f"[worker] done stage for {month}")
                publish_next(ch, {"step": "clean", "month": month})

            elif step == "clean":
                print(f"[worker] executing clean for {month}")
                handle_clean(month)
                print(f"[worker] done clean for {month}")
                publish_next(ch, {"step": "agg", "month": month})

            elif step == "agg":
                print(f"[worker] executing agg for {month}")
                handle_agg(month)
                print(f"[worker] done agg for {month}")

            else:
                print(f"[worker] unknown step: {step}, skipping")

        except Exception as e:
            print(f"[worker] ERROR: {e}")
            raise
        finally:
            ch.basic_ack(delivery_tag=method.delivery_tag)



    channel.basic_qos(prefetch_count=1)
    channel.basic_consume(queue=QUEUE_NAME, on_message_callback=callback)
    channel.start_consuming()

if __name__ == "__main__":
    main()