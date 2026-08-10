---
name: ci-gitlab-release
description: >
  GitLab CI/CD + automated semantic-release pipeline (gitlab.com or self-managed / CE). Use when adding
  or editing .gitlab-ci.yml, wiring a project's release on GitLab, or debugging a run. Pattern: a
  docker-enabled runner (dind service or mounted socket); .gitlab-ci.yml gates the build, computes
  semver from Conventional Commits, buildx-pushes the image to the GitLab Container Registry
  ($CI_REGISTRY_IMAGE), creates a git tag + a GitLab Release, then optionally bumps the image tag in a
  GitOps repo (<gitops_repo>; blank = skip). Job triggers are split by $CI_PIPELINE_SOURCE.
metadata: { axis: ci, host: gitlab, origin: "gitlab ci/cd release pipeline pattern" }
---

# GitLab CI & release

Releases are **fully automated** — no manual version bumps. The registry path is GitLab's built-in
`$CI_REGISTRY_IMAGE`; the optional GitOps repo is a **parameter** (`<gitops_repo>`), not hard-coded.
Create `.gitlab-ci.yml` from the shape below. Works the same on gitlab.com and a self-managed/CE
instance. Sibling of `ci-forgejo-release` / `ci-github-release` — same release shape, GitLab transport.

## Runner conventions

- **Docker daemon required** when the build/codegen or the image build needs one: add the
  `docker:dind` service (privileged runner) with `DOCKER_HOST=tcp://docker:2376` + TLS vars, **or** use
  a runner that mounts the host `/var/run/docker.sock` (drop the `services:`/`DOCKER_HOST` lines then).
- GitLab **auto-clones** the repo (no manual checkout). Set `GIT_DEPTH: "0"` so `git describe --tags`
  can see the last `v*` tag (the default clone is shallow).
- Install toolchains in `before_script` on a plain base image (e.g. `debian:bookworm`), or use a
  prebuilt image — mirror whatever the project's other CI host installs so the gate is byte-identical.
- Predefined vars do the wiring: `$CI_REGISTRY{,_IMAGE,_USER,_PASSWORD}`, `$CI_JOB_TOKEN`,
  `$CI_COMMIT_BRANCH`, `$CI_DEFAULT_BRANCH`, `$CI_API_V4_URL`, `$CI_PROJECT_{PATH,ID,URL}`,
  `$CI_SERVER_HOST`, `$CI_COMMIT_SHA`.

## Pipeline triggers — split by `$CI_PIPELINE_SOURCE`

Make the rules mutually exclusive so a scheduled pipeline doesn't re-run the release:

- **gate** — `merge_request_event`, or `push` on the default branch.
- **release** — `push` on the default branch only.
- **renovate / maintenance** — `schedule` only (create a weekly Pipeline Schedule in the UI).

## `.gitlab-ci.yml` — release job (default branch)

1. **Gate** — run the CI build (for Java: `mvn -B -ntp -DskipITs -Djacoco.skip=true verify`; ITs/coverage
   gated where ITs run — `build-maven-commands`).
2. **Compute next version** from Conventional Commits since the last `v*` tag (`proc-conventional-commits`).
3. **Build + push image** — `docker buildx build --push` to `$CI_REGISTRY_IMAGE:vX.Y.Z` (+ `:latest`),
   `--build-arg REVISION=$CI_COMMIT_SHA` and OCI labels. Log in with `$CI_REGISTRY_USER` / `$CI_JOB_TOKEN`
   for the project's own registry.
4. **Tag + release** — push an annotated `vX.Y.Z` tag (`https://oauth2:$RELEASE_TOKEN@$CI_SERVER_HOST/...`)
   and create a Release via `POST $CI_API_V4_URL/projects/$CI_PROJECT_ID/releases` (`PRIVATE-TOKEN`).
5. **Bump GitOps (optional)** — if `<gitops_repo>` is set, clone it, `sed` the image tag in the app's
   kustomization (`newTag:`), commit, push (→ Argo CD / Flux rolls out). If blank, skip.

A push with only `chore:`/`ci:`/`docs:`/`test:` commits computes no bump → no tag, no image (no-op).

## Variables (operator-set, Settings → CI/CD → Variables)

Until set, the release job logs a warning and **skips** publishing (graceful degradation):

- `RELEASE_TOKEN` — Project/Group Access Token, scopes `api` + `write_repository` (+ registry if the
  image isn't pushed with `$CI_JOB_TOKEN`). Pushes the tag and creates the Release.
- `GITOPS_TOKEN` + `GITOPS_REPO` + `GITOPS_FILE` — write token, repo path, and the kustomization path
  for the image-tag bump.
- `RENOVATE_TOKEN` — for the scheduled renovate job (`proc-renovate-policy`): the official
  `renovate/renovate` image with `RENOVATE_PLATFORM=gitlab`, `RENOVATE_ENDPOINT=$CI_API_V4_URL`.
