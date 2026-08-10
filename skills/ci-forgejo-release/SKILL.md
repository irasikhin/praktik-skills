---
name: ci-forgejo-release
description: >
  Forgejo Actions CI + automated semantic-release pipeline (also covers Codeberg, which runs Forgejo
  Actions). Use when adding or editing .forgejo/workflows, wiring a project's release, or debugging a
  run. Pattern: docker runner, manual git checkout (no actions/checkout), release.yml computes semver
  from Conventional Commits, buildx-pushes the image to <registry>/<org>/<repo>, tags + creates a
  release, then optionally bumps the image tag in a GitOps repo (<gitops_repo>; blank = skip).
metadata: { axis: ci, host: forgejo, origin: "Forgejo release pipeline (Java reference project)" }
---

# Forgejo (and Codeberg) CI & release

Releases are **fully automated** — no manual version bumps. Registry, org and the optional GitOps repo
are **parameters** (`<registry>`, `<org>`, `<gitops_repo>`), not hard-coded — fill them in per project.
Create `.forgejo/workflows/release.yml` from the shape below. **Codeberg** runs the same Forgejo
Actions — this skill applies there too.

## Runner conventions

- `runs-on: docker-bookworm` (or your runner label) — a Debian runner with a host docker socket; tools
  (`apt-get install`) are installed in the step, no `container:` block.
- **Manual checkout** — this runner does **not** use `actions/checkout`:
  ```bash
  git init -q .; git remote add origin "${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}.git"
  git -c http.extraHeader="Authorization: token ${GH_TOKEN}" fetch --tags --force origin
  git -c http.extraHeader="Authorization: token ${GH_TOKEN}" fetch origin "${GITHUB_SHA}"
  git checkout -q --detach FETCH_HEAD
  ```
- `defaults.run.shell: bash`.

## release.yml — on push to main/master

1. **Gate** — run the CI build (for Java: `mvn -B -ntp -DskipITs -Djacoco.skip=true verify`; ITs/coverage
   gated where ITs run — `build-maven-commands`).
2. **Compute next version** from Conventional Commits since the last `v*` tag (`proc-conventional-commits`).
3. **Build + push image** — `docker buildx build --push` to `<registry>/<org>/<repo>:vX.Y.Z` (+ `:latest`),
   `--build-arg REVISION=${GITHUB_SHA}` and OCI labels.
4. **Tag + release** — annotated `vX.Y.Z` tag + a release via the Forgejo API with a generated changelog.
5. **Bump GitOps (optional)** — if `<gitops_repo>` is set, clone it, `sed` the image tag in the app's
   kustomization, commit, push (→ ArgoCD/Flux rolls out). If blank, skip.

## Secrets (operator-set repo Actions secrets)

Until set, the job runs green and **skips** publishing (graceful degradation): `REGISTRY_USER` /
`REGISTRY_TOKEN` (packages:write on `<org>/<repo>`), `GITOPS_TOKEN` (write to `<gitops_repo>`),
`RENOVATE_TOKEN` (for the renovate runner — `proc-renovate-policy`).
