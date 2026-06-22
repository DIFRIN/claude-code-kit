---
name: next
description: Show the current active Issue or next available one. Recommended agent.
disable-model-invocation: true
---

Run `bash .claude/scripts/progress-status.sh` then read `.claude/workspace/current-issue.md`.
Reply in under 10 lines:

```
ACTIVE ISSUE  : [ISSUE-XXX — title] | None
STATUS        : [IN_PROGRESS / IN_REVIEW / CHANGES_REQUESTED / —]
NEXT ACTION   : [exact next step — e.g. "run issue-start.sh" or "activate @reviewer"]

NEXT WAITING (if no active):
  ISSUE-XXX — title — blocked by: nothing
  ISSUE-YYY — title — blocked by: ISSUE-XXX ⛔

RECOMMENDED AGENT: Developer | Reviewer | Tester | Architect | System Designer
```

Do not start any work. Load only these two sources. Wait for instruction.
