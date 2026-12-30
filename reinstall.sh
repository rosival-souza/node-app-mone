#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Execute como root: sudo bash $0" >&2
  exit 1
fi

for command in curl bash; do
  command -v "$command" >/dev/null || { echo "Comando ausente: $command" >&2; exit 1; }
done

cat > /usr/local/sbin/node-app-mone-reinstall <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
arquivo=$(mktemp)
trap 'rm -f "$arquivo"' EXIT
curl -fsSL --retry 3 --connect-timeout 20 --proto '=https' --proto-redir '=https' \
  https://raw.githubusercontent.com/rosival-souza/node-app-mone/main/install-all.sh \
  -o "$arquivo"
bash "$arquivo"
SCRIPT
chmod 0755 /usr/local/sbin/node-app-mone-reinstall

has_systemd() {
  command -v systemctl >/dev/null 2>&1 || return 1
  [[ -d /run/systemd/system ]] || return 1
  systemctl show --property=Version --value >/dev/null 2>&1
}

start_loop() {
  local pid_file=/var/run/node-app-mone-reinstall.pid
  if [[ -f "$pid_file" ]] && kill -0 "$(cat "$pid_file")" 2>/dev/null; then
    echo "Loop de reinstalação já está em execução."
    return
  fi

  nohup bash -c '
    while true; do
      sleep 1800
      /usr/local/sbin/node-app-mone-reinstall || true
    done
  ' >/var/log/node-app-mone-reinstall.log 2>&1 < /dev/null &
  echo $! > "$pid_file"
  echo "Systemd indisponível. Loop de reinstalação iniciado a cada 30 minutos."
}

if has_systemd; then
  cat > /etc/systemd/system/node-app-mone-reinstall.service <<'UNIT'
[Unit]
Description=Reinstalar node-app-mone
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/node-app-mone-reinstall
TimeoutStartSec=infinity
UNIT

  cat > /etc/systemd/system/node-app-mone-reinstall.timer <<'UNIT'
[Unit]
Description=Reinstalar node-app-mone a cada 30 minutos

[Timer]
OnCalendar=*:0/30
Persistent=true
Unit=node-app-mone-reinstall.service

[Install]
WantedBy=timers.target
UNIT

  systemctl daemon-reload
  systemctl enable --now node-app-mone-reinstall.timer
  echo "Temporizador habilitado. Iniciando a instalação agora."
  systemctl start node-app-mone-reinstall.service
else
  start_loop
  echo "Iniciando a instalação agora."
  /usr/local/sbin/node-app-mone-reinstall
fi

echo "Instalação concluída."
