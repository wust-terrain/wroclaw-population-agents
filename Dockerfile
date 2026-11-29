FROM python:3.12-slim

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends libexpat1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY pyproject.toml uv.lock .python-version README.md ./
RUN uv sync --frozen --no-install-project --group dev

COPY src ./src
COPY eksperymenty ./eksperymenty
COPY tests ./tests
RUN uv sync --frozen --group dev

VOLUME ["/app/data", "/app/wyniki"]

ENTRYPOINT ["python", "-m"]
CMD ["agenci.eksperyment", "eksperymenty/arkusze_haiku.toml", "--na-sucho"]
