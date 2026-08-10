---
name: lang-java-error-handling
description: >
  Error-handling conventions for a Java service. Use when throwing, catching, or wrapping exceptions.
  Domain exceptions are benign outcomes (callers report them, not crash), adapter exceptions are
  credential-free (never leak a raw third-party error, body, or secret), and a "row not found" at the
  persistence boundary becomes a domain/empty result, not a leaked SQL exception.
metadata: { axis: lang-java, origin: "Java reference project (error handling)" }
---

# Java error handling

## Domain exceptions are benign outcomes, not failures

"No applicable discount", "empty catalog" are `RuntimeException`s defined in the **domain** package. They
model a *result to report*, not a crash — callers catch them and turn them into a user message; they
don't bubble up as 500s. Name them for the outcome (`NoApplicableDiscountException`), keep them in the
domain, and let the use case decide how to report.

## Adapter exceptions are credential-free

An adapter (HTTP client, persistence, external service) **never lets a raw third-party error, request
body, or secret escape.** Wrap the failure in a generic, safe message:

```java
try {
  return paymentClient.status(orderId);
} catch (HttpException ex) {
  // log id/size, not the body or token; surface a safe message upward
  throw new PaymentUnavailableException("payment status lookup failed for order=" + orderId);
}
```

The wrapped exception carries an id/context the operator can act on — never the bearer token, the JWT,
or the upstream body (see `proc-security-posture`, `lang-java-logging`).

## Convert "not found" at the persistence boundary

A missing row is a domain/empty result, **not** a leaked SQL exception. Translate it at the boundary
(`return Optional…orElseThrow(NotFoundException::new)`); never let a raw `SQLException` / driver
exception cross out of the outbound-adapter layer.
