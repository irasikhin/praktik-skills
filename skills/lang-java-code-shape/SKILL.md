---
name: lang-java-code-shape
description: >
  Three mechanical code-shape rules for hand-written Java (main + test): top-level types only (no
  nested/inner/anonymous/local; one type per file), methods <=20 non-comment statements, and no
  single-character identifiers. Use when writing or reviewing Java, or when a build fails on
  TYPES_MUST_BE_TOP_LEVEL, an NcssCount limit, or a no-single-character-names rule. The rules are
  language-level; the enforcement (PMD/ArchUnit) is wired by the build (build-maven-quality).
metadata: { axis: lang-java, origin: "Java reference project (code shape)" }
---

# Java code-shape rules

Three shape rules over **all** hand-written sources (main and tests). They are cheap for a machine to
check, so they remove a whole class of review nits. Enforcement lives in the build
(`build-maven-quality` wires PMD + ArchUnit); a Gradle project would wire the same rules differently —
the rules below don't change.

## 1. Top-level types only

No nested, inner, anonymous, or local classes — **one type per file** (ArchUnit
`TYPES_MUST_BE_TOP_LEVEL`). Lambdas are fine (they compile to `invokedynamic`, not a class).

- DTOs that used to be grouped under a holder class become **top-level records** in the same package.
- For an anonymous/inner helper (common in tests), **hoist it to a top-level class**.

## 2. Methods ≤20 statements

Measured as **non-comment** statements (PMD `NcssCount`), so a wrapped builder chain counts as one, not
per line. Over the limit ⇒ extract a **named private helper**; each helper obeys the rule too.

## 3. No single-character names

Every identifier is **≥2 characters** — locals, fields, parameters, lambda/for/catch bindings, record
components. Use `idx` not `i`, `row` not `r`, `employee` not `e`. The two extra characters buy
grep-ability for free.

Tests obey the same three rules (`lang-java-testing`).
