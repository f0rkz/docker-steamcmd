# Half-Life Dedicated Server example

This example installs Steam App ID 90 and launches the original Half-Life
Deathmatch server.
It demonstrates that the base image can download, install, and run a real
32-bit dedicated game server as the non-root `steam` user.

Build and run it after version 2 is published:

```console
docker build --file examples/hlds/Dockerfile --tag docker-steamcmd:hlds .
docker run --rm --publish 27015:27015/udp docker-steamcmd:hlds
```

The example starts `crossfire` with eight player slots in LAN mode. Remove
`+sv_lan 1` and supply the appropriate server configuration before exposing it
outside a trusted local network.

To test the current repository instead of the published base image, run:

```console
bash examples/hlds/smoke-test.sh
```

The smoke test builds the local base image and HLDS image, starts the server on
an ephemeral localhost port, and completes a challenged A2S_INFO exchange. It
prints the server name and removes the test container when finished. The first
run downloads approximately 1 GB of game content; Docker caches that layer for
later runs.
