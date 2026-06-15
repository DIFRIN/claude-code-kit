---
name: commit-done
description: Create Conventional Commits for all DONE Issues with no git commit yet. Always dry-runs first and asks for confirmation.
disable-model-invocation: true
---

Run and show output:
```bash
bash .claude/scripts/commit-done-issues.sh --dry-run
```

Ask: "Commit these? (yes/no)"

If yes:
```bash
bash .claude/scripts/commit-done-issues.sh && git log --oneline -10
```

If no: stop and explain that files need `git add` first.
