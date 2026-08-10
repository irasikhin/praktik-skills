---
name: data-liquibase-changelog
description: >
  Liquibase changelog layout for a service, ORM- and framework-agnostic. Use when adding or editing a
  migration, organizing changelogs, or choosing a changeset format. One YAML changelog file per table
  (the whole history of that table in one place); a master changelog includes the per-table files;
  changesets are additive-only and immutable once shipped — to change a table, append a new changeset,
  never edit one in place. Raw SQL only via sqlFile when a change can't be expressed declaratively.
metadata: { axis: data, origin: "operator data projects (Liquibase changelog layout)" }
---

# Liquibase changelog layout — one YAML file per table

How a Liquibase changelog is organized, independent of the ORM and the web framework. It pairs with a
persistence skill — `data-jooq-liquibase` for the jOOQ stack; a JPA stack on Liquibase would reuse this
same layout. (A Flyway stack would be a sibling, `data-flyway-migrations`.)

## One file per table

- Each table owns one changelog file: `db/changelog/tables/<table>.yaml`. **Every** change to that
  table — the initial `createTable`, plus every later `addColumn` / `createIndex` / `addForeignKey` —
  lives in that one file, in chronological changeset order.
- The payoff is a **transparent, single-place history**: to see everything that ever happened to a
  table, you read one file top to bottom. Don't scatter a table's changes across dated "release"
  changelogs.

## YAML is the format

- Prefer **YAML** changelogs over XML or `.sql`-formatted changelogs: declarative, diffable, and
  dialect-portable. One file per table, one changeset per logical change:

  ```yaml
  databaseChangeLog:
    - changeSet:
        id: create-customer
        author: team
        changes:
          - createTable:
              tableName: customer
              columns:
                - column: { name: id, type: uuid, constraints: { primaryKey: true } }
                - column: { name: email, type: text, constraints: { nullable: false } }
    - changeSet:
        id: add-customer-created-at
        author: team
        changes:
          - addColumn:
              tableName: customer
              columns:
                - column: { name: created_at, type: timestamptz }
  ```

- Reserve **raw SQL** for `sqlFile` changesets that point at a separate `.sql` file (so the formatter
  can reach it — `lang-sql-format`), and only when a change genuinely can't be expressed
  declaratively. Avoid large inline `sql:` blocks — a `.sql` formatter can't reach SQL embedded inside
  YAML, and inline SQL hides the change from Liquibase's diff/rollback machinery.

## Additive-only, immutable changesets

- A shipped changeset is **immutable** — never edit one in place (its checksum is recorded against the
  applied database). To change a table, **append a new changeset** to its file.
- **One logical DDL change per changeset**, so it applies and rolls back atomically.
- Each changeset has a **stable, unique `id`** (unique within its file) and an `author`.

## Master changelog includes the per-table files

- A single master changelog aggregates the per-table files: `db/changelog/db.changelog-master.yaml`.
- Use an **explicit ordered `include` list** when foreign-key creation order matters (a referencing
  table must be created after the table it references):

  ```yaml
  databaseChangeLog:
    - include: { file: db/changelog/tables/customer.yaml }
    - include: { file: db/changelog/tables/order.yaml }
  ```

- `includeAll` over `tables/` is fine **only** when creation order is irrelevant. Whichever you pick,
  the order must be **deterministic** so dev codegen and prod runtime build the identical schema.

## Cross-references

- `data-jooq-liquibase` — the jOOQ stack renders this changelog (offline, into a throwaway database)
  to generate types, and applies the **same** changelog at runtime.
- `lang-sql-format` — formats the `.sql` files behind `sqlFile` changesets and any seed scripts.
- `proc-repo-hygiene` — the changelog is the source of truth; generated types stay out of git.
