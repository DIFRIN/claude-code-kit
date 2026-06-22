#!/usr/bin/env bash
# =============================================================================
# reformat-progress.sh — Convert progress.md to the standard sed-friendly format
#
# Use this when migrating an old progress.md with extra columns to the
# canonical 5-column format: | ID | Title | Status | PDR | Dependencies |
#
# Usage: bash .claude/scripts/reformat-progress.sh
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROGRESS="$ROOT/workspace/progress.md"
BACKUP="$ROOT/workspace/progress.md.bak-$(date +%Y%m%d-%H%M%S)"

echo "📦 Backup: $BACKUP"
cp "$PROGRESS" "$BACKUP"

# ── Extract Issues (reformat to canonical 5-column layout) ──────────────────
# Input:  any column order that includes ISSUE-XXX id and status
# Output: | ISSUE-XXX | Title | Status | PDR | Dependencies |
ISSUES=$(awk '
/^\| ISSUE-[0-9]+/ {
  n=split($0, a, "|")
  id=a[2]; gsub(/^ +| +$/, "", id)
  status=a[n-2]; gsub(/^ +| +$/, "", status)
  deps=a[n-1]; gsub(/^ +| +$/, "", deps)
  if(deps=="—"||deps=="") deps="-"
  pdr="UNKNOWN"
  for(i=3; i<=n; i++) if(a[i] ~ /PDR-[0-9]+/) { gsub(/^ +| +$/, "", a[i]); pdr=a[i]; break }
  title=""
  for(i=3; i<=n; i++) { if(a[i] ~ /PDR-[0-9]+/) break; gsub(/^ +| +$/, "", a[i]); if(a[i]!="") title=title a[i] " " }
  gsub(/^ +| +$/, "", title)
  printf "| %s | %s | %s | %s | %s |\n", id, title, status, pdr, deps
}
' "$PROGRESS")

# ── Extract PDRs ──────────────────────────────────────────────────────────────
PDRS=$(awk '/^## PDRs$/,/^---$/' "$PROGRESS" | grep '^| PDR-[0-9]' || true)

# ── Extract history ───────────────────────────────────────────────────────────
HISTORY=$(awk '
/^\| Date \| Item \| Transition \| Agent \|$/,0 {
  if (/^\| 20[0-9]{2}-[0-9]{2}-[0-9]{2}/) print
}
' "$PROGRESS")

# ── Reassemble ────────────────────────────────────────────────────────────────
{
  echo '# Progress'
  echo ''
  echo '> DO NOT load into AI context. Modified only by `.claude/scripts/issue-*.sh` scripts.'
  echo '> To view state: `bash .claude/scripts/progress-status.sh`'
  echo ''
  echo '## Issues'
  echo '| ID | Title | Status | PDR | Dependencies |'
  echo '|----|-------|--------|-----|--------------|'
  echo "$ISSUES"
  echo ''
  echo '## PDRs'
  echo '| ID | Name | Status | Issues | Deps |'
  echo '|----|------|--------|--------|------|'
  echo "$PDRS"
  echo ''
  echo '## History'
  echo '| Date | Issue | Transition | Note |'
  echo '|------|-------|------------|------|'
  echo "$HISTORY"
} > "$PROGRESS"

echo "✅ Canonical format written ($(echo "$ISSUES" | wc -l) issues, $(echo "$PDRS" | wc -l) PDRs)"
echo "   Backup: $BACKUP"
