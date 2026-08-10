---
name: proc-conventional-commits
description: >
  Conventional Commits as the source of automated semantic versioning in a project. Use when
  writing a commit message, opening a PR, or wiring a release pipeline. Commit type is not cosmetic —
  the release workflow derives the next semver from it: feat=minor, fix/perf/refactor=patch,
  ! or BREAKING CHANGE=major, and build/chore/ci/docs/style/test=no release.
metadata: { axis: proc, origin: "Java reference project (commits/contributing)" }
---

# Conventional Commits

Every commit follows [Conventional Commits](https://www.conventionalcommits.org/). The type is **load
bearing**: the release pipeline (see the `ci-*` release skills) computes the next version from the
commit types since the last tag, so the wrong type ships the wrong version — or no release at all.

## Format

```
<type>(<optional scope>)<optional !>: <summary>

<optional body — the "why">

<optional footer, e.g. BREAKING CHANGE: …>
```

## Types → release bump

| Type | Bump | Use for |
|---|---|---|
| `feat` | **minor** | new user-visible behaviour |
| `fix` | **patch** | bug fix |
| `perf` | **patch** | performance improvement |
| `refactor` | **patch** | internal change, no behaviour change |
| `build` `chore` `ci` `docs` `style` `test` | **none** | no release |
| any type with `!` or a `BREAKING CHANGE:` footer | **major** | incompatible change |

A push containing only `chore:`/`ci:`/`docs:`/`test:` commits is a release no-op.

## Rules

- **Summary** ≤ ~50 chars, imperative mood, lower-case, no trailing period: `fix(import): handle missing file path`.
- **Scope** is optional and names the area (`feat(auth): …`). Keep it short and stable.
- **Body** explains *why*, not *what* (the diff already shows what). Wrap at ~72 chars.
- **Breaking change**: either `feat!: …` / `fix(api)!: …` or a footer `BREAKING CHANGE: <explanation>`.
- A CI `commitlint`-style check rejects non-conforming subjects — fix the message, don't bypass.
- One logical change per commit; don't bundle a refactor with a feature (the bump would be ambiguous).

## Examples

```
feat: add stale-order cleanup job
fix(import): handle missing file path
refactor: extract price formatter from renderer
docs: clarify documentation policy
feat!: rename discount to promotion
```
