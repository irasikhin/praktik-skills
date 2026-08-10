---
name: lang-rust-error-handling
description: >
  Error-handling conventions for a Rust CLI/library. Use when defining, returning, wrapping, or reporting
  errors, or deciding an exit code. Library crates define a typed thiserror enum per domain (#[error]
  messages, #[source] chain, #[from] conversions) — no anyhow/eyre in a library; the binary reports with
  miette (fancy handler installed in main) and the CLI seam is the single place errors map to an exit code +
  stderr; rich user-facing errors derive Diagnostic with a stable code/help/labelled span backed by an
  `explain <code>` surface; adapter/transport errors stay credential-free and a boundary "not found" becomes
  a typed/empty result; never panic for an expected failure.
metadata: { axis: lang-rust, origin: "Rust reference project" }
---

# Rust error handling

Errors are values that travel up via `?` to one decision point — the CLI seam (`arch-rust-cli`) — where
they become an exit code and a stderr line. Everything below that point returns a typed error; it does not
print or exit. Mirrors `lang-go-error-handling` / `lang-java-error-handling`.

## Libraries: a typed `thiserror` enum per domain

A library crate defines its own error types — **never `anyhow`/`eyre` in a library** (they erase the type
the caller needs to branch on). One `<Domain>Error` enum per module:

```rust
#[derive(Debug, thiserror::Error)]
pub enum ConfigError {
    #[error("failed to read config file: {path}")]
    Io { path: String, #[source] source: std::io::Error },
    #[error("unsupported version: {found}")]
    Version { found: String },
}
```

- `#[error("…")]` carries a **user-shaped** message; `#[source]` keeps the underlying cause inspectable;
  `#[from]` generates the `?` conversion for a wrapped error type. Don't `format!` a cause into the message
  *and* drop the source — keep the chain.
- **No crate-wide `Result<T>` alias** — write `Result<T, ConfigError>` explicitly so every signature shows
  which errors it can produce (the reference crate's deliberate choice; the type stays visible at the call
  site). A per-fn signature is documentation.

## The binary reports with `miette`

The binary crate installs the fancy handler once in `main` and works in `miette::Result`:

```rust
fn main() -> std::process::ExitCode {
    miette::set_hook(Box::new(|_| Box::new(miette::MietteHandlerOpts::new().build()))).ok();
    // parse args, dispatch, map the error to an exit code (arch-rust-cli)
}
```

The CLI seam is the **only** place an error becomes an exit code and a stderr line. Command bodies
`return Err(...)`; they don't `std::process::exit` and don't print the error themselves.

## Rich diagnostics: stable code + help + span

User-facing config/parse errors derive `miette::Diagnostic` so the reader gets a code, a help line, and a
caret into their source:

```rust
#[derive(Debug, thiserror::Error, miette::Diagnostic)]
#[error("YAML parse error")]
#[diagnostic(code(config::parse), help("check the indentation under `jobs:`"))]
pub struct ParseError {
    #[source_code] src: miette::NamedSource<String>,
    #[label("{message}")] span: Option<miette::SourceSpan>,
    message: String,
}
```

- Codes form a **stable namespace** (`config::parse`, `exec::transport`, `render::template`) and are part of
  the public contract — don't rename one lightly.
- Back the namespace with an **`explain <code>` surface** (a single registry module mapping every code to
  its doc) so every code a user can hit is documented in one place.

## Boundaries stay clean

- **Adapter/transport errors are credential-free** — never surface a raw third-party error, a response body,
  or a secret. Wrap with a safe message; mask known secret values in any output (a `SecretMasker` over
  stdout/stderr), so a token never lands in a log or a diagnostic.
- A persistence/lookup **"not found" becomes a typed or empty result** (`Option::None`, an empty `Vec`), not
  a leaked driver/IO error.
- **Never `panic!` for an expected failure** (bad input, missing file, network down). Panic is for
  programmer bugs only (`lang-rust-style`).

Pairs with `lang-rust-style`, `arch-rust-cli`, `lang-rust-testing`.
