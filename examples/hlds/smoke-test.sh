#!/usr/bin/env bash

set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly REPOSITORY_ROOT="$(cd -- "${SCRIPT_DIR}/../.." && pwd)"
readonly BASE_IMAGE="${BASE_IMAGE:-docker-steamcmd:test}"
readonly SERVER_IMAGE="${SERVER_IMAGE:-docker-steamcmd:hlds-test}"
readonly CONTAINER_NAME="docker-steamcmd-hlds-test-${BASHPID}"

cleanup() {
    docker rm --force "${CONTAINER_NAME}" >/dev/null 2>&1 || true
}
trap cleanup EXIT

cd "${REPOSITORY_ROOT}"

if [[ "${BUILD_BASE_IMAGE:-true}" == "true" ]]; then
    docker build --tag "${BASE_IMAGE}" .
fi

docker build \
    --build-arg "STEAMCMD_IMAGE=${BASE_IMAGE}" \
    --file examples/hlds/Dockerfile \
    --tag "${SERVER_IMAGE}" \
    .

docker run \
    --detach \
    --name "${CONTAINER_NAME}" \
    --publish 127.0.0.1::27015/udp \
    "${SERVER_IMAGE}" >/dev/null

readonly PORT_BINDING="$(docker port "${CONTAINER_NAME}" 27015/udp)"
readonly HOST_PORT="${PORT_BINDING##*:}"

for _ in {1..30}; do
    if response="$(python3 examples/hlds/a2s_info.py 127.0.0.1 "${HOST_PORT}" 2>/dev/null)" \
        && [[ "${response}" == "A2S_INFO: Half-Life" ]]; then
        echo "${response}"
        exit 0
    fi
    sleep 1
done

docker logs "${CONTAINER_NAME}"
echo "HLDS did not return an A2S_INFO response" >&2
exit 1
