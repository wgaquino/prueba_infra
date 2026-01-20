FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY worker.py .
COPY jobs ./jobs

CMD ["python", "worker.py"]


FROM alpine:3.20
RUN apk add --no-cache bash postgresql-client
WORKDIR /app
COPY backup_loop.sh /app/backup_loop.sh
RUN chmod +x /app/backup_loop.sh
CMD ["/app/backup_loop.sh"]
