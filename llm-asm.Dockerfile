FROM ghcr.io/gamegc/llm-asm-gpu-test@sha256:2c67a788fa49782df55dae57e8df1500f74b86e53e7f10fedb1471a128aad0ba AS src

FROM debian:bookworm-slim
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates pciutils procps python3 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=src /opt/llm/bin/ /opt/llm/bin/
RUN chmod +x /opt/llm/bin/llm-asm
