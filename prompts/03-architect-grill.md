# Prompt 03 — Architect Grill Session

> Use this prompt to pressure-test your architecture BEFORE development starts.
> Run with the architect agent: `python3 .claude/scripts/agent.py architect`
> Best used after Prompt 01 output and before Prompt 02.

---

## The Prompt

```
@architect

I have completed the project specification. Before we start development,
I want you to stress-test the architecture.

Read: CLAUDE.md + specs/*.md + adr/*.md + constraints.md

Then conduct a full architectural review:

1. **Identify the 5 highest-risk decisions** in the current architecture.
   For each: what could go wrong, what is the mitigation.

2. **Challenge each ADR**: is the decision well-justified?
   Are there alternatives I haven't considered?
   What would make me regret each decision in 12 months?

3. **Find the hidden dependencies**: what components look independent
   but are actually tightly coupled?

4. **Identify the missing pieces**: what cross-cutting concerns
   (security, observability, error handling, configuration, deployment)
   are not addressed in the specs?

5. **Propose 2-3 additional ADRs** for decisions that were made implicitly
   but should be explicit.

6. **Final verdict**: is the architecture ready for development?
   What must be resolved before we start?

Be adversarial. Your job is to find problems, not validate choices.
```

---

## Expected output

- List of risks with mitigations
- Challenged ADRs with counter-arguments
- New ADRs to add
- Go/No-Go verdict with conditions
