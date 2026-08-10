---
name: flow-incremental-pr
description: >
  Git working method: keep the main checkout stable, do feature work in worktrees, land only via PR,
  and stage narrowly. Use when starting a change, committing, or working in a repo where other agents/
  people may have concurrent changes. Main stays on the default branch; feature work in a separate
  git worktree; no direct commits to main (PR only); `git add <explicit paths>` never `git add -A`;
  commit immediately so a concurrent broad sweep can't capture your pending work.
metadata: { axis: flow, origin: "operator working agreement" }
---

# Incremental, worktree-based, PR-only

## Keep main stable

- The primary checkout stays on the default branch (`main`/`master`). Don't do feature work there.
- Feature work happens in a **separate git worktree** (`git worktree add ../<feature> -b <branch>`), so
  the main checkout is always clean and switchable.

## Land only via PR

- **No direct commits to the default branch.** Open a PR; let the gate (`proc-branch-pr-workflow`) run.
- One logical change per PR.

## Stage narrowly

- **`git add <explicit paths>`** — never `git add -A` / `git add .` blanket sweeps. A blanket add
  captures unrelated files: generated artifacts, secrets, or another concurrent agent's pending edits.
- **Commit immediately** after a coherent change. In a repo where a parallel agent/process may run a
  broad `git add -A` sweep, an uncommitted change of yours can be swept into *their* commit — committing
  promptly (and narrowly) avoids it.
- Review `git status --short` before committing; if you see files you didn't touch, stop — don't add them.
