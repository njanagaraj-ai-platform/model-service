# uv installs the exact versions in uv.lock. This follows uv's Docker guide:
# https://docs.astral.sh/uv/guides/integration/docker/
FROM ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 AS uv

FROM python:3.15.0-slim@sha256:f5b92f2a669a4c347044f29367f31983280b648250ca94dea66f98c53bc87e58

WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN --mount=from=uv,source=/uv,target=/bin/uv \
    uv sync --locked --no-dev --no-cache
COPY app.py ./

# No user has this uid on the host, so the host user can't read files that belong to the service.
USER 10001
ENV PATH="/app/.venv/bin:$PATH"
EXPOSE 8000
# The image has no curl. urlopen fails on the 503 that /health answers until the model is loaded.
HEALTHCHECK --interval=30s --start-period=60s --start-interval=2s \
    CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"]
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
