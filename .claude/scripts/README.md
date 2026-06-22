# Scripts — Agent Lifecycle Management

## What these scripts do

Manage all issue state transitions and agent invocations. Agents call these scripts directly — you don't need to call them manually except to start a session or check status.

## Issue lifecycle scripts

| Script | Transition | Called by |
|--------|------------|-----------|
| `issue-start.sh [ISSUE-XXX]` | WAITING → IN_PROGRESS, creates `current-issue.md` | Developer |
| `issue-finish.sh` | IN_PROGRESS → IN_REVIEW | Developer |
| `issue-review.sh APPROVED` | IN_REVIEW → APPROVED | Reviewer |
| `issue-review.sh CHANGES_REQUESTED "reason"` | IN_REVIEW → CHANGES_REQUESTED | Reviewer |
| `issue-next.sh` | APPROVED → DONE, archives issue, picks next | Reviewer |
| `issue-block.sh "reason"` | any → BLOCKED | Developer |
| `issue-unblock.sh [--resume] [ISSUE-XXX]` | BLOCKED → WAITING or IN_PROGRESS | Developer / Architect |
| `progress-status.sh` | Prints one-line count per status (zero AI tokens) | Human / CI |
| `dev-loop.sh [--max N] [--dry-run]` | Runs Developer ↔ Reviewer in a loop | Human |
| `reformat-progress.sh` | Migrates progress.md to canonical 5-column format | Human (migration only) |

## Agent runner scripts

| Script | Purpose |
|--------|---------|
| `agent.py` | LLM router — selects Anthropic or DeepSeek per agent role |
| `agent.sh` | Same, bash version |
| `shell-functions.sh` | Shell aliases: `dev`, `designer`, `architect`, `reviewer`, `tester` |

## Git hooks

```bash
# Install once after git init/clone
bash .claude/scripts/setup-hooks.sh
```

`prepare-commit-msg` — auto-prefixes commit messages with `[ISSUE-XXX]` when an Issue is IN_PROGRESS. Transparent — no workflow change needed.

## Setup

```bash
cp .env.example .env
# Set ANTHROPIC_API_KEY and DEEPSEEK_API_KEY
```

## Shell shortcuts (add to `~/.zshrc` / `~/.bashrc`)

```bash
source /path/to/your-project/.claude/scripts/shell-functions.sh

dev        # developer on DeepSeek
reviewer   # reviewer on DeepSeek
tester     # tester on DeepSeek
designer   # system-designer on Claude Opus
architect  # architect on Claude Opus
```
