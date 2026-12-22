FROM nvidia/cuda:12.8.1-devel-ubuntu24.04 AS build
ENV DEBIAN_FRONTEND=noninteractive CARGO_HOME=/opt/cargo RUSTUP_HOME=/opt/rustup PATH=/opt/cargo/bin:/usr/local/cuda/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git build-essential \
    && rm -rf /var/lib/apt/lists/*
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable --no-modify-path
RUN git clone --depth 1 --branch v0.6.0 https://github.com/affifuddin-hazam/ghost-infer /opt/ghost-infer \
    && test "$(git -C /opt/ghost-infer rev-parse HEAD)" = "b7d9df84c3779aa157ec7d984ff0162d401fafc6" \
    && sed -i 's/target-cpu=native/target-cpu=x86-64-v3/' /opt/ghost-infer/.cargo/config.toml \
    && cd /opt/ghost-infer && cargo build --release --locked

FROM nvidia/cuda:12.8.1-runtime-ubuntu24.04
ENV DEBIAN_FRONTEND=noninteractive GHOST_INFER_NVRTC=/opt/ghost-infer/nvrtc/libnvrtc.so.12
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 cuda-nvrtc-12-8 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /opt/ghost-infer/target/release/ghost-infer /opt/ghost-infer/target/release/ghost-infer
RUN nvrtc="$(find /usr/local/cuda-12.8/targets /usr/local/cuda -path '*/stubs/*' -prune -o -name 'libnvrtc.so.12*' -type f -print 2>/dev/null | grep -v -E 'builtins|\.alt\.' | head -n 1)" \
    && test -n "$nvrtc" \
    && mkdir -p /opt/ghost-infer/nvrtc \
    && ln -sf "$nvrtc" /opt/ghost-infer/nvrtc/libnvrtc.so.12 \
    && ln -sf "$nvrtc" /usr/local/lib/libnvrtc.so \
    && ldconfig \
    && test -f /opt/ghost-infer/nvrtc/libnvrtc.so.12
WORKDIR /opt/ghost-infer
