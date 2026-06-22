# Claude AI Kit

A drop-in `.claude/` structure for software projects. Five specialized agents — each on the right model — that take you from blank repo to shipped feature with minimal human intervention.

---

## What it solves

Running one AI agent for everything means paying Opus prices for grunt work and getting Haiku thinking on architecture. It also means losing review context between sessions, pasting reports manually, and babysitting commits.

This kit routes each role to the right model, tracks all state as files, and lets agents hand off to each other automatically via a set of shell scripts that manage the issue lifecycle.

---

## Agents

| Agent | LLM | Role |
|---|---|---|
| **System Designer** | Claude Opus | Reads specs → creates PDRs + Issues in `progress.md` |
| **Architect** | Claude Opus | ADRs, escalations, phase validation |
| **Developer** | DeepSeek V3 | Reads `current-issue.md`, implements, calls `issue-finish.sh` |
| **Reviewer** | DeepSeek V3 | Runs ARCH/CRAFT/TEST/SPEC checklists, commits on APPROVED |
| **Tester** | DeepSeek V3 | Integration + E2E tests with real infrastructure |

System Designer and Architect use Claude Code native auth. Developer, Reviewer, and Tester use DeepSeek's Anthropic-compatible API — same Claude Code CLI, cheaper per-token cost for high-volume implementation work.

See `.claude/agents/llm-routing.md` for model IDs, DeepSeek endpoint config, and cost estimates.

---

## How it works

```
Phase 0 — Specification
  prompt 01 → specs, ADRs, CLAUDE.md, glossary
  @system-designer → PDRs + Issues in workspace/progress.md (waits for validation)
  @architect (opt) → stress-tests architecture before dev starts

Phase 1 — Development loop (repeats per Issue)
  bash .claude/scripts/issue-start.sh   → claims next WAITING Issue, creates current-issue.md
  @developer → reads current-issue.md, implements, calls issue-finish.sh
  /review → @reviewer runs checklists, writes .claude/reviews/ISSUE-XXX-review-v1.md
    APPROVED          → issue-review.sh APPROVED + git commit + issue-next.sh (automatic)
    CHANGES_REQUESTED → issue-review.sh appends feedback to current-issue.md
                      → developer reads current-issue.md, fixes, calls issue-finish.sh again
    REJECTED (2nd)    → @architect writes .claude/reviews/ISSUE-XXX-arch.md
                      → developer reads arch file, fixes, /review again

Phase 2 — Testing
  @tester → integration + E2E tests for completed phase
```

**You act at three moments**: validate the PDR proposal, trigger `/review` after implementation, and run `@architect` on rejection. Everything else is agent-to-agent.

For a fully automated loop: `bash .claude/scripts/dev-loop.sh`

---

## Prerequisites

- [Claude Code CLI](https://claude.ai/code) installed and authenticated
- Python 3.8+
- DeepSeek API key — [platform.deepseek.com](https://platform.deepseek.com/api_keys)
- Git

---

## Installation

```bash
# Copy into your project
cp -r claude-ai-kit/.claude your-project/
cp claude-ai-kit/CLAUDE.md your-project/
cp claude-ai-kit/.env.example your-project/
cd your-project

# Set your DeepSeek key
cp .env.example .env
echo "DEEPSEEK_API_KEY=sk-your-key-here" >> .env

# Install git hooks
bash .claude/scripts/setup-hooks.sh

# Copy personal permission settings (gitignored)
cp .claude/settings.local.json.tpl .claude/settings.local.json
```

---

## Usage

### Start a project

```bash
# Step 1 — define the project
# Paste .claude/prompts/01-project-specification.md with your project description

# Step 2 — generate PDRs and Issues
python3 .claude/scripts/agent.py system-designer
# → proposes PDR list, waits for your validation, then writes files

# Step 3 — (optional) stress-test the architecture
python3 .claude/scripts/agent.py architect
```

### Run the development loop

```bash
# Check state (zero AI tokens)
bash .claude/scripts/progress-status.sh

# Claim the next Issue and start implementing
bash .claude/scripts/issue-start.sh      # auto-detects first WAITING issue
python3 .claude/scripts/agent.py developer

# When implementation is done, move to review
bash .claude/scripts/issue-finish.sh
/review

# If CHANGES_REQUESTED — feedback is already in current-issue.md
python3 .claude/scripts/agent.py developer

# If REJECTED — architect writes recommendations, then developer applies them
python3 .claude/scripts/agent.py architect
python3 .claude/scripts/agent.py developer
/review

# Fully automated loop
bash .claude/scripts/dev-loop.sh [--max N] [--dry-run]
```

### Resume after a break

```
Use .claude/prompts/session-bootstrap.md
— reads current-issue.md + progress-status.sh, answers where you are in 2 questions
```

### Shell shortcuts (add to `~/.zshrc`)

```bash
source /path/to/your-project/.claude/scripts/shell-functions.sh

designer   # system-designer on Claude Opus
architect  # architect on Claude Opus
dev        # developer on DeepSeek
reviewer   # reviewer on DeepSeek
tester     # tester on DeepSeek
```

---

## Issue lifecycle scripts

The scripts manage all state transitions — agents call them directly:

| Script | Transition | Called by |
|---|---|---|
| `issue-start.sh [--dry-run] [ISSUE-XXX]` | WAITING → IN_PROGRESS; CHANGES_REQUESTED → IN_PROGRESS (resume) | Developer |
| `issue-finish.sh` | IN_PROGRESS → IN_REVIEW | Developer |
| `issue-review.sh APPROVED` | IN_REVIEW → APPROVED | Reviewer |
| `issue-review.sh CHANGES_REQUESTED "reason"` | IN_REVIEW → CHANGES_REQUESTED, appends feedback | Reviewer |
| `issue-next.sh` | APPROVED → DONE, archives issue, starts next | Reviewer |
| `issue-block.sh "reason"` | any → BLOCKED | Developer |
| `issue-unblock.sh [--resume] [ISSUE-XXX]` | BLOCKED → WAITING or IN_PROGRESS | Developer / Architect |
| `progress-status.sh` | Prints one-line count per status | Human / CI |
| `dev-loop.sh [--max N] [--dry-run]` | Runs Developer ↔ Reviewer loop (auto-handles CHANGES_REQUESTED rounds) | Human |
| `reformat-progress.sh` | Migrates progress.md to canonical 5-column format | Human (migration) |

---

## Slash commands

| Command | What it does |
|---|---|
| `/next` | Show active Issue, status, next action, recommended agent |
| `/done` | Verify done criteria, call `issue-finish.sh`, display commit message |
| `/review` | Delegate to @reviewer |
| `/commit-done` | Batch-commit all DONE Issues with no git commit yet |

---

## File structure

```
.claude/
├── agents/
│   ├── system-designer.md
│   ├── architect.md
│   ├── developer.md
│   ├── reviewer.md
│   ├── tester.md
│   └── llm-routing.md        model table, DeepSeek config, cost estimates
│
├── workspace/                ← live state (changes every session)
│   ├── current-issue.md      active issue — the only file Developer reads
│   ├── progress.md           all PDR + Issue statuses
│   ├── session-state.md      exact state at end of last session
│   ├── interfaces-registry.md
│   ├── decisions-log.md
│   ├── known-issues.md       cross-session tech debt tracker
│   ├── recommendations-tracking.md  pending Reviewer recommendations
│   ├── issues/               ISSUE-XXX.md (created by system-designer)
│   └── pdr/                  PDR-XXX.md (created by system-designer)
│
├── scripts/
│   ├── issue-start.sh        WAITING → IN_PROGRESS (also handles CHANGES_REQUESTED resume)
│   ├── issue-finish.sh       IN_PROGRESS → IN_REVIEW
│   ├── issue-review.sh       APPROVED | CHANGES_REQUESTED
│   ├── issue-next.sh         APPROVED → DONE + start next
│   ├── issue-block.sh        any → BLOCKED
│   ├── issue-unblock.sh      BLOCKED → WAITING or IN_PROGRESS
│   ├── progress-status.sh    one-line status (zero AI tokens)
│   ├── dev-loop.sh           automated Developer ↔ Reviewer loop (with fix-round cycle)
│   ├── reformat-progress.sh  migrate progress.md to canonical format
│   ├── agent.py              LLM router (Anthropic ↔ DeepSeek per agent)
│   ├── agent.sh              same, bash version
│   ├── setup-hooks.sh        install git hooks
│   ├── git-hooks/
│   │   └── prepare-commit-msg    auto-prefix commits with [ISSUE-XXX]
│   └── README.md             script reference
│
├── commands/                 /next · /done · /review · /commit-done
├── guides/
│   ├── agent-orchestration.md   full lifecycle, diagrams, anti-patterns
│   ├── workflow-commands.md     exact copy-paste commands for every scenario
│   ├── how-to-start.md          step-by-step new project kickoff
│   └── review-flow.md           review file formats, 2-cycle rule, commit behavior
│
├── prompts/
│   ├── 01-project-specification.md   define project → specs + ADRs + CLAUDE.md
│   ├── 02-system-designer.md         generate PDRs + Issues
│   ├── 03-architect-grill.md         stress-test architecture before dev
│   ├── 04-developer-session.md       developer session activation
│   ├── 05-review-session.md          review session activation
│   └── session-bootstrap.md          universal recovery prompt (lost context)
│
├── reviews/                  ISSUE-XXX-review-vN.md · ISSUE-XXX-arch.md (runtime)
├── skills/
│   ├── craftsman-design-patterns.md
│   ├── architecture-design-patterns.md
│   └── token-budget.md       per-role context loading rules
│
├── settings.json             shared team settings
└── settings.local.json.tpl   personal permissions (gitignored)

CLAUDE.md          project entry point — fill after init prompt
.env.example       API keys template
```

---

## Guides

- `.claude/guides/agent-orchestration.md` — complete lifecycle with diagrams, per-agent context rules, anti-patterns, conflict resolution
- `.claude/guides/workflow-commands.md` — exact copy-paste commands for every scenario
- `.claude/guides/how-to-start.md` — step-by-step guide from blank repo to first Developer session
- `.claude/guides/review-flow.md` — review cycle detail: file formats, who reads what, commit behavior, 2-cycle rule
