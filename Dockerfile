FROM nvidia/cuda:12.8.0-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTORCH_ALLOC_CONF=expandable_segments:True

# System deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 python3.10-venv python3.10-dev curl ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

WORKDIR /app

# Install dependencies first (cache-friendly)
COPY pyproject.toml .python-version uv.lock* ./
RUN uv sync --no-dev

# Copy project files
COPY . .

# Prepare data cache mount point
VOLUME /root/.cache/autoresearch

CMD ["uv", "run", "train.py"]
