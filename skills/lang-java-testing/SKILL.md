---
name: lang-java-testing
description: >
  Test-design conventions for a Java service (framework-agnostic). Use when writing or reviewing a test.
  Unit (*Test) covers pure domain logic and use cases with the ports faked, Docker-free; integration
  (*IT) covers the adapter itself or an end-to-end flow; pin new domain behaviour with a table-driven
  oracle; structure every test with // given / // when / // then. Tests obey the same code-shape rules
  as production code. Which runner picks up *Test vs *IT is a build detail (build-maven-commands).
metadata: { axis: lang-java, origin: "Java reference project (testing)" }
---

# Java test design

## Topology — `*Test` vs `*IT`

- **Unit (`*Test`)** — pure domain logic and use cases with the ports **faked**. Keep it **Docker-free**
  and fast.
- **Integration (`*IT`)** — when the behaviour *is* the adapter (real SQL via Testcontainers, real HTTP
  via WireMock) or an end-to-end flow; may need Docker.

The suffix also routes the runner (Surefire/Failsafe under Maven; see `build-maven-commands`) — that
mapping is a build detail. Framework slice-tests (`@DataJpaTest`, `@WebMvcTest`, `@MicronautTest`) are
in the framework skills.

## Pin behaviour with a table-driven oracle

New domain behaviour is pinned by a **table-driven oracle** as its source of truth — a table of
(input → expected) rows, one assertion loop. A new edge case becomes a new row, not new code.

## `// given` / `// when` / `// then`

Structure **every** test with these section comments: the fixture, the **single** action under test,
then the assertions.

```java
@Test
void guest_cannot_run_privileged_verb() {
  // given
  var authorizer = new CommandAuthorizer(Set.of());
  // when
  var allowed = authorizer.allows(Role.GUEST, "refund create");
  // then
  assertThat(allowed).isFalse();
}
```

A stage may collapse when empty (pure given/then).

Aim for ~100% coverage of logic-bearing code, excluding generated/glue code explicitly; the JaCoCo
floor is wired by `build-maven-quality` and the target by `proc-test-coverage`.

## Same shape rules as production

Tests obey `lang-java-code-shape`: no nested/inner/anonymous helpers (hoist to a top-level class),
methods ≤20 statements, no single-character names. **Don't relax a gate to make a test pass** — fix the
code or scope the test correctly.
