---
name: proc-test-coverage
description: >
  Test-coverage policy for a project: aim for ~100% coverage of code that carries logic, and treat
  "when feasible" as a narrow, declared exception — not a licence to skip the hard cases. Use when
  writing tests, setting or tuning a coverage gate, or deciding whether work is done. Cover every
  branch and error path of domain/use-case code; exclude only generated/glue/bootstrap code, and
  exclude it explicitly (annotation / config / pragma) so the gap is declared, never silent. The
  enforced gate is a floor that only ever ratchets up — a change may not lower coverage. Coverage
  proves a line ran, not that it was asserted, so pair it with a table-driven oracle. The mechanics
  (JaCoCo / pytest-cov / -coverprofile) live in the per-stack build & testing skills.
metadata: { axis: proc, origin: "praktik" }
---

# Aim for ~100% coverage; exclude explicitly, ratchet the floor

**Target: ~100% line + branch coverage of code that carries logic.** "When feasible" is not an
excuse to skip a hard-to-reach branch — it only acknowledges that some code is not worth a test. The
default stance: if it has a branch or an error path, it has a test.

## Cover vs. exclude

| Always cover | Excludable — but *declare* it |
|---|---|
| domain logic and use cases | generated sources (jOOQ types, Lombok `@Generated`) |
| **every branch**, not just the happy path | framework wiring / DI glue / `main` bootstrap |
| the **failure path** + error handling | trivial accessors with no logic (`toString`, plain getters) |
| edge cases pinned by a table-driven oracle | genuinely **unreachable** defensive branches |
| public behaviour of each port / service | a thin shim with nothing to assert |

An exclusion is **declared** — a JaCoCo exclude, a `# pragma: no cover`, a coverage-config rule — so
it shows up in review as a deliberate choice. A *silent* uncovered line is a hole in the suite, not
an exclusion. If you can't name why a line is excluded, write the test instead.

## Ratchet the floor — never lower it

The enforced gate is the **floor**; ~100% is the **aim** above it. Set the floor at the suite's
current real coverage and only ever raise it. **A change may not lower coverage** — new behaviour
without its test fails the gate (`proc-branch-pr-workflow`: new behaviour without a test is
incomplete). Don't relax the floor to make a check pass — fix the code or scope the test correctly.

## Coverage is presence, not quality

100% line coverage with no assertions is worthless. Coverage tells you what was **never executed**;
it does not tell you what was **verified**. Never write a test that runs a line just to colour it
green — assert the behaviour and pin it with a table-driven oracle (`lang-*-testing`). Treat the
number as a floor that catches *untested* code, not as the definition of *well-tested*.

## Where it's enforced (per stack)

- **Java** — JaCoCo line/instruction threshold on the **merged** unit+IT report (`build-maven-quality`).
- **Python** — `pytest --cov` + `fail_under` in `[tool.coverage]` (`build-python-tooling`, `lang-python-testing`).
- **Go** — `-coverprofile` with the floor checked in CI (`lang-go-testing`, `build-go-tooling`).

Pairs with `proc-branch-pr-workflow` (tests land with the behaviour) and the `lang-*-testing` skills
(how to write the test that earns the coverage).
