# Memory

Working memory for the build. **Read §0 first, update §0 last.**

This file records *state* (what exists, what is left) and *hindsight* (every bug hit, and
the rule it left behind). It points at decisions; it never restates them — that is what
`design-notes.md` is for.

**Rules**

1. Read §0 before touching code.
2. After each card, update §1 and §2.
3. After **any** bug, add a row to §6 with a `Guard` — even when the fix was obvious.
   Obvious-in-the-moment is exactly what gets forgotten.
4. Never delete a bug row; mark it superseded.
5. Unfixed limitations are not bugs: they go to `known-issues.md` as `KI-n`.
6. §0 is a cache. If it disagrees with §1/§2, they are right and §0 is stale.

_Last updated: YYYY-MM-DD_

---

## 0. Handoff — compressed context

Read this instead of the whole history.

**Product.** One sentence.

**Fingerprint.** `HEAD <sha>` · tree clean · `./checks/run-all --tier fast` exits 0.
*Verify this before any work. If it does not match, stop and report.*

**State.** M\<n\> of \<N\> complete. Next: M\<n\>.\<k\> — \<card title\>.

**Architecture.** One sentence: what talks to what, and where the contract lives.

**Non-negotiables.** The three or four things that must not be silently changed, one line
each, pointing at their `D#`.

**Known traps.** `KI-n`: one line each. The ones that would waste an hour if forgotten.

**Next action.** The single thing to do next, specific enough to start without a decision.

---

## 1. Status at a glance

| | |
|---|---|
| Phase | build |
| Milestone | M\<n\> |
| Fingerprint | `<sha>` · clean · fast tier 0 |
| Contract gate | `<command>` · passing / failing |
| Open questions | none blocking, see §7 |

## 2. Milestones

| # | Milestone | Cards | State | Date |
|---|---|---|---|---|
| M1 | | M1.1 | ⬜ | |

## 3. What exists

Annotated file map. Keep it to directories and the files a newcomer would not find by
reading.

```
<package>/      what it is, and the one entry point that matters
checks/         manifest + run-all
```

## 4. Contracts fixed

The invariants a change must not break, grouped by area. One line each. These are the
things a mid would otherwise "improve".

## 6. Bug log

Append-only. The `Guard` column is the point: it is the rule that stops the recurrence.

| ID | Date | Area | Symptom | Root cause | Resolution | Guard |
|---|---|---|---|---|---|---|
| B1 | | | what was seen | why it happened | what fixed it | the general rule |

## 7. Watch-list

| Risk | What it will look like | Pre-emptive move |
|---|---|---|
| KI register rot | entries stay "planned" forever | close or re-plan at each milestone boundary |
| Skill rot | a stale procedure followed confidently | `last-verified` checked at commit |

## 8. Close checklist

Run before closing a session.

1. `./checks/run-all --tier fast` — green.
2. §0 handoff updated, including the new fingerprint.
3. §1 status and §2 milestone updated.
4. §6 has a row for every bug hit, each with a guard.
5. Anything accepted rather than fixed is in `known-issues.md`.
6. Skills still true; `last-verified` updated if checked.
