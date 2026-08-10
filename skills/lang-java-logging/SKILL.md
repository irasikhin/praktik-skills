---
name: lang-java-logging
description: >
  Logging conventions for a Java service. Use when adding a logger or a log statement. One SLF4J
  logger per class (no global logger); never log secrets or request bodies (log a size or an id
  instead); and make background work (cron jobs, queue/outbox drainers) panic-safe so one tick's
  failure neither aborts siblings nor escapes the scheduler thread.
metadata: { axis: lang-java, origin: "Java reference project (logging)" }
---

# Java logging

## One SLF4J logger per class

SLF4J is the logging facade; one logger per class, no hand-rolled shared/global logger. If the project
uses Lombok, `@Slf4j` declares it — the lombok policy itself is a build concern (`build-maven-lombok`);
the logging *conventions* below hold either way.

## Never log secrets or request bodies

Tokens, JWTs, webhook secrets, and request/response bodies **must never appear in logs** — not at
DEBUG, not in an error path. Log a **size or an id** instead:

```java
log.info("callback received bytes={}", body.length());   // not: log.info("body={}", body)
log.warn("auth failed for account={}", accountId);       // never the token
```

Holds across the whole pipeline: no `set -x` near credentials, no `curl -v` on credentialed requests,
no exception that embeds a secret (`lang-java-error-handling`, `proc-security-posture`).

## Panic-safe background work

Cron jobs and queue/outbox drainers wrap **each tick** in try/catch so one failure neither aborts its
siblings nor escapes the scheduler thread:

```java
for (DueInvoice invoice : due) {
  try { notify(invoice); }
  catch (RuntimeException ex) { log.warn("notify failed invoice={}, continuing", invoice.id(), ex); }
}
```

An uncaught exception on a scheduler thread can silently kill the schedule — wrap every tick.
