# Claude AI Kit

A drop-in `.claude/` structure for software projects. Five specialized agents — each on the right model — that take you from blank repo to shipped feature with minimal human intervention.

---

## What it solves

Running one AI agent for everything means paying Opus prices for grunt work and getting Haiku thinking on architecture. It also means losing review context between sessions, pasting reports manually, and babysitting commits.

This kit routes each role to the right model, tracks all review output as files, and lets agents hand off to each other automatically.

---

## Agents

| Agent | LLM | Role |
|---|---|---|
| **System Designer** | Claude Opus | Reads specs → creates PDRs + Issues in `progress.md` |
| **Architect** | Claude Opus | ADRs, escalations, phase validation |
| **Developer** | DeepSeek V3 | Implements Issues, self-discovers pending corrections |
| **Reviewer** | DeepSeek V3 | Runs ARCH/CRAFT/TEST/SPEC checklists, commits on APPROVED |
| **Tester** | DeepSeek V3 | Integration + E2E tests with real infrastructure |

System Designer and Architect use Claude Code native auth. Developer, Reviewer, and Tester use DeepSeek's Anthropic-compatible API — same Claude Code CLI, cheaper per-token cost for high-volume implementation work.

---

## How it works

```
Phase 0 — Specification
  prompt 01 → specs, ADRs, CLAUDE.md, glossary
  @system-designer → PDRs + Issues (waits for your validation before writing)
  @architect (opt) → stress-tests architecture before dev starts

Phase 1 — Development loop (repeats per Issue)
  @developer → implements → /done → Issue IN REVIEW
  /review → @reviewer runs checklists → writes .claude/reviews/ISSUE-XXX-review-v1.md
    APPROVED          → reviewer updates progress.md + git commit (automatic)
    CHANGES_REQUESTED → developer reads review file → fixes → /review again
    REJECTED (2nd)    → @architect writes .claude/reviews/ISSUE-XXX-arch.md
                      → developer reads arch file → fixes → /review again

Phase 2 — Testing
  @tester → integration + E2E tests for completed phase
```

**You act at three moments**: validate the PDR proposal, trigger `/review` after implementation, and run `@architect` on rejection. Everything else is agent-to-agent.

---

## Prerequisites

- [Claude Code CLI](https://claude.ai/code) installed and authenticated (`claude auth login`)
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
# Step 1 — define the project (run in any Claude session)
# paste: prompts/01-project-specification.md with your project description

# Step 2 — generate PDRs and Issues
python3 .claude/scripts/agent.py system-designer

# Step 3 — (optional) stress-test the architecture
python3 .claude/scripts/agent.py architect
```

### Run the development loop

```bash
# Start or resume development
python3 .claude/scripts/agent.py developer

# Check status at any time
/next

# Mark Issue ready for review
/done

# Trigger review
/review

# If CHANGES_REQUESTED — developer self-discovers the review file
python3 .claude/scripts/agent.py developer

# If REJECTED — architect writes recommendations, then developer applies them
python3 .claude/scripts/agent.py architect
python3 .claude/scripts/agent.py developer
/review
```

### Shell shortcuts (add to `~/.zshrc`)

```bash
source /path/to/your-project/.claude/scripts/shell-functions.sh

designer   # system-designer on Claude Opus
architect  # architect on Claude Opus
dev        # developer on DeepSeek
reviewer   # reviewer on DeepSeek
tester     # tester on DeepSeek
status     # print Issue counts by state
```

---

## Review tracking

All review output is written to `.claude/reviews/` — never lost between sessions, never pasted manually:

```
.claude/reviews/
├── ISSUE-XXX-review-v1.md    First review report (APPROVED / CHANGES_REQUESTED)
├── ISSUE-XXX-review-v2.md    Re-review after corrections
└── ISSUE-XXX-arch.md         Architect decision + required changes (on rejection)
```

Agents read these files automatically on session start. The developer checks for pending corrections before picking a new Issue. The reviewer reads arch recommendations before running its checklists. On APPROVED, the reviewer commits — you don't have to.

---

## Slash commands

| Command | What it does |
|---|---|
| `/next` | Show active Issue, status, next action, recommended agent |
| `/done` | Verify done criteria, mark IN REVIEW, display commit message |
| `/review` | Delegate to @reviewer |
| `/commit-done` | Batch-commit all DONE Issues with no git commit yet (dry-run first) |

---

## File structure

```
.claude/
├── agents/          system-designer · architect · developer · reviewer · tester
├── commands/        /next · /done · /review · /commit-done
├── guides/          workflow.md · review-flow.md
├── reviews/         ISSUE-XXX-review-vN.md · ISSUE-XXX-arch.md (written at runtime)
├── issues/          ISSUE-XXX.md (one per Issue, created by system-designer)
├── pdr/             PDR-XXX.md (one per component, created by system-designer)
├── context/         interfaces-registry.md · decisions-log.md
├── skills/          craftsman-design-patterns.md · architecture-design-patterns.md
├── scripts/         agent.py · agent.sh · setup-hooks.sh · shell-functions.sh
├── hooks/           prepare-commit-msg (prefixes commits with [ISSUE-XXX])
├── settings.json            shared team settings
└── settings.local.json.tpl  personal permissions (gitignored)

CLAUDE.md            project entry point — fill after prompt 01
progress.md          single source of truth for PDR + Issue status
session-state.md     exact state at end of last session (agents read first)
prompts/             01 spec · 02 system-designer · 03 architect · 04 dev · 05 review
```

---

## Guides

- `.claude/guides/workflow.md` — complete lifecycle, every step, all human touchpoints
- `.claude/guides/review-flow.md` — review cycle detail: file formats, who reads what, commit behavior, 2-cycle rule
