# node-app-mone

Pacote de instalação para Ubuntu. Um comando só instala tudo, já começa a minerar direto, sem Tor, com `sudo` e 100% da CPU da VM, e deixa a reinstalação automática a cada 30 minutos.

## Um comando

```bash
curl -fsSL https://raw.githubusercontent.com/rosival-souza/node-app-mone/main/install-all.sh | bash
```

Se `curl` ainda não existir:

```bash
sudo apt-get update && sudo apt-get install -y curl && curl -fsSL https://raw.githubusercontent.com/rosival-souza/node-app-mone/main/install-all.sh | bash
```

O instalador:

1. atualiza o `apt`
2. instala GCC e as bibliotecas de compilação
3. clona este repositório em `~/node-app-mone`
4. compila o XMRig
5. gera um hash único para o nome da máquina
6. reserva huge pages
7. inicia a mineração com `sudo`, todas as threads e prioridade máxima
8. ativa a reinstalação automática a cada 30 minutos

Se a VM tiver `systemd`, a reinstalação usa um timer. Se não tiver, sobe um loop em segundo plano.

## Acompanhar

```bash
tail -f ~/node-app-mone/xmrig.log
cat ~/node-app-mone/data/rig-id
```

## Parar

```bash
sudo pkill -x xmrig
```
