# Prompt 04 — Developer Session Start

> Use at the start of every development session.
> Run with: `python3 .claude/scripts/agent.py developer`
> Or in Claude Code: type `@developer`

---

## Standard session start

```
@developer
```

That's it. The agent reads session-state.md and progress.md automatically.

---

## If you want to target a specific Issue

```
@developer implement ISSUE-XXX
```

---

## If resuming an interrupted session

```
@developer resume
```

The agent will read session-state.md "Resume" section and continue exactly where it stopped.

---

## If you want a status before starting

```
/next
```

Shows active Issue, next action, and recommended agent.
