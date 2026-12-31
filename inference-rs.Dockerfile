FROM nvidia/cuda:12.8.1-devel-ubuntu24.04 AS build
# 8.6 SASS also runs on 8.9 (Ada).
ENV DEBIAN_FRONTEND=noninteractive CARGO_HOME=/opt/cargo RUSTUP_HOME=/opt/rustup CARGO_BUILD_JOBS=4 CARGO_TERM_COLOR=never CUDA_COMPUTE_CAP=80,86,90 PATH=/opt/cargo/bin:/usr/local/cuda/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git build-essential pkg-config libssl-dev cmake clang libclang-dev \
    && rm -rf /var/lib/apt/lists/*
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable --no-modify-path
RUN git clone --filter=blob:none --no-checkout https://github.com/christopherthompson81/inference.rs /src \
    && git -C /src checkout b825670a094672271dd66b89f6c6215662098e93 \
    && test "$(git -C /src rev-parse HEAD)" = "b825670a094672271dd66b89f6c6215662098e93" \
    && sed -i 's/target-cpu=native/target-cpu=x86-64-v3/' /src/.cargo/config.toml \
    && cd /src && cargo build --release --locked -p inference-cli --no-default-features \
       --features cuda,models-llama,models-phi,models-ssm \
    && install -D /src/target/release/inference /opt/inference/bin/inference \
    && find /root/.cache/inference-rs/kernels/built -mindepth 3 -maxdepth 3 -type f -name 'lib*.so' \
       -exec sh -c 'for file do arch=$(basename "$(dirname "$file")"); mkdir -p "/opt/inference/bin/kernels/$arch"; cp "$file" "/opt/inference/bin/kernels/$arch/"; done' sh {} + \
    && test -n "$(find /opt/inference/bin/kernels -type f -name 'lib*.so')"

FROM nvidia/cuda:12.8.1-runtime-ubuntu24.04
ENV DEBIAN_FRONTEND=noninteractive HF_HOME=/tmp/opentune-hf
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /tmp/opentune-hf
COPY --from=build /opt/inference/bin/inference /opt/inference/bin/inference
COPY --from=build /opt/inference/bin/kernels /opt/inference/bin/kernels
COPY --from=build /src/chat_templates /chat_templates
WORKDIR /tmp/opentune-hf
