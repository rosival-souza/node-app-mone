#!/bin/bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_SCRIPT="$SCRIPT_DIR/install-macos.sh"

echo "Instalador MoneroOcean para macOS"
echo
if [[ ! -f "$INSTALL_SCRIPT" ]]; then
  echo "Não encontrei install-macos.sh ao lado deste arquivo."
  read -r -p "Pressione Enter para fechar..."
  exit 1
fi

if /bin/bash "$INSTALL_SCRIPT"; then
  STATUS=0
else
  STATUS=$?
fi

echo
if [[ "$STATUS" -eq 0 ]]; then
  echo "Instalação concluída."
else
  echo "A instalação terminou com erro. Consulte a mensagem acima."
fi
read -r -p "Pressione Enter para fechar..."
exit "$STATUS"
