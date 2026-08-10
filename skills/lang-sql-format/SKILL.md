---
name: lang-sql-format
description: >
  SQL formatting convention for a project — .sql files are auto-formatted to one canonical style as a
  gate, not optionally. Use when adding a .sql file, wiring a SQL formatter, or a build fails on a SQL
  format check. The rule is language-level; the enforcement is wired by the build tool. Java/Maven
  projects format via Spotless in the verify gate (pinned like google-java-format); other stacks use
  sqlfluff (sqlfluff format), run before committing so the format check can't fail the gate.
metadata: { axis: lang-sql, origin: "operator data projects (SQL formatting)" }
---

# SQL formatting

`.sql` files are auto-formatted to one canonical style, enforced as a **gate** — not left to taste.
The convention is language-level; the *enforcement* is wired by whatever build tool the project uses —
the same split as `lang-java-code-shape` (the rule is the language; PMD/ArchUnit is the wiring).

## Scope

- Applies to `.sql` files: Liquibase `sqlFile` changesets, hand-written migrations, seed / fixture
  scripts.
- SQL embedded **inline** in YAML/XML changesets is *not* reached by a `.sql` formatter — prefer
  declarative changesets and reserve raw SQL for separate `.sql` files (`data-liquibase-changelog`).

## Java / Maven → Spotless

- Format `.sql` with **Spotless**, in the same Maven quality gate as google-java-format
  (`build-maven-quality`). Add a generic Spotless `<format>` over `**/*.sql`:

  ```xml
  <formats>
    <format>
      <includes><include>**/*.sql</include></includes>
      <!-- one SQL step, pinned: prettier + prettier-plugin-sql, or the dbeaver SQL step -->
    </format>
  </formats>
  ```

- Run `mvn spotless:apply` **before committing**; `mvn spotless:check` runs in `verify`
  (`build-maven-commands`). Format first so the check can't fail the gate.
- **Pin** the SQL formatter step (and disable its dependency-bot bumps — `proc-renovate-policy`),
  exactly as google-java-format is pinned: a newer formatter can silently reflow every file. The firm
  rule is *a pinned Spotless SQL gate in `verify`*; the project picks the concrete step.

## Other stacks → sqlfluff

- Use **sqlfluff** (`sqlfluff format` + `sqlfluff lint`). Configure `.sqlfluff` with the **dialect set
  explicitly** (e.g. `postgres`) and rules pinned:

  ```ini
  [sqlfluff]
  dialect = postgres
  ```

- Run `sqlfluff format` **before committing** (format first, so the format check can't fail the gate —
  mirrors the `ruff format` / `spotless:apply` ordering); optionally run `sqlfluff lint` in CI.

## Single-sourced config

- Dialect and rules live in **one** config (`.sqlfluff`, or the Spotless/prettier config) committed to
  the repo, so every developer and CI format byte-identically. No per-developer formatter settings.

## Cross-references

- `build-maven-quality`, `build-maven-commands` — where the Spotless gate and `spotless:apply`/`check`
  goals live.
- `proc-renovate-policy` — why the formatter is pinned and held back from auto-bumps.
- `data-liquibase-changelog` — the migration layout that produces most of a service's `.sql` files.
- `lang-java-code-shape` — the same "rule is language-level, enforcement is build-wired" split.
