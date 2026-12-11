# Plan

**Status:** draft · **Hierarchy:** h1 · Decisions cite `D#` from `docs/design-notes.md`.

One paragraph describing what this project is, in the owner's words, so that a card can
quote it instead of paraphrasing.

---

## 1. Done when

The milestone table is empty and these hold. Keep this list short and checkable — if an
item cannot be checked by a machine or read by a person in a minute, rewrite it.

- [ ] Every deployable builds from a clean clone with the declared install command.
- [ ] `./checks/run-all --tier fast` exits 0 at HEAD.
- [ ] The contract gate passes: generated clients still compile.
- [ ] Every accepted limitation is in `docs/known-issues.md`.

## 2. Scope

**In:** <!-- the packages and capabilities that ship -->

**Out:** <!-- non-goals. This list is also the "constraints" field of every consult packet,
     so write it in the voice of a rule, not a wish. -->

## 3. Milestones

Vertical slices. Each ends with an integration step across the packages it touched.

| # | Milestone | Packages | State |
|---|---|---|---|
| M1 | <!-- foundation: install, fast tier, one green package --> | | ⬜ |
| M2 | <!-- first vertical slice end-to-end --> | | ⬜ |
| M3 | <!-- second vertical slice --> | | ⬜ |
| M4 | <!-- hardening: slow tier in CI, contract gate --> | | ⬜ |

### M1 — \<name\>

**Why.** The thing that is broken or missing today, with evidence rather than assertion.

**Acceptance.** A statement that says what is true when this is done. This is the source of
the milestone's checks; the architect writes the runnable form into `checks/`.

**Out.** What this milestone deliberately does not do.

### M2 — \<name\>

**Why.**

**Acceptance.**

**Out.**

## 4. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Checks authored before the code exists | Churn on signatures rather than behaviour | First task of each milestone reconciles skeleton and checks; amendments are diffed |
| A card sprawls across packages | Context grows, integration breaks silently | `touches:` is one package; the milestone owns the seam |
| Shared package contention | Two cards conflict | No two concurrent cards touch the same package |
| Stale skills | A wrong procedure followed confidently | `last-verified` on every skill, checked at commit |

## 5. Assumptions

1. <!-- e.g. Node on the CI runner, Expo SDK pinned -->
2. <!-- e.g. local Postgres is disposable; nothing else is -->
