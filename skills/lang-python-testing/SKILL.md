---
name: lang-python-testing
description: >
  pytest test conventions for a Python project. Use when writing or reviewing Python tests. Tests under
  tests/ named test_*.py; auto-discovered with ZERO per-test registration (no central list / no
  GRANDFATHERED arrays — adding a test or a system needs no edits elsewhere); shared setup via conftest
  fixtures, not import-time side effects; table-driven via @pytest.mark.parametrize; verify in-process
  (call the code, assert) over shelling out; coverage via [tool.coverage].
metadata: { axis: lang-python, origin: "operator python projects + test infra" }
---

# Python testing (pytest)

## Layout & discovery

- Tests live under `tests/`, files `test_*.py`, functions `test_*`. pytest auto-discovers them.
- **Zero per-test registration.** Adding a test, a module, or a whole subsystem must need **no edits to
  a central list** — no hand-maintained array of test names, no `GRANDFATHERED` allow-list. Discovery is
  by convention (glob / fixtures), so the suite scales without bookkeeping. If you're tempted to add a
  name to a list, restructure so discovery finds it automatically.

## Fixtures, not import-time side effects

Shared setup goes in `conftest.py` **fixtures** (scoped function/module/session as needed), not in
module top-level code that runs on import. Keep `import` side-effect-free so collection is cheap and
order-independent.

## Table-driven oracles

Pin a behaviour matrix with `@pytest.mark.parametrize` (id'd rows of input → expected) — the table is
the source of truth; a new edge case is a new row, not new test code (mirrors `lang-java-testing`).
`// given / when / then` sectioning (as comments) is encouraged for readability.

## Verify in-process

Prefer calling the code under test and asserting on the result **in-process** over shelling out to a
subprocess and scraping output — faster, precise failures, no environment coupling. Reach for a
subprocess/integration test only when the behaviour *is* the process boundary.

## Coverage

Coverage via `pytest --cov` / `[tool.coverage]` in `pyproject.toml`; gate threshold is opt-in per project
(`build-python-tooling`). Aim for ~100% of logic-bearing code, exclude glue explicitly, and ratchet the
floor up (`proc-test-coverage`). Don't relax a gate to make a test pass — fix the code or scope the test.
