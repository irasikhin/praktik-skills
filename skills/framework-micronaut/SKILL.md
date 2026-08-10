---
name: framework-micronaut
description: >
  Micronaut wiring conventions for a Java service — the framework half of the hexagon (arch-hexagonal
  delegates DI/config/optionality here). Use when wiring a bean, binding config, selecting an optional
  adapter, or writing a Micronaut test. Compile-time DI (constructor injection, @Singleton/@Named);
  config via @ConfigurationProperties bound from <APP>_* env; adapter selection via @Requires(property)/
  @Requires(missingProperty); tests via @MicronautTest.
metadata: { axis: framework, framework: micronaut, origin: "Java reference project (Micronaut wiring)" }
---

# Micronaut wiring

Micronaut realizes the wiring that `arch-hexagonal` delegates. Compile-time DI → fast JVM startup, no
reflection at runtime. The hexagon's layering/ports rules are unchanged; this skill is only about *how
beans are declared, configured, and selected*.

## Dependency injection

- **Constructor injection** of final fields (with Lombok, `@RequiredArgsConstructor`; see
  `build-maven-lombok`). No field `@Inject` on production beans.
- Beans are `@Singleton`; disambiguate multiple impls of a port with `@Named("…")` on the bean and at
  the injection point.

## Configuration

- Bind config into a typed `@ConfigurationProperties("<app>.…")` bean (named `*Properties`,
  `lang-java-naming`) — **no magic strings**, no bare `System.getenv`. Values come from `<APP>_*` env
  vars (Micronaut relaxed binding maps `APP_SECURITY_ALLOW_INSECURE` → `app.security.allow-insecure`).
- **Secrets default to empty**, never to a working value (`proc-security-posture`).

## Optionality — select an adapter by config, not edits

`@Requires(property = "…")` / `@Requires(missingProperty = "…")` selects exactly one implementation of a
port — e.g. a real messenger when `app.chat.bot-id` is present, a log adapter otherwise. The app boots
and the full test suite passes with the optional adapter unconfigured. This is how the hexagon's driven
ports stay swappable.

## Testing

- `@MicronautTest` for context-level tests; inject the beans under test. Keep pure-domain unit tests
  framework-free (`lang-java-testing`) — only reach for `@MicronautTest` when you need the container.
- Integration (`*IT`) tests exercise real adapters with Testcontainers (`data-jooq-liquibase`).
