---
name: arch-hexagonal
description: >
  Hexagonal (ports & adapters) architecture for a service, framework-agnostic and compiled in via
  ArchUnit: a framework-free domain, an app layer that owns the ports, and adapters that bind them to
  the outside world. Optionally sliced into vertical package-modules each publishing a single spi. Use
  when adding a class, wiring a dependency, or when a build fails on a layering / module-boundary rule.
  The DI/config wiring is delegated to the framework skill (framework-micronaut / framework-spring).
metadata: { axis: arch, origin: "Java reference project (hexagonal architecture)" }
---

# Hexagonal architecture

A framework-free domain at the centre, a thin application layer that owns the ports, and adapters that
bind those ports to the outside world. The hexagon is **compiled in** — ArchUnit fails the build on any
inward leak. Use `<root-package>` for the project's base package (e.g. `com.example.app`); it is a
project parameter, never hard-coded into these rules.

## Layering

```
core.domain      pure business logic — no framework (DI/ORM/mapper), no I/O
core.app         use cases + the ports (core.app.ports.in / core.app.ports.out)
integration.in   driving adapters — controllers, message/chat inbound, scheduled jobs
integration.out  driven adapters — HTTP clients, persistence, external services
```

Full package = `<root-package>.<layer>` (e.g. `com.example.app.core.domain`). Inbound = `in`,
outbound = `out`.

## Enforced rules (ArchUnit)

- `CORE_DOMAIN_MUST_NOT_DEPEND_ON_<FRAMEWORK>` / `…_ORM` / `…_INTEGRATION` — domain stays plain Java.
- `CORE_APP_MUST_NOT_DEPEND_ON_INTEGRATION` — use cases depend on **ports**, never adapters.
- `INTEGRATION_OUT_MUST_NOT_DEPEND_ON_INTEGRATION_IN` — driven adapters never reach back into driving.
- Generated classes (DI `$Definition`, Lombok) excluded via a `.*\$.*` name filter.

## Frozen ports

Port contracts (`core.app.ports.*`) are stable — **extend additively, never break.** Add a default
method or a new port; don't change an existing signature. DTOs that travel through ports are **top-level
records** in the ports package (no nesting — `lang-java-code-shape`). Moving a package is fine; changing
a signature breaks the frozen contract.

## Vertical package-modules (optional, larger apps)

Slice by responsibility into modules, each keeping its own hexagon under `internal` and publishing
exactly one `spi` package:

```
<root-package>.<module>.spi                    interfaces, value/data models, constants, config — NO impls
<root-package>.<module>.internal.core.{domain,app}
<root-package>.<module>.internal.integration.{in,out}
<root-package>.<module>.internal.config        private config beans / factories
```

Cross-module access only through `<root-package>.<module>.spi` (ArchUnit-enforced). Inbound ports not
called across modules (`*Repository`, command handlers) stay `internal`.

## Framework wiring is delegated

How an adapter is *selected and injected* — optionality, config binding, DI annotations — lives in the
framework skill (`framework-micronaut` / `framework-spring`), not here. A plain (no-framework) project
wires the hexagon by hand; the layering rules above are identical.

## Reliability patterns (when applicable)

- **Durable outbox** — side effects written to a row, delivered by a background drainer (`FOR UPDATE
  SKIP LOCKED`, stale-claim reclaim, per-message attempt cap → park). Safe across replicas.
- **Idempotent jobs** — act only on rows not yet stamped done, then stamp; a re-run / double-fire does
  nothing.
- **Ordered graceful shutdown** — set a `shuttingDown` flag (cron self-suppresses), drain the inbound
  processor, then loop the outbox drainer until empty or a timeout budget expires.

Data-stack specifics (SQL-first, codegen, migrations) → `data-jooq-liquibase`.
