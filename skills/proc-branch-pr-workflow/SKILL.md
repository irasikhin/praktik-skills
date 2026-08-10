---
name: proc-branch-pr-workflow
description: >
  Branch / PR / green-gate workflow for a project. Use when starting a change, opening a pull
  request, or deciding whether work is ready to land. Core rules: feature branch off main, one logical
  change per PR, tests alongside behaviour, and a change lands only when the full build gate is green.
metadata: { axis: proc, origin: "Java reference project (branch/PR workflow)" }
---

# Branch & PR workflow

## Branching

- Work on a feature branch off `main`/`master`. Never commit directly to the default branch.
- No force-pushes to the default branch. Rebase or merge your own branch as needed.
- Keep the main checkout stable; long-running work goes in its own branch/worktree.

## One change per PR

- **One logical change per PR.** Don't bundle a refactor with a feature — the release bump
  (`proc-conventional-commits`) and the review both get muddy.
- **Add or update tests alongside behaviour** in the same PR. New behaviour without a test is incomplete.
- Update the docs the change invalidates *in the same PR* (`proc-doc-as-code`): an ADR for a decision,
  README/usage for a user-visible change.

## The green-gate rule

A change lands **only when the full build gate is green.** Most conventions are enforced by the build,
so a green build is most of the review:

- formatter check (no diff), static analysis, architecture tests, type/nullness checks, unit tests —
  whatever the project's gate runs (for Java see `build-maven-commands` / `build-maven-quality`).
- Run the formatter and the gate locally before pushing; don't rely on CI to find a formatting miss.
- **Never relax a gate to make a check pass.** Fix the code, or scope the test correctly. A loosened
  gate is a silent regression for every future change.

## Review focus

Because the build enforces the mechanical rules, review attention goes to what a machine can't check:
correctness of the logic, architecture integrity (layering/boundaries), test quality (does it pin the
behaviour?), and whether the public surface is documented where the convention requires it.

## Commits

- [Conventional Commits](https://www.conventionalcommits.org/) — see `proc-conventional-commits`.
- Fix review issues with new commits; don't rewrite already-reviewed history mid-review.
