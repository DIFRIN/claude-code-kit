# Review Flow Guide

Detailed reference for the review cycle: what files are written, who reads them, when commits happen.

---

## Files involved

```
.claude/reviews/
├── ISSUE-XXX-review-v1.md    Written by Reviewer on first review
├── ISSUE-XXX-review-v2.md    Written by Reviewer on re-review (after corrections)
└── ISSUE-XXX-arch.md         Written by Architect on escalation (REJECTED)

.claude/workspace/current-issue.md   — live status + inline Reviewer Feedback section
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
| Reviewer (any cycle) | `current-issue.md` + `ISSUE-XXX-arch.md` (if exists) + source code |
| Developer (corrections) | `current-issue.md` "Reviewer Feedback" section + `ISSUE-XXX-arch.md` (if exists) |
| Architect (escalation) | `ISSUE-XXX-review-v1.md` + `ISSUE-XXX-review-v2.md` |

---

## Cycle 1 — First review

```
[YOU] /review
  → Reviewer reads: current-issue.md + arch.md (if exists) + source
  → Reviewer writes: ISSUE-XXX-review-v1.md

  APPROVED:
    bash .claude/scripts/issue-review.sh APPROVED
    git add -p && git commit -m "feat(scope): ..."
    bash .claude/scripts/issue-next.sh

  CHANGES_REQUESTED:
    bash .claude/scripts/issue-review.sh CHANGES_REQUESTED "reason"
    → current-issue.md gets "Reviewer Feedback" section appended
    (progress.md stays IN_REVIEW)

  REJECTED: not possible on cycle 1 (2-cycle rule)
```

---

## Cycle 2 — Re-review after corrections

```
[YOU] /review
  → Reviewer reads: current-issue.md + review-v1.md (context) + arch.md (if exists)
  → Reviewer writes: ISSUE-XXX-review-v2.md

  APPROVED:
    bash .claude/scripts/issue-review.sh APPROVED
    git add -p && git commit
    bash .claude/scripts/issue-next.sh

  CHANGES_REQUESTED → REJECTED (2-cycle rule):
    bash .claude/scripts/issue-review.sh CHANGES_REQUESTED "REJECTED — escalate to @architect"
    Manually update progress.md: IN_REVIEW → BLOCKED
    (no commit)
```

---

## Architect escalation

```
@architect ESCALATION — [problem description + precise question]
  → Architect reads: review-v1.md + review-v2.md + adr/ + pdr/
  → Architect writes: ISSUE-XXX-arch.md
  → Updates session-state.md: next action = "Developer: apply arch recommendations"

@developer
  → reads ISSUE-XXX-arch.md, applies all required changes
  → calls issue-finish.sh (BLOCKED → IN_REVIEW)

/review  (now cycle 1 of the corrected implementation)
  → Reviewer validates arch requirements met
  → Writes ISSUE-XXX-review-v1.md (fresh cycle — vN increments from existing files)
```

---

## Commit behavior

Reviewer commits only on APPROVED. The commit:
- Stages only Issue source files (`git add -p` — not review reports)
- Uses the Conventional Commit message from `workspace/issues/ISSUE-XXX.md`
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

Non-blocking points that are applied and confirmed go into `.claude/workspace/recommendations-tracking.md`.

---

## Review checklist reference

**ARCH**: domain layer purity · event-only inter-module · ports/adapters placement · auto-discovery · ADR for interface changes

**CRAFT**: glossary names · immutable value objects · Result types for business failures · size limits (class ≤300, method ≤40) · structured logging · no magic strings

**TEST**: unit test per public class · no framework in domain tests · error cases tested · no Thread.sleep() · domain coverage ≥90%

**SPEC**: signatures match PDR · all spec examples supported · events match spec list
