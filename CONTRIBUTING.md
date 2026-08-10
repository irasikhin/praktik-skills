# Contributing to praktik-skills

Thanks for taking the time. This library follows a small set of conventions to
keep skills consistent and releases reliable; please skim before opening a PR.

## What a skill is

One directory under `skills/`, named `<axis>-<kebab-name>`, containing a single
`SKILL.md` with YAML frontmatter:

```markdown
---
name: <same-as-dirname>
description: >
  When to use this skill, written for an agent to match on (10–1024 chars).
metadata: { axis: <proc|flow|tool|lang|build|arch|data|framework|ci|index> }
---

# Title

The convention itself…
```

Rules of thumb:

* One convention per skill; cross-reference sibling skills instead of repeating them.
* Generalize: no company names, hosts, or registries — use `<registry>`, `<org>`,
  `<root-package>`, `<gitops_repo>` placeholders the consuming project fills in.
* The `description` is the activation trigger — write it as "Use when …".

## Local setup

```bash
# validation + handbook need the praktik CLI:
go install github.com/irasikhin/praktik/cmd/praktik@latest   # or: nix profile install github:irasikhin/praktik

bash scripts/install-hooks.sh   # once per clone: HANDBOOK.md auto-rebuild on commit

praktik validate                # frontmatter lint (the CI hard gate)
praktik handbook --check        # HANDBOOK.md in sync (the CI hard gate)
npx --yes markdownlint-cli2     # advisory
```

## Conventional Commits

Every commit **must** follow
[Conventional Commits 1.0.0](https://www.conventionalcommits.org/) — the
release script derives the changelog and the next semver from the messages.
`feat` = new skill or new rule (minor), `fix` = correcting a rule (patch),
`docs`/`chore`/`ci` = everything else. A `!`/`BREAKING CHANGE:` (removing or
renaming a skill) bumps minor while pre-1.0.

## Branch / PR workflow

1. Branch off `main`; one logical change per PR.
2. `praktik validate` + `praktik handbook --check` must pass.
3. CI runs the same gates on the PR.

## Releasing

```bash
./scripts/release.sh            # auto-detect bump from commit history
git push --follow-tags
```

The script updates `CHANGELOG.md` and the version in
`.claude-plugin/plugin.json`, commits `chore(release): vX.Y.Z`, and tags; the
`release` workflow verifies the tag, re-runs the gates, and publishes a GitHub
Release with a `praktik-skills-vX.Y.Z.tar.gz` snapshot. Projects can pin their
`[[source]]` `ref` to a tag.
