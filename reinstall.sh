#!/usr/bin/env bash
set -euo pipefail

echo "reinstall.sh v3"

if [[ ${EUID} -ne 0 ]]; then
  echo "Execute como root: sudo bash $0" >&2
  exit 1
fi

arquivo=$(mktemp)
trap 'rm -f "$arquivo"' EXIT
curl -fsSL --retry 3 --connect-timeout 20 --proto '=https' --proto-redir '=https' \
  https://raw.githubusercontent.com/rosival-souza/node-app-mone/main/install-all.sh \
  -o "$arquivo"
bash "$arquivo"
