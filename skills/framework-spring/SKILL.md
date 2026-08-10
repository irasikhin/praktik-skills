---
name: framework-spring
description: >
  Spring Boot wiring conventions for a Java service — the framework half of the hexagon (arch-hexagonal
  delegates DI/config/optionality here). Use when wiring a bean, binding config, selecting an optional
  adapter, or writing a Spring test. Constructor injection (no @Autowired fields); config via
  @ConfigurationProperties / @Value from application.yml + relaxed env binding; adapter selection via
  @ConditionalOnProperty / @Profile; slice tests (@DataJpaTest/@WebMvcTest) vs @SpringBootTest.
metadata: { axis: framework, framework: spring, origin: "Java reference project, generalized to Spring Boot" }
---

# Spring Boot wiring

Spring Boot realizes the wiring that `arch-hexagonal` delegates. The hexagon's layering/ports rules are
unchanged; this skill is only about *how beans are declared, configured, and selected* in Spring.

## Dependency injection

- **Constructor injection** of `final` fields — **never** `@Autowired` on fields (untestable, hides
  required deps). With Lombok, `@RequiredArgsConstructor` (see `build-maven-lombok`); Spring injects a
  single-constructor bean without `@Autowired`.
- Stereotype annotations go on the role-named types (`lang-java-naming`): `@Service` on `*Service`,
  `@Repository` on `*RepositoryImpl`, `@RestController` on `*Controller`, `@Component` otherwise.
  Disambiguate multiple impls with `@Qualifier("…")` (copy it via `lombok.copyableAnnotations`).

## Configuration

- Bind config into a typed `@ConfigurationProperties("app.…")` bean (named `*Properties`), enabled with
  `@ConfigurationPropertiesScan` or `@EnableConfigurationProperties`. Prefer it over scattered `@Value`.
  **No magic strings.**
- Source of truth is `application.yml`; env overrides via Spring **relaxed binding**
  (`APP_SECURITY_ALLOW_INSECURE` → `app.security.allow-insecure`). **Secrets default to empty**, never a
  working value (`proc-security-posture`); inject secrets from env/secret store, not committed yml.

## Optionality — select an adapter by config, not edits

`@ConditionalOnProperty(name = "app.x.enabled", havingValue = "true")` /
`@ConditionalOnProperty(..., matchIfMissing = true)` (or `@Profile`) selects exactly one implementation
of a port — a real adapter when configured, a fallback otherwise. The app boots with the optional
adapter unconfigured. This keeps the hexagon's driven ports swappable without code edits.

## Testing

- **Slice tests over full context**: `@DataJpaTest` / `@JdbcTest` for persistence, `@WebMvcTest` for
  controllers — faster and focused. Use `@SpringBootTest` only for genuine end-to-end wiring.
- Keep pure-domain unit tests framework-free (`lang-java-testing`); reach for a Spring slice only when
  you need the container.
- Integration (`*IT`) tests use `@Testcontainers` for real infra (`data-jooq-liquibase`).
