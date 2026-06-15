---
name: review
description: Delegate the current IN REVIEW Issue to the @reviewer subagent.
disable-model-invocation: true
---

Delegate immediately to @reviewer.

The reviewer will:
1. Identify the Issue IN REVIEW in `progress.md`
2. Read any existing `.claude/reviews/ISSUE-XXX-arch.md` for architect requirements
3. Run all checklists (ARCH / CRAFT / TEST / SPEC)
4. Write the report to `.claude/reviews/ISSUE-XXX-review-vN.md`
5. On APPROVED: update `progress.md` + `interfaces-registry.md` + git commit
6. On CHANGES_REQUESTED: update `session-state.md` pointing developer to the review file
7. On REJECTED: escalate to @architect
