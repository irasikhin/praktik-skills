---
name: proc-skill-maintenance
description: >
  Skills are living artifacts — keep them current instead of working around a stale one. Use when the
  user asks you to update or fix a skill, or when work reveals a vendored convention is outdated, wrong,
  renamed, or missing a pattern worth capturing. Fix the OWNING skill upstream in the praktik library
  (never the vendored copy in a repo), land it as its own change, regenerate the index, and collapse any
  now-duplicated prose in local docs. A skill that lies silently misleads every agent that reads it, so a
  wrong skill is worse than no skill.
metadata: { axis: proc, origin: "operator working agreement" }
---

# Keep skills current — update the source, don't route around it

A vendored skill is read by **every** agent in **every** repo that adopts it. When it drifts from
reality — a tool got renamed, a rule changed, a better pattern emerged — it doesn't just go unused, it
actively steers agents wrong. So treat skills as living: when they're stale, **update them**, don't
paste a correction into the current task and move on. Pairs with `proc-skill-single-source` (where a rule
lives) and `flow-root-cause` (a recurring "the skill was wrong" is itself the signal to fix the source).

## The trigger

Update a skill when **either** holds:

1. **The user asks** — explicitly ("update the X skill", "that skill is out of date"), or implicitly by
   correcting a rule the skill owns.
2. **It's clear from context** — while doing the actual work you find a skill's claim is false now: a
   renamed/removed command, a superseded tool, a fact that no longer matches the code, or a repeated
   pattern the skill *should* capture but doesn't.

Don't wait for a dedicated "docs task". The moment you rely on a skill and notice it's wrong is the
cheapest moment to fix it — you already have the context.

## The obligation

- **Edit the source, in the praktik library** — `skills/<name>/SKILL.md`. **Never edit the vendored copy**
  under a repo's `.claude/skills/` (it's overwritten on the next `praktik update` and silently diverges) —
  this is the rule `proc-skill-single-source` owns.
- **Land it as its own change** — a Conventional Commit (`fix(skills): …` for a correction,
  `feat(skills): …` for new material) on a feature branch, PR into the library (`proc-branch-pr-workflow`,
  `proc-conventional-commits`). Don't smuggle a skill edit inside an unrelated PR.
- **Regenerate the derived index** (e.g. a HANDBOOK) and let the library's validation gate pass; the
  index is generated from frontmatter, never hand-edited.
- **Re-sync consumers** — `praktik update`/`sync` in the repos that vendor it, so the fix propagates.

## Scope discipline

- **Only generalizable changes belong in the skill.** A fact true only for one repo/cluster stays in
  that repo's `CLAUDE.md` (its parameters/deviations zone), not in the skill (`proc-skill-single-source`).
  Fixing a skill is not license to fold repo-specifics into it.
- **After updating a skill, de-duplicate local docs** — if a repo's `CLAUDE.md` restated the rule you
  just changed, collapse that prose to a one-line pointer so the two can't drift again.
- **Correct, don't just append.** If a rule changed, rewrite it; leaving the old statement beside the new
  one recreates the "two slightly-different copies" problem the whole discipline exists to prevent.
