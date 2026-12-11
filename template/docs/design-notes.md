# Design notes

The decision ledger for this project. Written during the design phase by the architect and
the owner; read during the build phase by the mid.

**Rules**

1. Append-only. Never delete a decision — supersede it with a new one.
2. Every row needs a **directive** (one line, imperative, obeyable) and a **rationale**
   (prose, for humans). The directive goes into consult packets; the rationale never does.
3. Status is one of `open`, `decided`, `deferred`, `superseded by Dn`.
4. A decision that constrains code also names the packages it binds, so a card can list it.
5. Amendments are diffs, not rewrites. The ledger is hashed at lock.

---

## Ledger

| # | Directive | Rationale | Status |
|---|---|---|---|
| D1 | One card touches exactly one package. | Keeps a session's context inside one package. Features are vertical and are carried by the milestone, not the card; the cost is an explicit integration step per milestone, which is cheaper than an oversized context. | decided |
| D2 | The architect authors every acceptance check; the mid never writes or edits one. | A check written by the implementer is the implementer grading their own homework, and the goal drifts from "behaves as specified" to "this assertion goes green". Authorship is what makes a check a gate rather than a formality. | decided |
| D3 | The fast tier is under 60 seconds with no network, no database and no device. | The fast tier exists to give the mid a feedback loop after every step. Anything slower than a minute stops being part of the loop and becomes something the mid does once and hopes about. | decided |
| D4 | Release, deploy and migration-execution skills are `owner-only`. | These are the operations that cannot be undone by a revert. A model preparing them is leverage; a model running them is risk without offsetting benefit. | decided |
| D5 | <!-- product decision --> | <!-- why, and what was rejected --> | open |
| D6 | <!-- product decision --> | <!-- why, and what was rejected --> | open |

> Replace D5 onward with the project's own decisions. Each one should be specific enough
> that a reader can tell whether a given change violates it.

---

## Questions this ledger answers

Track what drove each decision, so a later reader does not reopen a settled question.

| # | Question | Status |
|---|---|---|
| Q1 | What is the unit of work a session picks up? | answered — D1 |
| Q2 | Who decides when work is done? | answered — D2 |
| Q3 | How fast must the inner loop be? | answered — D3 |
| Q4 | <!-- e.g. how is the API contract enforced across packages? --> | open |
| Q5 | <!-- e.g. which store owns identity? --> | open |

---

## Session log

Append-only. One entry per design session; state what was decided and, importantly, what
was corrected.

### YYYY-MM-DD — design session 1

- Framed the problem and agreed the delivery shape.
- Closed Q1–Q3 as D1–D3.
- Correction worth keeping: <!-- the thing that was assumed and then measured -->
- Left open: Q4, Q5 — both block the first card, neither blocks M1.

### YYYY-MM-DD — design session 2

- ...
