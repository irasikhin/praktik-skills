---
name: lang-rust-style
description: >
  Rust language conventions (CLI/library, build-tool-agnostic). Use when writing or reviewing Rust.
  Model boundary data as typed structs/newtypes deriving the basics; modules are lowercase single words
  grouped by concern with minimal pub (default pub(crate)) and a deliberate lib.rs surface; no
  unwrap/expect/panic on a production path — propagate with ? and a Result; prefer borrows and iterator
  combinators over clones and index loops; serde lives at the edges. rustfmt/clippy own mechanical layout
  and lints (build-cargo-tooling); this skill is the judgement they can't mechanize.
metadata: { axis: lang-rust, origin: "Rust reference project" }
---

# Rust style

Idiomatic Rust, the way the reference CLI writes it. `rustfmt` already decides layout and `clippy`
catches the mechanical mistakes (enforcement → `build-cargo-tooling`); this skill is the judgement they
can't mechanize. Error propagation has its own skill (`lang-rust-error-handling`); testing has
`lang-rust-testing`.

## Types: model the boundary, derive the basics

- Give structured input/output **named types**, not tuples or bare maps — a `Project`, `Job`,
  `ReportTemplate` per concept. Boundary types derive `#[derive(Debug, Clone, Serialize, Deserialize)]`;
  add `PartialEq`/`Eq` where you compare them.
- Reach for a **newtype** when a `String`/`u32` carries meaning a caller can mix up (an id, a duration, a
  masked secret). A one-field wrapper is cheap and stops the wrong value flowing in.
- Prefer precise types over stringly-typed code: an `enum` over a free-form string, `Option<T>` over a
  sentinel, `Duration` over an `f64` of seconds.

## Modules: flat, by concern

- Module names are **lowercase, single word, no stutter** — `config`, `executor`, `render`, not
  `config_mod` or `config::config_loader`. One concern per file; group a family of variants in a subdir
  (`import/{csv,json,yaml}.rs`, `runtime/{context,discovery}.rs`).
- Keep the tree **flat and domain-focused**, not layered by kind (no `traits/`, `structs/`, `impls/`).
- **Minimise `pub`.** Default to `pub(crate)`; export a deliberate, documented surface from `lib.rs`. The
  crate root is the contract — everything else is an implementation detail.

## No panics on the happy path

- **No `unwrap`/`expect`/`panic!`/array-index-that-can-trap in production code.** A fallible step returns a
  `Result` and propagates with `?` (`lang-rust-error-handling`).
- `unwrap`/`expect` are fine **in tests** (`lang-rust-testing`) and acceptable for a genuine invariant that
  cannot fail — with an `expect("…")` message stating why. `panic!` is for programmer bugs only, never for
  bad input or a missing file.
- A crate-wide `#![allow(clippy::…)]` is for a handful of **commented, deliberate** exceptions in
  `lib.rs`/`main.rs` — not a blanket silencer (`build-cargo-tooling`).

## Idioms

- **Borrow, don't clone.** Take `&str`/`&[T]`/`&T` in function args; return owned values; clone only when an
  owned copy is genuinely needed. Don't `.clone()` to dodge the borrow checker — restructure.
- **Iterators over index loops.** `map`/`filter`/`collect`/`?`-in-`for` read better and bounds-check less
  than `for i in 0..len`. Use `if let`/`let else`/`match` over nested `is_some()`+`unwrap()`.
- **serde at the edges.** Derive `Deserialize`/`Serialize` on boundary types; carry schema in `#[serde(...)]`
  (`rename`, `default`, `deny_unknown_fields`, `flatten`); use `indexmap::IndexMap` when field/insertion
  order must survive a round-trip.

## Naming & shape

- `snake_case` functions/variables/modules, `PascalCase` types/traits/enum-variants, `SCREAMING_SNAKE`
  consts/statics. Acronyms are one word in a type: `HttpConfig`, `JsonError` (not `HTTPConfig`).
- **≥2-character identifiers** — `idx` not `i`, `req` not `r`; small single-purpose functions; return early
  over deep nesting. Match the surrounding module's style.

Pairs with `build-cargo-tooling`, `lang-rust-error-handling`, `lang-rust-testing`, `arch-rust-cli`.
