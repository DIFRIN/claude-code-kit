---
name: done
description: Mark current Issue as IN_REVIEW using issue-finish.sh, show commit message.
disable-model-invocation: true
---

Read `.claude/workspace/current-issue.md` to identify the IN_PROGRESS Issue.

Execute in order:
1. Check all done criteria in `current-issue.md` — all checked? If not: list missing and STOP.
2. Run `bash .claude/scripts/issue-finish.sh`
3. Update `.claude/workspace/interfaces-registry.md`: created interfaces → IN_PROGRESS
4. Update `.claude/workspace/session-state.md`: status → IN_REVIEW, next action → "Launch @reviewer"

Show the commit message to copy:
```
feat(scope): description

Module: [module]
Size: M

Refs: ISSUE-XXX
```

Do not run git commit — display only for human validation.
