# Prompt 05 — Review Session

> Run after Developer marks an Issue IN REVIEW (`/done` completed).
> Use: `python3 .claude/scripts/agent.py reviewer`
> Or in Claude Code: `/review` or `@reviewer`

---

## Standard review

```
/review
```

The reviewer automatically:
1. Identifies the Issue IN REVIEW in `progress.md`
2. Reads `.claude/reviews/ISSUE-XXX-arch.md` if it exists (architect requirements)
3. Runs all checklists: ARCH / CRAFT / TEST / SPEC
4. Writes the report to `.claude/reviews/ISSUE-XXX-review-v1.md` (or v2 on re-review)
5. Acts on the result — see below

---

## After review: what happens automatically

**APPROVED**
- `progress.md`: IN REVIEW → DONE
- `interfaces-registry.md`: interface status → STABLE
- `session-state.md`: updated
- `git commit` runs with Conventional Commit message
- Nothing for you to do — start next Issue with `@developer`

**CHANGES_REQUESTED**
- Report written to `.claude/reviews/ISSUE-XXX-review-vN.md`
- `session-state.md` updated: points developer to the review file
- Run `@developer` — it reads the review file automatically, no pasting needed

**REJECTED** (after 2 CHANGES_REQUESTED cycles)
- `progress.md`: IN REVIEW → BLOCKED
- Run `@architect` — it reads both review files and writes `.claude/reviews/ISSUE-XXX-arch.md`
- Then run `@developer` — it reads the arch file automatically
- Then run `/review` again for a fresh cycle

---

## If you want to give the reviewer context

```
@reviewer

Review ISSUE-XXX. Pay special attention to:
- [specific concern — e.g. thread safety in the event dispatcher]
- [specific concern — e.g. error handling in the transport adapter]
```

---

## If the reviewer failed to commit after APPROVED

Run:
```
/commit-done
```

Dry-runs first, asks for confirmation, then batch-commits all DONE Issues with no git commit.
