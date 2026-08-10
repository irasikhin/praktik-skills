---
name: proc-skill-single-source
description: >
  The contract between vendored praktik skills and a repo's own docs (CLAUDE.md / AGENTS.md), so a
  convention is never stated twice. Use when adopting praktik into a repo, vendoring/updating a skill, or
  writing CLAUDE.md. A generalizable rule lives in exactly one place — its skill; local docs hold only the
  delta (which skills are active, placeholder fills, justified deviations, repo-only runbooks/why). Never
  restate a skill's rule in local docs (link it) and never edit a vendored SKILL.md to fit a repo
  (override in CLAUDE.md instead). Two slightly-different copies confuse an agent more than none.
metadata: { axis: proc, origin: "praktik adoption — skill vs local-docs boundary" }
---

# Skills are the source of truth; local docs hold only the delta

When a repo adopts praktik, the same convention can end up in two places: the vendored `SKILL.md` and the
repo's `CLAUDE.md`/`AGENTS.md` prose — especially when a skill was *extracted from* that repo. Two copies
drift. This skill is the boundary that prevents it. Pairs with `proc-doc-as-code` (code is primary docs)
and the override rule in `praktik-index`.

## The contract

- A **generalizable rule lives in exactly one place — its skill.** Vendored skills own the portable
  conventions; editing a rule happens **once** in praktik and syncs to every repo via `praktik update`.
- **Local docs never restate a skill's rule.** They link to it and add only what the skill can't know.
- **A conflict is worse than a gap.** Two sources giving slightly different versions of a rule confuse an
  agent more than no skill at all. Always exactly one authoritative statement.

## CLAUDE.md in three zones

Structure every adopting repo's `CLAUDE.md` so each line has an unambiguous home:

```markdown
## Skills (authoritative — vendored from praktik)
<!-- praktik:skills BEGIN -->
lang-go-style, build-go-tooling, arch-go-cli, proc-conventional-commits, …
<!-- praktik:skills END -->
These own the generalizable rules. Do NOT restate them below — link instead.

## This repo: parameters & deviations
- <ns> = `myorg`; <registry> = `git.example.com/org`; deploy host = `…`
- Deviation from `proc-renovate-policy`: <what deviates from the skill> because <why>.

## Repo-only knowledge (not owned by any skill)
- Bootstrap / DR runbooks, the "why" behind a decision, cross-tool procedures.
```

1. **Skills manifest** — which praktik skills are active here (what's already covered). Keep it in a managed
   block (the `praktik:skills` markers) so the list can be regenerated, not hand-drifted.
2. **Parameters & deviations** — fills for a skill's placeholders (`<ns>`, `<registry>`, IPs) and
   **explicit, justified** overrides ("we deviate from skill X because …").
3. **Repo-only knowledge** — runbooks, bootstrap/DR, the "why", cross-tool procedures no skill owns.

## When extracting or vendoring a skill

- **Direction of truth:** once a convention is captured in a skill, **delete the prose** from local docs
  and replace it with a pointer to the skill. The skill now owns it.
- **Detect duplication on every `praktik add`/`update`:** scan local docs for any block that states a
  rule the just-vendored skill already owns; collapse that block to a one-line pointer. A CI check can warn
  when a vendored skill's topic reappears as a prose heading outside the managed block.

## Overrides, never edits

- **Never edit a vendored `SKILL.md` inside a repo** to fit local needs — `praktik update` overwrites
  vendored copies, so the edit is lost and silently diverges from praktik. Put the local need in CLAUDE.md
  zone 2 as a stated deviation. If the change is generalizable, make it upstream in praktik instead.
