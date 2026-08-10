#!/usr/bin/env bash
# One-time per clone: point git at the repo's versioned hooks (auto-rebuilds HANDBOOK.md on commit).
set -euo pipefail
root="$(git rev-parse --show-toplevel)"
chmod +x "$root"/scripts/git-hooks/* 2>/dev/null || true
git -C "$root" config core.hooksPath scripts/git-hooks
echo "git hooks enabled (core.hooksPath=scripts/git-hooks) — HANDBOOK.md now rebuilds on commit"
