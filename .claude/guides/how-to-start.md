# Guide — Starting a New Project

> Answers: "I have this repo, where do I begin?"
> Read ONCE at the start. Then follow `progress.md` and `current-issue.md`.

---

## Prerequisites

Before launching the first agent, verify:
- [ ] Runtime installed (language version required by the project)
- [ ] Build tool available
- [ ] Docker (if the project uses Testcontainers)
- [ ] API keys set (see `.claude/agents/llm-routing.md`)

---

## Step 1 — Understand the structure (10 minutes)

Read in this order:
```
1. CLAUDE.md                              ← project rules + session protocol
2. .claude/guides/agent-orchestration.md  ← how agents collaborate
3. .claude/agents/llm-routing.md          ← which model for which agent
```

Do not read specs in detail yet — they'll be read issue by issue.

---

## Step 2 — Fill in CLAUDE.md

Open `CLAUDE.md` and fill in:
- Project name and goal
- Tech stack table
- Non-Negotiable Rules (framework constraints, patterns to enforce)
- Alarm Signals (patterns that should always trigger Architect escalation)

This file is read by every agent at session start — completeness here avoids repeated questions.

---

## Step 3 — Activate the System Designer (do this first)

```
@system-designer
```

The System Designer will:
1. Read all specs (15-30 min)
2. Propose the list of PDRs (titles + modules only) — **STOP, wait for validation**
3. After validation: create `pdr/*.md`, `issues/*.md`, update `progress.md`

**Do not activate the Developer before `progress.md` is initialized.**

---

## Step 4 — Install git hooks

```bash
bash .claude/scripts/setup-hooks.sh
git add .
git commit -m "chore: init project structure and AI workflow"
```

---

## Step 5 — First Developer session

After `progress.md` has at least one WAITING Issue:

```
@developer
```

The Developer:
1. Runs `bash .claude/scripts/issue-start.sh` (or it runs automatically)
2. Reads `current-issue.md` — everything needed is there
3. Implements
4. Runs `bash .claude/scripts/issue-finish.sh`

---

## Step 6 — First Reviewer session

```
@reviewer
```

The Reviewer:
1. Reads `current-issue.md`
2. Runs all checklists (ARCH / CRAFT / TEST / SPEC)
3. Calls `issue-review.sh APPROVED` or `issue-review.sh CHANGES_REQUESTED "reason"`

---

## Step 7 — Daily rhythm

```
Each session = 1 role = 1 Issue (or 1 review, or 1 test suite)
Never mix roles in the same session.

Check state at start:
  bash .claude/scripts/progress-status.sh

See exact commands: .claude/guides/workflow-commands.md
```

---

## File Reference

| Need | File |
|---|---|
| Current state | `.claude/workspace/current-issue.md` |
| All issues and status | `.claude/workspace/progress.md` |
| Session history | `.claude/workspace/session-state.md` |
| Architectural decisions | `.claude/adr/*.md` |
| How agents collaborate | `.claude/guides/agent-orchestration.md` |
| Exact commands | `.claude/guides/workflow-commands.md` |
| Recovery after break | `.claude/prompts/session-bootstrap.md` |
