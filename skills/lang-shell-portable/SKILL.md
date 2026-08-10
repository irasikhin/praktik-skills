---
name: lang-shell-portable
description: >
  Portable shell-script conventions for a project. Use when writing or reviewing a committed shell script,
  or a shell one-liner run through a tool whose ambient shell is zsh. Every committed script gets an
  explicit shebang (`#!/usr/bin/env bash`, never zsh — zsh is an interactive shell, not a script
  interpreter) and `set -euo pipefail`; declare the target (bash vs POSIX sh) and avoid bash-isms when the
  target is sh; wrap array/`[[`/process-substitution one-liners in `bash -c` rather than trusting the
  ambient shell; escalate to Python once logic outgrows simple piping. Pairs with lang-python-style.
metadata: { axis: lang-shell, origin: "shell portability conventions (never zsh)" }
---

# Portable shell scripts (bash, never zsh)

Shell scripts run in places the author's login shell never sees — CI runners, app containers,
`ssh … bash -s` targets. Write for those, not for the interactive prompt.

## Explicit shebang; zsh is never a script interpreter

- **Every committed script starts with an explicit shebang** — `#!/usr/bin/env bash` for shell, or
  `#!/usr/bin/env python3` for Python. No relying on the caller's shell.
- **zsh is an interactive login shell, not a script interpreter.** CI runners, containers and remote
  `ssh … bash -s` targets ship **bash/sh only**. A zsh-only script — or, just as often, a bash-ism
  (`declare -A`, `${arr[k]}`, `[[ … ]]`) evaluated by an *ambient* zsh — dies with `bad substitution`-class
  errors. zsh never appears in a shebang here.

## Strict mode

- `set -euo pipefail` at the top of every bash script: fail on error, on unset variable, and on any
  failure in a pipeline. A script that silently continues past a failed step is a latent corruption.

## Know the target shell

- **State the contract.** If the script must run where only `sh`/dash exists (POSIX), avoid bash-isms:
  no `[[ … ]]` (use `[ … ]`), no arrays, no `${arr[k]}`, no process substitution `<(…)`.
- If bash is guaranteed at the target, bash-isms are fine — but the shebang is still
  `#!/usr/bin/env bash`, never `sh`, so the right interpreter is used regardless of how it's invoked.

## Ambient-shell trap (tool one-liners)

- When you run a one-liner through a tool/wrapper whose **default shell is zsh**, anything using shell
  arrays, `[[ … ]]`, or process substitution must be wrapped: `bash -c '…'`. Don't trust the ambient
  interpreter to be bash — make it explicit.

## Escalate to Python when logic grows

- Shell is for **simple piping and glue.** Once a script grows branching, data structures, JSON/YAML
  parsing, or real error handling, **rewrite it in Python** (`lang-python-style`, `lang-python-testing`).
- Prefer a **native library over shelling out** (e.g. a KeePass library over `keepassxc-cli`, a YAML lib
  over `yq` in a loop) — fewer subprocesses, real errors, testable in-process.

## Secrets in scripts

- **No `set -x` / `bash -x`** around credential handling — it echoes the value. No `echo "$secret"`, no
  `curl -v` on a credentialed request. Pass secrets via pipes / file descriptors / here-docs to the sink;
  use `trap`-shredded `/dev/shm` temp files for anything that must hit disk. Full discipline:
  `tool-secrets-no-eyes`.

## Optional gate

- Run **shellcheck** in CI. The bar for a committed script: explicit shebang + `set -euo pipefail` +
  shellcheck-clean. (Wire it like any other lint — see the build/CI skills for the project's host.)
