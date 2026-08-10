---
name: lang-go-error-handling
description: >
  Error-handling conventions for a Go CLI. Use when returning, wrapping, or inspecting errors, or deciding an
  exit code. Wrap with fmt.Errorf("...: %w", err) and inspect with errors.Is/errors.As; keep sentinels few;
  carry one typed user-facing error so the top level can tell an already-shaped message from an internal one;
  the cli.Run seam maps errors to exit codes (0 ok, 1 user error, 130 on context.Canceled) and prints to
  stderr; adapter errors stay credential-free; a boundary "not found" becomes a typed/empty result, not a raw
  leak; never panic for an expected failure.
metadata: { axis: lang-go, origin: "Go reference project (kpass)" }
---

# Go error handling

Errors are values that travel up to one decision point — `cli.Run` (`arch-go-cli`) — where they become an exit
code and a stderr line. Everything below that point wraps and returns; it does not print or exit.

## Wrap with %w, inspect with Is/As

- Add context as the error climbs: `fmt.Errorf("open %s: %w", path, err)`. The `%w` keeps the chain
  inspectable.
- Branch with `errors.Is(err, target)` (sentinels) and `errors.As(err, &typed)` (typed errors) — never
  string-match `err.Error()`.
- **Sentinels sparingly.** A handful of `var errFoo = errors.New(…)` for genuine control flow; don't grow a
  registry of them.

## One typed user-facing error

Carry a single error type whose message is **already shaped for the user**, so the top level can tell it apart
from an internal failure:

```go
type UserError struct{ Msg string }
func (e *UserError) Error() string { return e.Msg }
```

(Equivalently a `silentErr{err}` marker meaning "the command already printed its own diagnostic — don't prefix
it again".) Commands return it; `Run` recognizes it and prints accordingly.

## Exit codes live in Run

`cli.Run` is the **only** place that maps errors to exit status and writes to stderr:

```go
if err := dispatch(c, argv); err != nil {
    if errors.Is(err, context.Canceled) {        // Ctrl-C
        fmt.Fprintln(errw, "Interrupted.")
        return 130
    }
    var ue *UserError
    if errors.As(err, &ue) { /* print ue.Msg */ return 1 }   // shaped message
    fmt.Fprintln(errw, err.Error())               // anything else
    return 1
}
return 0
```

`0` success, `1` user/operational error, `130` interrupt (`context.Canceled`). Command bodies **return**
errors; they don't call `os.Exit`.

## Boundaries stay clean

- **Adapter errors are credential-free** — never surface a raw third-party error, response body, or secret
  (mirrors `lang-java-error-handling`). Wrap with a safe message.
- A persistence/lookup **"not found" becomes a typed or empty result**, not a leaked driver error.
- **Never `panic` for an expected failure** (bad input, missing file). Panic is for programmer bugs only.
