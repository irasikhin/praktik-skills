---
name: lang-go-testing
description: >
  Test conventions for a Go CLI. Use when writing or reviewing Go tests. Standard library testing only (no
  testify); table-driven cases with t.Run subtests; tests co-located as <base>_test.go; build fixtures with
  helper constructors + t.TempDir()/t.Setenv() and drive the whole CLI in-process through the Run stdio seam
  asserting (stdout, stderr, exit) rather than shelling out; integration tests sit behind a //go:build
  integration tag and skip gracefully when their engine/binary is missing; run with -race and a coverage
  profile (CI sets the floor); structure each case given/when/then.
metadata: { axis: lang-go, origin: "Go reference project (kpass)" }
---

# Go testing

Standard-library tests that exercise the real code path. The CLI's `Run(args, in, out, errw) int` seam
(`arch-go-cli`) lets a test drive the whole program in memory and assert on captured output — no subprocess,
no mocking of the framework.

## Standard library, table-driven

- **`testing` only — no testify.** Assert with plain `if got != want { t.Errorf(…) }`.
- Table-driven cases with subtests:

```go
for _, tc := range []struct{ name, in, want string }{
    {"empty", "", "…"},
    {"one entry", "a", "…"},
} {
    t.Run(tc.name, func(t *testing.T) {
        // given / when / then
    })
}
```

- Co-locate as `<base>_test.go`; same package for white-box, `<pkg>_test` for black-box API tests.

## Fixtures & the in-process seam

- Build state with a **helper constructor** + `t.TempDir()` and `t.Setenv()` — no shared mutable globals, no
  network, no `$HOME` writes. Cleanup is automatic.
- Drive the CLI through its `Run` seam and assert the triple:

```go
func runCLI(t *testing.T, args ...string) (stdout, stderr string, code int) { … }
```

  Assert on `(stdout, stderr, code)`. **Don't shell out** to the built binary for behaviour you can call
  in-process.

## Integration tests: tagged & skip-graceful

Real-engine tests (containers, OS keyring, network) sit behind a build tag and are opt-in:

```go
//go:build integration
```

Run with `go test -tags integration`. Each **skips gracefully** (`t.Skip`) when its prerequisite (podman,
smoke image, secret backend) is absent, so the default `go test ./...` stays green anywhere.

## Race & coverage

Run `go test ./... -race`; collect `-coverprofile`. The coverage **floor is enforced in CI**
(`ci-github-binary-release`), not hand-checked; aim for ~100% of logic-bearing code and ratchet that floor
up (`proc-test-coverage`). Tests obey the same `gofmt`/lint gate as production code (`build-go-tooling`).
