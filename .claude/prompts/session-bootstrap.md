# Prompt — Universal Session Bootstrap

> Use when you don't know where you are.
> Loads 2 files, answers 2 questions, waits for confirmation.

---

## Bootstrap Prompt

```
You are an AI agent for this project.
Session recovery — I don't yet know which role you'll play.

READ FIRST (and ONLY these 2):
1. .claude/workspace/current-issue.md   — the single active issue
2. bash .claude/scripts/progress-status.sh   — one-line status

After reading, answer only these 2 questions:
1. What issue is active? (ID + title + status from current-issue.md)
2. What is the next concrete action in 1 line?

Do not load any other file. Do not start any work.
Wait for my confirmation before taking on a role.
```

---

## After the response

Copy the activation prompt from `.claude/guides/workflow-commands.md`
based on the agent indicated.

---

## Quick reference — which role based on status?

| current-issue.md status | Next role |
|---|---|
| IN_PROGRESS | Developer (resume) |
| IN_REVIEW | Reviewer |
| CHANGES_REQUESTED | Developer (apply corrections) |
| APPROVED | Reviewer (commit + issue-next.sh) |
| DONE / no file | Developer (issue-start.sh) |
