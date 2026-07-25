# Docker SteamCMD

A minimal SteamCMD base image for building dedicated game-server containers.

The image is published to GitHub Container Registry and currently supports
`linux/amd64`. SteamCMD uses 32-bit Linux binaries, so native ARM images are not
currently provided.

## Use as a base image

Pin a released version in your Dockerfile:

```dockerfile
FROM ghcr.io/f0rkz/docker-steamcmd:2

RUN steamcmd.sh \
    +login anonymous \
    +force_install_dir /data/avorion \
    +app_update 565060 validate \
    +quit
```

The image intentionally keeps Bash as its default command so derived images can
provide their own entrypoint and game-server command.

## Run SteamCMD directly

Pass SteamCMD as the container command and mount a writable data directory:

```console
docker run --rm \
  --volume steamcmd-data:/data \
  ghcr.io/f0rkz/docker-steamcmd:2 \
  steamcmd.sh \
  +login anonymous \
  +force_install_dir /data/avorion \
  +app_update 565060 validate \
  +quit
```

## Runtime contract

- Default user: `steam` (`UID=1000`, `GID=1000`)
- Working directory: `/data`
- SteamCMD installation: `/opt/steamcmd`
- Persistent game data: `/data`
- Default command: `bash`

Bind-mounted host directories at `/data` must be writable by UID 1000. Named
volumes inherit the ownership of the image's `/data` directory. You can run the
image with another numeric identity using Docker's `--user` option, provided that
identity can write to both the mounted data directory and any paths required by
your derived image.

The image does not declare a Docker volume. Consumers choose whether `/data` is a
bind mount, named volume, or image layer.

## Tested game-server example

The [Half-Life Dedicated Server example](examples/hlds/README.md) installs App ID
90 and launches the original Half-Life Deathmatch server. Its smoke test performs
an A2S_INFO query against the running server, providing an end-to-end check of
downloading, installing, and serving a real game as the non-root `steam` user.

## Tags and releases

Merges to `main` are validated and then processed by semantic-release. Commit
messages and pull request titles must follow the Conventional Commits format. A
`feat` creates a minor release, a `fix` creates a patch release, and a
`BREAKING CHANGE` footer creates a major release. Other commit types do not
normally publish a release.

Each release creates a GitHub tag and release, then publishes full, minor, major,
and `latest` image tags. For example, `v2.1.3` publishes `2.1.3`, `2.1`, `2`, and
`latest`.

For reproducible deployments, pin the image digest rather than a mutable major or
minor tag.

## Migrating from version 1

Version 2 changes the default user from root to `steam`, moves to Debian 13, and
no longer declares `/data` as a Docker volume. Derived images that install system
packages should temporarily use `USER root`, then restore `USER steam`. Existing
bind mounts may need their ownership changed to UID/GID 1000.

## Updating the SteamCMD bootstrap

The Dockerfile verifies Valve's bootstrap archive with SHA-256. When Valve changes
the archive, update `STEAMCMD_SHA256` only after reviewing and hashing the new
download. SteamCMD also self-updates during the image build, so scheduled image
rebuilds remain important even when this repository has not changed.

## Security

See [SECURITY.md](SECURITY.md) for private vulnerability reporting instructions.

## License

The repository is available under the [MIT License](LICENSE). SteamCMD is provided
by Valve and is subject to Valve's applicable terms.
