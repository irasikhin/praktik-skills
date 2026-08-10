---
name: lang-python-style
description: >
  Python language conventions (build-tool agnostic). Use when writing or reviewing Python. Full type
  hints on public functions (mypy-clean), pydantic v2 for data models / config / validation (not bare
  dicts for external data), summary-first docstrings on the public API documenting only the non-obvious,
  snake_case/PascalCase naming with >=2-char identifiers, small focused functions, no magic strings.
metadata: { axis: lang-python, origin: "operator python projects" }
---

# Python style

## Typed by default

- **Full type hints** on every public function/method and on non-trivial locals; code is mypy-clean
  (enforcement → `build-python-tooling`). Use `from __future__ import annotations` for clean forward refs.
- Prefer precise types (`Sequence`, `Mapping`, `Literal`, `TypedDict`, enums) over `Any`. `Any` is a
  deliberate, commented exception, not a default.

## pydantic for data at the edges

- Model external/structured data (API payloads, config, messages) with **pydantic v2** `BaseModel` /
  `pydantic-settings` package, not bare dicts or unvalidated dataclasses. Validation happens at the boundary;
  the rest of the code works with typed models.
- Config binds from environment into a `BaseSettings` model — **no magic strings**, secrets default
  empty (`proc-security-posture`, `tool-secrets-no-eyes`).

## Docstrings — summary-first, non-obvious only

Module / class / public-function docstrings open with a one-line summary, then document only what the
signature doesn't say (mirrors `lang-java-javadoc`). No boilerplate restating params.

## Naming & shape

- `snake_case` functions/variables, `PascalCase` classes, `UPPER_SNAKE` constants.
- **≥2-character identifiers** (use `idx` not `i`); small, single-purpose functions; extract helpers
  rather than long bodies. Match the surrounding module's style.

## Prefer Python over shell once logic grows

Past simple piping, write Python, not bash. Committed shell scripts get an explicit `#!/usr/bin/env bash`
shebang and are **never** zsh (CI/containers ship bash/sh). See `build-python-tooling` for the toolchain.
