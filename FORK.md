# This fork

DanielvdSpoel/flowguard-proxy is a fork of
[chieftools/flowguard-proxy](https://github.com/chieftools/flowguard-proxy). It adds
running FlowGuard as a sidecar of an ingress controller on Kubernetes (README, "Run on
Kubernetes") and a container image. Everything else comes from upstream, so the fork
should stay as close to upstream main as it can: sync at least monthly, and right away
for a security fix.

This file is the fork's own; upstream has no FORK.md, so it never conflicts.

## What the fork changes

New files, which never conflict: `certmanager/kubernetes.go` and its test,
`proxy/upstream_override_test.go`, `cmd/run_test.go`, `Dockerfile`,
`.dockerignore`, `.github/workflows/image.yml`, `.github/workflows/sync-upstream.yml`,
`bin/sync-upstream.sh`, `deploy/kubernetes/`, this file.

Changes to upstream files, where a sync can conflict:

| File | What the fork adds | On a conflict |
|---|---|---|
| `certmanager/certmanager.go` | the `kubernetes` field, `KubernetesSynced`, loading the Secrets in `loadAllCertificates` | keep upstream's version and add the fork's lines back; Secrets load like the other sources (same parser, same `add`) |
| `cmd/run.go` | `--kubernetes-certificates` and `--upstream-*` flags, key from `FLOWGUARD_KEY` | keep both sets of flags |
| `proxy/manager.go`, `proxy/server.go`, `proxy/upstream.go` | the upstream address override | keep both |
| `.github/workflows/ci.yml` | the container image job | keep both jobs |
| `README.md` | "Run on Kubernetes" and the image section | keep both |
| `CHANGELOG.md` | the fork's entries under Unreleased | the fork's Unreleased section on top, then upstream's releases unchanged |

## Syncing

**Automatically:** the [Upstream sync](.github/workflows/sync-upstream.yml) workflow runs
every Monday and on demand (Actions > Upstream sync > Run workflow). When upstream has
new commits and they merge cleanly, it opens or updates the pull request from the branch
`sync-upstream` and starts CI on it. When they conflict, the run fails (GitHub emails the
failure) and its summary lists the files.

**By hand, or on a conflict:**

```bash
bin/sync-upstream.sh            # new branch sync-upstream-<date>, merge, push, open the PR
# on conflicts: resolve them (table above), then
git add <files> && git commit --no-edit
bin/sync-upstream.sh --push
```

Merge sync pull requests with **Create a merge commit**. Never squash or rebase them:
the merge commit records which upstream commits the fork has, so the next sync only
brings new ones. A squashed sync conflicts again on everything it contained.

## Releases

The fork publishes its image from `image-vX.Y.Z` tags (README, "Image"). Its version
numbers are the fork's own and can repeat an upstream version with different contents,
so each fork release says below which upstream it contains.

| Image | Upstream included | Fork changes |
|---|---|---|
| 0.34.0 | main of 2026-11-18 (0.33.4, never released) | Kubernetes sidecar, image |

To release: sync first, add a row here, move the fork's Unreleased entries in
CHANGELOG.md under the new version, then tag:

```bash
git tag image-vX.Y.Z origin/main && git push origin image-vX.Y.Z
```
