# Claude AI Kit — Start Here

A plug-and-play `.claude/` structure for any software project.
Drop it in, run the init prompt, and start building with 5 specialized AI agents.

---

## What's included

```
.claude/
├── agents/                    5 specialized agents
│   ├── system-designer.md     Reads specs → creates PDRs + Issues
│   ├── architect.md           Escalations, ADRs, phase validation
│   ├── developer.md           Implements Issues from progress.md
│   ├── reviewer.md            Craft + architecture review, auto-commits on APPROVED
│   └── tester.md              Integration + E2E tests after DONE
│
├── commands/                  Slash commands
│   ├── /next                  Show active Issue or next available
│   ├── /done                  Mark IN PROGRESS → IN REVIEW, show commit msg
│   ├── /review                Delegate to @reviewer
│   └── /commit-done           Batch-commit all DONE Issues
│
├── reviews/                   File-system store for all review output
│   ├── ISSUE-XXX-review-v1.md Reviewer report (cycle 1)
│   ├── ISSUE-XXX-review-v2.md Reviewer report (cycle 2, after corrections)
│   └── ISSUE-XXX-arch.md      Architect recommendations (on escalation)
│
├── guides/
│   ├── workflow.md            Complete lifecycle — every agent, every human action
│   └── review-flow.md         Review + corrections + architect loop in detail
│
├── scripts/
│   ├── agent.py               LLM router (Anthropic ↔ DeepSeek per agent)
│   ├── agent.sh               Same, bash version
│   ├── setup-hooks.sh         Install git hooks
│   └── commit-done-issues.sh  Auto-commit DONE Issues as Conventional Commits
│
├── hooks/
│   └── prepare-commit-msg     Git hook: prefix commits with [ISSUE-XXX]
│
├── context/
│   ├── interfaces-registry.md Tracks all public interfaces and their status
│   └── decisions-log.md       Lightweight log of key decisions
│
├── skills/
│   ├── craftsman-design-patterns.md   Developer + Reviewer reference
│   └── architecture-design-patterns.md Architect reference
│
├── settings.json              Shared team settings (deny rules + PostToolUse hook)
└── settings.local.json.tpl    Personal permissions template

CLAUDE.md                      Project root entry point (fill in after init)
.env.example                   API keys template
prompts/                       Step-by-step prompts for each phase
```

---

## Quick Start

### 1. Copy into your project

```bash
cp -r claude-ai-kit/.claude your-project/
cp claude-ai-kit/CLAUDE.md your-project/
cp claude-ai-kit/.env.example your-project/
cd your-project
```

### 2. Configure API keys

```bash
cp .env.example .env
# Edit .env: set DEEPSEEK_API_KEY (developer / reviewer / tester)
# Anthropic uses Claude Code native auth — no key needed
```

### 3. Install git hooks

```bash
bash .claude/scripts/setup-hooks.sh
```

### 4. Configure personal permissions

```bash
cp .claude/settings.local.json.tpl .claude/settings.local.json
# Already gitignored — edit to taste
```

### 5. Bootstrap the project (Phase 0)

Run the prompts in `prompts/` in order — see the full guide:

```
prompts/01-project-specification.md   Define project, get specs + ADRs + CLAUDE.md
prompts/02-system-designer.md         Generate PDRs + Issues
prompts/03-architect-grill.md         (Optional) Stress-test architecture before dev
```

### 6. Start building (Phase 1+)

```bash
python3 .claude/scripts/agent.py developer   # picks first WAITING Issue automatically
```

See `.claude/guides/workflow.md` for the complete lifecycle.

---

## Full Workflow (overview)

```
PHASE 0 — SPECIFICATION
  You: run prompt 01 → get specs, ADRs, CLAUDE.md, glossary
  You: run prompt 02 → @system-designer proposes PDRs → you validate → Issues created
  You (opt): run prompt 03 → @architect stress-tests architecture → fixes → dev starts

PHASE 1 — DEVELOPMENT LOOP (repeats per Issue)
  @developer → implements Issue → /done → Issue IN REVIEW
       │
       └─ /review → @reviewer
               │
               ├─ APPROVED ──────────────────────────────────────────────┐
               │    reviewer writes ISSUE-XXX-review-vN.md (APPROVED)    │
               │    reviewer updates progress.md → DONE                  │
               │    reviewer runs git commit  ◄──── auto, no human step  │
               │                                                          │
               ├─ CHANGES_REQUESTED ────────────────────────────────────┐│
               │    reviewer writes ISSUE-XXX-review-vN.md               ││
               │    reviewer updates session-state.md (pointer to file)  ││
               │    @developer reads review file → fixes → /review again ││
               │                                                          ││
               └─ REJECTED (2nd cycle) ─────────────────────────────────┘│
                    @architect writes ISSUE-XXX-arch.md                   │
                    @developer reads arch file → applies → /review again  │
                    @reviewer reads arch file too on re-review            │
                                                                          │
PHASE 2 — TESTING (after each Issue or phase)                            │
  @tester → integration + E2E tests → DONE  ◄─────────────────────────── ┘

PHASE 3 — NEXT ISSUE
  @developer picks next WAITING Issue (P0 → P1 → P2)
  (checks reviews/ first for any pending arch recommendations)
```

---

## Human Touchpoints

These are the only moments you need to act:

| When | What you do |
|---|---|
| After prompt 01 output | Review specs, copy files into project |
| After system-designer proposes PDRs | Validate dependency order + granularity, say OK |
| After architect stress-test | Resolve any Go/No-Go conditions before dev |
| After APPROVED | Nothing — reviewer commits automatically |
| After CHANGES_REQUESTED | Run `@developer` — agent finds the review file itself |
| After REJECTED | Run `@architect` — agent reads review files and writes `ISSUE-XXX-arch.md` |
| After a phase completes | Run `@tester`, then start next phase |

Everything else is agent-to-agent. You should not paste review reports manually.

---

## Slash Commands

| Command | What it does |
|---|---|
| `/next` | Show active Issue, status, next action, recommended agent |
| `/done` | Check all done criteria, mark IN REVIEW, display commit message |
| `/review` | Delegate to @reviewer (reads review files + arch files automatically) |
| `/commit-done` | Batch-commit all DONE Issues that have no git commit yet |

---

## Agent LLM Routing

| Command | Agent | LLM |
|---|---|---|
| `python3 .claude/scripts/agent.py system-designer` | System Designer | Anthropic (Claude Opus) |
| `python3 .claude/scripts/agent.py architect` | Architect | Anthropic (Claude Opus) |
| `python3 .claude/scripts/agent.py developer` | Developer | DeepSeek V3 |
| `python3 .claude/scripts/agent.py reviewer` | Reviewer | DeepSeek V3 |
| `python3 .claude/scripts/agent.py tester` | Tester | DeepSeek V3 |

Or use shell functions (add to `~/.zshrc`):

```bash
source .claude/scripts/shell-functions.sh
designer / architect / dev / reviewer / tester
```

---

## Key Design Decisions

**Reviews are files, not chat.** Every reviewer report and architect recommendation lands in `.claude/reviews/`. The developer reads them on session start — no copy-pasting, no lost context between sessions.

**Reviewer commits on APPROVED.** After approving (first review or re-review), the reviewer updates `progress.md`, `interfaces-registry.md`, `session-state.md`, and runs `git commit`. You don't need to.

**Developer self-discovers work.** On session start, the developer reads `session-state.md` and `.claude/reviews/ISSUE-XXX-*.md` to find any pending corrections or architect recommendations before picking a new Issue.
