---
name: ci-github-release
description: >
  GitHub Actions CI + automated semantic-release pipeline. Use when adding or editing .github/workflows,
  wiring a project's release on GitHub, or debugging a run. Pattern: actions/checkout, release.yml
  computes semver from Conventional Commits, docker buildx-pushes the image to <registry>/<org>/<repo>
  (GHCR by default), creates a git tag + GitHub Release, then optionally bumps the image tag in a GitOps
  repo (<gitops_repo>; blank = skip).
metadata: { axis: ci, host: github, origin: "praktik (GitHub Actions port of the forgejo pipeline)" }
---

# GitHub Actions CI & release

The GitHub realization of the CI/release axis (sibling of `ci-forgejo-release`). Registry, org and the
optional GitOps repo are **parameters** — fill them in per project. Create
`.github/workflows/release.yml` from the shape below.

## Runner conventions

- `runs-on: ubuntu-latest`. Use the marketplace actions: `actions/checkout@v4` (with
  `fetch-depth: 0` + tags for the changelog), `docker/setup-buildx-action`, `docker/login-action`,
  `docker/build-push-action`.
- Default registry is **GHCR** (`ghcr.io/<org>/<repo>`); login with `GITHUB_TOKEN` (`packages: write`).
  Override `<registry>` for another registry.

## release.yml — on push to main/master

1. **Gate** — run the CI build (for Java: `mvn -B -ntp -DskipITs -Djacoco.skip=true verify`).
2. **Compute next version** from Conventional Commits since the last `v*` tag (`proc-conventional-commits`).
3. **Build + push image** via `docker/build-push-action` to `<registry>/<org>/<repo>:vX.Y.Z` (+ `:latest`),
   `build-args: REVISION=${{ github.sha }}` and OCI labels.
4. **Tag + GitHub Release** — push the `vX.Y.Z` tag and create a Release with a generated changelog
   (`gh release create` or `softprops/action-gh-release`).
5. **Bump GitOps (optional)** — if `<gitops_repo>` is set, check it out with a deploy token / PAT, bump
   the image tag, commit, push (→ ArgoCD/Flux). If blank, skip.

## Secrets / permissions

`permissions: { contents: write, packages: write }`. `GITHUB_TOKEN` covers GHCR push + tag/release.
For a non-GHCR registry add `REGISTRY_USER`/`REGISTRY_TOKEN`; for the GitOps bump add a PAT/deploy key
scoped to `<gitops_repo>`. Conventional-Commits policy is shared with the forgejo pipeline
(`proc-conventional-commits`).
