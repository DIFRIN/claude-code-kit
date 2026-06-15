---
name: next
description: Show the current active Issue or next available one. Recommended agent.
disable-model-invocation: true
---

Read `session-state.md` and `progress.md` then reply in under 10 lines:

```
ACTIVE ISSUE  : [ISSUE-XXX — title] | None
STATUS        : [IN PROGRESS / IN REVIEW / —]
NEXT ACTION   : [exact next action from session-state.md]

NEXT WAITING (if no active):
  ISSUE-XXX [P0] [M] — title — blocked by: nothing
  ISSUE-YYY [P1] [L] — title — blocked by: ISSUE-XXX ⛔

RECOMMENDED AGENT: Developer | Reviewer | Tester | Architect | System Designer
```

Do not start any work. Load only these two files. Wait for instruction.
