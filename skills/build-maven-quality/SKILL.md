---
name: build-maven-quality
description: >
  The build-time quality gate for a Maven Java project — the compiler and verify phase are a gate, not
  just a translator. Use when configuring pom.xml quality plugins, escalating a check, or understanding
  why a build failed on static analysis. Plugins are opt-in and modular (projects vary): Spotless +
  google-java-format, Error Prone (+ Picnic), NullAway, PMD (code-shape), ArchUnit (architecture),
  JaCoCo (coverage). A green mvn clean install means the configured gates passed.
metadata: { axis: build-maven, origin: "Java reference project (Maven quality gate)" }
---

# Maven quality toolchain

`mvn clean install` is green or the change does not land. Each gate is **opt-in** — a project enables
the subset it wants (real projects range from all six to none) — but when enabled they run on
**hand-written** sources (generated/DI classes excluded).

| Gate | Plugin/tool | Enforces (which lang rule) |
|---|---|---|
| Formatting | **Spotless** + **google-java-format** | one canonical format, sorted imports, no trailing whitespace |
| Static analysis | **Error Prone** (+ **Picnic** error-prone-support) | curated checks promoted to `ERROR`; wired via `-Xplugin:ErrorProne` |
| Nullness | **NullAway** | `lang-java-nullness` at `ERROR` on main sources |
| Code shape | **PMD** | `lang-java-code-shape` (NcssCount ≤20, no single-char names) |
| Architecture | **ArchUnit** | `arch-hexagonal` (layering, top-level types, module boundaries) |
| Coverage | **JaCoCo** | line/instruction threshold on the **merged** unit+IT report |

## Conventions

- **Pin the formatter** at the last release known-good for the current JDK; a newer google-java-format
  can break the Spotless build on a new Java. Disable its dependency-bot bumps (`proc-renovate-policy`)
  and record the pin.
- **Escalate checks to `ERROR` deliberately** — a curated set, not "all checks on". A check that's noise
  for this codebase is left **off** on purpose; record why.
- **Suppress only a genuine false positive**, with a one-line reason:
  `@SuppressWarnings("CheckName") // <why>`. Never blanket-suppress to get green.
- **Coverage gate placement** — the merged unit+IT coverage gate runs where ITs run (a full
  `mvn clean install`), **not** in the CI gate where ITs are skipped (`-Djacoco.skip=true` there). See
  `build-maven-commands`, the `ci-*` skills. The JaCoCo threshold is the *floor*; aim for ~100% of
  logic-bearing code and ratchet it up — `proc-test-coverage`.

The Gradle build axis would wire the same conceptual gates via Gradle plugins (`build-gradle-quality`).
