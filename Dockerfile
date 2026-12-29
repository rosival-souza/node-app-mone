# syntax=docker/dockerfile:1

FROM debian:bookworm AS build

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        pkg-config \
        libuv1-dev \
        libssl-dev \
        libhwloc-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .

RUN cmake -S . -B build \
        -DCMAKE_BUILD_TYPE=Release \
        -DWITH_HWLOC=ON \
        -DWITH_OPENCL=OFF \
        -DWITH_CUDA=OFF \
    && cmake --build build --parallel "$(nproc)" \
    && strip build/xmrig


FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        libuv1 \
        libssl3 \
        libhwloc15 \
        libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --home /var/lib/xmrig --create-home --shell /usr/sbin/nologin xmrig

COPY --from=build /src/build/xmrig /usr/local/bin/xmrig
COPY config.json /etc/xmrig/config.json
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod 755 /usr/local/bin/xmrig /usr/local/bin/docker-entrypoint.sh \
    && chown -R xmrig:xmrig /etc/xmrig /var/lib/xmrig

# Mining starts as soon as the container starts. Root is used so RandomX can
# apply MSR and huge-page optimizations when the host allows them.
USER root
WORKDIR /var/lib/xmrig

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
