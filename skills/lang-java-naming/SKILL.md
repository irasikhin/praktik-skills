---
name: lang-java-naming
description: >
  Type-naming conventions for a Java service (build-tool and framework agnostic). Use when naming a
  class, port, adapter, service, controller, job, config bean, or test. No I-prefix / Impl on ports;
  data-access ports are *Repository with *RepositoryImpl; other adapters take a tech/usage name
  (*Adapter only as a last resort); use-case = *Service, controller = *Controller, scheduled job =
  *Job, config bean = *Properties; unit test = *Test, integration test = *IT.
metadata: { axis: lang-java, origin: "Java reference project (naming)" }
---

# Java naming conventions

Roles, not framework annotations. These suffixes name *what a type is for*; they hold regardless of
Maven/Gradle or Micronaut/Spring/plain.

| Kind | Convention | Example |
|---|---|---|
| Data-access port | `*Repository` | `OrderRepository`, `RuleRepository` |
| Other driven/driving port | action noun, **no `I`/`Impl`** | `Messenger`, `PaymentProvider`, `CommandHandler` |
| Repository impl | `*RepositoryImpl` (in the outbound-adapter package) | `OrderRepositoryImpl` |
| Other port impl | name for the tech/usage; `*Adapter` **only as last resort** | `RestPaymentProvider`, `YamlCatalogSource` |
| Use-case service | `*Service` | `CheckoutService`, `OutboxDrainService` |
| HTTP controller | `*Controller` | `WebhookController` |
| Scheduled job | `*Job` | `InvoiceRemindJob` |
| Config-binding bean | `*Properties` | `SecurityProperties` |
| Unit test | `*Test` | `PricingStrategyTest` |
| Integration test | `*IT` | `CatalogSourceIT` |

## Rules

- **No `I`-prefix and no `Impl` on a port interface.** A port is an action noun (`Messenger`,
  `PaymentProvider`). Only a repository *implementation* takes `*RepositoryImpl`.
- **Prefer a tech/usage name over a generic `*Adapter`.** `RestPaymentProvider` says what it binds to;
  `PaymentProviderAdapter` says nothing. Reach for `*Adapter` only when no better name exists.
- **Framework stereotypes align with the roles, they don't replace them.** Spring `@Service` /
  `@Repository` / `@RestController` and Micronaut equivalents go on the same `*Service` / `*Repository`
  / `*Controller` types — the suffix carries the role, the annotation carries the wiring
  (`framework-spring`, `framework-micronaut`).
- **The `*Test` / `*IT` suffix is also a *runner* contract** — which runner picks up which suffix is a
  build-tool detail (`build-maven-commands`). The naming itself is language-level.

Identifiers also obey `lang-java-code-shape` (≥2 characters everywhere).
