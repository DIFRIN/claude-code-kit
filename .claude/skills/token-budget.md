# Skill — Token Budget & Context Loading

> Read by all agents. Defines context consumption rules to minimize tokens without losing precision.

---

## Core Principle

> **Load only what is needed for the immediate action.**
> Not "just in case." Not "for general context."
> General context is in `.claude/workspace/session-state.md` — no need to re-read specs.

---

## Budget by Role

### Developer (standard session)
```
Mandatory (~400 tokens):
  .claude/workspace/current-issue.md     ← everything needed is here

Conditional (only if in session-state.md):
  .claude/agents/developer.md            ← first session or rule uncertainty
  .claude/workspace/interfaces-registry.md ← if working on public interfaces
  One spec section (targeted)            ← only if the issue explicitly requires it

Typical total: 400-800 tokens
Do NOT load: guides, adr, other specs, feature-summaries
```

### Reviewer (standard session)
```
Mandatory:
  .claude/workspace/current-issue.md     ← issue under review
  .claude/workspace/interfaces-registry.md ← expected status

Conditional:
  .claude/reviews/ISSUE-XXX-arch.md      ← if an arch escalation exists
  One spec section (interfaces only)     ← for signature verification

Typical total: 500-800 tokens
Do NOT load: session-state.md, skills, roadmap, other specs
```

### Tester (standard session)
```
Mandatory:
  .claude/workspace/current-issue.md     ← components to test
  .claude/workspace/interfaces-registry.md ← exact interfaces

Conditional:
  .claude/workspace/progress.md          ← check which issues are DONE (avoid duplicate tests)

Typical total: 450-700 tokens
```

### Architect (escalation session)
```
Mandatory:
  .claude/agents/architect.md
  .claude/adr/*.md                       ← all ADRs (avoid re-deciding what's decided)
  Current spec section (the escalation)

Conditional:
  .claude/workspace/interfaces-registry.md ← if interfaces are impacted

Typical total: 700-1000 tokens
```

---

## Partial Spec Reading

Specs can be long. Never read them fully except during initial System Designer run.

| Situation | Read |
|---|---|
| Implement an interface | "Interfaces" section only |
| Understand a behaviour | Relevant section + examples |
| Debug a validation | "Validation Rules" section only |
| Verify a return format | "Data Model" section only |

Note in `current-issue.md` **which section** to read, not just the file.

---

## Non-Repetition Rule

If information is in `.claude/workspace/session-state.md` → do not re-read the spec.
If a signature is in `.claude/workspace/interfaces-registry.md` → do not re-read the spec.
If a decision is in `.claude/workspace/decisions-log.md` → do not re-read the ADRs.

These 3 files are **caches** of the most-used information.
They eliminate the need to re-read primary sources in 80% of sessions.

---

## Context Killers

❌ Loading all files "to have context"
❌ Re-reading a full spec to find a signature already in interfaces-registry
❌ Loading guides/ and adr/ every session
❌ Asking for a project summary instead of reading session-state.md
❌ Reading feature-summaries in full instead of just the relevant section
