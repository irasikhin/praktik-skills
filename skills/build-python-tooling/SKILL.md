---
name: build-python-tooling
description: >
  Python build & quality toolchain for a project. Use when configuring pyproject.toml, choosing
  commands for a CI step / commit gate, or wiring lint/type/test. Stack: uv (deps/venv/lock) + hatchling
  (build backend) + ruff (format + lint, replaces black/flake8/isort) + mypy (static types at error) +
  pytest (+coverage). pyproject.toml is the single source of truth. Green gate = ruff + mypy + pytest
  before commit.
metadata: { axis: build-python, origin: "operator python projects" }
---

# Python tooling (uv + ruff + mypy + pytest)

`pyproject.toml` is the **single source of truth** — deps, build backend, and all tool config live there.

## Toolchain

| Concern | Tool | Notes |
|---|---|---|
| Deps / venv / lock | **uv** | `uv sync`, `uv run …`, `uv lock`; `uv.lock` pins exact versions |
| Build backend | **hatchling** (`[build-system]`) | `[tool.hatch...]` for build config |
| Format + lint | **ruff** | replaces black + flake8 + isort; one tool, fast |
| Static types | **mypy** | run at error on the package; `[tool.mypy]` |
| Tests + coverage | **pytest** (+ pytest-cov) | `[tool.pytest.ini_options]`, `[tool.coverage]` (`lang-python-testing`) |

## Commands

```bash
uv sync                      # create/refresh the venv from pyproject + uv.lock
uv run ruff format .         # auto-format — run before committing
uv run ruff check --fix .    # lint (+ autofix)
uv run mypy <package>        # static types
uv run pytest                # tests (+ --cov for coverage)
```

## The gate

A change lands only when **ruff (format clean + check) + mypy + pytest** are green — the Python
green-bar (mirrors `build-maven-commands`/`build-maven-quality`). Order: `ruff format` first (so the
format check can't fail the gate), then `ruff check`, `mypy`, `pytest`.

- **Pin tool versions** that affect output (ruff) so formatting is stable across machines; bump
  deliberately (`proc-renovate-policy`).
- Don't blanket-`# type: ignore` / `# noqa` — narrow, with a one-line reason, only for genuine false
  positives.
- Generated/vendored code and secrets stay out of git (`proc-repo-hygiene`, `tool-secrets-no-eyes`).
