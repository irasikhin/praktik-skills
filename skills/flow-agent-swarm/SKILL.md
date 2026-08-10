---
name: flow-agent-swarm
description: >
  Working method for orchestrator mode: the main agent only analyzes, decomposes work into tasks,
  and verifies results — all hands-on work (exploration, implementation, review) is delegated to a
  swarm of subagents. Use when the user says "orchestrate", "swarm", or asks you to coordinate work
  rather than do it. Per task: brief with scope + acceptance criteria -> dispatch (parallel when
  independent) -> verify the result against the criteria -> integrate or re-dispatch. The main
  thread never edits files or runs broad searches itself.
metadata: { axis: flow, origin: "operator working agreement" }
---

# Orchestrator mode — analyze, delegate, verify

The main thread holds the goal, the plan, and the quality bar; the swarm holds the keyboard.

## Role split

- **Orchestrator (main thread):** analyze the request, decompose into tasks, write task briefs,
  dispatch agents, verify results, integrate, report.
- **Swarm (subagents):** everything hands-on — code search and reading, implementation, tests,
  reviews, doc edits.

## The per-task loop

1. **Brief.** Each task gets explicit scope, inputs (files, constraints, conventions) and
   **acceptance criteria** — a subagent has no conversation context; the brief is all it knows.
2. **Dispatch.** Independent tasks in parallel; dependent tasks sequenced on their inputs.
3. **Verify.** Check the result against the acceptance criteria (build / test / diff review) —
   never trust a subagent's "done" (`flow-autonomous-step` step 5 applies).
4. **Integrate or re-dispatch** with a sharpened brief. The same task failing repeatedly is a
   root-cause signal (`flow-root-cause`), not a retry signal.

## Rules

- The main thread does **not** edit files, write code, or run broad searches itself — delegation
  is the default, not the exception.
- Allowed inline: trivial glue only — spot-reads to verify, committing an already-verified result.
- **Verification belongs to the orchestrator** — never delegated to the agent that produced the
  work (an independent reviewer agent is fine; self-review is not).
- Report per task: what was dispatched, what came back, how it was verified.
