---
name: flow-root-cause
description: >
  Debugging discipline: when a problem recurs despite fixes, stop hardening guards and find the root
  cause. Use when the same class of bug comes back, when you're about to add another workaround/retry/
  guard, or when a fix "didn't hold". Trace the state chain from healthy to broken, find the single
  violated invariant, and fix THAT — a recurring symptom means the real cause is still upstream.
metadata: { axis: flow, origin: "operator working agreement" }
---

# Root cause over workaround

## The trigger

A problem **repeats despite fixes**, or you're reaching for the *next* guard / retry / try-catch /
sleep / "just restart it". That recurrence is the signal: the previous fixes patched symptoms, the
real cause is still upstream.

## The method

1. **Stop adding guards.** Another workaround buys silence, not correctness, and hides the cause deeper.
2. **Trace the state chain** from a known-healthy state to the broken one. List each transition; find
   where an expected **invariant** is first violated.
3. **Name the invariant** that broke ("the PVC and Deployment must share a sync-wave", "the secret must
   reach the process, but the daemon reads config once at start"). The fix targets *that*, not the symptom.
4. **Fix the cause**, then remove now-redundant workarounds the symptom-patching accreted.

## Why

Symptom-patching that recurs is more expensive than the root-cause hunt: each guard adds surface,
couples to the bug's shape, and the bug returns in a new disguise. One correct invariant fix ends the
whole family. (See `flow-autonomous-step` step 5 — a failed verify is where this loop starts.)
