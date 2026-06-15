# Review Flow Guide

Detailed reference for the review cycle: what files are written, who reads them, and when commits happen.

---

## Files involved

```
.claude/reviews/
├── ISSUE-XXX-review-v1.md    Written by Reviewer on first review
├── ISSUE-XXX-review-v2.md    Written by Reviewer on re-review (after corrections)
└── ISSUE-XXX-arch.md         Written by Architect on escalation (REJECTED)
```

Review files persist. They are the audit trail of quality decisions for every Issue.

---

## Review file format

```markdown
## Review — ISSUE-XXX — YYYY-MM-DD
**Status**: APPROVED | CHANGES_REQUESTED | REJECTED
**Cycle**: v1 | v2

### Blocking Points
#### [ARCH-01] Title
File: path/to/File.ext:42   Problem: ...   Fix: ...

### Non-Blocking Points
#### [CRAFT-07] Title — RECOMMENDED
[description]

### Positive Points
- [always at least one]
```

---

## Arch file format

```markdown
# Arch — ISSUE-XXX — YYYY-MM-DD
**Decision**: [one sentence]

## Justification
[2-3 lines — concrete technical argument]

## Required Changes
- `path/to/File.ext` — what to change and why

## ADR
[ADR-XXX link, or inline if interface changed]
```

---

## Who reads what

| Agent | Reads |
|---|---|
| Reviewer (any cycle) | `ISSUE-XXX-arch.md` (if exists) + all source code |
| Developer (corrections) | `ISSUE-XXX-review-vN.md` + `ISSUE-XXX-arch.md` (if exists) |
| Architect (escalation) | `ISSUE-XXX-review-v1.md` + `ISSUE-XXX-review-v2.md` |
| Developer (next issue) | Checks `reviews/` for any pending `*-arch.md` before picking new work |

---

## Cycle 1 — First review

```
[YOU] /review
  → Reviewer reads: source + arch.md (if exists)
  → Reviewer writes: ISSUE-XXX-review-v1.md

  APPROVED:
    progress.md: IN REVIEW → DONE
    interfaces-registry.md: IN PROGRESS → STABLE
    session-state.md: updated
    git commit (reviewer runs it)

  CHANGES_REQUESTED:
    session-state.md: next action = "Developer: fix blocking points in review-v1.md"
    (progress.md stays IN REVIEW)

  REJECTED: not possible on cycle 1 (2-cycle rule)
```

---

## Cycle 2 — Re-review after corrections

```
[YOU] (after developer fixed blocking points)
[YOU] /review
  → Reviewer reads: source + review-v1.md (context) + arch.md (if exists)
  → Reviewer writes: ISSUE-XXX-review-v2.md

  APPROVED:
    progress.md: IN REVIEW → DONE
    interfaces-registry.md: STABLE
    git commit (reviewer runs it)

  CHANGES_REQUESTED → REJECTED (2-cycle rule):
    progress.md: IN REVIEW → BLOCKED
    session-state.md: next action = "@architect ISSUE-XXX rejected"
    (no commit)
```

---

## Architect escalation

```
[YOU] python3 .claude/scripts/agent.py architect
  → Architect reads: review-v1.md + review-v2.md + CLAUDE.md + adr/ + pdr/
  → Architect writes: ISSUE-XXX-arch.md
  → session-state.md: next action = "Developer: apply arch recommendations"

[YOU] python3 .claude/scripts/agent.py developer
  → Developer reads: ISSUE-XXX-arch.md → applies all required changes
  → Developer marks progress.md: BLOCKED → IN REVIEW

[YOU] /review  (now cycle 1 of the corrected implementation)
  → Reviewer reads: source + ISSUE-XXX-arch.md (validates arch reqs met)
  → Reviewer writes: ISSUE-XXX-review-v1.md (fresh cycle — vN increments from existing files)
```

---

## Commit behavior

Reviewer commits only on APPROVED. The commit:
- Stages only Issue source files (`git add -p` — not review reports)
- Uses the Conventional Commit message from `issues/ISSUE-XXX.md`
- Format: `feat(scope): description\n\nModule: xxx\nSize: M\n\nRefs: ISSUE-XXX`

If the reviewer fails to commit (e.g. session interrupted), use `/commit-done` to recover.

---

## 2-cycle rule

| Cycle | Possible outcomes |
|---|---|
| v1 | APPROVED, CHANGES_REQUESTED |
| v2 | APPROVED, REJECTED (→ architect) |
| After arch fix | Resets to v1 — fresh cycle |

A rejection is not a dead end. It triggers the architect, who writes required changes, and the developer applies them. The issue then goes through a fresh review cycle.

---

## Non-blocking points

Non-blocking points in a review report are `RECOMMENDED` — the developer is not required to fix them before approval. They are preserved in the review file for reference. If the same non-blocking point appears in both v1 and v2 reports on the same issue, the reviewer should escalate it to blocking on v2.

---

## Review checklist reference

**ARCH**: domain layer purity · event-only inter-module · ports/adapters placement · auto-discovery · ADR for interface changes

**CRAFT**: glossary names · immutable value objects · Result types for business failures · size limits (class ≤300, method ≤40) · structured logging · no magic strings

**TEST**: unit test per public class · no framework in domain tests · error cases tested · no Thread.sleep() · domain coverage ≥90%

**SPEC**: signatures match PDR · all spec examples supported · events match spec list
