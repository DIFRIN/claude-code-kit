# Reviews

File-system store for all review and architect outputs.

## Files

| Pattern | Written by | Contains |
|---|---|---|
| `ISSUE-XXX-review-v1.md` | Reviewer | First review report |
| `ISSUE-XXX-review-v2.md` | Reviewer | Re-review report after corrections |
| `ISSUE-XXX-arch.md` | Architect | Escalation decision + recommendations |

## Lifecycle

```
Developer finishes → Reviewer writes ISSUE-XXX-review-v1.md
  APPROVED           → Reviewer commits → DONE
  CHANGES_REQUESTED  → Developer reads review file + arch file (if exists) → fixes → Reviewer writes v2 + commits
  2nd CHANGES_REQ    → REJECTED → Architect escalation → writes ISSUE-XXX-arch.md
```

Developer reads ALL files matching `ISSUE-XXX-*.md` before starting corrections or picking the next issue.
