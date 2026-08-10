---
name: lang-rust-testing
description: >
  Test conventions for a Rust CLI/library. Use when writing or reviewing Rust tests. Unit tests live inline
  in a #[cfg(test)] mod tests { use super::*; } next to the code; reserve a top-level tests/ dir for true
  end-to-end. Build fixtures with helper constructors from inline YAML/JSON + tempfile, mock HTTP with a
  pinned wiremock, and diff with pretty_assertions; table-driven cases pin behaviour; prefer calling the
  library surface in-process over spawning the binary; unwrap is fine in tests; structure each case
  given/when/then. cargo test is the gate (build-cargo-tooling).
metadata: { axis: lang-rust, origin: "Rust reference project" }
---

# Rust testing

Tests that exercise the real code path, co-located with the code so they move with it. Call the library
surface in memory and assert on the result — no subprocess, no mocking of the framework.

## Location: inline `#[cfg(test)] mod tests`

- Unit tests live **in the same file** as the code under test, at the bottom:

```rust
#[cfg(test)]
mod tests {
    use super::*;
    use pretty_assertions::assert_eq;

    #[test]
    fn masks_each_secret_value() {
        // given
        let masker = SecretMasker::new(vec!["s3cret".to_string()]);
        // when
        let out = masker.mask("Authorization: Bearer s3cret");
        // then
        assert_eq!(out, "Authorization: Bearer ***");
    }
}
```

- Reserve a top-level **`tests/` dir for true end-to-end / integration** (a real binary invocation, a
  multi-module flow). Most coverage is inline unit tests against the library.

## Fixtures & tooling

- Build state with a **helper constructor** from inline YAML/JSON rather than external fixture files —
  `fn proj(yaml: &str) -> Project { serde_yaml_ng::from_str(yaml).unwrap() }` keeps the input next to the
  assertion. Use **`tempfile`** for filesystem fixtures (auto-cleaned), never a hand-rolled `$TMPDIR` path
  or a write into the repo.
- Mock HTTP with **`wiremock`, version-pinned** (`= x.y.z`) so a transport-layer bump can't silently change
  test behaviour. Don't hit the network.
- Diff with **`pretty_assertions::assert_eq!`** for readable colored failures.

## Shape

- **`// given / // when / // then`** in every test body. Table-driven where a rule has many cases — iterate
  a slice of `(input, expected)` and assert per row to pin behaviour.
- **Prefer in-process** over spawning the binary: call the function/module directly and assert its
  `Result`/value. Reach for a real subprocess only for behaviour that can't be exercised any other way.
- **`unwrap`/`expect` are fine in tests** — the no-panic rule (`lang-rust-style`) is about production paths.
  Tests still obey the same code-shape and naming rules as production code.

## The gate

`cargo test --all` runs unit + integration tests and is part of the green-bar (`build-cargo-tooling`). A CLI
that ships **example configs validates them in CI** as a smoke test (`cargo run -- validate examples/…`) so
a shipped example can never rot.

Pairs with `lang-rust-style`, `lang-rust-error-handling`, `build-cargo-tooling`, `arch-rust-cli`.
