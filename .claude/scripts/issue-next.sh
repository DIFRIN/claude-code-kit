#!/usr/bin/env bash
# =============================================================================
# issue-next.sh — APPROVED → DONE, archive current-issue.md, start next Issue
#
# Usage: bash .claude/scripts/issue-next.sh
# Called by: Reviewer agent (after APPROVED + commit)
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT/workspace"
CURRENT="$WORKSPACE/current-issue.md"
PROGRESS="$WORKSPACE/progress.md"
ARCHIVE_DIR="$WORKSPACE/issues/"

if [[ ! -f "$CURRENT" ]]; then
    echo "❌ No current-issue.md found."
    exit 1
fi

ISSUE_ID=$(grep -oP '^# \KISSUE-\d+' "$CURRENT")
TITLE=$(grep '^# ' "$CURRENT" | head -1 | sed 's/^# [A-Z0-9-]*: //')
CURRENT_STATUS=$(grep -oP '\*\*Status\*\*: \K\S+' "$CURRENT" | head -1)

if [[ "$CURRENT_STATUS" != "APPROVED" ]]; then
    echo "❌ Cannot advance: current status is ${CURRENT_STATUS} (expected APPROVED)"
    exit 1
fi

# ── APPROVED → DONE ──────────────────────────────────────────────────────────
sed -i "s/| ${ISSUE_ID} | .* | APPROVED |/| ${ISSUE_ID} | ${TITLE} | DONE |/" "$PROGRESS"
echo "| $(date -I) | ${ISSUE_ID} | APPROVED → DONE | issue-next.sh |" >> "$PROGRESS"

# ── Archive then remove so issue-start.sh sees no stale current-issue.md ──────
cp "$CURRENT" "${ARCHIVE_DIR}${ISSUE_ID}-completed.md"
echo "📦 Archived: ${ARCHIVE_DIR}${ISSUE_ID}-completed.md"
rm "$CURRENT"

# ── Start next ────────────────────────────────────────────────────────────────
exec "$(dirname "${BASH_SOURCE[0]}")/issue-start.sh"
