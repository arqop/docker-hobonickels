# syntax=docker/dockerfile:1
FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2 AS build
ARG SOURCE_COMMIT=5d25c6192234e79b302efbad146afce160858b1b
ARG SOURCE_ARCHIVE_SHA256=782707c4d4c7f38c02c188969068803c7043c42727fba345a00b14d9836c7673
ARG MAKE_JOBS=2
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl patch binutils build-essential cmake pkg-config libboost-all-dev libssl-dev libdb++-dev libminiupnpc-dev zlib1g-dev libsecp256k1-dev \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp
RUN curl --fail --show-error --location --retry 3 "https://codeload.github.com/arqop/HoboNickels/tar.gz/$SOURCE_COMMIT" -o source.tar.gz \
 && echo "$SOURCE_ARCHIVE_SHA256  source.tar.gz" | sha256sum --check --strict \
 && mkdir source && tar -xzf source.tar.gz -C source --strip-components=1
WORKDIR /tmp/source
COPY patches/arqop-dns-seed.patch /tmp/arqop-dns-seed.patch
RUN patch -p1 < /tmp/arqop-dns-seed.patch \
 && cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DENABLE_UPNP=ON -DBUILD_TESTS=OFF \
 && cmake --build build -j"$MAKE_JOBS" --target HoboNickelsd \
 && install -d /out/bin && install -m 0755 build/HoboNickelsd /out/bin/hobonickelsd && strip --strip-unneeded /out/bin/hobonickelsd

FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2
ARG SOURCE_COMMIT=5d25c6192234e79b302efbad146afce160858b1b
ARG HOBONICKELS_VERSION=2.3.6.0-g-V2.0
LABEL org.opencontainers.image.title="HoboNickels daemon" org.opencontainers.image.source="https://github.com/arqop/docker-hobonickels" org.opencontainers.image.revision="$SOURCE_COMMIT" org.opencontainers.image.version="$HOBONICKELS_VERSION"
ENV DEBIAN_FRONTEND=noninteractive HOME=/home/hobonickels
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates coreutils gosu curl libboost-system1.83.0 libboost-filesystem1.83.0 libboost-program-options1.83.0 libboost-thread1.83.0 libboost-chrono1.83.0t64 libdb5.3++t64 libssl3t64 libminiupnpc17 zlib1g libsecp256k1-1 \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --system --gid 10001 hobonickels \
 && useradd --system --uid 10001 --gid 10001 --create-home --home-dir /home/hobonickels --shell /usr/sbin/nologin hobonickels \
 && install -d -o 10001 -g 10001 /home/hobonickels/.HoboNickels /usr/share/doc/hobonickels
COPY --from=build /out/bin/hobonickelsd /usr/local/bin/hobonickelsd
COPY --from=build /tmp/source/COPYING /usr/share/doc/hobonickels/COPYING
RUN ldd /usr/local/bin/hobonickelsd > /tmp/ldd && cat /tmp/ldd && ! grep -F 'not found' /tmp/ldd && rm /tmp/ldd
WORKDIR /home/hobonickels
USER 10001:10001
VOLUME ["/home/hobonickels/.HoboNickels"]
EXPOSE 7372/tcp
ENTRYPOINT ["stdbuf", "-oL", "-eL", "hobonickelsd"]
