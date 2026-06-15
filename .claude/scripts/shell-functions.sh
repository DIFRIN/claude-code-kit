# Claude AI Kit — Shell Functions
# Add to ~/.zshrc or ~/.bashrc:
#   export DEEPSEEK_API_KEY="sk-..."
#   # No ANTHROPIC_API_KEY needed — Claude Code uses native auth
#   source /path/to/project/.claude/scripts/shell-functions.sh

_kit_root() { echo "${CLAUDE_KIT_ROOT:-$PWD}"; }
_run_agent() { python3 "$(_kit_root)/.claude/scripts/agent.py" "$1" "$@"; }

designer()  { _run_agent "system-designer"; }
architect() { _run_agent "architect"; }
dev()       { _run_agent "developer"; }
reviewer()  { _run_agent "reviewer"; }
tester()    { _run_agent "tester"; }

status() {
  local pf="$(_kit_root)/.claude/progress.md"
  echo "=== Project Status ==="
  grep -oE "ISSUE-[0-9]+" "$pf" 2>/dev/null | wc -l | xargs echo "Total Issues:"
  grep "IN PROGRESS" "$pf" 2>/dev/null | grep -oE "ISSUE-[0-9]+" | head -3 | xargs echo "In Progress:"
  grep "IN REVIEW"   "$pf" 2>/dev/null | grep -oE "ISSUE-[0-9]+" | head -3 | xargs echo "In Review:"
  grep "DONE"        "$pf" 2>/dev/null | grep -oE "ISSUE-[0-9]+" | wc -l | xargs echo "Done:"
}
