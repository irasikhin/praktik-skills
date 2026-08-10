---
name: ci-jenkins
description: >
  Jenkins-on-Kubernetes CI + release pipeline with the controller declared entirely as code (JCasC).
  Use when standing up a Jenkins controller, adding a Jenkinsfile, wiring org-folder / multibranch job
  discovery, or debugging a red agent pod. Pattern: a memory-bounded controller that builds nothing
  in-process (numExecutors 0), ephemeral agent pods in a separate <agents-ns> namespace under a
  ResourceQuota, JCasC owning securityRealm / authorization / kubernetes-cloud / job-DSL, credentials as
  labeled k8s Secrets (never inlined in JCasC), a declarative pipeline with one agent pod per lane, and an
  optional release lane that buildx/kaniko-pushes to <registry>/<org>/<repo> and bumps <gitops_repo>.
metadata: { axis: ci, host: jenkins, origin: "Jenkins-on-k8s reference controller" }
---

# Jenkins on Kubernetes — CI & release

**The controller is code, and it builds nothing itself.** Everything — security, authorization, the
Kubernetes cloud, the Forgejo/GitHub server, and the job tree — is declared via **Configuration as Code
(JCasC)**; the controller runs `numExecutors: 0` so every build runs in an **ephemeral agent pod** in a
separate namespace. Registry, org and the optional GitOps repo are **parameters** (`<registry>`, `<org>`,
`<repo>`, `<gitops_repo>`, `<agents-ns>`), never hard-coded. Pairs with `flow-declarative-first` (no click-config — the UI is
read-only); the chart itself is deployed GitOps-style.

## The controller (JCasC)

- **Deploy the official Helm chart** with a local `helm-values.yaml`; pin the chart, let its `appVersion`
  carry the Jenkins version (don't pin the image tag separately). All config lives under
  `controller.JCasC` — never configure through the UI (a `systemMessage` should say so).
- **Memory is bounded hard** (a JVM controller is heavy): a cgroup `limits.memory`, heap set to ~55% of
  it (`-XX:MaxRAMPercentage=55`) so GC reclaims before the OOM-kill, and `numExecutors: 0`.
- **securityRealm** — OIDC against the IdP (`oic-auth`: `wellKnownOpenIDConfigurationUrl`,
  `userNameField`/`groupsFieldName` as claim fields) with a break-glass `escapeHatch` local admin for
  when the IdP is down. **authorizationStrategy** — `globalMatrix`: admins by identity/group, everyone
  else `Overall/Read`. `authenticated` is a *group* SID, not a user.
- **Pin plugins, don't chase latest** (`installLatestPlugins: false`) — reproducible, and avoids
  transitive dep skew. On a constrained network point `JENKINS_UC_DOWNLOAD` at a reachable mirror.
- **PodSecurity**: the controller ns is `restricted`, so add the `runAsNonRoot` / drop-`ALL` / seccomp
  bits the chart omits (to the controller *and* the config-reload sidecar).

## Jobs as code (JobDSL)

Declare the job tree in a JCasC `configScripts` job-DSL block — reproducible, no seed job to babysit.
Two shapes, mixed as a **hybrid**:

- **Auto-discovery** — `organizationFolder('<owner>')` scans every repo of an org and builds any with a
  `Jenkinsfile`. Zero upkeep, but flat and undescribed. Scope it with a **repo-name filter** trait so it
  doesn't swallow repos owned by explicit jobs elsewhere.
- **Explicit** — `folder('a/b') { description(...) }` + `multibranchPipelineJob('a/b/<repo>') {
  description(...); branchSources { ... gitea/github source ... }; factory {
  workflowBranchProjectFactory { scriptPath('Jenkinsfile') } } }`. Full control of the tree and a
  human-readable `description()` on every folder and job.

Create parent folders **before** their children (top-down). Verify exact trait DSL against
`<jenkins>/plugin/job-dsl/api-viewer` — it's plugin-version-specific.

**A multibranch job is one job per branch/PR, not per repo** (the `Jenkinsfile` is versioned per branch,
so each branch is its own job with its own history/health). Control the sprawl, don't fight it:

- **Discovery + build strategy are different knobs.** Discovery decides which branches *become* jobs;
  the build strategy (`basic-branch-build-strategies`) decides which auto-*build*. Keep the primary
  branch under a name filter and route feature work through **pull-request discovery** so it lands in the
  PR tab, not the branch list. A bare feature-branch push with no PR then spawns nothing.
- **Prune old jobs.** Set `orphanedItemStrategy { discardOldItems { daysToKeep(N); numToKeep(M) } }` —
  the default keeps orphans forever. A merged/closed PR or deleted branch then disappears after the grace
  period (branch hygiene — delete merged branches — is what triggers it).

## Pipeline shape (the Jenkinsfile)

Declarative `pipeline`, **one agent pod per lane** so each lane gets exactly the tools it needs:

```groovy
stage('<lane>') {
  agent { kubernetes { yaml '''
    apiVersion: v1
    kind: Pod
    metadata: { namespace: <agents-ns>, labels: { jenkins-agent: <label> } }
    spec:
      containers:
        - name: <name>
          image: <toolchain-image>
          command: ["sleep"]; args: ["infinity"]
          resources: { requests: {cpu: "200m", memory: "256Mi"}, limits: {memory: "1Gi"} }
  ''' } }
  steps { container('<name>') { sh '...' } }   // steps run INSIDE the named container
}
```

- `options { timeout(...); disableConcurrentBuilds() }` on the pipeline.
- Gate lanes by trigger with `when { ... triggeredBy 'TimerTrigger' | changeRequest() ... }`.
- Set `currentBuild.description = '...'` per lane so a run's purpose is legible in the UI, not just its
  stage name (`proc-doc-as-code`).
- Downgrade *transient* infra failures (registry/CDN blips) to a SKIP; a real finding must still fail.

## Building & pushing images

- Prefer **kaniko** (no daemon) for image builds; use **rootless DinD** only when the build needs a real
  docker socket (e.g. Testcontainers). Both need the agent ns at PodSecurity `baseline`/privileged, not
  `restricted` — keep agents in `<agents-ns>`, separate from the `restricted` controller ns.
- The kaniko/DinD lane pushes to `<registry>/<org>/<repo>` using a **dockerconfigjson Secret that lives
  in `<agents-ns>`** (a pod only mounts Secrets from its own namespace — a common red-pod cause).

## Release lane (when the repo ships an image)

On the default branch: compute the next semver from Conventional Commits since the last `v*` tag
(`proc-conventional-commits`), build+push `:vX.Y.Z` (+`:latest`), tag + create a release via the forge
API, then — if `<gitops_repo>` is set — bump the image tag in the app's kustomization and push, so
ArgoCD/Flux rolls it out. If `<gitops_repo>` is blank, skip the bump.

## Out-of-cluster hosts (SSH-launcher lanes)

To reconcile a host that isn't in the cluster (e.g. a standalone VM or the k8s node itself), a lane runs a tiny
launcher pod that mounts an SSH key Secret (in `<agents-ns>`) and `ssh`es out to run the real work on the
target. Gate it to cron/manual so it doesn't fire on every PR.

## Credentials & secrets

Credentials are **not** in JCasC. Label k8s Secrets so the `kubernetes-credentials-provider` plugin
auto-imports them as Jenkins credentials referenced by `credentialsId`. No secret value is ever rendered
into git; sops-encrypt the Secret manifests and handle every value no-eyes
(`tool-secrets-no-eyes`). Commit + push + PR as the CI/agent identity, never a human's.
