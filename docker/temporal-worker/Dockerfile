# syntax=docker/dockerfile:1.7

FROM python:3.12.8-slim AS builder
WORKDIR /build
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY temporal/requirements.txt .
RUN pip install --no-cache-dir --upgrade pip==24.3.1 \
    && pip install --no-cache-dir -r requirements.txt

FROM python:3.12.8-slim AS production

LABEL org.opencontainers.image.title="abos-temporal-worker" \
      org.opencontainers.image.description="ABOS Temporal Durable Workflow Worker" \
      org.opencontainers.image.vendor="Bitspark ABOS"

RUN useradd --create-home --uid 10001 appuser
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app
COPY --chown=appuser:appuser temporal /app

USER appuser
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD python -c "import os, time; assert time.time() - os.path.getmtime('/tmp/worker_heartbeat') < 60" || exit 1

CMD ["python", "worker.py"]
