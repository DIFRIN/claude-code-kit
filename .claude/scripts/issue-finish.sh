#!/usr/bin/env bash
# =============================================================================
# issue-finish.sh — Move Issue IN_PROGRESS → IN_REVIEW
#
# Usage: bash .claude/scripts/issue-finish.sh
# Called by: Developer agent (when implementation is done)
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT/workspace"
CURRENT="$WORKSPACE/current-issue.md"
PROGRESS="$WORKSPACE/progress.md"

if [[ ! -f "$CURRENT" ]]; then
    echo "❌ No current-issue.md found. Run issue-start.sh first."
    exit 1
fi

ISSUE_ID=$(grep -oP '^# \KISSUE-\d+' "$CURRENT")
TITLE=$(grep '^# ' "$CURRENT" | head -1 | sed 's/^# [A-Z0-9-]*: //')
CURRENT_STATUS=$(grep -oP '\*\*Status\*\*: \K\S+' "$CURRENT" | head -1)

if [[ "$CURRENT_STATUS" != "IN_PROGRESS" && "$CURRENT_STATUS" != "CHANGES_REQUESTED" ]]; then
    echo "❌ Cannot finish: current status is ${CURRENT_STATUS} (expected IN_PROGRESS or CHANGES_REQUESTED)"
    exit 1
fi

# ── Mark IN_REVIEW in progress.md ────────────────────────────────────────────
sed -i "s/| ${ISSUE_ID} | .* | ${CURRENT_STATUS} |/| ${ISSUE_ID} | ${TITLE} | IN_REVIEW |/" "$PROGRESS"

# ── Update current-issue.md ───────────────────────────────────────────────────
sed -i "s/\*\*Status\*\*: ${CURRENT_STATUS}/**Status**: IN_REVIEW/" "$CURRENT"

# ── Append history line ───────────────────────────────────────────────────────
echo "| $(date -I) | ${ISSUE_ID} | ${CURRENT_STATUS} → IN_REVIEW | issue-finish.sh |" >> "$PROGRESS"

echo "✅ ${ISSUE_ID} → IN_REVIEW"
