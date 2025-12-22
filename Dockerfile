# ---------- Stage 1: Builder ----------
# Base image for your language (Python here)
FROM python:3.11-slim AS builder

# Set working directory
WORKDIR /app

# Copy dependency file
COPY requirements.txt .

# Install dependencies (optimized for caching)
RUN pip install --upgrade pip && \
    pip install --prefix=/install -r requirements.txt


# ---------- Stage 2: Runtime ----------
FROM python:3.11-slim AS runtime

# Set timezone to UTC (critical)
ENV TZ=UTC

# Set working directory
WORKDIR /app

# Install system dependencies: cron + timezone data
RUN apt-get update && \
    apt-get install -y --no-install-recommends cron tzdata && \
    # Configure timezone to UTC
    ln -fs /usr/share/zoneinfo/Etc/UTC /etc/localtime && \
    dpkg-reconfigure -f noninteractive tzdata && \
    # Clean up apt cache
    rm -rf /var/lib/apt/lists/*

# Copy Python packages from builder stage
COPY --from=builder /install /usr/local

# Copy application code
COPY . /app

# Copy cron configuration (assumes cron/app-cron exists in your project)
# Example line inside app-cron:
# * * * * * curl -s http://localhost:8080/generate-2fa > /dev/null 2>&1
# Copy cron configuration
COPY cron/2fa-cron /etc/cron.d/2fa-cron

RUN [ -s /etc/cron.d/2fa-cron ] && tail -c1 /etc/cron.d/2fa-cron | od -An -t uC | grep -qv 10 && printf '\n' >> /etc/cron.d/2fa-cron || true && \
    chmod 0644 /etc/cron.d/2fa-cron && crontab /etc/cron.d/2fa-cron

# Create volume mount points /data and /cron
RUN mkdir -p /data /cron && \
    chmod 755 /data /cron

VOLUME ["/data", "/cron"]

# Expose HTTP port
EXPOSE 8080

# Start cron service and API server
CMD ["bash", "-c", "cron && uvicorn main:app --host 0.0.0.0 --port 8080"]