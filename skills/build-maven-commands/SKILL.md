---
name: build-maven-commands
description: >
  Canonical Maven build & test commands and the *Test/*IT runner mapping for a Java project. Use when
  building, testing, formatting, or deciding which command a CI step or commit gate runs. mvn clean
  install is the green-bar full build; mvn clean verify -DskipITs is the CI gate (no Testcontainers);
  run the formatter before committing. Surefire runs *Test (unit), Failsafe runs *IT (integration).
  This is the Maven build axis; a Gradle project would have a build-gradle-commands sibling.
metadata: { axis: build-maven, origin: "Java reference project (build & test commands)" }
---

# Maven build & test commands

The Maven realization of the build axis. A full integration build needs **JDK** and a **reachable
Docker daemon** (codegen / Testcontainers). This is the canonical command list; other docs link here
rather than restating it (`proc-doc-as-code`).

| Command | What it does |
|---|---|
| `mvn clean install` | Full build: codegen, unit + integration tests, all gates. **The green-bar rule.** |
| `mvn clean verify -DskipITs` | Build + unit tests + formatter + static analysis, **no** Testcontainers ITs. The **CI gate**. |
| `mvn clean test` | Unit tests only (`*Test`, Surefire). |
| `mvn clean failsafe:integration-test failsafe:verify` | Integration tests only (`*IT`; needs Docker). |
| `mvn spotless:apply` | Auto-format. **Run before committing.** |
| `mvn spotless:check` | Fail if formatting is off (what `verify` runs). |
| `mvn -pl <app-module> -am package -DskipTests` | Build just the app artifacts (for the image build). |
| `mvn versions:display-property-updates -DprocessDependencyManagement=true` | Preview dependency upgrades (mirrors `proc-renovate-policy`). |

## Runner mapping (suffix → plugin)

- `*Test` → **Surefire** (unit, runs in `test` phase, Docker-free).
- `*IT` → **Failsafe** (integration, runs in `integration-test`/`verify`, may use Docker).

The suffix is the contract (`lang-java-naming`); Surefire/Failsafe is how Maven honours it.

## Order of operations

1. `mvn spotless:apply` — format first, so the formatter check can't fail the gate.
2. `mvn clean verify -DskipITs` — fast feedback (what CI runs).
3. `mvn clean install` — before pushing: full build incl. integration tests is the green-bar.

CI skips ITs and merged-coverage (`-DskipITs -Djacoco.skip=true`): a Testcontainers mapped port isn't
reachable from the runner, and the coverage gate checks *merged* unit+IT coverage — both are gated where
ITs actually run (a developer's full `mvn clean install`). See `build-maven-quality`, the `ci-*` skills.
