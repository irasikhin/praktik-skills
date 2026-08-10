---
name: arch-rust-cli
description: >
  Application architecture for a Rust command-line tool: a thin binary crate (crates/<app>) over a core
  library crate (crates/<app>-core). Use when laying out a Rust CLI, adding a subcommand, or wiring
  flags/config. The binary owns only wiring — clap-derive parsing, installing the miette handler, and mapping
  errors to an exit code at one seam — while all behaviour lives in the front-end-agnostic core lib;
  subcommands are clap enum variants (no central mutable registry); settings resolve flag -> env -> file ->
  default in one place; user-facing text routes through a single output/theme module with secrets masked;
  expensive resources open lazily. Pairs with lang-rust-error-handling, lang-rust-testing, build-cargo-tooling.
metadata: { axis: arch, origin: "Rust reference project" }
---

# Rust CLI architecture (thin binary, core library)

A Rust CLI is a thin entry point over a library. The workspace splits into a **binary crate**
(`crates/<app>`) that owns nothing but wiring, and a **core library crate** (`crates/<app>-core`) that owns
all behaviour and knows nothing about the command line — so the engine is reusable and unit-testable without
a process (`lang-rust-testing`). Mirrors `arch-go-cli`.

## The split

- `crates/<app>-core` — the engine: config loading, the domain model, execution, rendering, assertions. It
  returns **typed errors** (`lang-rust-error-handling`) and values; it never parses argv, prints to a global
  stream, or calls `exit`.
- `crates/<app>` — the binary: `main.rs` + a `cli.rs` of clap definitions. It depends on core, translates
  argv into core calls, and is the **only** crate that touches `clap`, `miette`'s reporter, and the exit code.

## Thin `main`, one error seam

`main` installs the diagnostic reporter, parses `Cli`, dispatches, and maps the result to an exit code —
the single place exit status is decided. Command handlers **return `Result`; they don't `exit` or print the
error themselves**.

```rust
fn main() -> ExitCode {
    miette::set_hook(Box::new(|_| Box::new(miette::MietteHandlerOpts::new().build()))).ok();
    let cli = Cli::parse();
    match dispatch(cli) {            // returns miette::Result<()>
        Ok(()) => ExitCode::SUCCESS,
        Err(report) => { eprintln!("{report:?}"); ExitCode::from(1) }
    }
}
```

`0` success, a small fixed set of non-zero codes for user/operational failure (`lang-rust-error-handling`
owns the mapping).

## clap derive, variants not a registry

- `#[derive(Parser)] struct Cli` holds global flags + `#[command(subcommand)] cmd: Command`;
  `#[derive(Subcommand)] enum Command` has **one variant per subcommand**, each carrying its own `Args`
  struct. Nest deeper with a sub-enum (`config get` / `config set`).
- Subcommands are **enum variants** — adding one is a new variant + a new `match` arm, no central mutable
  registry to edit. Attach long-form `after_help` to each command, not a wall of prose in one place.

## Config precedence, resolved once

Resolve every setting in **one place**, in a documented order, lowest → highest:

> built-in default → env (`<APP>_*`) → project config file → a named profile → explicit flags
> (`--var`, `--config <path>`) → per-invocation override

Generalised: **flag → env → file → default**. Compute the effective config once (a single `Effective`
struct merging CLI flag *or* config default *or* built-in), then pass it down — don't re-read env or
re-merge deep in the call tree.

## Output seam & lazy init

- **All user-facing text routes through one `output`/`Theme` module** (colour via a crate like `owo-colors`),
  honouring `--quiet`/`--verbose` and a no-colour/no-unicode mode — never scattered `println!`/`eprintln!`.
  Secret values are **masked** here on the way out (`lang-rust-error-handling`).
- Open expensive resources (the HTTP client, a file watcher, a TLS bundle) **lazily** — only when a
  subcommand actually needs them, not in `main` — so `--help`, `validate`, and arg errors never pay for them.

Pairs with `lang-rust-error-handling`, `lang-rust-testing`, `lang-rust-style`, `build-cargo-tooling`,
`ci-github-binary-release`.
