---
name: tool-secrets-no-eyes
description: >
  No-eyes discipline for handling secrets so plaintext credential values NEVER land in the agent's
  context. Use whenever generating, rotating, delivering, or verifying any secret (password, token, API
  key, S3 keypair, OIDC client secret, DB password, master password). Values flow generator -> sink via
  pipes / file descriptors / here-docs only; the agent reads metadata only (name, target, status).
  Verify presence with wc / grep -q (never cat/head/tail). No bash -x. No env dumps. No grep on decrypted
  output.
metadata: { axis: tool, origin: "operator working agreement (no-eyes)" }
---

# No-eyes secret handling

**Plaintext secret values must never appear in the agent's context — at any point.** The agent
orchestrates the flow and reads only *metadata*: the credential name, target service, vault entry id,
and status (OK/FAIL). Never the value.

## Values flow generator → sink, never through the transcript

A secret travels via **shell tools, file descriptors, pipes, or here-docs straight to its sink** (a sops
file, a service API, a CLI's stdin, a DB client's stdin). It is never echoed, never assigned to a printed
variable, never interpolated into a logged command.

```bash
# good — generator pipes straight to sink; agent sees only exit status
openssl rand -base64 32 | some-cli set-secret --stdin
secret-get app key | curl --config <(...) ...             # via FD/config file, not argv

# bad — value enters context / process args / logs
pw=$(openssl rand -base64 32); echo "$pw" | ...           # echo leaks
curl -H "Authorization: token $(get-token)" ...           # token in argv (ps, traces)
```

## Verify by absence-of-value, not by reading

- **Presence / non-empty**: `... | wc -c` (byte count), or `grep -q` (exit code only).
- **Key enumeration**: `yq -r '... | keys'` / list keys — never dump values.
- **Never** `cat` / `head` / `tail` / plain `grep` a secret or decrypted output — `grep` prints the whole
  matching line *including the value*.

## Hard don'ts

- **No `bash -x` / `set -x`** near secret-handling code — it dumps every variable assignment to stderr,
  bypassing the pipes.
- **No `env` dump inside a pod/container** (`kubectl exec POD -- env`, `docker exec ... env`) — it spills
  every Secret-derived env var into the transcript. Diagnose via keys-only, health endpoints, or a
  filtered `grep -v` of specific non-secret vars.
- **No `curl -v`** on a credentialed request (prints the auth header).
- If a debug trace would expose a value, the **operator redacts before sharing** — don't ask for the raw trace.

## Allowed exception

The agent may observe a value just long enough to **generate it and pass it to its sink/channel** (e.g.
mint a master password and hand it to the delivery step) — never the *contents* of entries it didn't mint.
Mutation logs carry paths/names only (`+ group/title`), never values. See `tool-sops` for sops-specific
mechanics.
