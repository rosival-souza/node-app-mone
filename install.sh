#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/rosival-souza/node-app-mone.git}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/node-app-mone}"

need_cmd() {
  command -v "$1" >/dev/null 2>&1
}

install_docker() {
  if need_cmd docker && docker compose version >/dev/null 2>&1; then
    return
  fi

  if ! need_cmd apt-get; then
    echo "Instale o Docker e o plugin Compose nesta VM e rode o script de novo." >&2
    exit 1
  fi

  sudo apt-get update
  sudo apt-get install -y ca-certificates curl git docker.io docker-compose-v2
  sudo systemctl enable --now docker
}

install_docker

if ! docker info >/dev/null 2>&1; then
  if need_cmd sudo; then
    sudo usermod -aG docker "$USER" || true
  fi
  DOCKER=(sudo docker)
else
  DOCKER=(docker)
fi

if [[ ! -f "$INSTALL_DIR/docker-compose.yml" ]]; then
  if [[ -f ./docker-compose.yml && -f ./Dockerfile ]]; then
    INSTALL_DIR="$(pwd)"
  else
    git clone "$REPO_URL" "$INSTALL_DIR"
  fi
fi

cd "$INSTALL_DIR"
"${DOCKER[@]}" compose up -d --build
"${DOCKER[@]}" compose ps
echo
for _ in 1 2 3 4 5 6 7 8 9 10; do
  [ -f "$INSTALL_DIR/data/rig-id" ] && break
  sleep 1
done
if [ -f "$INSTALL_DIR/data/rig-id" ]; then
  echo "Nome da máquina: $(cat "$INSTALL_DIR/data/rig-id")"
fi
echo "Minerador iniciado. Logs: ${DOCKER[*]} compose logs -f"
