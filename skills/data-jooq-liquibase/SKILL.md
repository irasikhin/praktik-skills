---
name: data-jooq-liquibase
description: >
  Data-stack conventions for a service using jOOQ + Liquibase (framework-agnostic). Use when touching
  the schema, jOOQ codegen, or migrations. SQL-first via jOOQ (no ORM); generated jOOQ types are never
  checked in (the Liquibase changelog is the single source of truth); the changelog layout — one YAML
  file per table, additive-only — is `data-liquibase-changelog`.
metadata: { axis: data, origin: "Java reference project (jOOQ/Liquibase)" }
---

# jOOQ + Liquibase data stack

A data-stack convention bundle, independent of the web framework (works under Micronaut, Spring, or
plain). A JPA+Flyway stack would be a sibling (`data-jpa-flyway`).

## SQL-first via jOOQ — types generated, never committed

- Persistence is **SQL-first** via jOOQ — no ORM. You write type-safe SQL against generated records.
- **Generated jOOQ types are never checked into git** (`proc-repo-hygiene`). They are regenerated at
  build time; the source of truth is the changelog, not the generated output.
- Codegen runs **offline**: at `generate-sources` the build renders the Liquibase changelog into a
  throwaway Testcontainers database, introspects it, and emits records. (This needs a Docker daemon —
  `build-maven-commands`.)

## Liquibase — the changelog is the schema source of truth

- The changelog **layout** — one YAML file per table, additive-only, immutable once shipped — lives in
  `data-liquibase-changelog`. This skill only adds the jOOQ-specific relationship to it.
- The **same changelog** is applied at runtime (e.g. via the framework's Liquibase integration), so dev
  codegen and prod runtime see identical schema.
- Convert "row not found" at the persistence boundary into a domain/empty result, never a leaked
  `SQLException` (`lang-java-error-handling`).
