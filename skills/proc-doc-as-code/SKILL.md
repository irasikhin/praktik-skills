---
name: proc-doc-as-code
description: >
  Documentation policy for a project: code is the primary documentation, prose is justified only
  when it answers a question the code cannot (a decision's why, a cross-tool procedure, bootstrap/DR
  knowledge) and must be verifiable. Use when adding/editing docs, writing an ADR, or tempted to write
  a descriptive document that mirrors the code. Decisions go in ADRs; usage in README + usage.md; the
  "why" in inline comments. Link, don't duplicate.
metadata: { axis: proc, origin: "Java reference project (doc-as-code)" }
---

# Doc-as-code

**Code, manifests, pipelines and tests are the primary documentation.** A prose document is justified
only when it answers a question the code cannot, and only when it is **verifiable** (exercised by CI, a
test, or a drill). Descriptive docs that mirror the code are forbidden — they drift and become a false
second source of truth.

## When prose is justified

- **Why** a decision was made → an ADR.
- A cross-tool **procedure** that spans systems → keep it executable where possible.
- **Bootstrap / disaster-recovery** knowledge not derivable from the repo.

Operational procedures (restore runbooks, etc.) are written as **executable code with a self-verifying
drill**, not standalone prose — a test/drill that fails when the procedure rots, not a markdown file
that silently lies.

## The document set

| Doc | Holds | Rule |
|---|---|---|
| ADRs (`docs/adr/`) | the **decisions** and their *why* | the only place decisions are recorded |
| `README.md` | what it is + how to run, top-level index | thin; links to the rest |
| `docs/usage.md` | what it does / how to operate | user/operator facing |
| code conventions (e.g. `CONVENTIONS.md`) | naming, errors, logging, … | the rulebook; mostly build-enforced |
| `ARCHITECTURE.md` | patterns and the *why* behind them | the pattern catalogue, not a tutorial |
| inline comments | intent — the "why", in English | explain non-obvious decisions, match surrounding style |

## Single source of truth — link, don't duplicate

- A fact lives in exactly one place; everywhere else **links** to it. (E.g. the full env-var reference
  is one ADR table; other docs link to it rather than restating — restated tables drift.)
- The build command list, the config reference, the security posture each have one canonical home.
- An index/agent file (`CLAUDE.md` / `AGENTS.md`) is a **thin index** that points at the substance —
  it does not re-host it.

## ADRs

One decision per record under `docs/adr/`, numbered, with a short status (Proposed / Accepted /
Superseded). Capture context, the decision, and the consequences. A template lives at
`docs/adr/0000-template.md`. Superseding a decision adds a new ADR that links the old one — never edit
history in place.
