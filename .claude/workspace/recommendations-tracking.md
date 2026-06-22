# Recommendations Tracking

> Non-blocking Reviewer recommendations and Architect corrections that span Issues.
> Read by Developer before considering any Issue finished.
> Updated by Reviewer at APPROVED time. Cleared after CONFIRMED re-review.

---

## Workflow

```
Reviewer: APPROVED with recommendations
  → writes items here with status PENDING
  → does NOT commit yet (waiting for re-review)

Architect: architectural correction
  → writes [ARCH-XX] items with status PENDING
  → notes target Issue and priority (BLOCKING before ISSUE-XXX / MINOR)

Developer: reads this file, applies recommendations
  → sets status to APPLIED
  → requests re-review (@reviewer re-review)

Reviewer: re-review confirms corrections
  → sets status to CONFIRMED
  → commits (git add + git commit)
```

---

## Pending Recommendations

*None.*

---

## Format

```markdown
**[CODE-XX]** [date] [STATUS: PENDING | APPLIED | CONFIRMED] [TYPE]
Description of the recommendation.
**File**: path/to/file:line
**Fix**: what to do
```

Status codes:
- `PENDING` — emitted by Reviewer, not yet applied
- `APPLIED` — Developer applied it, awaiting re-review
- `CONFIRMED` — Reviewer confirmed in re-review, commit done
