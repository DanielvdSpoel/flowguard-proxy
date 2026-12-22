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
`proxy/upstream_override_test.go`, `proxy/idle_timeout_test.go`, `cmd/run_test.go`, `Dockerfile`,
`.dockerignore`, `.github/workflows/image.yml`, `.github/workflows/sync-upstream.yml`,
`bin/sync-upstream.sh`, `deploy/kubernetes/`, this file.

Changes to upstream files, where a sync can conflict:

| File | What the fork adds | On a conflict |
|---|---|---|
| `certmanager/certmanager.go` | the `kubernetes` field, `KubernetesSynced`, loading the Secrets in `loadAllCertificates` | keep upstream's version and add the fork's lines back; Secrets load like the other sources (same parser, same `add`) |
| `cmd/run.go` | `--kubernetes-certificates` and `--upstream-*` flags, key from `FLOWGUARD_KEY` | keep both sets of flags |
| `proxy/manager.go`, `proxy/server.go`, `proxy/upstream.go` | the upstream address override | keep both |
| `proxy/server.go` | `tcpIdleTimeout`: idle TCP connections close after 90 seconds (upstream: 900) | keep the fork's value |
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

The fork publishes its image from `image-vA.B.C.N` tags (README, "Image"): `A.B.C` is
the upstream release the fork's main contains, `N` counts the fork's releases on top of
it, from 1. After syncing upstream 0.35.0, the next fork release is `0.35.0.1`. The fourth
number makes every fork release newer than the upstream release it builds on, never equal
to another upstream version, and Renovate still compares it as a plain version.

The program inside reports only `A.B.C` (`flowguard version`, the control panel): with
`0.34.0.1` FlowGuard's control panel sent a config without the request-log sink seconds
after the proxy registered, so no request logs arrived (2026-12-16). The image tag and its
`org.opencontainers.image.version` label keep the fourth number; `image.yml` strips it
only from the `VERSION` build argument.

| Image | Upstream included | Fork changes |
|---|---|---|
| 0.34.0 | main of 2026-11-18 (0.33.4, never released); before this scheme | Kubernetes sidecar, image |
| 0.34.0.1 | 0.34.0 | Kubernetes sidecar, image, `--kubernetes-namespaces` |
| 0.34.0.2 | 0.34.0 | as 0.34.0.1; reports version 0.34.0, so request logs upload again |
| 0.34.0.3 | 0.34.0 | as 0.34.0.2; idle TCP connections close after 90 seconds instead of 900 |

To release: sync first, add a row here, then tag the commit on main:

```bash
git tag image-vA.B.C.N origin/main && git push origin image-vA.B.C.N
```

The fork's own CHANGELOG.md entries stay under Unreleased; moving them under a version
of the fork's would conflict with upstream's next release section. This table is the
record of what each fork image contains.
