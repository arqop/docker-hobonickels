# ARQOP HoboNickels image

[![Image build](https://github.com/arqop/docker-hobonickels/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-hobonickels/actions/workflows/publish.yml)

This repository builds HoboNickels for `linux/amd64` from [`arqop/HoboNickels`](https://github.com/arqop/HoboNickels), pinned to commit `5d25c6192234e79b302efbad146afce160858b1b` (the staking wallet lock-order fix). The codeload archive SHA-256 is `782707c4d4c7f38c02c188969068803c7043c42727fba345a00b14d9836c7673`. The Docker build applies the ARQOP DNS seed patch in `patches/arqop-dns-seed.patch` (`seed.hbn.arqop.org`).

The image builds the daemon with CMake on Ubuntu 24.04, checks runtime library links, runs as UID/GID 10001 with a real `/home/hobonickels`, and line-buffers daemon output with `stdbuf`. It starts `hobonickelsd` directly; Compose supplies its data and config paths. Image materials use MIT; the source `COPYING` notice is retained in `/usr/share/doc/hobonickels/`.

## Compose

`compose.yaml` publishes only P2P TCP 7372. RPC TCP 7373 remains private. For a fresh node, create a private config and set its credential placeholders before startup:

```sh
mkdir -p hobonickels-data
cp HoboNickels.conf.example hobonickels-data/HoboNickels.conf
chmod 600 hobonickels-data/HoboNickels.conf
chown -R 10001:10001 hobonickels-data
docker compose up -d
```

For migrations, preserve the existing `HoboNickels.conf`, wallet, and complete datadir. The published image is `ghcr.io/arqop/hobonickels:v2.3.6.0-arqop1`.
