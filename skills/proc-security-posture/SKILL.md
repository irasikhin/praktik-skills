---
name: proc-security-posture
description: >
  Baseline security posture for a service, enforced in code. Use when adding an authenticated
  surface (webhook, ops endpoint, API), handling secrets, or writing a Dockerfile / k8s manifest.
  Stances: fail-closed by default, default-deny authorization, constant-time secret comparison, no
  algorithm confusion, secrets default empty and are never logged, non-root container (uid 10001) with
  /healthz + /readyz.
metadata: { axis: proc, origin: "Java reference project (security posture)" }
---

# Security posture

Language-agnostic stances, enforced in code (not just documented).

## Fail-closed by default

- A single flag (e.g. `*.security.allow-insecure`) defaults to **`false`**. In that mode every
  authenticated surface **rejects requests when its secret is unconfigured** — a misconfigured deploy
  fails closed rather than running open.
- `allow-insecure=true` is a **private-network development escape hatch only**; never in production.

## Default-deny authorization

- Authorization is a **pure, default-deny** decision: an enumerated allow-list of verbs per role; a
  privileged verb requires the privileged role; an **unknown verb is denied**. Don't write
  "deny-list" checks that fail open on anything you forgot.

## Inbound authentication

- **Constant-time comparison** for every secret/token/signature (e.g. `MessageDigest.isEqual`), never
  `==`/`String.equals` — those leak timing.
- **No algorithm confusion** — pin the signature algorithm (e.g. JWT HS256), **reject `none`**, check
  expiry, fail closed when no secret is configured.
- Webhook bodies are authenticated by a shared-secret header or an HMAC over the **raw** body.

## Secrets handling

- **Secrets default to empty**, never to a working/open value. An empty required secret + fail-closed
  ⇒ that surface refuses traffic.
- **Never log secrets or request bodies** — log a size or an id instead (see the per-language logging
  skill, e.g. `lang-java-logging`). Tokens, JWTs, webhook secrets must never appear in logs, error
  responses, or traces (`no bash -x`, no `curl -v` on credentialed requests).
- Keep secrets **out of git** — encrypted at rest (SOPS / sealed secrets); in k8s, non-secret config in
  a ConfigMap and credentials in a Secret.
- Adapter/outbound errors are **credential-free**: wrap third-party failures in a generic safe message;
  never let a raw upstream error, body, or secret escape.

## Configuration & secrets defaults

- Bind all config from environment variables into **typed config beans** — no magic strings, no scattered `getenv`. The framework mechanics are in `framework-micronaut` / `framework-spring`; the principle is universal.
- **Secrets default to empty**, never to a working/open value; combined with fail-closed, an empty required secret means the surface refuses traffic.

## Container & runtime hardening

- Base image is a slim JRE/runtime; the container runs **non-root** (uid/gid `10001`) with a
  `HEALTHCHECK`.
- k8s manifests use a non-root `securityContext`. Health endpoints: `GET /healthz` (liveness),
  `GET /readyz` (readiness).
