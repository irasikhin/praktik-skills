---
name: praktik-index
description: >
  Umbrella index of the praktik skill library, organized by axis. Use at the start of work in any project
  that adopts praktik to see which skills apply and which to consult. Axes compose: always-on process
  (proc-*) and working methods (flow-*) and tool how-tos (tool-*); plus per-stack — language (lang-*),
  build tool (build-*), architecture (arch-*), data (data-*), framework (framework-*), CI host (ci-*).
metadata: { axis: index, origin: "praktik" }
---

# praktik — skill library index

Portable personal skills distributed to every AI coding agent and bootstrapped into
projects (vendored per-project via the `praktik` CLI). Pick the subset a project needs; the rest stay
dormant (the agent activates by `description`). Skills are flat dirs named by **axis prefix** — adding
anything is additive.

## Always-on (any project, any language)

- **proc-*** — process: `proc-conventional-commits`, `proc-branch-pr-workflow`, `proc-renovate-policy`,
  `proc-doc-as-code`, `proc-security-posture`, `proc-repo-hygiene`, `proc-test-coverage`
  (aim ~100%, exclude glue explicitly, ratchet the floor), `proc-skill-single-source`
  (skill ↔ CLAUDE.md boundary — never state a convention twice), `proc-skill-maintenance`
  (keep skills current — fix the source when one is stale).
- **flow-*** — working methods: `flow-autonomous-step` (step-by-step mode), `flow-root-cause`
  (cause over workaround), `flow-incremental-pr` (worktrees + PR + narrow add), `flow-declarative-first`,
  `flow-agent-swarm` (orchestrator working method for multi-agent work).
- **tool-*** — tool how-tos: `tool-secrets-no-eyes` (no plaintext creds in context), `tool-sops`.

## Per-stack (pick what matches the project)

- **Language** `lang-<lang>-*`:
  - Java: `lang-java-{naming,code-shape,error-handling,logging,nullness,javadoc,testing}`
  - Go: `lang-go-{style,error-handling,testing}`
  - Rust: `lang-rust-{style,error-handling,testing}`
  - Python: `lang-python-style`, `lang-python-testing`
  - Shell: `lang-shell-portable` (portable bash, never zsh)
  - SQL: `lang-sql-format`
- **Build tool** `build-<tool>-*`:
  - Maven: `build-maven-{commands,quality,lombok}`
  - Go: `build-go-tooling` (gofmt + golangci-lint + go test -race)
  - Cargo: `build-cargo-tooling` (cargo fmt + clippy -D warnings + test; edition/MSRV; rustls+ring cross-compile)
  - Python: `build-python-tooling` (uv + ruff + mypy + pytest)
- **Architecture** (pick what matches):
  - `arch-hexagonal` (Java service; `<root-package>` parametrized; framework wiring delegated)
  - `arch-go-cli` (Go CLI: thin `main` + testable `Run` seam)
  - `arch-rust-cli` (Rust CLI: thin binary crate + core lib; clap derive; var precedence; lazy init)
- **Data** `data-jooq-liquibase`, `data-liquibase-changelog`.
- **Framework** (Java, pick one or none): `framework-micronaut`, `framework-spring`.
- **CI host** (pick one): `ci-github-release`, `ci-github-binary-release` (multi-target Go/Rust binary
  matrix), `ci-gitlab-release`, `ci-forgejo-release` (also Codeberg),
  `ci-jenkins` (Jenkins-on-k8s: JCasC controller + org-folder/multibranch job-DSL + agent pods).

## How a project selects its subset

`praktik init <axis|glob|name>...` (or `praktik add` against an existing manifest) vendors the chosen
subset into a project; globally, every agent activates the right skill by its `description`.
Project-specific deviations live in the project's own `CLAUDE.md` overrides section — never by editing a
vendored skill. CI/registry specifics (`<root-package>`, `<registry>`, `<org>`, `<gitops_repo>`) are
placeholders the consuming project fills in. The skill ↔ CLAUDE.md boundary (so a convention is never
stated twice) is itself a skill: `proc-skill-single-source`.
