# Guide — Agent Orchestration

> How to coordinate Developer, Reviewer, Tester, and Architect
> to produce production-grade code with minimum back-and-forth.
> Read by the human orchestrating agents; can also be given as context to any agent.

---

## 1. Workflow Overview

```
┌─────────────────────────────────────────────────────┐
│           PHASE 0 — DESIGN (once)                   │
│                                                     │
│  ┌─────────────────┐    ┌────────────┐              │
│  │ SYSTEM DESIGNER │───▶│  ARCHITECT │ (escalations) │
│  └─────────────────┘    └────────────┘              │
│    Produces PDRs + Issues in progress.md            │
└─────────────────────────────────────────────────────┘
                       │
                       ▼ progress.md initialized
┌─────────────────────────────────────────────────────┐
│       DEVELOPMENT LOOP (per Issue)                  │
│                                                     │
│  issue-start.sh ──▶ DEVELOPER ──▶ REVIEWER ──▶ TESTER │
│  (picks Issue)    (implements)   (reviews)  (integr.) │
│       ▲                │              │              │
│       │   CHANGES_REQUESTED           │ FAIL         │
│       └───────────────────────────────┘              │
│                                                     │
│  Each Issue: WAITING→IN_PROGRESS→IN_REVIEW→DONE     │
└─────────────────────────────────────────────────────┘
```

**Fundamental rule**: Agents never short-circuit each other.
Code never goes from Developer to the next phase without Reviewer APPROVED.

---

## 2. The Five Agents

| Agent | File | When to activate |
|---|---|---|
| **System Designer** | `.claude/agents/system-designer.md` | **Once at start** — reads specs, creates PDRs + Issues |
| **Architect** | `.claude/agents/architect.md` | Escalations, ADRs, blocking ambiguities |
| **Developer** | `.claude/agents/developer.md` | Each session — reads `current-issue.md`, implements |
| **Reviewer** | `.claude/agents/reviewer.md` | After each Issue IN_REVIEW |
| **Tester** | `.claude/agents/tester.md` | After APPROVED on Issues requiring integration tests |

---

## 3. Activation

Each agent's activation prompt is in its `.claude/agents/<role>.md` file.
Exact copy-paste commands for every scenario: `.claude/guides/workflow-commands.md`.

For session recovery: `.claude/prompts/session-bootstrap.md`.

---

## 4. Detailed Issue Lifecycle

### 4.1 Starting a new phase / project

```
1. Human verifies previous phase is ✅ complete
2. Activate Architect:
   "Validate start of Phase X. Check:
    - Prerequisites from previous phase satisfied
    - Specs complete and unambiguous
    - Risks identified"
3. Architect validates or adjusts
4. System Designer creates Phase X Issues in progress.md
```

### 4.2 Implementation cycle

```
┌─ START ──────────────────────────────────────────────┐
│ bash .claude/scripts/issue-start.sh                  │
│ → auto-detects first WAITING issue                   │
│ → creates current-issue.md                           │
└──────────────────────────────────────────────────────┘
          │
          ▼
┌─ DEVELOPMENT ────────────────────────────────────────┐
│ Activate Developer                                   │
│ → reads current-issue.md (only this file)            │
│ → implements + writes unit tests                     │
│ → bash .claude/scripts/issue-finish.sh               │
│                                                      │
│ ⚠️ If Developer escalates → activate Architect first │
└──────────────────────────────────────────────────────┘
          │
          ▼
┌─ REVIEW ─────────────────────────────────────────────┐
│ Activate Reviewer                                    │
│ → reads current-issue.md + existing arch file        │
│ → runs all checklists                                │
│ → bash .claude/scripts/issue-review.sh APPROVED      │
│   OR                                                 │
│ → bash .claude/scripts/issue-review.sh CHANGES_REQUESTED "reason" │
│                                                      │
│ APPROVED → commit + issue-next.sh                    │
│ CHANGES_REQUESTED → back to Developer (see 4.3)      │
└──────────────────────────────────────────────────────┘
          │ APPROVED
          ▼
┌─ INTEGRATION TESTS ──────────────────────────────────┐
│ Activate Tester (if Issue requires integration tests)│
│ → defines test plan                                  │
│ → writes integration tests with real infrastructure  │
│ → runs and verifies                                  │
│                                                      │
│ All pass → Issue ✅ DONE                             │
│ Failure → back to Developer with precise report      │
└──────────────────────────────────────────────────────┘
```

### 4.3 Correction cycle (CHANGES_REQUESTED)

```
Reviewer → CHANGES_REQUESTED with list of blocking points

Activate Developer:
"Reviewer requested corrections on ISSUE-XXX.
Feedback is in current-issue.md section 'Reviewer Feedback'.
Fix the BLOCKING points only. Do not touch anything outside scope."

→ Developer applies corrections
→ issue-finish.sh
→ Re-activate Reviewer for re-review of corrected points only

Rule: maximum 2 CHANGES_REQUESTED cycles.
3rd cycle → escalate to Architect.
```

### 4.4 Architect escalation

```
Activate Architect:
"Escalation from [Developer/Reviewer] on ISSUE-XXX.
Problem: [precise description]
Spec: [reference]
Question: [precise question]"

→ Architect decides
→ Updates spec or creates ADR if needed
→ Developer resumes with Architect's decision
```

---

## 5. Context Loading Rules

### Problem
Context windows are finite. Loading all files each session wastes tokens.

### Minimal loading rule

**Developer**:
```
.claude/workspace/current-issue.md     ← everything needed
(conditional) .claude/workspace/interfaces-registry.md
(conditional) one spec section — only if the issue requires it
```

**Reviewer**:
```
.claude/workspace/current-issue.md
.claude/workspace/interfaces-registry.md
.claude/reviews/ISSUE-XXX-arch.md      ← if it exists
```

**Architect**:
```
.claude/agents/architect.md
.claude/adr/*.md                       ← all (don't re-decide what's decided)
[spec section relevant to the escalation]
```

### Golden rule
> Never load a file "just in case." If an agent needs a file it doesn't have,
> it asks explicitly rather than guessing.

See `.claude/skills/token-budget.md` for precise token budgets.

---

## 6. State Files

| File | Updated by | Frequency |
|---|---|---|
| `.claude/workspace/current-issue.md` | Scripts (`issue-start/finish/review/next`) | Every status change |
| `.claude/workspace/progress.md` | Scripts | Every status change |
| `.claude/workspace/session-state.md` | Any agent | End of each session |
| `.claude/workspace/interfaces-registry.md` | Developer + Reviewer | When interfaces change |
| `.claude/workspace/decisions-log.md` | Architect | On architectural decision |
| `.claude/adr/` | Architect | On ADR creation/update |

---

## 7. Recommended Activation Sequences

### From scratch (first project)
```
Session 1 — System Designer
"Read all specs. Produce the list of PDRs (titles + modules only).
STOP — wait for my validation before writing files."

Session 2 — (after validation) System Designer
"OK, proceed to creation."

Session 3 — Developer
@developer

Session 4 — Reviewer
@reviewer

Session 5 — Tester (if integration tests needed)
@tester
```

### Resuming after a break
```
Use .claude/prompts/session-bootstrap.md
```

---

## 8. Anti-Patterns

| Anti-pattern | Problem | Solution |
|---|---|---|
| Activating Developer without a WAITING Issue | Agent can't choose a task → blocks | System Designer must create Issues first |
| Skipping the Reviewer | Technical debt accumulates undetected | Reviewer is mandatory after every Developer session |
| Loading all files every session | 5-10× unnecessary token consumption | Minimal loading per context loading rules |
| Letting Architect write code | Loses architectural perspective | Architect decides, Developer codes |
| Re-discussing an ADR without new context | Wasted time and inconsistencies | Always check ADRs before deciding |
| One Issue covers multiple modules | Scope too wide, review difficult | One Issue = one module = one Developer session |
| Asking Tester to write unit tests | Crossed responsibility | Unit tests = Developer, integration = Tester |

---

## 9. Conflict Resolution

### Developer vs Reviewer (disagreement on a correction)
→ Human decides based on the spec.
→ If spec is ambiguous → escalate to Architect.

### Reviewer vs Spec (spec seems wrong)
→ Reviewer documents the inconsistency in the report.
→ Human decides: correct the spec (ADR) or apply spec as-is.
→ Never "interpret" a spec — follow it or correct it officially.

### Tester vs Developer (test fails on unspecified behaviour)
→ If behaviour is not in the spec: escalate to Architect.
→ Architect decides: bug or unspecified behaviour to document.
