---
name: lang-java-javadoc
description: >
  JavaDoc conventions for a Java service — summary-first, documents only the non-obvious, no boilerplate
  restating the signature. Use when writing or reviewing JavaDoc on the public API surface (ports,
  *Service, *Controller, *Job, *Properties, key domain types, package-info). Add @param/@return/@throws
  only when the signature alone is insufficient; always document a domain exception a caller must handle.
metadata: { axis: lang-java, origin: "Java reference project (javadoc)" }
---

# LLM-optimized JavaDoc

JavaDoc on the **public API surface** — ports, `*Service`, `*Controller`, `*Job`, `*Properties`, key
domain types, `package-info`. Internal/private code is documented by inline "why" comments, not JavaDoc.
A review convention, not a build gate.

## Rules

1. **Summary-first** — the first sentence is a self-contained statement of what the thing does, ending
   with a period.
2. **Role + contract** — state the responsibility and any non-obvious invariant; skip the obvious.
3. **Document only the non-obvious** — `@param`/`@return`/`@throws` **when the signature alone is
   insufficient**; always document a **domain exception** a caller must handle. No boilerplate restating
   the signature (`@param id the id` adds nothing).
4. **Link the graph** — `{@link}`/`{@code}` for cross-references.
5. **Concise** — one tight paragraph; a second only for a genuinely non-obvious mechanism.
6. **package-info** — state the package's responsibility + its architectural layer, and carry
   `@NullMarked` (`lang-java-nullness`).

```java
/**
 * Resolves the discounts applicable to an order, honouring the declarative pricing rules.
 *
 * <p>Returns an empty list rather than throwing when no rule matches — an empty list is a valid
 * "no discount" outcome; see {@link NoApplicableDiscountException} for downstream handling.
 *
 * @throws RuleConfigException if the rule set fails to parse
 */
List<Discount> applicable(OrderEvent event);
```

Avoid: `/** Gets the name. @return the name */` — say nothing instead.
