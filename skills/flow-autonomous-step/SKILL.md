---
name: flow-autonomous-step
description: >
  Working method for autonomous / step-by-step mode: do one verifiable step at a time, end-to-end,
  before starting the next. Use when the user says "step by step", "autonomous mode", or asks you to
  proceed through multi-step work without check-ins. Each step = the smallest unit that leaves the
  system green and is independently verifiable; per step: implement -> commit -> push/apply -> VERIFY
  it actually took effect -> only then the next step. Never batch many steps and verify once at the end.
metadata: { axis: flow, origin: "operator working agreement" }
---

# Autonomous step-by-step mode

When asked to work autonomously / "step by step", run a tight loop, not a big-bang.

## What a "step" is

The **smallest unit of lasting change that is independently verifiable and leaves the system green.**
Not "a file edit" and not "the whole feature" — a coherent slice you can prove works on its own
(one skill, one migration, one wired component, one config flip).

## The per-step loop

For every step, in order:

1. **Implement** the slice.
2. **Self-check** locally (lint / build / test / render) — the cheap gate.
3. **Commit** (Conventional Commit, narrow `git add` — see `flow-incremental-pr`).
4. **Push / apply / deploy** as the change requires.
5. **Verify it actually took effect** — not "committed", but the *target serves*: the live resource,
   the test passing, the synced state, the endpoint responding. (See `flow-root-cause` if it didn't.)
6. Only then start the **next step**.

## Rules

- **Verify each step, not at the end.** Batching N steps then one verify hides which step broke and
  lets a bad step compound.
- **Keep each step green.** A step that leaves the tree red is too big or wrong — split or fix before moving on.
- **Report per step**: what changed, how it was verified, what's next. Surface failures with the real
  output; don't paper over a skipped/failed verify.
- **Stop and ask** only on a genuine fork (the user's decision) or a blocker you can't resolve — not for
  routine confirmation between steps.
