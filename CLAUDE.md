# CLAUDE.md — [PROJECT_NAME]

> Fill this file after running the project init prompt.
> This is the entry point read by every agent at session start.

---

## Project

**Name** : [PROJECT_NAME]
**Goal** : [One sentence describing what this project builds]
**Stack** : [Tech stack — language, framework, DB, etc.]
**Status** : See `progress.md` and `session-state.md`

---

## Session Start Protocol

Every agent reads these files first, in this order:

```
1. session-state.md          ← exact state from last session
2. CLAUDE.md                 ← this file
3. progress.md               ← find / confirm active issue
4. .claude/agents/<role>.md  ← role-specific behaviour
```

Do not read other files unless listed in session-state.md.

---

## Agents

| Agent | File | LLM | When |
|---|---|---|---|
| System Designer | `.claude/agents/system-designer.md` | Anthropic | Once — reads specs, creates PDRs + Issues |
| Architect | `.claude/agents/architect.md` | Anthropic | Escalations, ADRs, phase validation |
| Developer | `.claude/agents/developer.md` | DeepSeek | Implements Issues from progress.md |
| Reviewer | `.claude/agents/reviewer.md` | DeepSeek | After every Issue → IN REVIEW |
| Tester | `.claude/agents/tester.md` | DeepSeek | Integration + E2E tests after APPROVED |

Slash commands: `/next` `/done` `/review` `/commit-done`
Full workflow: `.claude/guides/workflow.md`

---

## Tech Stack

> Fill after project init prompt.

| Layer | Technology | Version |
|---|---|---|
| Language | [e.g. Java] | [e.g. 25] |
| Framework | [e.g. Spring Boot] | [e.g. 4.x] |
| Build | [e.g. Maven] | — |
| Database | [e.g. PostgreSQL] | — |
| Tests | [e.g. JUnit 5 + Testcontainers] | — |

---

## Non-Negotiable Rules

> Fill with project-specific constraints after init.

- [e.g. domain layer has zero framework dependency]
- [e.g. no exceptions for business failures — use Result types]
- [e.g. all inter-module communication via events]

---

## Alarm Signals → Escalate to Architect

> Fill with project-specific red flags after init.

- [e.g. framework annotation in domain package]
- [e.g. direct call between modules]
