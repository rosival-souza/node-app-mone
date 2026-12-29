#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

need_cmd() {
  command -v "$1" >/dev/null 2>&1
}

port_open() {
  if need_cmd ss; then
    ss -ltn | grep -q '127.0.0.1:9050'
  else
    bash -c 'echo >/dev/tcp/127.0.0.1/9050' >/dev/null 2>&1
  fi
}

install_deps() {
  if need_cmd cmake && need_cmd g++ && need_cmd tor && [[ -f /usr/include/uv.h || -f /usr/include/uv/uv.h ]]; then
    return
  fi

  sudo apt-get update
  sudo apt-get install -y \
    ca-certificates \
    curl \
    git \
    build-essential \
    cmake \
    pkg-config \
    libuv1-dev \
    libssl-dev \
    libhwloc-dev \
    tor
}

start_tor() {
  if port_open; then
    echo "Tor já está em 127.0.0.1:9050"
    return
  fi

  sudo tor --RunAsDaemon 1

  for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do
    if port_open; then
      echo "Tor pronto em 127.0.0.1:9050"
      return
    fi
    sleep 1
  done

  echo "Tor não abriu a porta 9050." >&2
  exit 1
}

build_xmrig() {
  if [[ -x "$ROOT/build/xmrig" ]]; then
    ln -sfn "$ROOT/build/xmrig" "$ROOT/xmrig"
    return
  fi

  cmake -S "$ROOT" -B "$ROOT/build" -DWITH_HWLOC=ON -DWITH_OPENCL=OFF -DWITH_CUDA=OFF
  cmake --build "$ROOT/build" --parallel "$(nproc)"
  ln -sfn "$ROOT/build/xmrig" "$ROOT/xmrig"
}

install_deps
start_tor
build_xmrig

echo "Binário pronto: $ROOT/xmrig"
echo "Agora rode:"
echo "./xmrig --config=./config.json -o mo2tor2amawhphlrgyaqlrqx7o27jaj7yldnx3t6jip3ow4bujlwz6id.onion:10004 -x 127.0.0.1:9050 -u 44ouQCW2Ui3L1hmocrE6GE73Nr8oeEHbEMpcp5m2iaJb5fhp9UutSmGM6ESXfTXdnXY6evtsCcz558NuauSUaibD24Frtn5 --rig-id rig01 --keepalive"
