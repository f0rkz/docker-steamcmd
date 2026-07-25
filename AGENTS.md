# Agent Development Instructions

This repository uses Conventional Commits, semantic PR titles, and semantic-release. Future agent work must preserve those standards so releases and container image tags are generated correctly.

## Commit Standards

Use Conventional Commit messages for every commit:

```text
type(scope): short imperative summary
```

The scope is optional, but useful when the change is clearly isolated.

Accepted types:

- `feat`: New user-facing or image behavior. Creates a minor release.
- `fix`: Bug fix. Creates a patch release.
- `docs`: Documentation-only change.
- `test`: Test additions or corrections.
- `ci`: GitHub Actions, release, or pipeline changes.
- `build`: Build system, Docker, or dependency changes.
- `refactor`: Code restructuring without behavior changes.
- `perf`: Performance improvement.
- `style`: Formatting-only change.
- `chore`: Maintenance that does not affect image behavior.
- `revert`: Revert a prior commit.

Use a breaking-change footer when a major release is required:

```text
BREAKING CHANGE: describe the incompatible behavior or migration.
```

Examples:

```text
ci(release): publish semantic container images to ghcr
feat(image): add a configurable SteamCMD install path
fix(runtime): preserve the steam user home directory
```

## PR Title Standards

PR titles must also use the same semantic format because the repository validates PR titles:

```text
ci(release): add semantic container image publishing
```

Avoid vague titles such as `updates`, `work on issue`, or `fix stuff`.

## Release Behavior

Releases are generated from commits merged into `main`.

- `feat` commits produce a minor version.
- `fix` commits produce a patch version.
- `BREAKING CHANGE` produces a major version.
- Other commit types normally do not create a release unless semantic-release rules are changed.

When semantic-release publishes a new version, the container image is pushed to GitHub Container Registry with `X.Y.Z`, `X.Y`, `X`, and `latest` tags.

## Agent Workflow

Before committing or opening a PR:

1. Confirm the final commit message follows Conventional Commits.
2. Confirm the PR title follows the same semantic format.
3. Choose a release-producing type only when the change should publish a new image version.
4. Include relevant issue references in the PR body, not by weakening the commit or PR title.
5. Run the relevant tests or document why they could not be run.
