FROM rust:bookworm AS build
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch v0.80.0 https://github.com/antonellof/frink /src \
    && test "$(git -C /src rev-parse HEAD)" = "0efa9a530661eb4b53c597ea07726e970e254987" \
    && cd /src && cargo build --locked --release -p frink-server --features cuda

FROM nvidia/cuda:12.9.1-runtime-ubuntu24.04
ENV DEBIAN_FRONTEND=noninteractive FRINK_CUDA=1
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 cuda-nvrtc-12-9 \
    && nvrtc="$(find /usr/local/cuda-12.9/targets -name libnvrtc.so.12 -print -quit)" \
    && test -f "$nvrtc" \
    && ln -sf "$nvrtc" /usr/local/lib/libnvrtc.so \
    && ldconfig \
    && install -d /var/lib/frink /models \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/target/release/frink-server /opt/frink/bin/frink-server
WORKDIR /var/lib/frink
