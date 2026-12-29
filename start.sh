#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN="$ROOT/build/xmrig"

if [[ ! -x "$BIN" ]]; then
  echo "Binário não encontrado. Compile primeiro com: cmake --build '$ROOT/build' -j4" >&2
  exit 1
fi

exec "$BIN" --config="$ROOT/config.json"
