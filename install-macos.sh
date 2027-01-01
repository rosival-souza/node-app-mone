#!/usr/bin/env bash
set -euo pipefail

# Execute como usuário normal, dentro de uma sessão macOS.
if [[ "$(uname -s)" != Darwin || "$(id -u)" == 0 ]]; then
  echo "Execute no macOS como usuário normal, sem sudo." >&2
  exit 1
fi
if ! command -v brew >/dev/null 2>&1; then
  echo "Instale o Homebrew primeiro: https://brew.sh" >&2
  exit 1
fi
if ! launchctl print "gui/$(id -u)" >/dev/null 2>&1; then
  echo "Execute em uma sessão de usuário com login gráfico." >&2
  exit 1
fi

DIR="${INSTALL_DIR:-$HOME/xmrig-moneroocean}"
THREADS="${THREADS:-$(sysctl -n hw.logicalcpu)}"
WALLET="${WALLET:-44ouQCW2Ui3L1hmocrE6GE73Nr8oeEHbEMpcp5m2iaJb5fhp9UutSmGM6ESXfTXdnXY6evtsCcz558NuauSUaibD24Frtn5}"
POOL="${POOL:-gulf.moneroocean.stream:10512}"
HOST="$(scutil --get LocalHostName 2>/dev/null || hostname -s)"
HOST_HASH="$(printf '%s' "$HOST" | shasum -a 256 | awk '{print substr($1, 1, 12)}')"
RIG_ID="${RIG_ID:-MAC-$HOST_HASH}"
LABEL="com.moneroocean.xmrig"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG_DIR="$HOME/Library/Logs/XMRig"
DOMAIN="gui/$(id -u)"

if [[ ! "$THREADS" =~ ^[1-9][0-9]*$ ]]; then
  echo "THREADS deve ser um inteiro positivo." >&2
  exit 1
fi
case "$DIR" in /*) ;; *) echo "INSTALL_DIR deve ser um caminho absoluto." >&2; exit 1 ;; esac

echo "==> Instalando dependências"
brew install git cmake libuv openssl@3 hwloc pkg-config

echo "==> Preparando MoneroOcean XMRig"
if [[ ! -d "$DIR/.git" ]]; then
  git clone https://github.com/MoneroOcean/xmrig.git "$DIR"
fi
cmake -S "$DIR" -B "$DIR/build" \
  -DWITH_HWLOC=ON -DWITH_OPENCL=OFF -DWITH_CUDA=OFF \
  -DOPENSSL_ROOT_DIR="$(brew --prefix openssl@3)" \
  -DCMAKE_PREFIX_PATH="$(brew --prefix)"
cmake --build "$DIR/build" --parallel "$(sysctl -n hw.logicalcpu)"
[[ -x "$DIR/build/xmrig" ]] || { echo "Binário não encontrado." >&2; exit 1; }

mkdir -p "$HOME/Library/LaunchAgents" "$LOG_DIR"
xml_escape() {
  printf '%s' "$1" | sed 's/\&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
}
cat > "$PLIST" <<PLISTEOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>$(xml_escape "$DIR/build/xmrig")</string>
    <string>-o</string><string>$(xml_escape "$POOL")</string>
    <string>-u</string><string>$(xml_escape "$WALLET")</string>
    <string>-p</string><string>x</string>
    <string>--rig-id</string><string>$(xml_escape "$RIG_ID")</string>
    <string>--threads=$THREADS</string>
    <string>--keepalive</string>
    <string>--no-color</string>
    <string>--print-time=30</string>
  </array>
  <key>WorkingDirectory</key><string>$(xml_escape "$DIR")</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>15</integer>
  <key>StandardOutPath</key><string>$(xml_escape "$LOG_DIR/xmrig.log")</string>
  <key>StandardErrorPath</key><string>$(xml_escape "$LOG_DIR/xmrig-error.log")</string>
</dict>
</plist>
PLISTEOF
plutil -lint "$PLIST"
launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
launchctl enable "$DOMAIN/$LABEL"
launchctl bootstrap "$DOMAIN" "$PLIST"
launchctl kickstart -k "$DOMAIN/$LABEL"

echo "Instalação configurada. Worker: $RIG_ID | Threads: $THREADS | Pool: $POOL"
echo "Log: $LOG_DIR/xmrig.log"
echo "Inicialização automática ao entrar na conta."
