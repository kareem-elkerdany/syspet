FROM debian:12-slim
RUN apt-get update && apt-get install -y --no-install-recommends iproute2 tzdata && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY collector collector
COPY brain brain
COPY web web
