# LLM Routing — Agent → Model

> Definitive routing table. Each agent runs with a specific LLM.
> Selection happens at session launch, not dynamically.
> Tool: `.claude/scripts/agent.sh <agent>` or `.claude/scripts/agent.py <agent>`

---

## Routing Table

| Agent | model: (frontmatter) | Real model (via agent.sh) | Rationale |
|---|---|---|---|
| **system-designer** | `opus` | Claude Opus (Anthropic native) | Reads all specs + produces PDRs with exact interfaces — needs best structural reasoning |
| **architect** | `opus` | Claude Opus (Anthropic native) | Architectural decisions, ADRs, trade-off reasoning — same requirement |
| **developer** | `inherit` | DeepSeek (via `ANTHROPIC_MODEL` env) | Precise implementation, strong on code, good cost/quality ratio |
| **reviewer** | `inherit` | DeepSeek (via `ANTHROPIC_MODEL` env) | Checklist verification, code reading — structured task, no architectural reasoning |
| **tester** | `inherit` | DeepSeek (via `ANTHROPIC_MODEL` env) | Integration test writing — structured technical task |

`model:` frontmatter only accepts: `sonnet`, `opus`, `haiku`, `inherit`.
Full model IDs (`claude-opus-4-8`, `deepseek-v4-pro`) are invalid in that field.

---

## Required Environment Variables

```bash
# Anthropic — System Designer + Architect
ANTHROPIC_API_KEY=sk-ant-...

# DeepSeek — Developer + Reviewer + Tester (Anthropic-compatible endpoint)
DEEPSEEK_API_KEY=sk-...
```

---

## Endpoints

| Provider | Base URL | Model |
|---|---|---|
| Anthropic | native Claude Code auth | `opus` |
| DeepSeek | `https://api.deepseek.com/anthropic` | `deepseek-v4-pro` |

DeepSeek exposes an **Anthropic-compatible SDK** endpoint (not OpenAI).
`agent.sh` sets `ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic` for Developer/Reviewer/Tester.

---

## Context Window Limits

| LLM | Context window | Impact |
|---|---|---|
| Claude Opus | 200K tokens | Sufficient for System Designer loading all specs |
| DeepSeek | 64K tokens | Sufficient for Developer (session-state + 1 Issue + 1 PDR ≈ 3-5K) |

---

## Cost Estimate per Session

| Agent | Typical tokens (in+out) | Estimated cost |
|---|---|---|
| system-designer (initial) | ~50K in + 20K out | ~$0.07 (Opus) |
| architect (escalation) | ~10K in + 3K out | ~$0.02 (Opus) |
| developer (per Issue) | ~5K in + 8K out | ~$0.004 (DeepSeek) |
| reviewer (per Issue) | ~6K in + 3K out | ~$0.003 (DeepSeek) |
| tester (per Issue) | ~5K in + 6K out | ~$0.003 (DeepSeek) |

> Full project (~50 Issues): < $1.50 total. Dominant cost is System Designer — one session only.
