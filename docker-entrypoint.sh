#!/bin/sh
set -eu

CONFIG="${XMRIG_CONFIG:-/etc/xmrig/config.json}"
STATE_DIR="${XMRIG_STATE_DIR:-/var/lib/xmrig}"
ID_FILE="$STATE_DIR/rig-id"

if [ ! -f "$CONFIG" ]; then
  echo "Configuração não encontrada: $CONFIG" >&2
  exit 1
fi

mkdir -p "$STATE_DIR"

if [ -n "${RIG_ID:-}" ]; then
  :
elif [ -s "$ID_FILE" ]; then
  RIG_ID="$(cat "$ID_FILE")"
else
  seed="$(hostname 2>/dev/null || true)-$(cat /etc/machine-id 2>/dev/null || true)-$(cat /proc/sys/kernel/random/uuid)-$(date +%s)"
  RIG_ID="$(printf '%s' "$seed" | sha256sum | cut -c1-16)"
  printf '%s\n' "$RIG_ID" > "$ID_FILE"
fi

echo "Nome da máquina: $RIG_ID"

exec /usr/local/bin/xmrig --config="$CONFIG" --no-color --rig-id="$RIG_ID" --pass="$RIG_ID" "$@"
