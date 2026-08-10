---
name: build-cargo-tooling
description: >
  Rust build & quality toolchain for a Cargo project. Use when configuring Cargo.toml, choosing commands for
  a CI step or commit gate, or wiring fmt/clippy/test. Cargo.toml/Cargo.lock is the single source of truth
  (workspace resolver "2", committed lock for a binary, pinned edition + MSRV via rust-version); rustfmt
  formats, clippy lints with -D warnings as the gate (deliberate exceptions are commented crate-wide
  #![allow] in lib.rs/main.rs, never blanket), cargo test gates behaviour, cargo build --release --locked
  ships; rustls+ring (rustls-no-provider) over aws-lc-sys for portable cross-compilation. Green gate = fmt
  clean + clippy -D warnings + test before commit.
metadata: { axis: build-cargo, origin: "Rust reference project" }
---

# Cargo tooling (cargo + rustfmt + clippy + test)

`Cargo.toml`/`Cargo.lock` is the **single source of truth** — the edition, MSRV, and the (deliberately
minimal) dependency set live there. `cargo` is self-contained; there is no separate build file.

## Workspace & versions

- A multi-crate repo is a **workspace** (`[workspace] resolver = "2"`); shared deps go in
  `[workspace.dependencies]` and crates inherit with `dep.workspace = true`.
- **`Cargo.lock` is committed** for an application/binary (reproducible builds); a pure library may gitignore
  it. **`edition`** is pinned (e.g. `2024`). **MSRV** is declared via `rust-version` (e.g. `1.88`) with the
  reason recorded where it's bumped (which dep forced it) — CI installs that exact toolchain.

## Toolchain

| Concern | Tool | Notes |
|---|---|---|
| Deps / lock | **cargo** | `Cargo.toml` + committed `Cargo.lock`; `cargo update` deliberately |
| Format | **rustfmt** | `cargo fmt`; defaults unless a committed `rustfmt.toml` says otherwise |
| Lint | **clippy** | `-D warnings` is the gate; runs in CI and pre-commit |
| Tests | **cargo test** | unit (inline) + integration (`lang-rust-testing`) |
| Release build | **cargo build** | `--release --locked`, per-target for cross-compile |

## Commands

```bash
cargo fmt --all -- --check                 # formatting (CI fails on a diff)
cargo clippy --all-targets -- -D warnings  # lint; warnings are errors
cargo test --all                           # unit + integration
cargo build --release --locked --target <triple>   # ship (locked = honour Cargo.lock)
```

## Lint policy

- **`clippy -D warnings` is the gate** — every warning is an error. Don't sprinkle `#[allow]` at call sites
  to silence one.
- The **few genuine, deliberate exceptions** live as crate-wide `#![allow(clippy::…)]` at the top of
  `lib.rs`/`main.rs`, **each with a one-line comment** explaining why (e.g. `too_many_arguments`,
  `result_large_err`, `large_enum_variant`, `type_complexity`). Narrow and documented — never a blanket
  `#![allow(clippy::all)]`.

## The gate

A change lands only when **`cargo fmt` (clean) + `cargo clippy -D warnings` + `cargo test`** are all green —
the Rust green-bar (mirrors `build-go-tooling` / `build-maven-quality`), wired as a pre-commit hook and
re-checked in CI. Run **`fmt` first** so the format check can't fail the gate. Generated artifacts (`target/`)
and secrets stay out of git (`proc-repo-hygiene`, `tool-secrets-no-eyes`).

## Cross-compile & packaging delta

- For a portable multi-target binary, build TLS on **`rustls` + `ring`** (reqwest's
  `rustls-no-provider` + an explicit `ring` provider) rather than `aws-lc-sys`, which drags a C toolchain
  into every cross target. Release builds pass **`--locked`**.
- This is the Rust-binary delta to `ci-github-binary-release` / `ci-forgejo-release` (the multi-target
  build/release matrix); the CLI architecture itself is `arch-rust-cli`.

Pairs with `lang-rust-style`, `lang-rust-error-handling`, `lang-rust-testing`, `arch-rust-cli`,
`ci-github-binary-release`.
