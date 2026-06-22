# CLAUDE.md — [PROJECT_NAME]

> This file is the entry point read by every agent at session start.
> Fill after running the project init prompt (`.claude/prompts/01-project-specification.md`).

---

## Project

**Name** : [PROJECT_NAME]
**Goal** : [One sentence describing what this project builds]
**Stack** : [Tech stack — language, framework, DB, etc.]
**Status** : See `.claude/workspace/progress.md` and `.claude/workspace/session-state.md`

---

## Session Start Protocol

Every agent reads these files first, in this order:

```
1. .claude/workspace/current-issue.md    ← active issue (single file — DO read this)
2. CLAUDE.md                             ← this file (rules)
3. .claude/workspace/progress.md         ← confirm issue status if needed
4. .claude/agents/<role>.md              ← role-specific behaviour
```

Do not read other files unless explicitly needed by the active issue.

---

## Agents

| Agent | File | Model | When |
|---|---|---|---|
| System Designer | `.claude/agents/system-designer.md` | Opus | Once — reads specs, creates PDRs + Issues |
| Architect | `.claude/agents/architect.md` | Opus | Escalations, ADRs, phase validation |
| Developer | `.claude/agents/developer.md` | inherit | Implements Issues from current-issue.md |
| Reviewer | `.claude/agents/reviewer.md` | inherit | After every Issue → IN_REVIEW |
| Tester | `.claude/agents/tester.md` | inherit | Integration + E2E tests after APPROVED |

LLM routing details: `.claude/agents/llm-routing.md`
Slash commands: `/next` `/done` `/review` `/commit-done`
Full workflow: `.claude/guides/agent-orchestration.md`
Exact commands: `.claude/guides/workflow-commands.md`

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

---

## Routing Table — Files to Load by Topic

> Load ONLY the files relevant to the current task.

| Topic | File |
|---|---|
| Active issue (always) | `.claude/workspace/current-issue.md` |
| All issue statuses | `.claude/workspace/progress.md` |
| Session history | `.claude/workspace/session-state.md` |
| Implemented interfaces | `.claude/workspace/interfaces-registry.md` |
| Past decisions | `.claude/workspace/decisions-log.md` |
| Known bugs / debt | `.claude/workspace/known-issues.md` |
| Pending recommendations | `.claude/workspace/recommendations-tracking.md` |
| ADR (architectural decisions) | `.claude/adr/*.md` |
| Architecture patterns | `.claude/skills/architecture-design-patterns.md` |
| Code craft patterns | `.claude/skills/craftsman-design-patterns.md` |
| Token budget rules | `.claude/skills/token-budget.md` |
| Review file format | `.claude/guides/review-flow.md` |
| Agent coordination | `.claude/guides/agent-orchestration.md` |
| Exact CLI commands | `.claude/guides/workflow-commands.md` |
| New project kickoff | `.claude/guides/how-to-start.md` |
| Recovery prompt | `.claude/prompts/session-bootstrap.md` |
| LLM model selection | `.claude/agents/llm-routing.md` |
