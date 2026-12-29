#!/bin/sh
set -eu

CONFIG="${XMRIG_CONFIG:-/etc/xmrig/config.json}"

if [ ! -f "$CONFIG" ]; then
  echo "Configuração não encontrada: $CONFIG" >&2
  exit 1
fi

exec /usr/local/bin/xmrig --config="$CONFIG" --no-color "$@"
