FROM rust:1.100.1-bookworm AS build
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --filter=blob:none --no-checkout https://github.com/GameGC/tinyllm /src \
    && git -C /src checkout 33a8c0b1466b09f5c66c6c8533b5f4f3aa03e4af \
    && test "$(git -C /src rev-parse HEAD)" = "33a8c0b1466b09f5c66c6c8533b5f4f3aa03e4af" \
    && sed -i 's/target-cpu=native/target-cpu=x86-64-v3/' /src/.cargo/config.toml \
    && cd /src && cargo build --release --locked \
    && install -D /src/target/release/tinyllm /opt/tinyllm/bin/tinyllm

FROM nvidia/cuda:12.9.1-runtime-ubuntu24.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /models
COPY --from=build /opt/tinyllm/bin/tinyllm /opt/tinyllm/bin/tinyllm
RUN /opt/tinyllm/bin/tinyllm --version
WORKDIR /opt/tinyllm
