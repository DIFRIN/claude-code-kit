#!/usr/bin/env bash
# =============================================================================
# commit-done-issues.sh
#
# Creates one Conventional Commit per DONE issue in progress.md
# that has no git commit yet, in the order they appear in progress.md.
#
# File detection (3 strategies, in priority order) :
#   1. Parse paths declared in "## Fichiers à Créer / Modifier"
#   2. Fallback: all untracked/modified files under the issue's **Module**
#   3. Last resort: all untracked/modified files in the repo
#
# Usage :
#   bash scripts/commit-done-issues.sh [--dry-run] [--verbose]
# =============================================================================

set -euo pipefail
export LC_ALL=C   # byte-mode: avoids UTF-8 issues with tree chars (├└│) and em-dash (—)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GIT_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel)"

if [[ -f "$GIT_ROOT/.claude/progress.md" ]]; then
  PROGRESS_FILE="$GIT_ROOT/.claude/progress.md"
  ISSUES_DIR="$GIT_ROOT/.claude/issues"
else
  PROGRESS_FILE="$GIT_ROOT/progress.md"
  ISSUES_DIR="$GIT_ROOT/issues"
fi

DRY_RUN=false
VERBOSE=false
for arg in "$@"; do
  [[ "$arg" == "--dry-run" ]] && DRY_RUN=true
  [[ "$arg" == "--verbose" ]] && VERBOSE=true
done

log() { $VERBOSE && echo "    [v] $*" || true; }

# ─── Field extraction ─────────────────────────────────────────────────────────

issue_field() {
  local file="$1" field="$2"
  grep -m1 "^\*\*${field}\*\*" "$file" 2>/dev/null \
    | sed "s/^\*\*${field}\*\*[[:space:]]*:[[:space:]]*//" \
    | tr -d '\r' | sed 's/`//g' | xargs
}

# ─── Strategy 1 : parse declared file paths ───────────────────────────────────
#
# Parses "## Fichiers à Créer / Modifier" section, handles:
#
#   platform-domain/src/.../   ← directory header
#     ├── Foo.java             ← tree entry (UTF-8 box chars matched as bytes)
#     └── Bar.java
#
# LC_ALL=C is active so grep/sed work in byte mode.

extract_declared_files() {
  local issue_file="$1"
  local in_section=0 in_block=0 current_dir=""

  while IFS= read -r raw; do
    local line
    line=$(printf '%s' "$raw" | tr -d '\r')

    # Wait for section header (contains "Fichiers")
    if [[ $in_section -eq 0 ]]; then
      echo "$line" | grep -q "Fichiers" && in_section=1
      continue
    fi

    # Exit section on next heading or horizontal rule
    if echo "$line" | grep -qE "^## |^---$"; then
      break
    fi

    # Toggle code block on backtick fence
    if echo "$line" | grep -qE '^```'; then
      [[ $in_block -eq 0 ]] && in_block=1 || in_block=0
      continue
    fi
    [[ $in_block -eq 0 ]] && continue

    # Strip inline comment: everything after " — " or " - " (byte-safe)
    local clean
    clean=$(echo "$line" \
      | sed 's/[[:space:]]*\xe2\x80\x94[[:space:]].*$//' \
      | sed 's/[[:space:]]*\xe2\x80\x93[[:space:]].*$//' \
      | sed 's/[[:space:]]*  -[[:space:]].*$//' \
      | sed 's/[[:space:]]*$//')
    [[ -z "${clean// }" ]] && continue

    # Detect tree entry bytes: UTF-8 for ├ is \xe2\x94\x9c, └ is \xe2\x94\x94, │ is \xe2\x94\x82
    local has_tree=0
    printf '%s' "$clean" | grep -qP '\xe2\x94[\x9c\x94\x82]' 2>/dev/null && has_tree=1 \
      || printf '%s' "$clean" | grep -q $'\xe2\x94\x9c\|\xe2\x94\x94\|\xe2\x94\x82' 2>/dev/null && has_tree=1 \
      || true

    if [[ $has_tree -eq 0 ]]; then
      # Directory or file path line (no tree chars)
      local stripped
      stripped=$(echo "$clean" | sed 's/^[[:space:]]*//')

      if echo "$stripped" | grep -qE '\.[a-zA-Z0-9]+$'; then
        # Full file path
        _emit "$GIT_ROOT/$stripped"
        current_dir="$GIT_ROOT/$(dirname "$stripped")"
      elif echo "$stripped" | grep -q '/'; then
        # Directory header
        current_dir="$GIT_ROOT/${stripped%/}"
        log "dir: $current_dir"
      fi
    else
      # Tree entry line — extract filename (part after the last box-drawing char sequence)
      local filename
      filename=$(echo "$clean" \
        | sed 's/.*\xe2\x94[^\xe2]*//' \
        | sed 's/^[─ ]*//' \
        | sed 's/^[[:space:]]*//' \
        | xargs 2>/dev/null || true)

      # Fallback: strip everything up to and including "── " pattern
      if [[ -z "$filename" ]] || ! echo "$filename" | grep -qE '\.[a-zA-Z0-9]+$'; then
        filename=$(echo "$clean" \
          | sed 's/^.*[[:space:]]\([A-Z][A-Za-z0-9_]*\.[a-z]*\)/\1/' \
          | xargs 2>/dev/null || true)
      fi

      log "tree filename: [$filename]"
      if [[ -n "$filename" ]] && echo "$filename" | grep -qE '\.[a-zA-Z0-9]+$'; then
        if [[ -n "$current_dir" ]]; then
          _emit "$current_dir/$filename"
        else
          _emit "$GIT_ROOT/$filename"
        fi
      fi
    fi

  done < "$issue_file"
}

_emit() {
  local abs="$1"
  if [[ -f "$abs" ]]; then
    local status
    status=$(git -C "$GIT_ROOT" status --porcelain --untracked-files=all "$abs" 2>/dev/null | head -1 || true)
    if [[ -n "$status" ]]; then
      echo "$abs"
      log "  emit (${status:0:2}): ${abs#$GIT_ROOT/}"
    else
      log "  skip (already committed or unchanged): ${abs#$GIT_ROOT/}"
    fi
  else
    log "  miss (not on disk): ${abs#$GIT_ROOT/}"
  fi
}

# ─── Strategy 2 : module-level fallback ───────────────────────────────────────

files_for_module() {
  local module="$1"
  local module_dir="$GIT_ROOT/$module"
  [[ ! -d "$module_dir" ]] && { log "module dir not found: $module_dir"; return; }
  git -C "$GIT_ROOT" status --porcelain --untracked-files=all "$module_dir" 2>/dev/null \
    | awk '{print $NF}' \
    | while IFS= read -r rel; do
        local abs="$GIT_ROOT/$rel"
        [[ -f "$abs" ]] && echo "$abs"
      done
}

# ─── Strategy 3 : all untracked/modified ──────────────────────────────────────

all_untracked_modified() {
  git -C "$GIT_ROOT" status --porcelain --untracked-files=all 2>/dev/null \
    | awk '{print $NF}' \
    | while IFS= read -r rel; do
        local abs="$GIT_ROOT/$rel"
        [[ -f "$abs" ]] && echo "$abs"
      done
}

# ─── Commit message helpers ───────────────────────────────────────────────────

commit_type() {
  local combined
  combined="$(issue_field "$1" "Titre") $(issue_field "$1" "Module")"
  combined="${combined,,}"
  if   echo "$combined" | grep -qE "init|setup|scaffold|docker|k8s|kubernetes|deploy|helm"; then echo "chore"
  elif echo "$combined" | grep -qE "\btest\b|testcontainer|integration.test|\be2e\b";       then echo "test"
  elif echo "$combined" | grep -qE "fix|bugfix|hotfix|correct|repair";                       then echo "fix"
  elif echo "$combined" | grep -qE "refactor|cleanup|rename|reorgani";                       then echo "refactor"
  elif echo "$combined" | grep -qE "\bdoc\b|readme|javadoc";                                 then echo "docs"
  else echo "feat"
  fi
}

commit_scope() {
  local module pdr_id
  module=$(issue_field "$1" "Module")
  if [[ -n "$module" && "$module" != "—" && "$module" != "-" ]]; then
    echo "$module" | sed 's/^platform-//' | tr -d ' '
  else
    pdr_id=$(issue_field "$1" "PDR")
    [[ -n "$pdr_id" && "$pdr_id" != "—" ]] && echo "${pdr_id,,}" || echo "core"
  fi
}

commit_description() {
  local titre
  titre=$(issue_field "$1" "Titre")
  if [[ -n "$titre" && "$titre" != "["* ]]; then
    echo "${titre,,}"; return
  fi
  head -3 "$1" \
    | grep -E "^# ISSUE-[0-9]" \
    | sed 's/^# ISSUE-[0-9][0-9]* — //' \
    | tr '[:upper:]' '[:lower:]' | xargs
}

commit_body() {
  local issue_id="$2"
  local objective module taille
  objective=$(awk '/^## Objectif/{f=1;next} f&&/^(---|##)/{exit} f&&NF{print}' "$1" \
    | head -2 | tr '\n' ' ' | xargs)
  module=$(issue_field "$1" "Module")
  taille=$(issue_field "$1" "Taille")
  echo "Module: ${module:-unknown}"
  [[ -n "$taille" && "$taille" != "—" ]] && echo "Size: $taille"
  [[ -n "$objective" ]] && printf "\n%s\n" "$objective"
  printf "\nRefs: %s\n" "$issue_id"
}

# ─── Main ─────────────────────────────────────────────────────────────────────

[[ ! -f "$PROGRESS_FILE" ]] && { echo "❌  progress.md not found at $PROGRESS_FILE"; exit 1; }

# 1. Collect DONE issues in order
DONE_ISSUES=()
while IFS= read -r line; do
  if echo "$line" | grep -qE "ISSUE-[0-9]+" \
  && echo "$line" | grep -qiE "DONE"; then
    issue_id=$(echo "$line" | grep -oE "ISSUE-[0-9]+" | head -1)
    [[ -n "$issue_id" ]] && DONE_ISSUES+=("$issue_id")
  fi
done < "$PROGRESS_FILE"

[[ ${#DONE_ISSUES[@]} -eq 0 ]] && { echo "ℹ️  No DONE issues found in progress.md"; exit 0; }

# 2. Filter already-committed issues
UNCOMMITTED=()
for issue_id in "${DONE_ISSUES[@]}"; do
  committed=$(git -C "$GIT_ROOT" log --all --format="%s%n%b" 2>/dev/null \
    | grep -iE "\[$issue_id\]|Refs:[[:space:]]*$issue_id" | head -1 || true)
  [[ -z "$committed" ]] && UNCOMMITTED+=("$issue_id")
done

[[ ${#UNCOMMITTED[@]} -eq 0 ]] && { echo "✅  All DONE issues already committed."; exit 0; }

echo "📋  Issues DONE without commit (in order): ${UNCOMMITTED[*]}"
echo ""

# 3. One commit per issue
for issue_id in "${UNCOMMITTED[@]}"; do

  ISSUE_FILE=""
  for f in "$ISSUES_DIR/${issue_id}-"*.md "$ISSUES_DIR/${issue_id}.md"; do
    [[ -f "$f" ]] && ISSUE_FILE="$f" && break
  done
  if [[ -z "$ISSUE_FILE" ]]; then
    echo "⚠️  $issue_id — issue file not found in $ISSUES_DIR/, skipping"
    continue
  fi

  TYPE=$(commit_type  "$ISSUE_FILE")
  SCOPE=$(commit_scope "$ISSUE_FILE")
  DESC=$(commit_description "$ISSUE_FILE")
  [[ -z "$DESC" ]] && DESC="implement ${issue_id,,}"
  BODY=$(commit_body "$ISSUE_FILE" "$issue_id")
  COMMIT_MSG="${TYPE}(${SCOPE}): ${DESC}

${BODY}"

  echo "─── $issue_id — ${TYPE}(${SCOPE}): ${DESC}"

  # Strategy 1: declared files
  mapfile -t TO_ADD < <(extract_declared_files "$ISSUE_FILE")
  log "strategy 1: ${#TO_ADD[@]} files"

  # Strategy 2: module fallback
  if [[ ${#TO_ADD[@]} -eq 0 ]]; then
    MODULE=$(issue_field "$ISSUE_FILE" "Module")
    if [[ -n "$MODULE" && "$MODULE" != "—" ]]; then
      echo "  ⚠️  No declared files parsed — falling back to module: $MODULE"
      mapfile -t TO_ADD < <(files_for_module "$MODULE")
      log "strategy 2: ${#TO_ADD[@]} files"
    fi
  fi

  # Strategy 3: stage everything
  if [[ ${#TO_ADD[@]} -eq 0 ]]; then
    echo "  ⚠️  Module fallback found nothing — staging ALL untracked/modified files"
    mapfile -t TO_ADD < <(all_untracked_modified)
    log "strategy 3: ${#TO_ADD[@]} files"
  fi

  if [[ ${#TO_ADD[@]} -eq 0 ]]; then
    echo "  ❌  Nothing to stage — no changes detected on disk for $issue_id"
    echo "      Check 'Fichiers à Créer / Modifier' section in the issue file"
    echo ""
    continue
  fi

  if $DRY_RUN; then
    echo "  Files to stage (${#TO_ADD[@]}):"
    for f in "${TO_ADD[@]}"; do echo "    + ${f#$GIT_ROOT/}"; done
    echo "  Commit message:"
    echo "$COMMIT_MSG" | sed 's/^/    /'
    echo ""
  else
    echo "  Staging ${#TO_ADD[@]} file(s):"
    for f in "${TO_ADD[@]}"; do
      git -C "$GIT_ROOT" add "$f"
      echo "    + ${f#$GIT_ROOT/}"
    done

    if git -C "$GIT_ROOT" diff --cached --quiet; then
      echo "  ⚠️  Nothing staged — files may already be committed or unchanged"
      echo ""
      continue
    fi

    git -C "$GIT_ROOT" commit -m "$COMMIT_MSG"
    echo "  ✅  Committed"
    echo ""
  fi
done

$DRY_RUN && echo "Dry run complete. Run without --dry-run to commit."
