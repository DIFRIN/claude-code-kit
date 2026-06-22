#!/usr/bin/env bash
# =============================================================================
# progress-status.sh — One-line project status (zero AI tokens)
#
# Usage: bash .claude/scripts/progress-status.sh
# Output: DONE:5 APPROVED:0 IN_REVIEW:1 IN_PROGRESS:0 CHANGES_REQUESTED:0 WAITING:12 BLOCKED:0
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROGRESS="$ROOT/workspace/progress.md"

for status in DONE APPROVED IN_REVIEW IN_PROGRESS CHANGES_REQUESTED WAITING BLOCKED; do
    count=$(grep -cP "^\| ISSUE-\d+ \| .* \| ${status} \|" "$PROGRESS" 2>/dev/null || :)
    printf "%s:%s " "$status" "${count:-0}"
done
echo
