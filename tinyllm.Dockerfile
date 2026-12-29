FROM ubuntu:22.04 AS build
ENV DEBIAN_FRONTEND=noninteractive RUSTUP_HOME=/usr/local/rustup CARGO_HOME=/usr/local/cargo PATH=/usr/local/cargo/bin:$PATH
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential ca-certificates curl git \
    && rm -rf /var/lib/apt/lists/*
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path --profile minimal --default-toolchain 1.100.1
RUN git clone --filter=blob:none --no-checkout https://github.com/GameGC/tinyllm /src \
    && git -C /src checkout b709d5d656801bd9db30fb176cabee188e3e0a62 \
    && test "$(git -C /src rev-parse HEAD)" = "b709d5d656801bd9db30fb176cabee188e3e0a62" \
    && sed -i 's/target-cpu=native/target-cpu=x86-64-v3/' /src/.cargo/config.toml \
    && cd /src && cargo build --release --locked \
    && install -D /src/target/release/tinyllm /opt/tinyllm/bin/tinyllm

FROM nvidia/cuda:11.8.0-base-ubuntu22.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /models
COPY --from=build /opt/tinyllm/bin/tinyllm /opt/tinyllm/bin/tinyllm
RUN /opt/tinyllm/bin/tinyllm --version
WORKDIR /opt/tinyllm
