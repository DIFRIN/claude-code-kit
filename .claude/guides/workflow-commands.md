# Guide — Exact Workflow Commands

> Copy-paste commands for every scenario, from project start to daily development loop.
> No decisions to make — follow the sequence.

---

## PHASE 0 — Initial Setup (once)

### 0.1 — API keys

```bash
# Add to ~/.zshrc or ~/.bashrc
export ANTHROPIC_API_KEY="sk-ant-..."
export DEEPSEEK_API_KEY="sk-..."   # optional — for DeepSeek routing
source ~/.zshrc

# Verify
claude --version
```

See `.claude/agents/llm-routing.md` for DeepSeek setup.

### 0.2 — Install git hooks

```bash
bash .claude/scripts/setup-hooks.sh
# → installs prepare-commit-msg hook
# → auto-prefixes commits with [ISSUE-XXX] when an Issue is IN_PROGRESS
```

---

## PHASE 1 — System Designer (once, before coding)

> Goal: transform specs into PDRs and Issues in progress.md.
> After this phase, the Developer never needs to read specs.

### Session 1.A — Launch System Designer

```
@system-designer
```

The System Designer will:
1. Read all specs and adr/
2. Propose the list of PDRs (titles + modules only)
3. **STOP — wait for human validation**

### Session 1.B — Validate and trigger creation

If the list is correct:
```
OK, proceed to creation.
```

If adjustments needed:
```
Adjustment: [describe the change]
Then proceed to creation.
```

The System Designer then creates:
- `.claude/workspace/pdr/PDR-XXX.md`
- `.claude/workspace/issues/ISSUE-XXX.md`
- Updates `.claude/workspace/progress.md`
- Updates `.claude/workspace/interfaces-registry.md`

### After System Designer

```bash
git add .claude/workspace/pdr/ .claude/workspace/issues/ .claude/workspace/progress.md
git commit -m "feat: system designer — PDRs and Issues created"
```

---

## PHASE 2 — Development Loop (repeat per Issue)

### Start of day — check state

```bash
# Quick status (zero AI tokens)
bash .claude/scripts/progress-status.sh

# Active issue
cat .claude/workspace/current-issue.md | head -5

# Next available issues
grep "WAITING" .claude/workspace/progress.md | head -5
```

---

### Developer session — new Issue

```
@developer
```

Developer follows its protocol: reads `current-issue.md`, runs `issue-start.sh` if needed, implements, calls `issue-finish.sh`.

---

### Reviewer session

```
@reviewer
```

Reviewer reads `current-issue.md`, runs all checklists, calls `issue-review.sh`.

**→ Three outcomes:**

---

#### CASE A — APPROVED ✅

Reviewer calls:
```bash
bash .claude/scripts/issue-review.sh APPROVED
git add -p   # stage issue files only, not review reports
git commit -m "feat(scope): description

Module: xxx
Size: M

Refs: ISSUE-XXX"
bash .claude/scripts/issue-next.sh
```

→ Back to Developer session — New Issue.

---

#### CASE B — CHANGES_REQUESTED ⚠️

Reviewer calls:
```bash
bash .claude/scripts/issue-review.sh CHANGES_REQUESTED "Detailed reason"
```

Then reactivate Developer:
```
@developer
The Reviewer requested corrections on ISSUE-XXX.
Feedback is in .claude/workspace/current-issue.md section "Reviewer Feedback".
Fix the BLOCKING points only.
```

Then re-review:
```
@reviewer re-review ISSUE-XXX — blocking points only.
```

---

#### CASE C — Architect Escalation 🏛️

> When 2nd CHANGES_REQUESTED, or blocking ambiguity.

```
@architect ESCALATION — [problem description + precise question]
```

If Architect produces an ADR:
```bash
git add .claude/adr/ADR-XXX-*.md
git commit -m "arch: ADR-XXX — [decision title]"
```

---

### Tester session

```
@tester
```

```bash
# Run integration tests
[project test command with integration profile]

git add .
git commit -m "test(ISSUE-XXX): integration tests

Tests: X integration, Y contracts
Result: X/X pass"
```

---

## PHASE 3 — Resuming after interruption

```
Use .claude/prompts/session-bootstrap.md
```

Or directly:
```
Read .claude/workspace/current-issue.md and run progress-status.sh.
Tell me: what issue is active, what is the next action?
```

---

## Quick Reference — Which prompt for which situation?

| Situation | Prompt |
|---|---|
| PDR + Issue creation | `@system-designer` |
| Architectural decision | `@architect [question]` |
| Development | `@developer` |
| Review | `@reviewer` |
| Corrections after review | `@developer — apply feedback in current-issue.md` |
| Re-review | `@reviewer re-review ISSUE-XXX — blocking points only` |
| Integration tests | `@tester` |
| Recovery / state | Use `session-bootstrap.md` |

---

## Slash Commands (any session)

```
/next     → What is the next action? Which Issue to take?
/done     → Mark Issue IN_REVIEW + show commit message
/review   → Delegate to @reviewer on the IN_REVIEW Issue
```

---

## Project Health Commands

```bash
# Global status (zero AI tokens)
bash .claude/scripts/progress-status.sh

# Build
[project build command]

# Tests
[project test command]

# Check no framework annotations in domain layer
grep -r "@Component\|@Service\|@Repository\|@Autowired" src/domain/ \
  && echo "❌ VIOLATION" || echo "✅ DOMAIN CLEAN"
```
