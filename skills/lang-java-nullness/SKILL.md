---
name: lang-java-nullness
description: >
  Nullness conventions for a Java service: JSpecify @NullMarked on every package-info, non-null by
  default, mark exceptions @Nullable. Use when adding a package, a field, or a parameter, or when the
  build fails on a nullness error. The annotations are language-level; the enforcement (NullAway at
  ERROR on main sources, off for tests) is wired by the build (build-maven-quality). Fix the nullness,
  do not suppress it.
metadata: { axis: lang-java, origin: "Java reference project (nullness)" }
---

# Java nullness (JSpecify)

## Non-null by default

- Every package has a `package-info.java` annotated `@NullMarked` (JSpecify). **Non-null is the
  default**; you only annotate the exceptions.
- Mark a genuinely-nullable type `@Nullable` (`org.jspecify.annotations.Nullable`). Everything else is
  guaranteed non-null and the checker holds you to it.

```java
// package-info.java
@NullMarked
package com.example.app.review;
import org.jspecify.annotations.NullMarked;
```

## Enforcement (build wires it)

A nullness checker (NullAway via the build, see `build-maven-quality`) runs at **`ERROR` on main
sources** — a nullness leak fails the build. **Fix the nullness** (add a guard, return `Optional`, mark
`@Nullable`); **do not suppress it.** Suppress only for a genuine framework false positive with a
one-line reason: `@SuppressWarnings("NullAway") // injected post-construction`.

The checker is **off for test compilation** — tests share the `@NullMarked` packages and would
otherwise raise test-only false positives. That's the one deliberate asymmetry; don't widen it. DI/test
field annotations (`@Inject`, `@Mock`, `@InjectMocks`) are excluded from the uninitialized-field check;
generated sources are excluded by path.
