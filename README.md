# praktik-skills

[![validate](https://github.com/irasikhin/praktik-skills/actions/workflows/validate.yml/badge.svg?branch=main)](https://github.com/irasikhin/praktik-skills/actions/workflows/validate.yml?query=branch%3Amain)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Portable, framework-agnostic **coding conventions as agent skills**. One git repo, edited per-skill,
distributed to every AI coding agent you use (Claude Code, Codex, opencode, pi, Cursor, …) and
bootstrapped into projects. Conventions originated in real reference projects (Java/Micronaut, Go and
Rust CLIs, Python operators) and were generalized here so any project — any language, build tool,
framework, or CI host — can adopt them.

**This repo is the single source of truth** — projects vendor copies, they never fork the rules.

📖 **People:** browse every skill in [HANDBOOK.md](HANDBOOK.md) — a plain-Markdown index grouped by axis,
generated from the skills themselves (`praktik handbook`), so it can't drift. Agents discover the
same skills by their `description`.

## Skills compose along axes

Skills are flat directories named by **axis prefix**, so adding a language / build tool / framework /
CI host is purely additive (drop in new `prefix-*` skills):

| Axis | Prefix | Examples | Extend with |
|---|---|---|---|
| Process (every project) | `proc-` | conventional-commits, branch-pr-workflow, doc-as-code, security-posture, repo-hygiene, renovate-policy, test-coverage, skill-single-source, skill-maintenance | — |
| Working methods | `flow-` | autonomous-step, root-cause, incremental-pr, declarative-first, agent-swarm | any method |
| Tool how-tos | `tool-` | secrets-no-eyes, sops | git, docker, kubectl, … |
| Language | `lang-<lang>-` | `lang-java-*` (naming…testing), `lang-go-*`, `lang-rust-*`, `lang-python-*`, `lang-shell-portable`, `lang-sql-format` | `lang-ruby-*` |
| Build tool | `build-<tool>-` | `build-maven-*` (commands, quality, lombok), `build-go-tooling`, `build-cargo-tooling`, `build-python-tooling` (uv/ruff/mypy/pytest) | `build-gradle-*` |
| Architecture | `arch-` | `arch-hexagonal` (Java), `arch-go-cli`, `arch-rust-cli` | `arch-layered-*` |
| Data stack | `data-` | `data-jooq-liquibase`, `data-liquibase-changelog` | `data-jpa-flyway-*` |
| Framework | `framework-` | `framework-micronaut`, `framework-spring` (plain = none) | `framework-quarkus` |
| CI host | `ci-<host>-` | `ci-github-release`, `ci-github-binary-release`, `ci-gitlab-release`, `ci-forgejo-release` (also Codeberg), `ci-jenkins` | `ci-buildkite-*` |

`praktik-index` is the umbrella map. Nothing is hard-coded to a company or registry — `<root-package>`,
`<registry>`, `<org>`, `<gitops_repo>` are placeholders the consuming project fills in.

## Install & use — the `praktik` CLI

Distribution and vendoring are owned by [`praktik`](https://github.com/irasikhin/praktik), a
self-contained CLI (declare sources in `praktik.toml`, vendor skills as real committed files, keep a
lock + a tool-managed skill list in `CLAUDE.md`):

```bash
# install the CLI
nix profile install github:irasikhin/praktik              # or:
go install github.com/irasikhin/praktik/cmd/praktik@latest

# inside a project: pin this repo as a source and vendor a subset
praktik init --source github.com/irasikhin/praktik-skills lang-go proc
praktik add build-go-tooling
praktik status && praktik sync

# globally (skills for every agent on this machine)
praktik -g init --source github.com/irasikhin/praktik-skills praktik-index proc flow
```

Project files (CI workflows, lombok.config, renovate.json, .gitignore) are not generated — the relevant
skill (`ci-*`, `build-maven-lombok`, `proc-renovate-policy`, `proc-repo-hygiene`) carries the pattern;
copy it and fill the `<registry>`/`<org>`/`<root-package>` placeholders.

## Editing a skill

First clone only: `scripts/install-hooks.sh` (points git at `scripts/git-hooks/` so commits auto-rebuild
the handbook; needs `praktik` on PATH).

1. Edit `skills/<name>/SKILL.md`. Keep the YAML frontmatter (`name`, `description`) valid.
2. Commit with a [Conventional Commit](https://www.conventionalcommits.org/) (we dogfood
   `proc-conventional-commits`). **`HANDBOOK.md` rebuilds itself** in the commit via the pre-commit hook —
   no manual step. (No hook installed? CI fails on a stale handbook; run `praktik handbook` and amend.)
3. In each project / on each workstation, `praktik update` to pull the change.

CI (`.github/workflows/validate.yml`) lints every `SKILL.md` frontmatter and gates that `HANDBOOK.md` is
in sync (`praktik validate` + `praktik handbook --check`).

## Releasing

Tag-driven: `scripts/release.sh` computes the next semver from Conventional Commits, updates
`CHANGELOG.md` + the version in `.claude-plugin/plugin.json`, commits and tags; `git push --follow-tags`
publishes a GitHub Release with a `skills.tar.gz` snapshot. Projects can pin a source `ref` to a tag.

## Origin & license

Conventions generalized from real reference projects. MIT-licensed; contributions welcome.
