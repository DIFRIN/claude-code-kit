---
name: review
description: Delegate the current IN_REVIEW Issue to the @reviewer subagent.
disable-model-invocation: true
---

Delegate immediately to @reviewer.

The reviewer will:
1. Read `.claude/workspace/current-issue.md` — verify Status is IN_REVIEW
2. Read any existing `.claude/reviews/ISSUE-XXX-arch.md` for architect requirements
3. Run all checklists (ARCH / CRAFT / TEST / SPEC)
4. Write the report to `.claude/reviews/ISSUE-XXX-review-vN.md`
5. On APPROVED: run `issue-review.sh APPROVED` + git commit + `issue-next.sh`
6. On CHANGES_REQUESTED: run `issue-review.sh CHANGES_REQUESTED "reason"`
7. On REJECTED (2nd cycle): run `issue-review.sh CHANGES_REQUESTED "REJECTED"` + escalate to @architect
