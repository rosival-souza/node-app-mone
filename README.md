# node-app-mone

Instalação rápida do XMRig MoneroOcean em Docker. Ao iniciar o container, o minerador já começa a trabalhar com `config.json`.

## Instalação em outra VM

Na VM com Debian/Ubuntu:

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/rosival-souza/node-app-mone.git
cd node-app-mone
bash install.sh
```

O `install.sh` instala Docker se precisar, compila a imagem e sobe o container.

## Comandos

```bash
docker compose logs -f
docker compose ps
docker compose down
```

Se o usuário ainda não estiver no grupo `docker`:

```bash
sudo docker compose logs -f
```

## Configuração

Edite `config.json` para trocar carteira, pool ou `rig-id`, depois:

```bash
docker compose restart
```

O serviço usa `restart: unless-stopped`, então volta sozinho se a VM ou o Docker reiniciar.
