---
name: proc-repo-hygiene
description: >
  Repository hygiene for a project: what stays out of git and out of the Docker build context.
  Use when adding .gitignore / .dockerignore, or when a generated artifact, secret, or IDE file is
  about to be committed. Rules: no build output, no generated sources, no secrets, no IDE/OS cruft in
  git; keep the Docker build context tiny — only what the image actually copies.
metadata: { axis: proc, origin: "Java reference project (repo hygiene)" }
---

# Repository hygiene

## Never in git

- **Build output / generated artifacts** — `target/`, `build/`, `*.class`, `*.jar`, generated sources.
  The source of truth is the input (changelog, schema, template), not the generated output; regenerate it.
- **Secrets** — `.env`, `.env.local`, `*.pem`, key material, tokens. Encrypted-at-rest only
  (`proc-security-posture`). A secret committed once is compromised even after removal.
- **IDE / OS cruft** — `.idea/`, `*.iml`, `.vscode/`, `.project`, `.classpath`, `.settings/`, `.DS_Store`.
- **Logs / local reports** — `*.log`, `/reports/`, `/site/`, crash dumps (`hs_err_pid*`, `replay_pid*`).
- **Agent session state** — `.claude/projects/`, `.claude/todos/`, `.claude/worktrees/`.

Codify these patterns in the project's own `.gitignore` / `.dockerignore` (add the Java/Maven build noise above when relevant).

## Tiny Docker build context (`.dockerignore`)

The build context should contain **only what the Dockerfile actually copies**. Exclude everything heavy:

- `.git`, `.github`, `.idea`, `.vscode`, `.claude`, `docs`, `deploy`, `**/*.md`, source (`**/src`).
- Build noise that the image never needs: `*-sources.jar`, `*-javadoc.jar`, `**/target/classes`,
  `**/target/test-classes`, `**/target/generated-*`, `surefire-reports`, `failsafe-reports`,
  `jacoco*`, `spotless*`, `**/target/site`.
- **But keep** the specific artifacts the image copies (e.g. a module's `target` that bundles generated
  types into the app jar, and the thin app jar + `lib/`). Comment *why* each kept-but-unusual path stays.

A smaller context = faster builds and no accidental secret/source leak into image layers.
