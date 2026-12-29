# XMRig MoneroOcean — Debian

Este diretório é um checkout separado de `MoneroOcean/xmrig`; o projeto anterior em `xmrig` não é modificado.

## Compilar

Dependências Debian: `git`, `cmake`, `build-essential`, `libuv1-dev`, `libssl-dev` e `libhwloc-dev`.


$ sudo apt update && sudo apt upgrade -y
$ sudo apt install git cmake build-essential cmake libuv1-dev libssl-dev libhwloc-dev -y

```bash
cmake -S . -B build -DWITH_HWLOC=ON
cmake --build build -j4
```

## Executar

```bash
./start.sh
```

O minerador usa `config.json`, com a carteira existente e limite de 90% de threads. O endpoint está em `gulf.moneroocean.stream:10512`; a porta foi estimada pelo script de instalação da MoneroOcean a partir dos 16 processadores lógicos deste host. Se o pool não aceitar a conexão, confira a porta recomendada pela página de configuração da MoneroOcean.

O XMR ainda não pago na SupportXMR permanece na conta daquele pool. O saldo da MoneroOcean começa a acumular nesta carteira após o pool aceitar shares.


## INSTALL

git clone https://github.com/MoneroOcean/xmrig.git xmrig-moneroocean
cd xmrig-moneroocean
mkdir build
cd build
cmake .. -DWITH_HWLOC=ON
make -j"$(nproc)"
