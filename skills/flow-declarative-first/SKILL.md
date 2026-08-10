---
name: flow-declarative-first
description: >
  Operations discipline: prefer invoking an existing declarative artifact over an ad-hoc imperative
  command, even for one-shot tasks. Use when about to run a manual/imperative fix (rollout restart,
  hand-typed command, one-off script) where a defined mechanism already exists. Reuse the declared
  thing parameterized (e.g. `kubectl create job --from=cronjob/X` instead of restarting a deployment),
  so the one-shot runs the same tested logic and leaves no drift.
metadata: { axis: flow, origin: "operator working agreement" }
---

# Declarative-first ops

## The principle

For any operation — including a **one-shot** — prefer triggering an **existing declarative artifact**
over typing a bespoke imperative command. The declared thing is already tested, version-controlled, and
reproducible; an ad-hoc command is none of those and silently drifts from what the repo says.

## Examples

- Force a job to run now → `kubectl create job --from=cronjob/<x>` (runs the *defined* job spec), **not**
  `kubectl rollout restart` of some deployment or a hand-built `kubectl run`.
- Re-render / re-apply config → re-run the generator / `kustomize` / the committed script, **not** a
  manual `kubectl edit`.
- Rebuild an artifact → invoke the CI workflow / Make target, **not** a one-off local sequence.

## Why

- The imperative one-off runs *different* logic than production → it can "work" while masking that the
  declared path is broken, or leave the cluster in a state no manifest describes (drift).
- Reusing the declared artifact means the one-shot is the same code that runs in steady state — if it's
  wrong, you find it where it matters, and there's nothing extra to clean up.
- If no declarative mechanism exists for a recurring need, that's a signal to **add one** (a CronJob, a
  script, a workflow), not to keep typing the imperative command.
