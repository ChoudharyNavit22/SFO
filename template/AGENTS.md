# AGENTS.md

Working hierarchy for this repository. Loaded at the start of every session.

This file is a **contract**, not documentation: it says who may decide what, and how work
is accepted. Anything not needed on every turn belongs in `docs/` or `.agents/skills/`. If
this file grows past about a page, something in it is in the wrong place.

`hierarchy: h1`

---

## 0. Does this apply?

Use this hierarchy when the repo is a **monorepo with two or more deployables that share a
contract** — where a change in `backend/` can break `web/` or `mobile/`.

Do not use it for a single-package project. There, one agent and a written plan is enough,
and this file is pure overhead.

## 1. Roles

| Role | Model | Owns | May not |
|---|---|---|---|
| **architect** | `<strongest reasoning>` | design, decision ledger, plan, cards, **all acceptance checks** | write product code, read secrets, apply a migration |
| **mid** | `<cheap and obedient>` | one card, end to end | amend a `D#`, edit a check, declare done |
| **junior** | `<fastest>` | one small independent task, read-mostly | write to a package, make a decision |
| **verifier** | `<strongest reasoning>` | review of a diff it did not write | edit code |

Model names are set here and nowhere else. An unfilled slot is a decision not yet made.

Recommendations, by capability rather than by product name, because names age badly:

- **architect** and **verifier** — your strongest reasoning model. Each looks at something
  once and at scale: the whole repo at design time, one diff at review time. This is where
  judgement gets bought, and it is the only place worth paying for.
- **mid** — the cheapest model that reliably follows a one-line directive and runs a check
  without help. Almost all the volume is here, so this is the only real cost lever.
- **junior** — the fastest. Optimise for latency, not depth: its answer is worthless if it
  arrives after the builder needed it.

**One model for all four is fine.** What must be separated is the *session*, not the
model — never let one session both author a check and satisfy it.

## 2. Authority

1. **The architect authors checks.** The mid never writes or edits one.
2. **The owner executes privileged operations** (§6). No model does.
3. **The harness declares a card done** — it runs the check and records exit code and
   output. A model's report is a claim, not evidence.
4. **The owner accepts a milestone.**
5. **Models write records; owners write rules.** Bug-log rows, KI entries and handoff
   updates may be written by the mid. Decisions, checks and skills may not.

## 3. Phases

**Design** — architect and owner. Output, all in `docs/`:

- `design-notes.md` — decisions `D1..Dn`, each a one-line **directive** plus a prose
  **rationale**;
- `plan.md` — milestones, each with an acceptance statement;
- `cards/M<n>.<k>.md` — cards for the **next milestone only**, never the whole project.

Then it is **locked**: decisions, checks and cards are hashed. Later changes are
amendments and show up as diffs.

**Build** — mid, one card at a time. The architect is dormant until consulted.

## 4. Escalation

Ladder, in order — do not skip a rung:

1. Search `docs/memory.md` §6 (bug log, `Guard` column) and `docs/known-issues.md`.
2. Send a junior to fetch the missing fact.
3. Consult the architect.

A consult is **one completion** against the architect model. It has no tools and sees only
the packet:

```
question:     one sentence
tried:        what was attempted, with verbatim error output
constraints:  the D# directives that rule out the obvious answers
searched:     [KI-n, B-n]   required — an empty list rejects the consult
shape:        decision | next action | stop
```

The answer is **decision → reason → next concrete action → stop-if**, about 500 tokens.
Budget: three consults per card; on the fourth, escalate to the owner.

Escalate when the card's `escalate_if` fires, a `D#` looks wrong, a check looks
unimplementable, or two directives conflict. **"The check is wrong" is a legitimate
escalation — it goes up, never around.**

## 5. Checks

Authored by the architect, hashed at lock, run by the harness. Never edited by the mid.

| package | tier | command | why this is the criterion |
|---|---|---|---|
| `backend/` | fast | `tsc --noEmit && vitest run` | *example* — proves types and logic; proves nothing about the API contract |
| `mobile/` | slow | `expo export --platform ios` + `tsc --noEmit` | *example* — proves it resolves and bundles; proves no behaviour |
| `db/` | manual | `migrate up` from empty, and from current | *example* — owner-run, because it is privileged |

- **fast** — under ~60 s, no network, no database, no device. Runs after every step.
- **slow** — everything else. Runs at the milestone boundary.
- **manual** — the owner runs it and records the result.

Rules:

- A check needing a privileged operation is `manual`, never `fast`.
- **A migration is never referenced from `checks/`.** The runner must not be able to
  execute one by accident.
- Every justification must say what the check does **not** prove.

## 6. Access classes

| Class | Contents | Agent may |
|---|---|---|
| **A** | `.env`, `.env.local`, `*.pem`, `*.key`, `id_*`, cloud credentials, registry tokens, keystores | nothing |
| **B** | SQL migrations, deploy scripts, destructive shell, deploy CI | write, never execute |
| **C** | lockfiles, generated clients, vendored code, infra definitions | read |
| **D** | the card's own package: source, tests, docs, `.env.example` | read and write |

Enforcement is **credential absence, not instruction**: no production credential exists in
any agent's environment. Class A applies to the architect too — authority is delegated,
secrecy is not.

`.env.example` is class D. It is default-secret: a variable without a `PUBLIC_` marker (or
a framework equivalent such as `EXPO_PUBLIC_`) is treated as a secret and may hold only a
placeholder.

**Privileged operations, owner only:** apply a migration, deploy, rotate a secret, delete
or backfill data, publish a package, submit a store build, force-push.

## 7. Skills

Skills live in `.agents/skills/<name>/SKILL.md` and load on demand — only name and
description sit in the prompt. This section carries **policy, never a catalogue**.

- Default invocation: `auto`.
- `owner-only`: <!-- name the side-effecting skills -->
- A card may declare `requires: [skill]`.
- **One job per skill.** A new skill must not overlap an existing description, and its
  description must say when *not* to use it.
- Compose, never restate: a skill that needs another's rule names it.
- Extracted material carries `origin:` and `last-verified:`.

## 8. Session protocol

**Start — verify, do not assume.** Confirm the fingerprint in `docs/memory.md` §0: HEAD
hash, clean tree, and `./checks/run-all --tier fast` exiting 0. If it does not match, the
documents no longer describe the system — stop and report.

**End — write back.** Before the session closes: update §0 handoff, §1 status, §2
milestone, §6 bug log (with a `Guard` line), and `docs/known-issues.md` for anything
accepted rather than fixed. A milestone is not done until this is written.

## 9. Non-negotiables

Each names its enforcement, not its intention.

- The mid does not declare done → the harness runs the check (§2.3).
- Checks are not editable by the mid → hashed at lock (§5).
- Secrets never enter a context → not present in the tree (§6).
- A model never executes a migration → no production credential (§6).
- Two cards never touch the same package at once → `touches:` is disjoint across
  concurrent cards (§10).
- The plan is not beyond review → the owner reads the directive column at lock (§3).

## 10. Project

Declared per project. The spine above never changes; this block does.

```yaml
packages:
  backend: { path: backend/, runtime: node, paradigm: "" }
  web:     { path: web/,     runtime: node, paradigm: "" }
  mobile:  { path: mobile/,  runtime: expo, paradigm: "" }

contract:
  kind: ""            # openapi | shared-types
  artifact: ""        # path to the schema, or the shared types package
  gate: ""            # command proving consumers still compile

commands:
  install: ""
  fast:    "./checks/run-all --tier fast"
  slow:    "./checks/run-all --tier slow"

databases: []         # postgres | mongo | dynamo — and which environment owns it
```

## 11. Map

| Path | Holds | Owner | Models may write |
|---|---|---|---|
| `AGENTS.md` | this contract | owner | no |
| `docs/design-notes.md` | decisions, directives, rationale | architect | amendments only |
| `docs/plan.md` | milestones and acceptance | architect | no |
| `docs/cards/` | one card per task | architect | no |
| `docs/memory.md` | state, handoff, bug log | mid | append |
| `docs/known-issues.md` | accepted debt | mid | append |
| `checks/` | runnable acceptance | architect | no |
| `.agents/skills/` | procedures | owner | no |
