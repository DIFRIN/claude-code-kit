# Prompt 02 — System Designer Session

> Run AFTER the project specification is complete (Prompt 01 done).
> Use the system-designer agent: `python3 .claude/scripts/agent.py system-designer`
> Or in Claude Code: type `@system-designer` then paste this.

---

## The Prompt

```
@system-designer

The project specification is complete. Here is what exists:
- CLAUDE.md: project entry point with stack and constraints
- specs/: all specification files
- adr/: architectural decision records
- glossary.md: domain vocabulary
- constraints.md: non-negotiable rules

Your mission:
1. Read all files listed in your system-designer.md protocol
2. Propose the PDR list in chat (wait for my validation)
3. After validation: create PDRs, Issues, update progress.md

Remember:
- STOP after proposing PDRs — wait for my OK
- Each Issue must be self-contained (Developer never reads specs)
- Max Issue size: L — split XL Issues before creating
- Interfaces in PDRs: real compilable code, not pseudocode
```

---

## What to validate in the PDR proposal

Before saying OK, check:
- Is the dependency order correct? (foundation before features)
- Are there any missing PDRs for cross-cutting concerns (observability, security, deployment)?
- Is the granularity right? (one PDR = one cohesive component)
- Do the estimated Issue counts seem reasonable?
