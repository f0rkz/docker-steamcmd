# syntax=docker/dockerfile:1

FROM debian:13-slim@sha256:020c0d20b9880058cbe785a9db107156c3c75c2ac944a6aa7ab59f2add76a7bd AS runtime-base

ARG STEAM_UID=1000
ARG STEAM_GID=1000

# Debian package revisions follow the pinned base image and receive automated digest updates.
# hadolint ignore=DL3008
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
        ca-certificates \
        lib32gcc-s1 \
        lib32stdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid "${STEAM_GID}" steam \
    && useradd --uid "${STEAM_UID}" --gid steam --create-home --shell /bin/bash steam \
    && install --directory --owner=steam --group=steam \
        /data \
        /home/steam/.steam/sdk32 \
        /home/steam/.steam/sdk64 \
        /opt/steamcmd \
    && ln --symbolic /opt/steamcmd/linux32/steamclient.so /home/steam/.steam/sdk32/steamclient.so \
    && ln --symbolic /opt/steamcmd/linux64/steamclient.so /home/steam/.steam/sdk64/steamclient.so

FROM runtime-base AS steamcmd-builder

ARG STEAMCMD_URL=https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz
ARG STEAMCMD_SHA256=cebf0046bfd08cf45da6bc094ae47aa39ebf4155e5ede41373b579b8f1071e7c

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

USER root

# Builder-only packages do not enter the final image.
# hadolint ignore=DL3008
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
        curl \
        locales \
    && sed --in-place 's/^# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8

USER steam
WORKDIR /opt/steamcmd

RUN curl --fail --location --silent --show-error \
        --output /tmp/steamcmd_linux.tar.gz "${STEAMCMD_URL}" \
    && echo "${STEAMCMD_SHA256}  /tmp/steamcmd_linux.tar.gz" | sha256sum --check --strict \
    && tar --extract --gzip --file /tmp/steamcmd_linux.tar.gz \
    && rm /tmp/steamcmd_linux.tar.gz \
    && ./steamcmd.sh +quit

FROM runtime-base

LABEL org.opencontainers.image.title="Docker SteamCMD" \
      org.opencontainers.image.description="Minimal SteamCMD base image for dedicated game servers" \
      org.opencontainers.image.source="https://github.com/f0rkz/docker-steamcmd" \
      org.opencontainers.image.licenses="MIT"

COPY --from=steamcmd-builder /usr/lib/locale/locale-archive /usr/lib/locale/locale-archive
COPY --from=steamcmd-builder --chown=steam:steam /opt/steamcmd /opt/steamcmd

ENV HOME=/home/steam \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    PATH="/opt/steamcmd:${PATH}"

USER steam
WORKDIR /data

CMD ["bash"]
