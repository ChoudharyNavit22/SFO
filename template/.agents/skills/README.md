# `.agents/skills/` — procedures, loaded on demand

One directory per skill: `.agents/skills/<name>/SKILL.md`. Only the `name` and
`description` sit in the prompt on every turn; the body loads when the skill is invoked.

That is the whole reason skills exist here: a procedure that is needed once a week should
not cost context sixty times a day.

## Policy

1. **One job per skill.** A new skill must not overlap an existing description — a
   collision makes the model choose arbitrarily, silently.
2. **Every description states when *not* to use it.** A description that only says what it
   does cannot be discriminated from its neighbour.
3. **Compose, never restate.** If this skill needs another's rule, name it.
4. **Default set: three.** Each skill's description is a permanent context tax. The
   upstream reference point: a well-engineered pack of ten role skills costs about 2,180
   tokens of passive frontmatter before any work starts.
5. **Skills rot.** A stale procedure is followed confidently, which makes it more dangerous
   than no skill. Every skill carries `owner` and `last-verified`; the commit checklist
   asks whether it is still true.

## Provenance — extracted material is a fork

When a skill is extracted from a third-party pack rather than installed whole, record where
it came from. Extracted rules are current *with this project* and frozen *relative to
upstream*; both halves are true, and the second is the cost.

```yaml
---
name: systematic-debugging
description: Root-cause a defect in four phases. Use when a test fails for an unclear
  reason or a fix did not hold. Do not use for a straightforward compile error.
owner: <name>
origin: superpowers@<commit-or-version>
last-verified: YYYY-MM-DD
---
```

## Extracting safely

- Take the **guardrails with the rule**. The most common extraction error is keeping the
  constraint and dropping the sentence that made it safe — e.g. a minimalism ladder without
  "never cut validation, security or accessibility" produces an agent that deletes error
  handling and feels clever about it.
- Prefer a source's own compact form if it ships one, rather than re-summarising by hand.
- Extract to the **smallest home that still loads when needed**: every-turn disposition
  belongs in `AGENTS.md`, a sometimes-procedure belongs here.

## Candidate set (three)

| Skill | Job | Origin |
|---|---|---|
| `systematic-debugging` | Root-cause before fixing | superpowers |
| `using-git-worktrees` | Isolated worktree per parallel card | superpowers |
| `commit` | Message format and close checklist | project-local |
