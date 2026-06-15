#!/usr/bin/env bash
# PostToolUse hook — silently runs commit-done if any new DONE Issue has no commit
set -euo pipefail
GIT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
PROGRESS="$GIT_ROOT/.claude/progress.md"
[[ ! -f "$PROGRESS" ]] && exit 0
# Only act if there are uncommitted DONE issues — check quietly
bash "$(dirname "$0")/commit-done-issues.sh" --dry-run 2>/dev/null \
  | grep -q "^─── ISSUE-" && \
  bash "$(dirname "$0")/commit-done-issues.sh" 2>/dev/null || true
