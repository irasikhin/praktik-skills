---
name: build-go-tooling
description: >
  Go build & quality toolchain for a project. Use when configuring go.mod, choosing commands for a CI step or
  commit gate, or wiring fmt/vet/lint/test. go.mod/go.sum is the single source of truth (pinned Go version,
  minimal deps); gofmt + goimports format, golangci-lint lints (copyloopvar, misspell, nilerr, revive,
  unconvert, unparam, wastedassign), go vet + go test ./... -race -cover gate behaviour; the binary ships via
  go build -trimpath -ldflags "-X main.version=..." and is packaged with Nix buildGoModule. Green gate =
  gofmt + vet + golangci-lint + go test before commit.
metadata: { axis: build-go, origin: "Go reference project (kpass)" }
---

# Go tooling (go + gofmt/goimports + golangci-lint)

`go.mod`/`go.sum` is the **single source of truth** — the Go version and the (deliberately minimal) dependency
set live there. The `go` tool is self-contained; there is no separate build file.

## Toolchain

| Concern | Tool | Notes |
|---|---|---|
| Deps / version | **go modules** | `go.mod` pins the Go version; `go.sum` locks hashes; `go mod tidy` |
| Format + imports | **gofmt + goimports** | goimports `local-prefixes` = the module path groups local imports |
| Lint | **golangci-lint** | config below; runs in CI and pre-commit |
| Vet | **go vet** | catches suspicious constructs the compiler allows |
| Tests + coverage | **go test** | `-race`, `-coverprofile` (`lang-go-testing`) |

## Commands

```bash
gofmt -l .                              # list misformatted files (CI fails if non-empty)
goimports -w -local <module-path> .     # group + fix imports
go vet ./...
golangci-lint run ./...
go test ./... -race -coverprofile=coverage.out
go build -trimpath -ldflags "-s -w -X main.version=vX.Y.Z" -o dist/<app> ./cmd/<app>
```

## golangci-lint config

`.golangci.yml` enables a small, high-signal set on top of the defaults:

```yaml
linters:
  enable: [copyloopvar, misspell, nilerr, revive, unconvert, unparam, wastedassign]
  settings:
    errcheck:            # a CLI writes to stdout/stderr and best-effort-closes files
      exclude-functions: [fmt.Fprint, fmt.Fprintf, fmt.Fprintln, (*os.File).Close]
formatters:
  enable: [gofmt, goimports]
  settings:
    goimports: { local-prefixes: [<module-path>] }
```

`revive` carries the idiom rules (`context-as-argument`, `error-naming`, `error-strings`, `receiver-naming`,
`if-return`, …). The `errcheck` exclusions encode that a CLI's `fmt.Fprint*` and `defer f.Close()` returns
aren't worth a `_ =` at every call site.

## Version injection & packaging

- **Version** is stamped at link time: `-ldflags "-X main.version=vX.Y.Z"`; `-trimpath` for reproducible
  paths; `-s -w` strips debug info for release.
- **Nix**: package with `buildGoModule` (`subPackages = ["cmd/<app>"]`, a pinned `vendorHash`, the same
  `ldflags`, shell completions generated in `postInstall`) behind a flake overlay + dev shell.

## The gate

A change lands only when **gofmt (clean) + go vet + golangci-lint + go test -race** are all green — the Go
green-bar, wired as pre-commit hooks and re-checked in CI (`ci-github-binary-release`). Generated/vendored code
and secrets stay out of git (`proc-repo-hygiene`, `tool-secrets-no-eyes`).
