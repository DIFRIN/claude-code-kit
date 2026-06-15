---
name: done
description: Mark current Issue as IN REVIEW, update all state files, generate commit message.
disable-model-invocation: true
---

Read `progress.md` and `session-state.md` to identify the IN PROGRESS Issue.

Execute in order:
1. Check all done criteria in `issues/ISSUE-XXX.md` — all checked? If not: list missing and STOP.
2. Update `progress.md`: IN PROGRESS → IN REVIEW + history line
3. Update `.claude/context/interfaces-registry.md`: created interfaces → IN PROGRESS
4. Update `session-state.md`: status → IN REVIEW, next action → "Launch @reviewer"

Show the commit message to copy:
```
feat(scope): description

Module: platform-xxx
Size: M

Refs: ISSUE-XXX
```

Do not run git commit — display only for human validation.
