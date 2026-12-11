# Software Factory Orchestration

A small set of markdown files that stop your coding agent from lying to you about being
done.

No install, no runtime, no dependencies. You copy nine files into a repo and work from
them. Works with Claude Code, Codex, Cursor, DSH, or anything else that reads an
`AGENTS.md`.

---

## The problem

If you build software with AI agents, you have met all three of these:

**It says it's done, and it isn't.** You ask for a feature. It writes code, writes tests,
the tests pass, and the feature is wrong. The tests were written by the same model that
wrote the code — it graded its own homework.

**It does things you didn't ask for.** One small fix turns into a forty-file diff, a
refactor of code that wasn't broken, and a deleted comment that explained why something
existed.

**It confidently does the wrong thing.** You point a cheap model at a hard design question
and it invents an answer instead of stopping. It doesn't know it's out of its depth, so it
plows on.

This repository is a contract that fixes all three, by deciding **who is allowed to decide
what** before any code gets written.

---

## The one rule

> **The model that writes the code never gets to say it's finished.**

A command decides. A test, a build, a type check, a script — something that returns pass or
fail without asking the model's opinion if it can.

Everything else in this repo exists to make that rule practical: who writes that command,
what it's allowed to check, how you ask for help when you're stuck, and how the next
session knows what happened.

If you take nothing else, take that rule.

---

## Is this for you?

**Yes, if** your project is a monorepo with two or more deployables that share a contract —
say a `backend/`, a `web/`, and a `mobile/` — where changing one can break another. That's
the case this was built for: lots of moving parts, real money, and a genuine risk of "each
package is correct and the system is wrong."

**No, if** you're building one app. One folder, one stack, one deploy. You don't need
roles, cards, or escalation rules — the overhead would be real and the benefit wouldn't.
This is written into the contract itself as a gate, so nobody forgets it.

### If you're building one app, here's the 10% that still helps

Skip this repo. Do these three things instead:

1. **Write a `SPEC.md` before prompting** — what it does, what it doesn't, and how you'll
   know it works. Ask your agent to interview you if you can't articulate it.
2. **Give it one command to check itself** — `npm test`, `pytest`, a script that curls the
   endpoint. Put the command in `AGENTS.md` so it doesn't have to guess.
3. **Review in a fresh session** — new chat, paste the diff, ask for problems only. A
   reviewer that didn't watch the code being written catches things the author can't.

That's most of the value, for free.

---

## How it works

```
you ──▶ planner (expensive model)     decides, writes cards, writes the checks
             │
             ▼
        a task card                  one package, a goal, its limits, the check
             │
             ▼
        builder (cheap model)        writes the code, runs the check for feedback
             │
             ▼
        the check                    pass or fail — run by the tooling, not the builder
             │
      fail ──┴── pass ──▶ you accept the milestone
```

Four ideas, and they're all variations on "don't let the same session decide and do":

| | |
|---|---|
| **Planner** | Looks at the whole repo once, at the start. Writes the decisions, the plan, the task cards, and the checks. Writes no code. |
| **Builder** | Picks up one card and finishes it. Never edits the check, never invents its own success criteria, never declares victory. |
| **Researcher** | A cheap model for small side tasks — "look up this API's response shape while I keep working". Keeps the builder from stopping. |
| **Reviewer** | Reads a diff it didn't write. The only model that's allowed to have an opinion about quality. |

The analogy people reach for is a senior, a mid-level and a junior developer. That's right
about the **escalation**: the builder asks when it's stuck, and the senior answers a narrow
question without needing the whole story. It's wrong about the **management**: the senior
doesn't assign work, review everything, or run the project. The senior is the person you
ping for five minutes, not the tech lead. If the planner starts managing, you've rebuilt the
expensive thing this design exists to avoid.

---

## What you get

Nine files. Each one earns its place, and each one answers a question the others can't.

| File | Answers |
|---|---|
| `AGENTS.md` | Who may decide what, and how work is accepted. The contract. Loaded every session. |
| `docs/design-notes.md` | Why the system is the way it is, one decision per row, with a one-line rule you can obey and a paragraph of reasoning for humans. |
| `docs/plan.md` | What ships, what doesn't, and what "done" means at each milestone. |
| `docs/cards/` | One card per task: the goal, the limits, the check, and when to stop and ask. |
| `docs/memory.md` | Where things stand, plus a bug log where every bug leaves behind a rule that stops it recurring. |
| `docs/known-issues.md` | The limitations you accepted on purpose, so they don't get rediscovered. |
| `checks/` | The commands that decide whether work is done. Written by the planner, run by the tooling. |
| `.agents/skills/` | Procedures, loaded only when needed. |
| `bin/init.sh` | Puts all of the above into an empty repo. |

---

## Quickstart

```bash
git clone <this-repo> /tmp/sfo
cd /path/to/your-new-project
/tmp/sfo/template/bin/init.sh --apply .
```

It prints the plan first. `--apply` writes. It never overwrites an existing file, and if
the directory already has a `docs/` or a `checks/` it asks before doing anything.

### Which `--tool`?

The contract is `AGENTS.md` at the repo root, and most agents read it there directly. Two
need a pointer file, and `--tool` writes it:

| `--tool` | Adds | Why |
|---|---|---|
| `claude` | `CLAUDE.md` | Claude Code looks for `CLAUDE.md`; the file says "read `AGENTS.md`" |
| `cursor` | `.cursor/rules/sfo.mdc` | Cursor reads rules from its own directory |
| `dsh`, `codex`, `antigravity`, `other` | nothing | `AGENTS.md` at the root is read natively |

If your tool's convention has moved since this was written, delete the pointer and put the
same three lines wherever it now looks. That is cheaper than trusting a table.

It also never writes a model name. Those are yours to choose, and `AGENTS.md` §1 carries a
recommendation per role by *capability* rather than product — "strongest reasoning" ages
better than a version number.

Then, by hand, six steps:

1. **Fill `AGENTS.md` §10.** Your packages, your package manager, your database, and how
   packages agree on an interface. It's one block, about fifteen lines. Everything above it
   is generic and should stay that way.
2. **Check the model names in §1.** See *Do I need four models?* below — you probably
   don't.
3. **Run the design session.** Planner model, no code, one sitting. Ask for three things:
   decisions (with one-line rules), milestones with acceptance statements, and **cards for
   the first milestone only**.
4. **Write the checks.** One per package. Then break the code on purpose and watch the
   check go red. A check you've never seen fail isn't a check.
5. **Lock it.** Hash the decisions, cards and checks, and record the hashes. From here,
   changes show up as diffs, and a changed check is a signal, not an accident.
6. **Build one card at a time.** Start each session by confirming the repo is where the docs
   say it is. End each session by writing down what happened.

### The bit people skip and shouldn't

Two minutes of work that saves whole afternoons:

```bash
# after writing your checks, prove they can fail:
#   break something on purpose — delete a line, return null, comment out the work
npm test              # must fail
git checkout src/thing.ts
```

If it stays green, you don't have a check. You have a checkbox.

---

## Do I need four models?

No. The separation that matters is **the session**, not the model.

You can run all four roles on one model and lose nothing structurally — because what must
be separated is who wrote the check and who was graded by it:

- write the decisions, cards and checks in a session that writes no code;
- pick up a card in a **fresh** session that never saw the design reasoning;
- review in another fresh session, with the diff and no history;
- run anything irreversible yourself.

What must never happen is one session both writing a check and satisfying it. Everything
else is a cost optimisation: put the expensive model where judgement is needed, and the
cheap one where the work is.

---

## FAQ

**Does it work with my agent?**
It's markdown in `AGENTS.md`, `docs/` and `checks/`. If your agent reads a project
instructions file, it works. The bootstrap shell script is plain `sh`.

**Will it slow me down?**
On a monorepo, it replaces the time you'd otherwise spend discovering that "done" wasn't
done. On a single app, it will absolutely slow you down — don't use it there.

**What if my team hates process?**
Then don't adopt the process. Adopt the one rule: the model that writes the code doesn't
declare it finished. Add the rest when a specific failure bites.

**How much context does it cost?**
`AGENTS.md` loads every session, so it's kept near a page. Everything else is read on
demand. Skills cost only their one-line description until used — which is why the contract
caps the default set at three.

**Where's the automation?**
`bin/init.sh` creates the files. `checks/run-all` — the runner — is specified but not
implemented yet; the first real project should write it against real packages. The rest is
deliberately files, not software: you can read it, diff it, and argue with it.

**Can I use it on an existing repo?**
Partly. Start with `AGENTS.md`, `docs/memory.md` and one check. Add cards when you next
plan a milestone. Retrofitting all of it at once mostly produces documents nobody reads.

---

## Limitations, honestly

- **Checks are written before the code exists**, so the first failure is often a signature
  mismatch rather than a wrong behaviour. Each milestone therefore starts with a task that
  reconciles the skeleton with the checks, where amendments are expected and reviewed.
- **Nothing verifies the plan.** Checks verify code; decisions are verified by a human
  reading the one-line rules at lock time. Five minutes, and it's the only defence.
- **Enforcement is partly manual until a tool parses the contract.** Checks are hashed and
  run by hand. "The builder may not edit a check" is a convention plus a diff review, not
  yet a wall.
- **A green package doesn't mean a green workspace**, unless your slow tier runs the
  affected build graph.
- **The builder is a cheap model, and cheap models don't reliably know when to stop.**
  That's why every card lists explicit escalation triggers instead of relying on the
  model's self-awareness.

These are tracked as `KI-1`…`KI-5` in `template/docs/known-issues.md`. A register that
holds its own author's shortcomings is the point of having one.

---

## This repo

- `template/` — the nine files, ready to copy or bootstrap.
- `BRAINSTORM-NOTES.md` — the design log: what was decided, what was rejected and why,
  where the architecture breaks, what was discarded. Long, and the honest half of the
  project.
- `README.md` — this file.

The design log is why the template looks the way it does. If you disagree with something
here, the reasoning is in there for you to argue with.

## License

MIT — see [LICENSE](LICENSE). Take it, change it, ship it.
