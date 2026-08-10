---
name: proc-renovate-policy
description: >
  Dependency-update policy via Renovate for a project. Use when adding renovate.json, reviewing
  a dependency-bump PR, or deciding whether to take a major upgrade. Policy: latest stable only
  (ignoreUnstable), pinned ranges, weekly schedule, breaking majors deliberately held for a focused
  tested upgrade pass, and every bump must pass the green CI gate before merge.
metadata: { axis: proc, origin: "Java reference project (Renovate policy)" }
---

# Renovate dependency policy

Automated dependency updates via [Renovate](https://docs.renovatebot.com/). The bot opens PRs for
**stable** upgrades; the green-gated CI must pass before any bump merges. The `renovate.json` baseline is
below; the renovate runner workflow lives with the CI host skill (`ci-forgejo-release` / `ci-github-release`).

## renovate.json baseline

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended", ":dependencyDashboard", ":semanticCommits"],
  "ignoreUnstable": true,
  "rangeStrategy": "pin",
  "labels": ["dependencies"],
  "schedule": ["before 6am on monday"],
  "prConcurrentLimit": 5,
  "prHourlyLimit": 0,
  "packageRules": [ ... ]
}
```

- **`ignoreUnstable: true`** — pre-releases / RCs are never proposed.
- **`rangeStrategy: pin`** — exact versions, not ranges. Reproducible builds; upgrades are explicit PRs.
- **`:semanticCommits`** — Renovate writes Conventional Commit subjects (`proc-conventional-commits`).
- **Weekly** (`before 6am on monday`), max 5 concurrent PRs, no hourly cap.
- **Dependency Dashboard** on — one issue tracks the backlog.

## packageRules patterns

- **Group a coordinated family into one PR** when a platform BOM coordinates their versions
  (e.g. all `io.micronaut` modules → `groupName: "micronaut"`). One bump, one PR, one CI run.
- **Hold breaking majors** — disable major bumps for dependencies whose new major changes APIs/behaviour
  and needs a focused, tested upgrade pass (`matchUpdateTypes: ["major"], enabled: false`). Document
  *why* in the rule `description` and in an ADR.
- **Pin a tool at a known-good version** when a newer release breaks the build on the current toolchain
  (`matchPackageNames: [...], enabled: false`), with the reason in the `description`.

## Renovate runner

The renovate runner (`ci-forgejo-release` / `ci-github-release`): a docker-capable runner (`runs-on` label per host), weekly cron + `workflow_dispatch`, runs the official
`renovate/renovate` image against the host forge's API (e.g. for Gitea/Forgejo:
`RENOVATE_PLATFORM=gitea`, `RENOVATE_ENDPOINT=${GITHUB_SERVER_URL}/api/v1`,
`RENOVATE_AUTODISCOVER=false`). Needs the `RENOVATE_TOKEN` repo secret (read/write repo + PRs) for the
bot account.

## Local preview

Mirror the policy locally before/independently of the bot — e.g. for Maven:
`mvn versions:display-property-updates -DprocessDependencyManagement=true`. The held majors and the
local check share one policy so the two views agree.
