#!/usr/bin/env bash
# =============================================================================
# issue-start.sh — Start an Issue (WAITING → IN_PROGRESS) and create current-issue.md
#
# Usage:
#   issue-start.sh              Auto-detect first WAITING issue
#   issue-start.sh ISSUE-042    Start the specified issue
#
# Called by: Developer agent
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT/workspace"
PROGRESS="$WORKSPACE/progress.md"

# ── Resolve issue ─────────────────────────────────────────────────────────────
if [[ $# -ge 1 ]]; then
    ISSUE_ID="$1"
else
    ISSUE_ID=$(grep -oP '^\| \KISSUE-\d+' "$PROGRESS" | while read -r id; do
        if grep -qP "^\| ${id} \| .* \| WAITING \|" "$PROGRESS" 2>/dev/null; then
            echo "$id"
            break
        fi
    done)

    if [[ -z "$ISSUE_ID" ]]; then
        echo "✅ No WAITING issues remaining."
        {
            echo "# No active issue — all work complete"
            echo "**Status**: DONE"
            echo "**Date**: $(date -Iminutes)"
            echo ""
            echo "Run \`progress-status.sh\` to verify."
        } > "$WORKSPACE/current-issue.md"
        exit 0
    fi
fi

ISSUE_FILE="$WORKSPACE/issues/${ISSUE_ID}.md"

if [[ ! -f "$ISSUE_FILE" ]]; then
    echo "❌ Issue file not found: $ISSUE_FILE"
    exit 1
fi

# ── Extract metadata ──────────────────────────────────────────────────────────
TITLE=$(grep '^# ' "$ISSUE_FILE" | head -1 | sed 's/^# [A-Z0-9-]*[: —-]* *//')
PDR=$(grep -oP 'PDR-\d+' "$ISSUE_FILE" | head -1 || echo "UNKNOWN")
MODULE=$(grep -oP '\*\*Module\*\* *: *`?\K[^`\n]+' "$ISSUE_FILE" | head -1 | tr -d '`' || echo "UNKNOWN")

# ── Mark IN_PROGRESS in progress.md ──────────────────────────────────────────
sed -i "s/| ${ISSUE_ID} | .* | WAITING |/| ${ISSUE_ID} | ${TITLE} | IN_PROGRESS |/" "$PROGRESS"

# ── Append history line ───────────────────────────────────────────────────────
echo "| $(date -I) | ${ISSUE_ID} | WAITING → IN_PROGRESS | issue-start.sh |" >> "$PROGRESS"

# ── Create current-issue.md ───────────────────────────────────────────────────
{
    echo "# ${ISSUE_ID}: ${TITLE}"
    echo "**Status**: IN_PROGRESS"
    echo "**PDR**: ${PDR}"
    echo "**Module**: ${MODULE}"
    echo "**Started**: $(date -Iminutes)"
    echo ""
    tail -n +2 "$ISSUE_FILE"
    echo ""
    echo "## Reviewer Feedback"
    echo "(None yet)"
} > "$WORKSPACE/current-issue.md"

echo "✅ ${ISSUE_ID} → IN_PROGRESS | current-issue.md ready"
echo "   Module: ${MODULE} | PDR: ${PDR}"
