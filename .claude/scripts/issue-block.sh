#!/usr/bin/env bash
# =============================================================================
# issue-block.sh — Block the current Issue
#
# Usage:
#   issue-block.sh "Waiting for ISSUE-012 to complete"
#   issue-block.sh              (no message)
#
# Called by: Developer agent (when blocked)
# =============================================================================
set -euo pipefail

REASON="${1:-No reason provided}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT/workspace"
CURRENT="$WORKSPACE/current-issue.md"
PROGRESS="$WORKSPACE/progress.md"

if [[ ! -f "$CURRENT" ]]; then
    echo "❌ No current-issue.md found."
    exit 1
fi

ISSUE_ID=$(grep -oP '^# \KISSUE-\d+' "$CURRENT")
TITLE=$(grep '^# ' "$CURRENT" | head -1 | sed 's/^# [A-Z0-9-]*: //')
OLD_STATUS=$(grep -oP '\*\*Status\*\*: \K\S+' "$CURRENT" | head -1)

# ── Mark BLOCKED ──────────────────────────────────────────────────────────────
sed -i "s/| ${ISSUE_ID} | .* | ${OLD_STATUS} |/| ${ISSUE_ID} | ${TITLE} | BLOCKED |/" "$PROGRESS"
sed -i "s/\*\*Status\*\*: ${OLD_STATUS}/**Status**: BLOCKED/" "$CURRENT"

{
    echo ""
    echo "---"
    echo "## Blocked — $(date -Iminutes)"
    echo "**Reason**: ${REASON}"
} >> "$CURRENT"

echo "| $(date -I) | ${ISSUE_ID} | ${OLD_STATUS} → BLOCKED | ${REASON} |" >> "$PROGRESS"

echo "🚫 ${ISSUE_ID} BLOCKED: ${REASON}"
