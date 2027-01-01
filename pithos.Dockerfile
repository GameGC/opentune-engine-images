FROM ubuntu:24.04 AS build
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git build-essential \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch v0.9.7.1 https://github.com/benmaster82/Pithos /src \
    && test "$(git -C /src rev-parse HEAD)" = "9c8c957dfe372f6e94dbe7b5eb40dff6deb4733a" \
    && make -C /src -j"$(nproc)" \
    && install -D /src/build/pithos /opt/pithos/bin/pithos

FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive NVIDIA_DRIVER_CAPABILITIES=compute,utility,graphics
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 ocl-icd-libopencl1 libvulkan1 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /opt/pithos/bin/pithos /opt/pithos/bin/pithos
RUN /opt/pithos/bin/pithos --help >/dev/null
WORKDIR /opt/pithos
