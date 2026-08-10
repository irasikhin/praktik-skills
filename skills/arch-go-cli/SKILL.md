---
name: arch-go-cli
description: >
  Application architecture for a Go command-line tool: a thin cmd/<app>/main.go that injects the version and
  delegates to internal/cli.Run(args, in, out, errw) int, with all logic under internal/ packaged by concern.
  Use when laying out a Go CLI, adding a command, or wiring flags/config. The whole CLI runs in-process through
  explicit stdio seams (so it is testable without a subprocess); a command is a parser struct/factory and the
  parser (kong or cobra) is a per-repo choice; flag -> env -> config-file -> default precedence; resources
  open lazily. Pairs with lang-go-error-handling, lang-go-testing, build-go-tooling.
metadata: { axis: arch, origin: "Go reference project (kpass)" }
---

# Go CLI architecture (thin main, testable Run seam)

A Go CLI is a thin entry point over a library: `cmd/` owns nothing but wiring, `internal/` owns all behaviour.
The defining seam is a single `Run` function that takes its IO explicitly and returns an exit code — so the
whole program is exercised in-process by a test, never as a spawned subprocess.

## Entry point: thin `cmd/<app>/main.go`

`main` injects the build-time version and delegates; it holds no logic.

```go
var version = "dev" // set via -ldflags "-X main.version=vX.Y.Z" (build-go-tooling)
var exit = os.Exit  // seam so a test can drive main() in-process

func main() {
    cli.Version = version
    exit(cli.Run(os.Args[1:], os.Stdin, os.Stdout, os.Stderr))
}
```

## The `Run` seam

`internal/cli` exposes one signature, identical regardless of parser:

```go
func Run(args []string, in io.Reader, out, errw io.Writer) int
```

- **IO is injected, never global.** Commands write to the passed `out`/`errw`, not `os.Stdout`. This is what
  makes the CLI testable (`lang-go-testing`) and pipe-friendly.
- `Run` builds the command tree, dispatches, and **maps every error to an exit code** — it is the one place
  exit codes are decided (`lang-go-error-handling`). It does not `os.Exit`; it returns an `int`.

## Packages: thin `cmd/`, everything in `internal/`

One `cmd/<app>/` per binary; all real code under `internal/<concern>/` — lowercase, short, no stutter (`cli`,
`config`, `db`). `internal/cli` owns command wiring; domain packages stay parser-agnostic so they could be
reused under a different front end.

## Commands

A command is a unit the parser dispatches: a struct with a `Run(ctx) error` method (kong) or a factory
returning `*cobra.Command` (cobra). **The parser — `alecthomas/kong` or `spf13/cobra` — is a per-repo choice
recorded in CLAUDE.md (`proc-skill-single-source`); this architecture is the same either way.** Register
commands without a central edit point (kong struct fields; cobra `init()` factories appended to a slice).

## Config precedence & lazy init

- Resolve settings **flag → `<APP>_*` env → config file → default**, in that order.
- Open expensive resources (database, network client) **lazily** — only when a command actually needs them,
  not in `Run` — so `--help` and arg validation never pay for them.
