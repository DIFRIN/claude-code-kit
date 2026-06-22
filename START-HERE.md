# Claude AI Kit — Start Here

A plug-and-play `.claude/` structure for any software project.
Drop it in, run the init prompt, and start building with 5 specialized AI agents.

---

## What's included

```
.claude/
├── agents/                           5 specialized agents
│   ├── system-designer.md            Reads specs → creates PDRs + Issues
│   ├── architect.md                  Escalations, ADRs, phase validation
│   ├── developer.md                  Reads current-issue.md, implements, calls issue-finish.sh
│   ├── reviewer.md                   Craft + architecture review, auto-commits on APPROVED
│   ├── tester.md                     Integration + E2E tests after DONE
│   └── llm-routing.md                Model table, DeepSeek config, cost estimates
│
├── workspace/                        Live state — changes every session
│   ├── current-issue.md              Active issue (single file — the only thing Developer reads)
│   ├── progress.md                   All PDR + Issue statuses
│   ├── session-state.md              Exact state at end of last session
│   ├── interfaces-registry.md        Public interfaces and their status
│   ├── decisions-log.md              Lightweight key-decision log
│   ├── known-issues.md               Cross-session tech debt tracker
│   ├── recommendations-tracking.md   Pending Reviewer recommendations
│   ├── issues/                       ISSUE-XXX.md (created by system-designer)
│   └── pdr/                          PDR-XXX.md (created by system-designer)
│
├── scripts/
│   ├── issue-start.sh                WAITING → IN_PROGRESS, creates current-issue.md
│   ├── issue-finish.sh               IN_PROGRESS → IN_REVIEW
│   ├── issue-review.sh               APPROVED | CHANGES_REQUESTED verdict
│   ├── issue-next.sh                 APPROVED → DONE + start next issue
│   ├── issue-block.sh                any → BLOCKED
│   ├── progress-status.sh            One-line status (zero AI tokens)
│   ├── dev-loop.sh                   Automated Developer ↔ Reviewer loop
│   ├── agent.py                      LLM router (Anthropic ↔ DeepSeek per agent)
│   ├── agent.sh                      Same, bash version
│   └── setup-hooks.sh                Install git hooks
│
├── commands/                         /next · /done · /review · /commit-done
│
├── guides/
│   ├── agent-orchestration.md        Full lifecycle, diagrams, anti-patterns
│   ├── workflow-commands.md          Exact copy-paste commands for every scenario
│   ├── how-to-start.md               Step-by-step new project kickoff
│   └── review-flow.md                Review cycle detail: formats, 2-cycle rule
│
├── prompts/
│   ├── 01-project-specification.md   Define project → specs + ADRs + CLAUDE.md
│   ├── 02-system-designer.md         Generate PDRs + Issues
│   ├── 03-architect-grill.md         Stress-test architecture before dev
│   ├── 04-developer-session.md       Developer session activation
│   ├── 05-review-session.md          Review session activation
│   └── session-bootstrap.md          Universal recovery prompt (lost context)
│
├── reviews/                          ISSUE-XXX-review-vN.md · ISSUE-XXX-arch.md (runtime)
├── skills/
│   ├── craftsman-design-patterns.md
│   ├── architecture-design-patterns.md
│   └── token-budget.md               Per-role context loading rules
│
├── hooks/
│   └── prepare-commit-msg            Git hook: prefix commits with [ISSUE-XXX]
│
├── settings.json                     Shared team settings
└── settings.local.json.tpl           Personal permissions template

CLAUDE.md                             Project root entry point (fill in after init)
.env.example                          API keys template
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

```
.claude/prompts/01-project-specification.md   Define project → specs + ADRs + CLAUDE.md
.claude/prompts/02-system-designer.md         Generate PDRs + Issues
.claude/prompts/03-architect-grill.md         (Optional) Stress-test architecture before dev
```

### 6. Start building

```bash
bash .claude/scripts/issue-start.sh               # claims first WAITING Issue
python3 .claude/scripts/agent.py developer        # reads current-issue.md, implements
```

See `.claude/guides/how-to-start.md` for the full step-by-step guide.

---

## Full Workflow

```
PHASE 0 — SPECIFICATION
  You: run prompt 01 → specs, ADRs, CLAUDE.md, glossary
  You: run prompt 02 → @system-designer proposes PDRs → you validate → Issues written
  You (opt): run prompt 03 → @architect stress-tests → fixes → dev starts

PHASE 1 — DEVELOPMENT LOOP (repeats per Issue)
  issue-start.sh → current-issue.md created (WAITING → IN_PROGRESS)
  @developer → reads current-issue.md only → implements → issue-finish.sh
       │
       └─ /review → @reviewer
               │
               ├─ APPROVED ──────────────────────────────────────────────────┐
               │    issue-review.sh APPROVED                                  │
               │    git commit (reviewer runs it)                             │
               │    issue-next.sh → DONE + starts next Issue                 │
               │                                                              │
               ├─ CHANGES_REQUESTED ─────────────────────────────────────────┤
               │    issue-review.sh CHANGES_REQUESTED "reason"               │
               │    → feedback appended to current-issue.md                  │
               │    @developer re-reads current-issue.md → fixes             │
               │    issue-finish.sh → /review again                          │
               │                                                              │
               └─ REJECTED (2nd cycle) ───────────────────────────────────── ┤
                    @architect writes .claude/reviews/ISSUE-XXX-arch.md      │
                    @developer applies → issue-finish.sh → /review           │
                                                                              │
PHASE 2 — TESTING                                                             │
  @tester → integration + E2E tests → DONE ◄────────────────────────────── ──┘

PHASE 3 — NEXT ISSUE
  issue-next.sh auto-calls issue-start.sh → picks next WAITING Issue
```

**Automated mode**: `bash .claude/scripts/dev-loop.sh` runs the loop without manual steps.

---

## Human Touchpoints

| When | What you do |
|---|---|
| After prompt 01 output | Review specs, copy files into project |
| After system-designer proposes PDRs | Validate dependency order + granularity, say OK |
| After architect stress-test | Resolve any Go/No-Go conditions |
| After APPROVED | Nothing — reviewer commits automatically |
| After CHANGES_REQUESTED | Run `@developer` — feedback is already in `current-issue.md` |
| After REJECTED | Run `@architect` → writes `ISSUE-XXX-arch.md` → `@developer` applies |
| After a phase completes | Run `@tester`, then start next phase |

---

## Slash Commands

| Command | What it does |
|---|---|
| `/next` | Show active Issue, status, next action, recommended agent |
| `/done` | Check done criteria, call `issue-finish.sh`, display commit message |
| `/review` | Delegate to @reviewer |
| `/commit-done` | Batch-commit all DONE Issues with no git commit yet |

---

## LLM Routing

| Agent | Model | Why |
|---|---|---|
| System Designer | Claude Opus | Reads all specs, produces compilable interfaces |
| Architect | Claude Opus | Architectural decisions, ADRs, trade-off reasoning |
| Developer | DeepSeek V3 | Precise implementation, strong on code, low cost |
| Reviewer | DeepSeek V3 | Structured checklist task, no architectural reasoning needed |
| Tester | DeepSeek V3 | Structured technical task |

Full details + DeepSeek endpoint config: `.claude/agents/llm-routing.md`

---

## Key Design Decisions

**`current-issue.md` is the only file Developer reads.** The System Designer writes a self-contained issue file (objective, files, interfaces, done criteria). Developer reads one file and calls two scripts. No parsing of `progress.md`, no loading of specs.

**Scripts manage all state transitions.** `issue-start/finish/review/next/block.sh` handle every status change in `progress.md` and `current-issue.md`. Agents call scripts — no manual file editing.

**Reviewer feedback lives inline.** `issue-review.sh CHANGES_REQUESTED "reason"` appends a "Reviewer Feedback" section to `current-issue.md`. Developer re-reads the same file — no separate report file to find.

**Reviewer commits on APPROVED.** After `issue-review.sh APPROVED`, the reviewer runs `git commit` and then `issue-next.sh`. You don't have to.

**Token budget by design.** Each agent loads only what it needs — Developer reads one file, Reviewer reads one file + one optional arch file. See `.claude/skills/token-budget.md` for per-role budgets.
