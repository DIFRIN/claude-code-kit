# Prompt 01 — Project Specification & Init

> Use this prompt at the very start of a new project.
> Run it in a Claude session (Anthropic model recommended — system-designer/architect quality).
> The output becomes your `CLAUDE.md`, `specs/`, `adr/`, and `glossary.md`.

---

## The Prompt

Paste this into Claude, replacing the [PLACEHOLDERS]:

---

```
You are a senior software architect and system designer.

I want to build: [ONE SENTENCE DESCRIBING THE PROJECT]

## Context

[2-5 sentences: what problem does it solve, who uses it, what are the main constraints]

## Key Requirements

[List 5-10 bullet points: what the system must do]

## Non-Requirements (explicit out of scope)

[List things the system will NOT do — helps bound the scope]

## Technical Preferences

- Language: [e.g. Java 25, TypeScript, Go, Python]
- Framework: [e.g. Spring Boot 4, Fastify, Gin, FastAPI — or "no preference"]
- Database: [e.g. PostgreSQL, MongoDB, Redis — or "no preference"]
- Deployment target: [e.g. Docker/K8s, serverless, bare metal]
- Testing: [e.g. JUnit + Testcontainers, Jest + Supertest]

## My Questions for You

Before producing anything, conduct a requirements clarification session:

1. Ask me the 5-10 most important questions to remove ambiguity from the requirements.
   Focus on: edge cases, scaling constraints, consistency requirements,
   integration points, security model, data model boundaries.

2. After I answer, produce:
   a. **Glossary** — 15-25 domain terms with precise definitions
   b. **Architecture Decision Records (ADRs)** — 3-5 foundational decisions
      (language, framework, architecture style, data store, deployment model)
      Each ADR: Decision / Justification / Consequences / Alternatives rejected
   c. **Constraints** — Non-negotiable rules (technical + business)
   d. **Specification files** — One file per major component/domain
      Format per file:
      - Objective
      - Interfaces / Contracts (with example inputs/outputs)
      - Behaviour rules
      - Edge cases
      - Out of scope
   e. **CLAUDE.md** — Filled project entry point (use the template in CLAUDE.md)
   f. **Roadmap** — Phases in dependency order, each with done criteria

3. After producing all of the above, summarize:
   - What I should review carefully before starting development
   - The 3 highest-risk decisions made
   - What information is still missing

Format all output as markdown files I can copy directly into my project.
```

---

## What to do with the output

1. Copy `CLAUDE.md` content → replace `CLAUDE.md` in project root
2. Create `specs/` directory → one file per specification produced
3. Create `adr/` directory → one file per ADR produced
4. Create `glossary.md` → the domain glossary
5. Create `constraints.md` → the constraints file
6. Create `roadmap.md` → the phases roadmap
7. Run Prompt 02 (System Designer) to create PDRs and Issues
