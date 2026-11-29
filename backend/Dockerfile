# Server image for Google Cloud Run (London, europe-west2).
# Database migrations are NOT run at start, so a waking instance answers quickly:
# run `alembic upgrade head` as a separate step before deploying a change that has one.
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /srv

COPY requirements.txt .
RUN pip install -r requirements.txt

COPY alembic.ini .
COPY alembic ./alembic
COPY app ./app

# Cloud Run sets PORT (8080 by default). One worker: rate limits and quotas live in this
# process's memory, so the service must also be deployed with --max-instances=1.
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8080}"]
