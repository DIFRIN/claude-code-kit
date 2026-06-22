#!/usr/bin/env bash
# =============================================================================
# issue-start.sh — Start or resume an Issue for the Developer
#
# Usage:
#   issue-start.sh                 Auto-detect (CHANGES_REQUESTED > WAITING)
#   issue-start.sh ISSUE-042       Start/resume the specified Issue
#   issue-start.sh --dry-run       Show what would start (no state change)
#   issue-start.sh --dry-run ISSUE-042
#
# Scenarios:
#   1. current-issue.md absent → finds first WAITING (deps DONE), creates current-issue.md
#   2. current-issue.md CHANGES_REQUESTED → resumes, sets IN_PROGRESS, preserves feedback
#   3. current-issue.md IN_PROGRESS → confirms already active, exits 0
#   4. Architect recommendations PENDING → injected into current-issue.md
#   5. --dry-run → shows which Issue would start without modifying state
#
# Called by: Developer agent
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT/workspace"
PROGRESS="$WORKSPACE/progress.md"
CURRENT="$WORKSPACE/current-issue.md"
RECOMMENDATIONS="$WORKSPACE/recommendations-tracking.md"

# ── Args ───────────────────────────────────────────────────────────────────────
DRY_RUN=false
ISSUE_ARG=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) DRY_RUN=true; shift ;;
        --help|-h)
            echo "Usage: issue-start.sh [--dry-run] [ISSUE-XXX]"
            echo "  --dry-run  Show what would start without modifying state"
            exit 0
            ;;
        ISSUE-*) ISSUE_ARG="$1"; shift ;;
        *) echo "Unknown: $1"; exit 1 ;;
    esac
done

# ── Helper: escape a string for use as sed s/// replacement (RHS) ─────────────
escape_sed_rhs() {
    local s="$1"
    s="${s//\\/\\\\}"   # backslash first
    s="${s//&/\\&}"     # & expands to full match
    s="${s//\//\\/}"    # / is the delimiter
    echo "$s"
}

# ── Helper: inject pending Architect/Reviewer recommendations ─────────────────
inject_architect_recs() {
    if [[ ! -f "$RECOMMENDATIONS" ]]; then
        return 0
    fi

    local pending
    pending=$(grep -E '^\*\*\[(ARCH|CRAFT|TEST|PRECISION|SPEC|CONFIG|ROBUSTNESS|NAMING|VERSION|DRY|IMPORT|DESIGN|DOC)\-' "$RECOMMENDATIONS" 2>/dev/null | grep 'PENDING\]' || true)

    if [[ -n "$pending" ]]; then
        cat >> "$CURRENT" << INNEREOF

---
## ⚠️ Pending Recommendations
> Apply BEFORE marking the Issue IN_REVIEW.
> Source: \`.claude/workspace/recommendations-tracking.md\`

$(echo "$pending")

**Action**: Apply each recommendation, then mark as APPLIED in recommendations-tracking.md.
INNEREOF
        echo "   ⚠️  $(echo "$pending" | wc -l) pending recommendation(s) injected into current-issue.md"
    fi
}

# ── Helper: extract dependencies for an Issue from progress.md ─────────────────
get_deps() {
    local issue_id="$1"
    sed -n '/^## Issues/,/^## /p' "$PROGRESS" \
        | grep -P "^\| ${issue_id} \|" \
        | awk -F'|' '{gsub(/^[[:space:]]+|[[:space:]]+$/, "", $6); print $6}' \
        | tr -d ' '
}

# ── Helper: check if a status is in the Issues table ──────────────────────────
is_status_in_table() {
    local issue_id="$1"
    local expected_status="$2"
    sed -n '/^## Issues/,/^## /p' "$PROGRESS" \
        | grep -qP "^\| ${issue_id} \| .* \| ${expected_status} \|"
}

# ── Helper: check all dependencies of an Issue are DONE ────────────────────────
deps_are_done() {
    local issue_id="$1"
    local deps
    deps=$(get_deps "$issue_id")

    if [[ -z "$deps" || "$deps" == "-" ]]; then
        return 0
    fi

    local IFS=','
    for dep in $deps; do
        dep=$(echo "$dep" | tr -d ' ')
        [[ -z "$dep" ]] && continue
        if ! is_status_in_table "$dep" "DONE"; then
            return 1
        fi
    done
    return 0
}

# ── Helper: find the next startable Issue ──────────────────────────────────────
find_next_issue() {
    local table
    table=$(sed -n '/^## Issues/,/^## /p' "$PROGRESS")

    # Priority 1: CHANGES_REQUESTED (resume after Reviewer feedback)
    local changed
    changed=$(echo "$table" | grep 'CHANGES_REQUESTED' | grep -oP '^\| \KISSUE-\d+' | head -1)
    if [[ -n "$changed" ]]; then
        echo "$changed"
        return 0
    fi

    # Priority 2: first WAITING with all dependencies DONE
    local waiting_ids
    waiting_ids=$(echo "$table" | grep 'WAITING' | grep -oP '^\| \KISSUE-\d+')
    for id in $waiting_ids; do
        if deps_are_done "$id"; then
            echo "$id"
            return 0
        fi
    done

    return 1
}

# ── Helper: extract metadata from an Issue file ────────────────────────────────
extract_metadata() {
    local issue_file="$1"
    TITLE=$(grep '^# ' "$issue_file" | head -1 | sed -E 's/^# [A-Z0-9-]+[[:space:]]*[-–—:][[:space:]]*//')
    PDR=$(grep -oP '\*\*PDR\*\*[[:space:]]*:[[:space:]]*\K[^\s`]+' "$issue_file" | head -1 | tr -d '`' || echo "UNKNOWN")
    MODULE=$(grep -oP '\*\*Module\*\* *: *`?\K[^`\n]+' "$issue_file" | head -1 | tr -d '`' || echo "UNKNOWN")
}

# ═══════════════════════════════════════════════════════════════════════════════
# Scenario 2/3: Resume (current-issue.md already exists)
# ═══════════════════════════════════════════════════════════════════════════════
if [[ -f "$CURRENT" ]]; then
    CURRENT_STATUS=$(grep -oP '\*\*Status\*\*: \K\S+' "$CURRENT" 2>/dev/null || echo "")
    CURRENT_ISSUE=$(grep -oP '^# \KISSUE-\d+' "$CURRENT" 2>/dev/null || echo "")

    case "$CURRENT_STATUS" in
        IN_PROGRESS)
            if [[ -n "$ISSUE_ARG" && "$ISSUE_ARG" != "$CURRENT_ISSUE" ]]; then
                echo "⚠️  current-issue.md has ${CURRENT_ISSUE} (IN_PROGRESS), but you requested ${ISSUE_ARG}"
                echo "   Finish or block ${CURRENT_ISSUE} first, then re-run with ${ISSUE_ARG}"
                exit 1
            fi
            echo "📌 ${CURRENT_ISSUE} already IN_PROGRESS — resuming"
            echo "   current-issue.md is ready"
            inject_architect_recs
            exit 0
            ;;

        CHANGES_REQUESTED)
            if [[ -n "$ISSUE_ARG" && "$ISSUE_ARG" != "$CURRENT_ISSUE" ]]; then
                echo "⚠️  current-issue.md has ${CURRENT_ISSUE} (CHANGES_REQUESTED), but you requested ${ISSUE_ARG}"
                echo "   Finish the review cycle for ${CURRENT_ISSUE} first, or run issue-next.sh if APPROVED."
                exit 1
            fi

            ISSUE_ID="$CURRENT_ISSUE"
            TITLE=$(grep '^# ' "$CURRENT" | sed 's/^# [A-Z0-9-]*: //')

            if [[ "$DRY_RUN" == true ]]; then
                echo "🔍 DRY-RUN: Would resume ${ISSUE_ID} (CHANGES_REQUESTED → IN_PROGRESS)"
                echo "   Title: ${TITLE}"
                echo "   Action: apply Reviewer feedback, then issue-finish.sh"
                exit 0
            fi

            # Update status in current-issue.md
            sed -i 's/\*\*Status\*\*: CHANGES_REQUESTED/**Status**: IN_PROGRESS/' "$CURRENT"

            # Update progress.md
            TITLE_ESC=$(escape_sed_rhs "$TITLE")
            sed -i "/^## Issues/,/^## /{s/| ${ISSUE_ID} | .* | CHANGES_REQUESTED |/| ${ISSUE_ID} | ${TITLE_ESC} | IN_PROGRESS |/}" "$PROGRESS"
            echo "| $(date -I) | ${ISSUE_ID} | CHANGES_REQUESTED → IN_PROGRESS (resume) | issue-start.sh |" >> "$PROGRESS"

            echo "♻️  ${ISSUE_ID} CHANGES_REQUESTED → IN_PROGRESS"
            echo "   📋 Reviewer feedback preserved in current-issue.md"
            echo "   Apply fixes, then run issue-finish.sh"
            inject_architect_recs
            exit 0
            ;;

        *)
            # Unexpected status (APPROVED, DONE, BLOCKED...)
            if [[ -n "$ISSUE_ARG" ]]; then
                echo "⚠️  current-issue.md has ${CURRENT_ISSUE} (${CURRENT_STATUS}) — archiving and starting ${ISSUE_ARG}"
                if [[ "$DRY_RUN" == true ]]; then
                    echo "🔍 DRY-RUN: Would archive ${CURRENT_ISSUE} and start ${ISSUE_ARG}"
                    exit 0
                fi
                mkdir -p "$WORKSPACE/issues"
                mv "$CURRENT" "${WORKSPACE}/issues/${CURRENT_ISSUE}-completed.md"
                echo "📦 Archived previous: ${CURRENT_ISSUE}-completed.md"
            else
                echo "❌ current-issue.md has status '${CURRENT_STATUS}' — cannot start"
                echo "   Run issue-next.sh first if APPROVED/DONE, or check manually."
                exit 1
            fi
            ;;
    esac
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Scenario 1: New Issue
# ═══════════════════════════════════════════════════════════════════════════════

# ── Determine Issue ID ─────────────────────────────────────────────────────────
if [[ -n "$ISSUE_ARG" ]]; then
    ISSUE_ID="$ISSUE_ARG"
    if ! grep -qP "^\| ${ISSUE_ID} \|" "$PROGRESS"; then
        echo "❌ ${ISSUE_ID} not found in progress.md"
        exit 1
    fi
    if ! is_status_in_table "$ISSUE_ID" "WAITING" && ! is_status_in_table "$ISSUE_ID" "CHANGES_REQUESTED"; then
        ACTUAL_STATUS=$(sed -n '/^## Issues/,/^## /p' "$PROGRESS" \
            | grep -P "^\| ${ISSUE_ID} \|" \
            | awk -F'|' '{gsub(/^[[:space:]]+|[[:space:]]+$/, "", $4); print $4}')
        echo "❌ ${ISSUE_ID} has status '${ACTUAL_STATUS}' (expected WAITING or CHANGES_REQUESTED)"
        exit 1
    fi
    if is_status_in_table "$ISSUE_ID" "WAITING" && ! deps_are_done "$ISSUE_ID"; then
        DEPS=$(get_deps "$ISSUE_ID")
        echo "❌ ${ISSUE_ID} dependencies not all DONE: ${DEPS}"
        echo "   Run: bash .claude/scripts/progress-status.sh to check status"
        exit 1
    fi
else
    ISSUE_ID=$(find_next_issue || echo "")

    if [[ -z "$ISSUE_ID" ]]; then
        if [[ "$DRY_RUN" == true ]]; then
            echo "🔍 DRY-RUN: No WAITING issues with all dependencies DONE."
            echo "   Run progress-status.sh to see current state."
            exit 0
        fi
        echo "✅ No startable issues remaining."
        {
            echo "# No active issue — all work complete"
            echo "**Status**: DONE"
            echo "**Date**: $(date -Iminutes)"
            echo ""
            echo "Run \`progress-status.sh\` to verify."
        } > "$CURRENT"
        exit 0
    fi
fi

# ── Find the Issue file ────────────────────────────────────────────────────────
ISSUE_FILE=$(ls "$WORKSPACE/issues/${ISSUE_ID}"*.md 2>/dev/null | head -1 || echo "")

if [[ ! -f "$ISSUE_FILE" ]]; then
    echo "❌ Issue file not found: $WORKSPACE/issues/${ISSUE_ID}*.md"
    exit 1
fi

# ── Extract metadata ──────────────────────────────────────────────────────────
extract_metadata "$ISSUE_FILE"

# ── Dry-run: display without modifying ────────────────────────────────────────
if [[ "$DRY_RUN" == true ]]; then
    DEPS=$(get_deps "$ISSUE_ID" || echo "-")
    echo "🔍 DRY-RUN: Would start ${ISSUE_ID}"
    echo "   Title    : ${TITLE}"
    echo "   PDR      : ${PDR}"
    echo "   Module   : ${MODULE}"
    echo "   Deps     : ${DEPS:--}"
    echo "   Action   : mark IN_PROGRESS, create current-issue.md"
    exit 0
fi

# ── Mark IN_PROGRESS in progress.md ──────────────────────────────────────────
OLD_STATUS=$(sed -n '/^## Issues/,/^## /p' "$PROGRESS" \
    | grep -P "^\| ${ISSUE_ID} \|" \
    | awk -F'|' '{gsub(/^[[:space:]]+|[[:space:]]+$/, "", $4); print $4}')
TITLE_ESC=$(escape_sed_rhs "$TITLE")
sed -i "/^## Issues/,/^## /{s/| ${ISSUE_ID} | .* | ${OLD_STATUS} |/| ${ISSUE_ID} | ${TITLE_ESC} | IN_PROGRESS |/}" "$PROGRESS"
echo "| $(date -I) | ${ISSUE_ID} | ${OLD_STATUS} → IN_PROGRESS | issue-start.sh |" >> "$PROGRESS"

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
} > "$CURRENT"

# ── Inject pending Architect recommendations ───────────────────────────────────
inject_architect_recs

echo "✅ ${ISSUE_ID} → IN_PROGRESS | current-issue.md ready"
echo "   Module: ${MODULE} | PDR: ${PDR}"
