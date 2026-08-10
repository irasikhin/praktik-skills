---
name: ci-github-binary-release
description: >
  GitHub Actions CI + release for a compiled-binary CLI (Go/Rust) — the binary-artifact counterpart to
  ci-github-release (which ships a Docker image). Use when wiring a project's release on GitHub, editing
  .github/workflows, or debugging a binary release. A release.sh computes semver from Conventional Commits,
  updates CHANGELOG + the nix package version, commits chore(release) and tags; release.yml triggers on the
  v* tag, cross-builds a {os}x{arch} matrix with -ldflags version injection, packages tar.gz + sha256, and
  creates a GitHub Release; ci.yml gates build + go test -race + coverage floor + vet + lint + nix check.
metadata: { axis: ci, host: github, origin: "Go reference project (kpass)" }
---

# GitHub release for a compiled binary

The release artifact is a **set of cross-compiled binaries**, not a container image — this is the binary-CLI
counterpart to `ci-github-release` (Docker image + GitOps bump). Versioning is still driven by Conventional
Commits (`proc-conventional-commits`).

## `scripts/release.sh` — cut the version locally

Run by a maintainer; computes and records the release, then the maintainer pushes the tag:

- Compute the next semver from Conventional Commits since the last tag (`feat`→minor, `fix`/`perf`/`refactor`→
  patch, `!` / `BREAKING CHANGE`→major; **in 0.x, breaking → minor**).
- Update `CHANGELOG.md` (a section grouped by type) and the `version` in `nix/package.nix`.
- Commit `chore(release): vX.Y.Z`, tag `vX.Y.Z`, and stop — the maintainer pushes with `git push --follow-tags`.

## `.github/workflows/release.yml` — on the tag

Triggered by `push: tags: ["v*"]`:

- Build matrix `{linux,darwin} × {amd64,arm64}` with
  `go build -trimpath -ldflags "-s -w -X main.version=${GITHUB_REF_NAME}" -o <app> ./cmd/<app>`.
- **Verify the tag matches** the `version` in `nix/package.nix` (fail the release on drift).
- Package each target as `<app>-vX.Y.Z-<goos>-<goarch>.tar.gz` + a `.sha256`.
- Create the GitHub Release with the matching `CHANGELOG.md` section as the body.

## `.github/workflows/ci.yml` — the gate

On push / PR: `go build ./...`, a cross-build smoke (arm64), `go test ./... -race`, a **coverage floor** check,
`go vet`, `golangci-lint run` (`build-go-tooling`), and `nix flake check` + `nix build .#<app> --no-link`. A
separate job validates Conventional Commit messages on the PR.

## Placeholders

`<module-path>`, `<app>`, and the platform list are project fills (`proc-skill-single-source`). No image
registry or `<gitops_repo>` here — those belong to `ci-github-release`.
