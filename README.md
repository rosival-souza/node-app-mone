# node-app-mone

XMRig MoneroOcean para VM. Na VM de estudo sem `systemd`, use o instalador abaixo.

## VM Ubuntu sem systemd

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/rosival-souza/node-app-mone.git
cd node-app-mone
bash start-vm.sh
```

Depois:

```bash
./xmrig --config=./config.json -o mo2tor2amawhphlrgyaqlrqx7o27jaj7yldnx3t6jip3ow4bujlwz6id.onion:10004 -x 127.0.0.1:9050 -u 44ouQCW2Ui3L1hmocrE6GE73Nr8oeEHbEMpcp5m2iaJb5fhp9UutSmGM6ESXfTXdnXY6evtsCcz558NuauSUaibD24Frtn5 --rig-id rig01 --keepalive
```

O `start-vm.sh` instala as dependências, sobe o Tor com `tor --RunAsDaemon 1`, compila o XMRig e cria `./xmrig`.

## Docker

```bash
bash install.sh
docker compose logs -f
```

Na primeira subida do Docker, cada instalação gera um hash próprio e usa esse valor como nome da máquina (`rig-id`). O hash fica em `data/rig-id`.
