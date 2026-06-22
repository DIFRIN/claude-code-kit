#!/usr/bin/env bash
# =============================================================================
# issue-unblock.sh — Unblock an Issue (BLOCKED → WAITING or IN_PROGRESS)
#
# Usage:
#   issue-unblock.sh                    Unblock the Issue in current-issue.md
#   issue-unblock.sh ISSUE-042          Unblock the specified Issue
#   issue-unblock.sh --resume           BLOCKED → IN_PROGRESS (resume work)
#   issue-unblock.sh --resume ISSUE-042
#
# Called by: Developer or Architect (when the blocker is resolved)
# =============================================================================
set -euo pipefail

RESUME=false
ISSUE_ARG=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --resume) RESUME=true; shift ;;
        --help|-h)
            echo "Usage: issue-unblock.sh [--resume] [ISSUE-XXX]"
            echo "  --resume  BLOCKED → IN_PROGRESS (resume work)"
            echo "  default   BLOCKED → WAITING (return to queue)"
            exit 0
            ;;
        ISSUE-*) ISSUE_ARG="$1"; shift ;;
        *) echo "Unknown: $1"; exit 1 ;;
    esac
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT/workspace"
CURRENT="$WORKSPACE/current-issue.md"
PROGRESS="$WORKSPACE/progress.md"

# ── Determine Issue ID ─────────────────────────────────────────────────────────
if [[ -n "$ISSUE_ARG" ]]; then
    ISSUE_ID="$ISSUE_ARG"
    ISSUE_LINE=$(sed -n '/^## Issues/,/^## /p' "$PROGRESS" | grep -P "^\| ${ISSUE_ID} \|")
    if [[ -z "$ISSUE_LINE" ]]; then
        echo "❌ ${ISSUE_ID} not found in progress.md"
        exit 1
    fi
    TITLE=$(echo "$ISSUE_LINE" | awk -F'|' '{gsub(/^[[:space:]]+|[[:space:]]+$/, "", $3); print $3}')
    CURRENT_STATUS=$(echo "$ISSUE_LINE" | awk -F'|' '{gsub(/^[[:space:]]+|[[:space:]]+$/, "", $4); print $4}')
else
    if [[ ! -f "$CURRENT" ]]; then
        echo "❌ No current-issue.md found. Specify ISSUE-XXX or run issue-start.sh first."
        exit 1
    fi
    ISSUE_ID=$(grep -oP '^# \KISSUE-\d+' "$CURRENT")
    TITLE=$(grep '^# ' "$CURRENT" | sed 's/^# [A-Z0-9-]*: //')
    CURRENT_STATUS=$(grep -oP '\*\*Status\*\*: \K\S+' "$CURRENT")
fi

# ── Validate current status ────────────────────────────────────────────────────
if [[ "$CURRENT_STATUS" != "BLOCKED" ]]; then
    echo "❌ ${ISSUE_ID} is '${CURRENT_STATUS}', not BLOCKED"
    exit 1
fi

# ── Determine new status ───────────────────────────────────────────────────────
if [[ "$RESUME" == true ]]; then
    NEW_STATUS="IN_PROGRESS"
    echo "🔓 ${ISSUE_ID} BLOCKED → IN_PROGRESS (resuming work)"
else
    NEW_STATUS="WAITING"
    echo "🔓 ${ISSUE_ID} BLOCKED → WAITING (returned to queue)"
fi

# ── Update progress.md ────────────────────────────────────────────────────────
sed -i "/^## Issues/,/^## /{s/| ${ISSUE_ID} | .* | BLOCKED |/| ${ISSUE_ID} | ${TITLE} | ${NEW_STATUS} |/}" "$PROGRESS"
echo "| $(date -I) | ${ISSUE_ID} | BLOCKED → ${NEW_STATUS} | issue-unblock.sh |" >> "$PROGRESS"

# ── Update current-issue.md if present ────────────────────────────────────────
if [[ -f "$CURRENT" ]]; then
    CURRENT_ISSUE=$(grep -oP '^# \KISSUE-\d+' "$CURRENT" 2>/dev/null || echo "")
    if [[ "$CURRENT_ISSUE" == "$ISSUE_ID" ]]; then
        sed -i "s/\*\*Status\*\*: BLOCKED/**Status**: ${NEW_STATUS}/" "$CURRENT"
        sed -i '/^## Blocked/,/^\*\*Reason\*\*:/d' "$CURRENT"
        echo "   current-issue.md updated"
    fi
fi

echo "✅ ${ISSUE_ID} unblocked → ${NEW_STATUS}"
