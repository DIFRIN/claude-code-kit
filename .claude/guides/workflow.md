# Workflow Guide

Complete lifecycle of a project using Claude AI Kit — every phase, every agent, every human action.

---

## Overview

```
Phase 0  Specification     (you + Claude, one time)
Phase 1  Development loop  (agents, repeats per Issue)
Phase 2  Testing           (tester agent, after phase or project)
```

Human actions are marked **[YOU]**. Everything else is agent-driven.

---

## Phase 0 — Specification

Run once at project start. Produces all the context agents need.

### Step 0.1 — Define the project

**[YOU]** Open Claude (Anthropic model). Paste `prompts/01-project-specification.md` with your project description filled in.

Claude will:
1. Ask 5-10 clarification questions
2. Wait for your answers
3. Produce: `CLAUDE.md`, `specs/*.md`, `adr/*.md`, `glossary.md`, `constraints.md`, `roadmap.md`

**[YOU]** Copy each output into your project. Review the specs carefully — this is the last time you'll touch them before development.

**[YOU]** Things to check:
- ADRs cover language, framework, architecture style, data store, deployment
- Constraints are precise and testable (not vague)
- Specs have concrete interface examples, not just descriptions
- Roadmap phases have explicit done criteria

---

### Step 0.2 — Create PDRs and Issues

**[YOU]** Start the system-designer agent:
```bash
python3 .claude/scripts/agent.py system-designer
```
Or in Claude Code: paste `prompts/02-system-designer.md`.

System Designer will:
1. Read `CLAUDE.md`, `specs/`, `adr/`, `interfaces-registry.md`
2. Propose the PDR list in chat — **STOPS and waits**

**[YOU]** Validate the PDR proposal before saying OK:
- Dependency order correct? (foundation before features)
- No missing cross-cutting concerns (observability, security, config)?
- Each PDR covers one cohesive component?
- Issue counts reasonable? (L max, split XL)

**[YOU]** Say OK (or ask for adjustments).

System Designer then creates: `pdr/*.md`, `issues/*.md`, updates `progress.md` and `interfaces-registry.md`.

---

### Step 0.3 — Stress-test the architecture (optional but recommended)

**[YOU]** Run the architect grill:
```bash
python3 .claude/scripts/agent.py architect
```
Or paste `prompts/03-architect-grill.md`.

Architect will:
- Find the 5 highest-risk decisions
- Challenge each ADR
- Identify hidden couplings and missing cross-cutting concerns
- Give a Go / No-Go verdict with conditions

**[YOU]** Resolve any No-Go conditions. Update specs/ADRs if needed. Then start development.

---

## Phase 1 — Development Loop

Repeats for every Issue until all Issues are DONE.

### Step 1.1 — Check status

**[YOU]** (Optional but useful at session start):
```
/next
```
Shows: active Issue, status, next action, recommended agent.

---

### Step 1.2 — Implement

**[YOU]** Start the developer:
```bash
python3 .claude/scripts/agent.py developer
```
Or in Claude Code: `@developer`

Developer will automatically:
1. Read `session-state.md` — pending corrections? → go to Step 1.4
2. Read `progress.md` — find next WAITING Issue (P0 → P1 → P2)
3. Check `.claude/reviews/ISSUE-XXX-*.md` — pending arch recommendations? → apply first
4. Implement the Issue
5. Run tests
6. Update `progress.md` (IN PROGRESS → IN REVIEW), `session-state.md`, `interfaces-registry.md`

**To target a specific Issue**:
```
@developer implement ISSUE-XXX
```

**To resume an interrupted session**:
```
@developer resume
```

---

### Step 1.3 — Review

**[YOU]** Trigger the review:
```
/review
```
Or: `@reviewer`

Reviewer will automatically:
1. Identify the Issue IN REVIEW in `progress.md`
2. Read any existing `.claude/reviews/ISSUE-XXX-arch.md` (architect requirements)
3. Run all checklists: ARCH / CRAFT / TEST / SPEC
4. Write report to `.claude/reviews/ISSUE-XXX-review-v1.md`
5. Act on the result (see below)

---

### Step 1.3a — Review result: APPROVED

Reviewer automatically:
- Updates `progress.md`: IN REVIEW → DONE
- Updates `interfaces-registry.md`: IN PROGRESS → STABLE
- Updates `session-state.md`
- Runs `git commit` with Conventional Commit message

**[YOU]** Nothing to do. Start the next iteration at Step 1.2.

---

### Step 1.3b — Review result: CHANGES_REQUESTED

Reviewer automatically:
- Writes `.claude/reviews/ISSUE-XXX-review-v1.md` (blocking + non-blocking points)
- Updates `session-state.md`: next action → "Developer: fix blocking points in review file"
- Does NOT commit

**[YOU]** Run the developer again — it will self-discover the corrections:
```bash
python3 .claude/scripts/agent.py developer
```

Developer will:
1. See `session-state.md` says "fix blocking points"
2. Read `.claude/reviews/ISSUE-XXX-review-v1.md` — blocking points only
3. Read `.claude/reviews/ISSUE-XXX-arch.md` if it exists
4. Apply fixes (only in Issue scope — nothing else)
5. Leave `progress.md` as IN REVIEW

**[YOU]** Re-trigger the review:
```
/review
```

Reviewer writes `.claude/reviews/ISSUE-XXX-review-v2.md` and re-applies the same outcome logic.

---

### Step 1.3c — Review result: REJECTED (2nd CHANGES_REQUESTED)

After two failed cycles, reviewer:
- Updates `progress.md`: IN REVIEW → BLOCKED
- Updates `session-state.md`
- Escalates: "@architect ISSUE-XXX rejected after 2 cycles"

**[YOU]** Run the architect:
```bash
python3 .claude/scripts/agent.py architect
```

Architect will:
1. Read `.claude/reviews/ISSUE-XXX-review-v1.md` and `v2.md`
2. Read `CLAUDE.md`, relevant `adr/`, `specs/`, `pdr/`
3. Write decision + required changes to `.claude/reviews/ISSUE-XXX-arch.md`
4. Update `session-state.md`: next action → "Developer: apply arch recommendations"
5. Create an ADR if a public interface is affected

**[YOU]** Run the developer — it reads the arch file automatically:
```bash
python3 .claude/scripts/agent.py developer
```

**[YOU]** Re-trigger review:
```
/review
```

Reviewer reads `ISSUE-XXX-arch.md` as part of the review — validates that arch requirements were applied.

---

### Step 1.4 — Corrections flow (session resume)

This happens when `session-state.md` says "fix blocking points" and you start a new developer session. The developer handles it without you needing to paste anything:

1. Reads `session-state.md` → sees pending corrections
2. Reads `.claude/reviews/ISSUE-XXX-review-vN.md` → fixes all blocking points
3. Reads `.claude/reviews/ISSUE-XXX-arch.md` if present → applies all required changes
4. Leaves `progress.md` as IN REVIEW
5. Updates `session-state.md`: next action → "Launch @reviewer"

**[YOU]** Run `/review`.

---

## Phase 2 — Testing

Run after a phase of Issues is complete (or after the full project).

**[YOU]** Start the tester:
```bash
python3 .claude/scripts/agent.py tester
```

Tester writes integration and E2E tests for all DONE Issues in the phase.

---

## Batch Commit (manual fallback)

If you need to commit multiple DONE Issues at once (e.g. after a session where the reviewer failed to commit):

```
/commit-done
```

This dry-runs first, shows you the commit list, asks for confirmation.

---

## Reviews Directory Reference

```
.claude/reviews/
├── ISSUE-XXX-review-v1.md   First review report
├── ISSUE-XXX-review-v2.md   Re-review after corrections
└── ISSUE-XXX-arch.md        Architect decision + required changes
```

All agents read these files automatically. You never paste them manually.

Status values in review files: `APPROVED` | `CHANGES_REQUESTED` | `REJECTED`

---

## Issue Status Flow

```
WAITING → IN PROGRESS → IN REVIEW → DONE
                              │
                              └─ BLOCKED (after 2 failed cycles + arch escalation)
```

After architect fixes: BLOCKED → IN PROGRESS → IN REVIEW → DONE

---

## Priority Order

Developer always picks in this order:
1. Pending corrections (session-state.md flag)
2. Pending arch recommendations (`.claude/reviews/ISSUE-XXX-arch.md`)
3. P0 WAITING Issues with all deps DONE
4. P1 WAITING Issues with all deps DONE
5. P2 WAITING Issues with all deps DONE
