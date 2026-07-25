# syntax=docker/dockerfile:1

ARG STEAMCMD_IMAGE=ghcr.io/f0rkz/docker-steamcmd:2
FROM ${STEAMCMD_IMAGE}

ARG HLDS_APP_ID=90

RUN steamcmd.sh \
        +force_install_dir /data/hlds \
        +login anonymous \
        +app_set_config "${HLDS_APP_ID}" mod valve \
        +app_update "${HLDS_APP_ID}" validate \
        +quit

WORKDIR /data/hlds

EXPOSE 27015/udp

ENTRYPOINT ["./hlds_run"]
CMD ["-game", "valve", "-console", "-port", "27015", "+map", "crossfire", "+maxplayers", "8", "+sv_lan", "1"]
