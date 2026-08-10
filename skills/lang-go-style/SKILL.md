---
name: lang-go-style
description: >
  Go language conventions (CLI/library, framework-agnostic). Use when writing or reviewing Go. Packages are
  lowercase single words with no stutter; accept interfaces and return concrete structs, defining small
  interfaces at the consumer; dependencies arrive through constructors/struct fields (package-level var
  function seams for tests are idiomatic), not globals; short receiver/loop names are correct Go (do not
  impose a >=2-char rule); context.Context is the first arg only when used; zero values and early returns over
  nil ceremony. gofmt/goimports own formatting (build-go-tooling).
metadata: { axis: lang-go, origin: "Go reference project (kpass)" }
---

# Go style

Idiomatic Go, the way the reference CLIs write it. `gofmt`/`goimports` already decide layout and imports
(enforcement → `build-go-tooling`); this skill is the judgement they can't mechanize.

## Packages & files

- Package names are **lowercase, single word, no underscores, no stutter** — `config`, not `configs` or
  `config_pkg`; call it `config.Load`, not `config.ConfigLoad`. Group by concern, not by layer-type.
- Files named for the concept they hold (`open.go`, `errors.go`, `<command>.go`); tests co-located as
  `<base>_test.go` (`lang-go-testing`).

## Interfaces: accept interfaces, return structs

- Functions **return concrete types**; a caller that needs to swap an implementation **defines a small
  interface at the point of use**. Don't pre-declare a wide `FooService` interface next to its only impl.
- Keep interfaces 1–3 methods. The implementation is not named after the interface (no `IFoo` / `FooImpl`).

## Dependencies & seams

- Inject via **constructor `New…` funcs and struct fields**, or a runtime `ctx` struct threaded into commands
  — never package globals for real state.
- A **package-level `var fn = realFn`** indirection purely so a test can substitute a side-effecting call (OS
  keyring, clock, clipboard) is idiomatic and encouraged — it is a test seam, not hidden global state.

## Naming & shape

- **Short names are correct Go**: one-letter receivers (`func (c *ctx) …`) and loop indices (`i`, `r`) are the
  convention — do **not** import other languages' ≥2-char rule. Exported identifiers are descriptive; acronyms
  keep one case (`ID`, `URL`, `HTTP`).
- Small, single-purpose functions; **return early** instead of nesting; no naked returns in long bodies.

## nil & context

- Lean on **zero values** (`var buf bytes.Buffer`, nil-safe slices/maps where the API allows); take the error
  path first rather than building a deeply nested happy path.
- `context.Context` is the **first parameter when a function uses it** (cancellation, deadlines). Both
  reference CLIs use it sparingly — don't thread a `ctx` argument nothing consumes.
