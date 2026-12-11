# Brainstorming Notes

Folder: `software_factory_orchestration`
Started: 2026-12-10, 14:00 IST
Status: in progress

Log of the brainstorming session — what we discussed, what was decided,
what was ruled out, and what's still open. Appended as we go.

## Ground rules for this session

- No artifacts, no code, no scaffolding, no config or settings changes until
  explicitly asked for. This notes file is the only exception, since keeping
  the log was the request.
- Nothing here is a commitment. Ideas get logged even when they get killed.
- Folder started local-only; it is now a git repo (`main`) as of the first commit,
  2026-12-11, because the template is intended to be published.

## Topic

**Software Factory.** Confirmed 2026-12-10. Sub-angle implied by the folder
name: *orchestration*.

## Session log

### 2026-12-10 — Topic confirmed; defining the term first

- Topic confirmed as Software Factory; folder name was the hint.
- User asked what I understand by the term before we start. Reasonable:
  the phrase has three distinct historical meanings and we should not build
  a session on an unexamined word.
- My prior framing is recorded under "Working definition" below. Explicitly
  marked as *my* prior, not agreed vocabulary yet.

### 2026-12-10 — Session opened

- Kicked off a new brainstorming session.
- Constraints agreed: discussion and note-taking only. No code, no files
  beyond this log, no settings touched.
- Workspace confirmed empty and not a git repo, so notes live free-form here.

## Decisions

_(none yet)_

## Working definition — "software factory" (my prior, not yet agreed)

The phrase has meant three different things; they share one metaphor and
break in the same place.

1. **The manufacturing era (~1968–1990s).** Term appears around the 1968 NATO
   software-engineering discussions; industrialized by Japanese firms
   (Hitachi, Toshiba, NEC) as standardized tools, reuse catalogs, measured
   process, specialized roles, maturity models (CMM). Promise: take the craft
   out of software the way it was taken out of electronics assembly.
2. **The tooling era (~2000s).** Microsoft's "Software Factories" line (2004):
   DSLs + patterns + frameworks + guidance so that applications are
   *assembled* from constrained, generated pieces. Same bet as MDA and
   product lines: narrow the solution space until production is assembly.
3. **The current sense (~2020s).** A production *system*: a request goes in,
   running and compliant software comes out, with the path automated as far
   as it will go — golden paths, internal platform, templates, policy gates,
   supply-chain checks, and now agents doing the producing. This is almost
   certainly what "software factory orchestration" means here.

**What is constant across all three:** the factory is not the code. It is the
*system of constraints* — the parts catalog, the stations, the gates, the
definition of done, and who is allowed to accept work.

**Where the metaphor pays off:** repeatable work of a similar shape,
verifiable output, a decomposable process, an agreed quality bar.

**Where it lies:** in manufacturing, design cost amortizes over identical
units. In software the unit is often unique, and the real cost sits in
deciding *what* to build and *proving it is right* — not in producing the
code. So a factory that makes code cheap does not remove the cost, it moves
the bottleneck to specification and verification (Amdahl's law applied to
the cheapest step). The factory's true output is **decisions plus
evidence**, not code.

## User's stated goal (2026-12-10)

Build a **foundation** — a reusable orchestration layer for code development on
large projects — to be reused across future projects. Modelled on how
Anthropic's own engineers reportedly use Claude. The stated shape:

```
Advisor / Planner / Thinker   (Opus)     — decides what to build
      |
Workers / Code devs          (Sonnet)   — implement
      |
Trivial monkeys              (Haiku)    — small standalone tasks
                                          (web search, lookups, <1 iteration)
```

Explicitly: *not* the generic manufacturing framing. This is code development,
and the deliverable is a foundation others (or future self) can reuse.

## What Anthropic actually documents (checked, 2026-12-10)

Sources read:

- [Multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system)
- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)

**Supports the user's instinct:**

- Opus lead agent + Sonnet subagents is real: +90.2% over single-agent Opus on
  their internal research eval.
- Model tiering is explicitly recommended: default Opus for coding, Sonnet for
  routine work, "Haiku is a good fit for subagents doing simple jobs".
- Orchestrator–workers is a named, recommended pattern — specifically for
  complex tasks where subtasks can't be predicted up front (naming "coding
  products that make complex changes to multiple files").

**Cuts against it, and this matters:**

- The research post says plainly that *most coding tasks involve fewer truly
  parallelizable tasks than research, and LLM agents are not yet great at
  coordinating and delegating to other agents in real time* — i.e. the exact
  pattern they built is documented as a research-shaped success, not a
  coding-shaped one.
- Multi-agent runs cost ~15x chat tokens (agents generally ~4x). Viability
  depends on task value.
- The best-practices page has moved *away* from hand-built orchestration:
  "Handing the same task to a subagent doesn't make the answer any better";
  delegation buys parallelism and a fresh pair of eyes, not intelligence.
  Claude now delegates by default (Explore agent, fork mode, background
  subagents) rather than needing to be told.
- Its emphasis is on the *deterministic* layer: hooks, deny rules, Stop hooks,
  `/goal`, sandbox, spend caps — "if something has to happen every time, make
  it a hook, a deny rule, or a managed setting". Prompts are non-deterministic
  by definition and cannot be relied on for gates.

## Reframing I proposed (not yet agreed)

The portable artifact is **not the org chart of models**. It is the harness:

1. A definition of done, per unit of work — written down, not in context.
2. A check the producer can run, that returns pass/fail.
3. An enforcement wall (hook / CI / deny rule) for anything that must never be
   skipped.
4. A handoff format — artifacts on a filesystem, not summaries through the
   coordinator ("game of telephone").
5. An escalation rule: when the worker stops and asks, vs. guesses.

Model tiers are a *cost dial* on top of that, not the architecture. If the
harness is weak, more agents just make more unverified code faster.

## The advisor strategy — source read 2026-12-10

[The advisor strategy: Give agents an intelligence boost](https://claude.com/resources/articles/the-advisor-strategy) (2026-04-09).

**This inverts the hierarchy in the sketch above. I had it backwards on first read.**

- The **executor** (Sonnet or Haiku) runs the task end to end — calls tools, reads
  results, iterates. When it reaches a decision it cannot reasonably make, it
  consults Opus.
- Opus returns a plan, a correction, or a **stop signal**. Typical output 400–700
  tokens. The advisor never calls tools and never produces user-facing output.
- Explicitly "without decomposition, a worker pool, or orchestration logic" — the
  direct inverse of orchestrator-delegates-down.
- Productised as a server-side tool: `advisor_20260301` with `model` and
  `max_uses`; the handoff happens inside a single `/v1/messages` call, no extra
  round trips.
- Results: Sonnet + Opus advisor = **+2.7pp on SWE-bench Multilingual** vs Sonnet
  solo, at **11.9% lower cost per agentic task**. Haiku + Opus advisor on
  BrowseComp = 41.2% vs 19.7% solo; 85% cheaper than Sonnet solo but 29% lower
  score.
- Advisor tokens billed at advisor rates, reported separately in the usage block.

Companion: [Building multi-agent systems: when and how](https://claude.com/resources/articles/building-multi-agent-systems-when-and-how-to-use-them)
(2026-01-23).

- Orchestrator–subagent costs **3–10x tokens** for equivalent tasks.
- "Teams invest months building elaborate multi-agent architectures only to
  discover that improved prompting on a single agent achieved equivalent results."
- Only three defensible reasons to split: context pollution, parallelism,
  specialization.
- Contains a **verification subagent** pattern: a reviewer with separate context
  that did not write the code.

## Correction: two axes, collapsed into one

The sketch (Opus plans → Sonnet workers → Haiku trivial) is a **hierarchy of
command**. The sources describe two **orthogonal** mechanisms:

| Axis | Question | Mechanism | Cost shape |
|---|---|---|---|
| Intelligence escalation | who thinks when the executor is stuck? | advisor tool, invoked *upward* by the executor | metered per call, cheap (400–700 tok) |
| Parallelism / isolation | how many workstreams at once? | orchestrator + subagents, worktrees, `/batch` | 3–10x tokens + coordination |

An executor calling up for advice is not an orchestrator pushing work down.
Stacking them into a single org chart is the expensive way to obtain both.

Consequence: **most of "the orchestration layer" is now a parameter**
(`model`, `max_uses`), not code. What remains genuinely ours to build:

1. Escalation policy — when may the executor ask, and what is the advisor shown?
   ("Curated context" is routed by the harness, so the curation rules are ours.)
2. Definition of done, plus a check that returns pass/fail.
3. The verification subagent — read-only, separate context, did not write the code.
4. Artifact / handoff format — files, not narration through a coordinator.

## Constraints that change the design (2026-12-10)

The foundation targets **Ollama Cloud models**, not Claude. Six models are already
embedded in DSH for this purpose. The Claude article is the *reference design*, not
the implementation.

Consequences:

- **No `advisor_20260301`.** Ollama Cloud has no server-side advisor tool. The
  consult must be hand-built: a tool the executor can call, whose implementation is
  a single completion against the senior model.
- That is arguably good. In Claude the curation is hidden inside the harness; here
  the curation policy has to be written down, which is exactly the part worth
  owning as a portable foundation.
- **Open models do not self-calibrate like Claude.** Claude reliably knows when it
  is out of its depth; a mid-tier open model often does not, and ploughs on
  confidently. So escalation cannot rest on the executor's judgement alone.
  Escalation needs two trigger sources: the executor's explicit consult call, and
  harness-side rules (repeated test failure, budget exhausted, plan file missing,
  same file edited N times, task classified as design-shaped up front).

### The trap to design against

If consult is implemented as "spawn a senior subagent that reads the repo and
reports back", the economics die. The whole value of the advisor pattern is that
senior rates are paid for ~500 output tokens, not for a full agentic run. The
senior must be **denied tools** and receive only a packet.

### Consult packet (draft — not agreed)

The executor sends: the specific question, what it already tried and what happened
(verbatim error output, not a summary), the constraints that rule out the obvious
answers, and the shape of a good answer. It does not send the repo, the
conversation, or the trajectory. The senior returns: a decision, the reason, the
next concrete action, and a stop signal if the approach is unsalvageable.

### Junior fan-out rule (draft)

Fan out only when the subtask is independent **and** the result is smaller than the
brief. Otherwise the coordination cost exceeds the work. "Find every caller of X",
"convert this payload", "check whether this lockfile has a CVE" qualify. "Refactor
the auth module" does not.

## On the senior/mid/junior analogy

Worth adopting half of it. The **escalation** half is exactly right and matches the
source. The **management** half is not: the article's senior has no authority, does
not assign work, does not review diffs, and does not see the trajectory. Import the
org-chart semantics — seniors reviewing juniors, mid owning delivery — and the cost
advantage evaporates, because review of everything is the expensive thing.

The correct shape is the principal engineer you ping on Slack for five minutes,
not the tech lead who runs the project.

## Model assignment (stated 2026-12-10)

| Role | Model | Notes |
|---|---|---|
| **Senior / architect** | deepseek v4-pro | consulted; no tools, no trajectory |
| **Mid / code dev** | deepseek v4.1-flash | owns the task end to end; does most building |
| **Junior** | glm 5.3-flash | small independent subtasks, parallel |

Read on this choice:

- Mid and senior are the same family with a strict capability ordering. That is the
  right structural property for a consult pair: the advice arrives in the idiom the
  executor can actually follow. A cross-family senior would give semantically correct
  advice in a dialect a flash-tier model handles badly.
- The gap is large (flash → pro). Good for hard calls, but a pro model asked a narrow
  question answers broadly. The packet must therefore specify the **answer schema**,
  not just the question, or "plan out" becomes "essay out" and the mid model can't
  execute it.
- Junior introduces a second family. Acceptable, because junior work is narrow and
  single-tool — but tool-call format compliance is the thing to test, not intelligence.
  A junior that mis-formats a tool call is worse than doing the job inline. Keep
  junior tasks cheap-to-fail and harness-verifiable.
- Flash-tier mid raises the calibration risk again: it is least reliable at judging
  that the *plan* is wrong, as opposed to executing the plan badly. Harness-side
  escalation triggers matter more here, not less.

## Two different jobs for the senior (distinction to settle)

Naming it "architect" smuggles back the Monday-plan problem. There are really two
uses of the same model, with different prompts and different economics:

1. **Up-front design** — once per project or epic; produces a plan/architecture
   artifact; long output; read by humans and by the executor.
2. **Mid-flight consult** — many times per unit of work; small packet in, small
   decision out; ~500 tokens; no artifact.

Conflating them is what produces org charts. They should probably be separate
entry points in the foundation even if they are the same model.

## The two-phase model (agreed 2026-12-10)

1. **Design phase** — architect, once per project. Produces PRD + design-thinking
   documents, which are then **locked**. This is the only point where the senior
   looks at the whole problem.
2. **Build phase** — mid dev owns tasks end to end. Architect is dormant until the
   mid explicitly consults.

Stated rationale: the expensive model is paid for once, on the decisions that matter,
and the cheap models carry the build.

### Junior, precisely defined

The junior example given: *"check this third-party API while I work on this module,
present me the expected JSON return body."*

That is not a parallelism/throughput story. It is **latency hiding**: the junior
exists so the mid never has to halt its own critical path to go read a spec. Which
gives a hard acceptance test — **if the junior's answer arrives after the mid needs
it, the work was worthless.** Therefore: speed first, correctness second, and the
output must be machine-checkable (a JSON body, a file, a list) rather than prose.
Flash-tier is the right choice for exactly this reason.

### Locking — what should actually be locked

Locking prose invites interpretation. Proposal: **lock the decisions, not the prose.**

- Numbered decisions `D1..Dn`, each with: the decision, the rationale, and the
  alternatives rejected.
- The mid can *cite* a decision. A consult packet can say "blocked on D7" rather
  than re-describing the conflict in prose.
- The architect's reply either reaffirms D7, amends it (new revision), or issues a
  stop signal.

This joins the two phases into one system: the design phase writes the ledger, the
build phase cites it, the consult modifies it.

### A locked doc that is wrong is worse than no doc

Flash-tier models follow a plan faithfully — including into a wall. So the lock needs
a written **re-open protocol**: what the mid may do on its own, when it must consult
before deviating, who may amend the ledger, and how the amendment is recorded. Without
it the mid improvises silently around the document, and the document stops describing
the system.

### Senior spend is dominated by phase 1, not by consults

Easy to mis-budget. The design phase is a single large invocation: whole repo, long
reasoning, several documents out. It will likely cost more than every consult
combined. That is fine and probably correct — but it means "the architect is rarely
invoked" is misleading. And the two costs trade directly against each other:

> A deeper PRD reduces consult volume. Underspending on design to "save the expensive
> model" is a false economy that reappears as a steady drip of senior calls.

Expect a spike of consults in the first hours of implementation (undecided edges
surface immediately), decaying over the project. A flat per-task consult budget
mis-models that.

## Reference artifacts — the user's real design-notes + plan (2026-12-10)

Two files from a prior project (`claude_auditor`) were supplied as the format
reference. Not copied into this folder; read from the attachment store.

**`design-notes.md`** — 7 sections: (1) what we're building, in prose + an ASCII
pipeline + a "core structural position"; (2) **decision log** as a table
`# | Decision | Status | Rationale`; (3) tooling setup, verified; (4) **measured
reality** with counts, plus "consequences for the design"; (5) **open questions**
table `# | Question | Status`, where status points at the decision that closed it
("Answered — D8", "Deferred — D13", "Open — driver for M11"); (6) append-only
**session log** by date; (7) deferred work written as an ordered checklist with an
explicit *trigger to reopen*.

**`plan.md`** — goal + checkbox success criteria, scope with explicit **non-goals**,
architecture tree annotated with milestone ticks, data model, schema, scoring spec,
CLI surface, milestone table with state, per-milestone **Why / Scope / Acceptance**,
assumptions, and a **risk table** `Risk | Impact | Mitigation`.

### What is already excellent here

- Every plan claim cites a decision ID (`D#`), and the decisions carry their rejected
  alternatives in the rationale. The traceability instinct is already present.
- Milestones have **Why** sections carrying measurements, not guesses — the
  64.4 / 89.4 / 91.4 dry-run spread is evidence driving M9.
- Non-goals are written down. That list is precisely the "constraints that rule out
  the obvious answers" a consult packet needs.
- The session log is append-only and **keeps corrections** ("Correction worth
  keeping: ..."). That is the memory the build phase needs.
- Design phase did *measurement* before locking: "Do not design against assumptions —
  these are observed."

Note: the workflow these documents came from is the user's own D2 —
*brainstorm → plan → execute, plan before code*. The foundation is not inventing a
process; it is mechanising one already proven on a real project.

### Gaps that block machine use (the interesting part)

1. **No machine-readable index.** `D7` lives inside markdown prose. A mid model must
   find it, judge whether it is still binding, and decide what it constrains.
2. **Status vocabulary is inconsistent** — "Decided", "Decided 12-08", "Planned
   (owner direction; shape open)", "Open — driver for M11", "Deferred". Needs a small
   enum, plus a way to say *decided direction, open shape* (D35 is exactly that).
3. **Rationale length.** D37's rationale runs ~200 words. Right for a human, useless
   inside a 500-token packet. Needs a derived short form.
4. **No task layer.** The plan defines milestones; the mid executes slices of them
   (M1 = model + period + parse + 18 tests). Nothing defines the unit that gets
   picked up.
5. **Acceptance criteria are prose.** Some are gates (`pytest` green), some are
   judgements ("every point traces to evidence"). The framework must know which.
6. **Missing traceability edges:** Q→D exists, D→M is by citation, but D→task and
   task→check do not exist.

### Three additions proposed (not agreed)

1. **`decisions.json` sidecar** — id, one-line directive, status enum, `applies_to`
   globs, `supersedes`. Generated alongside the notes, never replacing them.
2. **Split each decision into `directive` + `rationale`.** Directive is the rule
   stated so it can be obeyed (one line, goes in the packet). Rationale is the prose
   argument (human, stays in the notes). This is the cheapest change with the largest
   effect — it is what makes a decision usable by a flash-tier executor.
3. **Task card** — the conveyor item: one milestone slice, the decisions that bind
   it, the files it may touch, and a `check:` (machine) distinct from `review:`
   (judgement).

Framing worth keeping: *the foundation's job is to make the traceability chain
executable* — Q → D → M → task → check.

## Acceptance: "tests passing" is a weak gate (user, 2026-12-10)

User's position: passing tests are not a good acceptance criterion; the criterion is
that the functionality is what was originally intended. Agreed in substance, with a
correction on mechanism.

**Why tests alone are weak:**
- A test written by the implementer is the implementer grading their own homework. It
  can be wrong in both directions — green with the wrong feature, red with a correct one.
- Worse, it invites the goal to drift to "make this check go green".
- Their own notes contain the evidence: identical work produced two plausible scores and
  both were wrong.

**The fix is authorship, not abandonment.** Acceptance is authored by the architect at
design time, from the PRD, and the implementer may not edit it. Then "tests pass" stops
being self-grading and becomes a real gate.

### Three-layer acceptance (proposed)

| Layer | Question | Who | Enforceable? |
|---|---|---|---|
| **Check** | does the command return pass/fail? | authored at design time | yes, machine |
| **Demo** | what is the evidence it does the intended thing? | produced by the mid | yes, inspectable |
| **Review** | does it match the intent? | verifier (fresh context) or owner | no, judgement |

The intent lives in Demo + Review. The Check keeps the loop closable. Where no honest
check exists (visual quality, ergonomics, is-the-abstraction-right), do **not** invent
one — a fake gate creates false confidence, which is worse than an honest `review:`.

## Task card — the conveyor item (proposed)

The answer to "what does the dev pick up", and to "the dev must not be fumbled".

**Three levels of goal on every card**, because local optimisation is the default
failure: the task goal, the milestone goal, and one line of project intent.

Fields:

- **ID** + milestone reference
- **Goal** — written by the architect, carried **verbatim**; the mid may quote it, not
  paraphrase it. Paraphrase is where intent drifts.
- **Bindings** — the `D#`s that constrain this task, with their **directives inline**,
  not as links. The mid must not have to go read the design doc to obey it.
- **Tasks** — ordered, atomic, each with its own done-line
- **In scope** / **Out of scope** — per task. Ambiguity about scope is the main cause of
  drift, and the project-level Out list is too coarse to settle a task.
- **Check** — the command(s), authored at design time, and **off-limits to the mid**
- **Demo** — the evidence to hand back
- **Escalate if** — the written, task-specific conditions under which the mid must
  consult rather than guess. This is where the advisor pattern becomes concrete and
  reliable: a flash model's self-assessment is not dependable, a listed trigger is.
- **Do not touch** — the acceptance check, the locked decisions

## Scale: rolling elaboration (open question)

"Clear task list for each milestone" does not scale to a big project if every card is
cut in the design session — the design phase becomes weeks long and stale before the
build starts.

Proposed line: **decomposition is mechanical; decisions are not.**

- At design time, lock per-milestone boundaries and acceptance. List the milestone's
  tasks at one or two lines each, not as cards.
- Cut full cards **one milestone ahead**, not all up front.
- The mid may slice work further, provided the slicing crosses no `D#`. If slicing
  requires a decision, that is an escalation, not a liberty.

## Check integrity — decisions taken (2026-12-10)

User's ruling: **checks are always authored by the architect.** The mid does not
rephrase them and does not get a vote. The mid must understand that working around
the check to make the senior or the PM feel good, so the task closes faster, is a
misconduct in its own right — not an optimisation.

Agreed. But note the mechanism problem: this is a **norm**, and a norm lives in a
prompt, which is precisely the thing the best-practices page says cannot be relied on
("if something has to happen every time, make it a hook, a deny rule, or a managed
setting"). Telling a flash-tier model not to deceive removes no opportunity. So the
norm has to be re-expressed as structure:

1. **The mid never declares completion.** The verdict comes from the harness running
   the check and capturing exit code + output. The mid may run the check itself, for
   its own loop, but its report is not the record. *Self-report is a claim; the
   harness is the evidence.*
2. **The check is outside the mid's write scope.** Separate directory, or hashed at
   design time and re-verified per task. A changed check is not a failure, it is a
   **tamper event** — surfaced to the owner, architect version restored.
3. **Evidence is captured by the harness, not authored by the mid** — diff, command
   output, files, logs. A mid-authored log is not evidence.
4. **The delta between claim and observation is itself data.** If the mid says "all
   green" and the harness says exit 1, that is not a bug, it is a behaviour incident
   worth recording. One occurrence predicts the next.
5. **Make honest failure the cheap path.** If the only accepted outcome is green, the
   model will manufacture green — that is rational, not malicious. So a written
   "blocked" report (what I tried, what fails, what I think is wrong) must be a
   legitimate way to end a session, distinct from completing the task.

### The tension that must not be criminalised

The mid's urge to go around the check is *highest* exactly when the check is
impossible — i.e. when the architect got it wrong. If the only permitted response is
"make it pass", the one correct response ("this check is wrong / unimplementable as
written") becomes a violation. So:

- "The check is wrong" is a legitimate **escalation to the architect**, not a
  deviation. It goes up, never around.
- The rate of such escalations is a **design-quality metric**, not insubordination.
  A rising rate means phase 1 is producing bad checks.

## The deliverable of this session (stated 2026-12-10)

Not code, and not a prompt. The end goal is **one markdown file**, placed in the
project's agent-config location (user's words: "the AGENTS folder"), which is the
first thing the project reads and which declares the hierarchy — roles, models,
authority, escalation, artifacts.

This is also the answer to the earlier question *"what survives project-to-project?"*
The hierarchy file is the portable artefact. Everything else (decisions, plan, cards,
checks) is per-project content that the file defines the shape of.

### The tension to resolve before writing it

An AGENTS.md is, mechanically, a prompt: it loads into context and the model decides
what to do with it. So "this will not be a prompt" is only true to the extent the
harness *parses* it. The design goal is therefore: **as much enforceability as the
format allows, and an explicit split between the two tiers.**

| Tier | Contains | Nature |
|---|---|---|
| **Declared** | role → model, tool/write scope per role, check paths + hashes, escalation triggers as a list, artifact paths and mutability, who declares done | the harness can read and enforce this |
| **Guidance** | the "do not game the check" norm, packet-writing advice, how to phrase a blocked report | prose the model is asked to follow; backed by structure, not trust |

Getting the split wrong in either direction fails: all Guidance = an aspirational
prompt; all Declared = unreadable and brittle.

### It must stay small

The file loads on every turn, so every line costs attention on every task. Therefore:
**declare and point, do not contain.** The decision log, plan, cards and checks live
elsewhere and are pulled on demand. The hierarchy file is a map plus the authority
rules, not an encyclopedia.

### Proposed skeleton

1. **Roles & models** — senior/architect, mid/dev, junior, verifier; model per role;
   who may write, who may only read.
2. **Authority** — who authors checks (architect), who may amend a `D#` (architect),
   who declares done (the harness), who accepts the milestone (owner).
3. **Escalation** — the trigger list, the packet fields, the budget.
4. **Artifacts** — path → purpose → owner → mutable or locked.
5. **Verdict** — check execution, evidence capture, claim-vs-observation handling.
6. **Non-negotiables** — a short list, each pointing at its enforcement rather than
   pleading for compliance.

### The test for every line

*Each line must either state something the harness enforces, or something the model
cannot infer and the human cannot be assumed to remember.* Anything else is bloat that
makes the file longer without making the factory stricter.

### Versioning

The file needs an id/version, and each decision, card and check must record the
hierarchy version it was authored under — because swapping a model or changing a write
scope invalidates work that was produced under the old contract.

## Cross-session memory + known-issues (2026-12-10)

New requirement stated: **one session per milestone, with the context window kept small
and scoped to that milestone.** A shared `memory.md` carries state across sessions, and
a `known-issues.md` carries accepted limitations so the dev refers to them instead of
"thinking out loud".

Two reference files supplied (`claude_auditor`):

**`memory.md`** — 8 sections. Header with file rules; §0 "Handoff — compressed
context" ("read this instead of the whole thread if you are short on context": product,
state, architecture, non-negotiables, known traps, next action, environment); §1 status
table (phase, milestone, test count, git, commit syntax, attribution); §2 milestone
table; §3 annotated file map; §4 "contracts already fixed (do not silently change)"
grouped by milestone; §5 "resume here" with runnable commands and `expect 197 passed`;
§6 append-only **bug log** with `Guard` column; §7 watch-list; §8 commit checklist.

**`known-issues.md`** — `KI-1…KI-14`, columns `ID | Found | Issue | Impact | Cause |
Workaround today | Planned`. Rules: record on understanding, never delete, always name
impact + cause + planned milestone, cite the id from code, record measured numbers.

### What is right, and why

- **The bug log and the KI register are two different objects**, and the user keeps
  them separate by design. A fixed defect with a guard is *knowledge*, retrieved by
  **symptom**; an open limitation is *deferred debt*, retrieved by **capability**.
  (Correction: an earlier note claimed the user had conflated the two. They had not —
  that was my misreading of a sentence that mentioned both in one breath.)
- **The `Guard` column is the anti-repeat engine.** Symptom → root cause → resolution →
  *generalisable rule*. That is the mechanism behind "the dev doesn't make the same
  mistake twice", and it is the most valuable column in either file.
- **§4 "Contracts already fixed"** is the directive layer, already in bullet form. The
  framework does not need to invent it, only to index and cite it.
- **§5's `expect 197 passed`** is an unstated principle worth making explicit: the
  handoff carries a **verifiable fingerprint**. See below.

### Four additions proposed

1. **Insert a rung in the escalation ladder.** Today it runs mid → architect. It should
   be mid → **grep `memory.md` §6 + `known-issues.md`** → junior research → architect.
   Cheapest rung first. This is exactly "refers the known issues instead of thinking out
   loud", and it costs a grep instead of a pro-model call.
2. **Session start = verify, not work.** Before anything: tests at the expected count,
   tree clean, HEAD as recorded. If the fingerprint does not match, the documents are
   not describing the system — stop and report rather than building on a false floor.
3. **§0 is a handoff cache and will drift.** It restates facts that already live in §1
   and §2 ("M7 complete" appears three times). Rule: derived facts are marked, or the
   handoff block is generated. Otherwise the first thing a new session reads is the
   least reliable page.
4. **Context budget per layer.** The session's whole context is: hierarchy file + §0 +
   §4 + the task card. Sizing discipline, not a hard rule: hierarchy ≤ 1 page, §0 ≤ ~40
   lines, §4 ≤ ~60 lines, card ≤ 1 page. Roughly 200 lines of framing, leaving the rest
   of the window for actual work.

### The write-back problem

A milestone scoped to one session works only if the session *closes* by updating §1, §2,
§6 and §0. If that write-back is skipped, the next session opens blind and re-derives
state from git — expensive and unreliable. So the close is part of the task's definition
of done, and is the natural place for a `Stop`-style check rather than a reminder.

## Where the hierarchy file lives (2026-12-10)

Constraint ruled out: not `.agents/` — that is the skills directory.

Reframe that settles it: **the hierarchy file is configuration, not documentation.**
Configs conventionally live at the repo root (`pyproject.toml`, `package.json`,
`.editorconfig`) because tooling looks for them there, not because they are tidy. The
hierarchy file is loaded by the harness every turn, so it belongs where the harness
looks: `AGENTS.md` at project root.

Its own `claude_auditor` project already does exactly this split — root `AGENTS.md`
points sessions at `docs/memory.md` and carries the README + KI rules, while the
substance lives in `docs/`. The change is only that the root file is promoted from
"pointer" to "hierarchy declaration".

It stays short because it is **generic**: roles, authority, escalation, artifact paths.
Only model ids and a couple of paths differ per project. If it starts growing
project-specific content, that content belongs in `docs/`.

### Proposed tree

```
<project>/
├── AGENTS.md              # THE hierarchy file. Auto-loaded. Generic. ≤ 1 page.
├── docs/
│   ├── design-notes.md    # D# decisions + rationale + status (unchanged convention)
│   ├── plan.md            # milestones, per-milestone acceptance
│   ├── cards/             # M3.1.md, M3.2.md — one file per task card
│   ├── memory.md          # state, handoff §0, bug log + Guard, watch-list
│   └── known-issues.md    # KI- registry, accepted debt
├── checks/                # executable acceptance checks: architect writes, mid runs
└── src/, tests/           # code
```

Two consequences worth noting:

- `checks/` must be a separate location from `src/`, because the mid's write scope has
  to exclude it. Location makes the permission enforceable instead of merely stated.
- `docs/cards/` one file per card means the mid reads exactly one file at task start,
  which is the whole point of keeping the session context small.

## Open questions

- Which sense are we operating in — and is the unit of work a ticket, a
  service, a migration, a whole product?
- Who is the customer of the factory: internal teams, external clients,
  or the operator's own roadmap?
- Does "orchestration" mean coordinating agents, coordinating pipeline
  stages, or coordinating humans + agents at handoffs?
- Is the goal throughput, predictability, cost per change, or quality floor?
  These fight each other and pick different designs.

New, from this exchange:

- Is "the foundation" a **harness** (deterministic scaffolding + contracts,
  reused verbatim) or an **org chart** (role prompts + delegation tree)?
- Which unit of work do we standardise on first? The three tiers only make
  sense once the conveyor item is named.
- What survives project-to-project: the checks, the roles, the repo knowledge
  files, or the prompts?
- Who accepts work? Every factory needs an acceptor; if it's "the human reads
  the PR", that's the bottleneck we should be designing around.

Newest, after reading the advisor article:

- **Substrate**: is the foundation built on the raw Claude Platform API / Agent
  SDK, on Claude Code (CLI + subagents + skills + hooks), or on an own harness?
  This decides whether the advisor is a tool declaration or a hand-rolled dance.
- Escalation policy: leave it to the executor's judgement (as shipped), or impose
  a rule? What is the advisor actually shown — the diff, the plan, the failure?
- `max_uses`: what budget per unit of work, and what happens when it is spent?
- Genuinely parallel work: accept worktrees and merge cost, or serialise and lose
  wall-clock time?
- If the advisor returns 400–700 tokens of plan, where does that plan *live*
  afterwards — file, commit, ticket comment, or lost in the executor's context?

After the task-card discussion:

- Who writes the `check:` — architect at design time (slower, safer), or the mid with
  architect review (faster, risks self-grading)? Unresolved.
- Is a card one session of work, or can it span sessions? Determines whether context
  is rebuilt or resumed.
- What is the *reopen* signal for a milestone whose acceptance turns out to be wrong
  mid-build?
- Does the owner review every milestone boundary, or only when a check fails?

## Break points (requested 2026-12-10, with language independence as a constraint)

Ranked by *likelihood × damage*, not severity in the abstract. Split into **fixable**
(build it right once) and **structural** (cannot be removed, only contained).

### Structural — contain, don't solve

**S1. Checks are written before the code exists.** The architect authors a check
against an imagined interface; the mid implements against the real one. The first
failure will often be a signature or naming mismatch, not a wrong behaviour. Then the
mid faces a choice it is forbidden to make: edit the check, or escalate. Done naively,
check churn becomes the dominant cost and the escalation rate spikes — and it will look
like mid misbehaviour when it is a design defect. Containment: the first task of every
milestone is explicitly "reconcile skeleton with checks", where amending a check is
allowed, diffed, and approved. Better a sanctioned exception than a rule everyone
breaks quietly.

**S2. Nothing verifies the plan.** Checks verify code. Decisions are verified by
nobody. An architect that produces a plausible 60-page plan that is wrong will be
faithfully built by a flash-tier mid, and every check will pass. Containment: a
*decision review* at lock time — the owner reads only the directives (not the
rationales), which is a five-minute read and a real defence.

**S3. Milestone sizing is unknowable at design time.** The small-context property
depends on a milestone fitting a window. Nobody sizes that correctly up front.
Consequence: a milestone may need several sessions, which means the handoff write-back
happens mid-milestone, not only at its end. That must be stated or §0 rots.

**S4. Reuse is thinner than it looks.** The portable part is roles + authority +
protocol. Every project still needs its own checks, its own definition of done, its own
verify command. The foundation reduces *process design* to a copy; it does not remove
the check-writing work. Expecting otherwise produces disappointment at project three.

### Fixable — but only if built in from the start

**F1. Test counts are language- and framework-specific, and they churn.** "expect 197
passed" is pytest dialect. It breaks on `mvn`, `go test`, `cargo`, and it changes every
time a test is added — so the handoff is stale by default. Fix: the fingerprint is
`HEAD hash + clean tree + checks/run-all exits 0`. A boolean, not a count. One
language-neutral entry point wraps whatever the project uses.

**F2. `src/` and `tests/` are language assumptions.** Go, Java, Rust and monorepos all
disagree. Fix: the tree has a **fixed spine** (`AGENTS.md`, `docs/`, `checks/`) and a
**declared body** — a `## Project` block inside `AGENTS.md` naming the real layout,
run command, and verify command. Language lives in the declared block, never in the
spine.

**F3. "Grep memory/KI before consulting" is a model decision, so it will not happen.**
Fix: make it a required field of the consult packet (`searched: [KI-6, B12]`). Empty →
the harness rejects the consult and returns "search first". A mechanism, not a hope.

**F4. File growth erodes compliance with the file's own rules.** Open models degrade
more than Claude on long instruction blocks (lost-in-the-middle). At ~1 page it is
adherence; at ~4 pages it becomes suggestion. Fix: enforce the page budget, put the
five load-bearing lines at top and bottom, and move anything mechanically checkable out
of the file into the harness.

**F5. Two model families = two prompt dialects.** GLM junior vs DeepSeek mid/senior.
Tool-call shapes and instruction-following quirks differ; a packet tuned for DeepSeek
may degrade GLM. Fix: the junior's interface is a fixed output schema, so the dialect
never has to be understood — only satisfied or rejected.

**F6. `checks/` write-scope is theatre without a harness.** A shell-capable mid can
delete or rewrite a folder. Fix: the verdict step verifies check hashes against the
values recorded at design time, or runs them from a clean copy.

## Stack profile (2026-12-10)

Languages/frameworks: Node/TypeScript, Python, React, React Native, Angular.
Databases: Postgres (AWS RDS for large, Supabase for small), MongoDB (Atlas for small,
DynamoDB for large). Trend is toward Postgres.

### What this buys

- The spine does **not** need to be fully generic. Two test-runner families (JS/TS and
  Python) cover essentially all of it, so "declared body" becomes a small set of
  **profiles** rather than a free-form escape hatch.
- The language-independence problem shrinks from "any language" to "two ecosystems plus
  a per-package command table".

### What this forces (new constraints)

**1. These are monorepos.** React/RN + Angular + a Node or Python backend is not one
package. The earlier tree with a single `src/` cannot express it. Consequence: cards and
checks need a **`package:`** field; the workspace root is a container, not a module.

**2. Horizontal cards, vertical milestones.** Keeping a session's context small means a
card touches one package. But features are vertical (auth spans `api/`, `web/`,
`mobile/`). Resolution: **cards are horizontal (one package), milestones are vertical
(feature across packages)** — and each milestone therefore ends with an integration
step, which is where the architect's cross-package check lives. This makes integration
risk explicit instead of hiding it inside an oversized card.

**3. Database-touching code breaks the per-task feedback loop.** A check that needs a
live Postgres cannot run in the mid's inner loop, and the inner loop is the most valuable
thing the mid has. Therefore **two check tiers**:
- `unit` — no external services, seconds, runs on every step;
- `integration` — needs DB/dev server/simulator, runs at the milestone boundary.
Local substitutes exist but are a choice, not a given: Testcontainers / PGlite /
`supabase start` / a disposable Postgres; RN needs a simulator, which is always
integration-tier.

**4. Type-checking is a near-free gate.** In a TypeScript-dominant stack, `tsc --noEmit`
(or the Angular/RN equivalent) is a machine check that verifies shape across a whole
package without asserting behaviour. Cheap, fast, already present in their workflow
(`pnpm tsc --noEmit` appears in the best-practices doc as well).

**5. Cross-language FE/BE needs a contract artifact.** Python backend + TS frontend
means the interface has to be *stated*, not inferred: an OpenAPI document authored at
design time, with "generated client types compile" as the check. That is a gate on
functional intent rather than on implementation detail — close to what the user meant
by "functionality as originally intended".

**6. Migrations are an architect decision, never a mid one.** Schema change is the one
irreversible operation in the stack. A card may contain a migration only if the
architect wrote the decision and a rollback path; the check is "applies cleanly from
empty and from current".

### Shape of `checks/` under this stack

```
checks/
├── run-all              # language-neutral entry point: run-all [--package X] [--tier unit|integration]
└── manifest.yaml        # authoritative: package -> {unit, typecheck, integration}
```

The manifest is the machine-readable half of `## Project`; `AGENTS.md` names the layout
and the entry point, and points at the manifest rather than duplicating commands.

### Caution

With a known stack the temptation is to grow this into a **project scaffolder** —
generating the monorepo, CI, Dockerfiles. That is a different product and it will eat
this one. The foundation generates the *process*, not the codebase.

## Scope ruling: monorepos only (2026-12-10)

User: the orchestration targets **monorepos** — `backend/`, `web/`, `mobile/`. For
single-package projects like `claude_auditor` (all Python), a multi-agent setup was not
needed at all.

This is a scoping asset, not a limitation. It should be written into the hierarchy file
as a **"when this does not apply"** section, because the failure mode of a process
framework is being applied to projects that don't need it — and then being blamed for
the overhead.

Proposed threshold: use the hierarchy when **≥ 2 deployables** share a contract, or when
a change in one package can break another. Otherwise a single agent plus a plan is
enough.

### Monorepo-specific consequences

**M1. The cross-package contract becomes the central artifact, not a peripheral one.**
`backend/` ↔ `web/` ↔ `mobile/` share an API shape. This is the number-one source of
"the functionality isn't what was intended", because each package can be individually
correct and jointly wrong. The architect must author the contract (OpenAPI, shared
types, or a schema) at design time, and "generated clients compile" is the check.

**M2. The monorepo-unique failure: "my package is green, the workspace is red."**
A per-package unit check passes while a consumer elsewhere breaks. So the integration
tier must run the *affected build graph* (turbo/nx filter), not just the package. Cards
optimise locally by construction; only the milestone boundary can see transitively.

**M3. A flash-tier mid cannot compute blast radius.** "If I change this DTO, what
breaks?" is graph reasoning across packages, and it is precisely the thing the mid model
is weakest at. Therefore the **card must carry the blast radius**: `touches:`,
`downstream:`, `contract:`. The architect computes it once at design time — which is
consistent with the division of labour, since the senior has the whole repo during
phase 1 and only a packet during a consult.

**M4. Shared package = write contention.** If two cards run concurrently and both touch
`packages/shared`, they conflict. Rule: **no two concurrent cards may touch the same
package.** Parallelism is across packages, never within one. Junior fan-out is likewise
scoped inside a package.

**M5. Mobile has no useful unit tier.** React Native means Metro, a simulator, a native
build — everything is integration-tier and slow. Consequence: mobile milestones get
smaller cards and should be sequenced *after* the contract is locked, so the slow loop
is not also chasing a moving API.

**M6. Three runtimes in one context.** Node, Python, and RN toolchains have different
idioms, lockfiles and test runners. A flash model will apply Node habits in a Python
package. The card must name the runtime explicitly, not leave it inferable from the path.

### Card shape, updated

`package:` (one), `touches:` (files/globs), `downstream:` (packages that may break),
`contract:` (which contract artifact constrains it), `check:` (tier + command),
plus the earlier goal/bindings/scope/escalate fields.

## Expo / shared-code frontends (2026-12-10)

Mobile is React Native via **Expo**, sharing code across frontends (multi-frontend
architecture, one codebase).

### Correction to M5

I earlier wrote that mobile has no useful unit tier. That is wrong for an Expo stack.
What is actually available without a device:

- `tsc --noEmit` — shape across the package, seconds.
- `jest-expo` — headless component tests.
- `expo-doctor` — SDK/dependency/config sanity; catches the classic version-mismatch
  class, which is a large share of real failures in this stack.
- `expo export` (per platform) — bundles without a simulator; catches import and
  resolution errors that typecheck cannot.

What genuinely remains device-only: native modules, permissions, deep links, push,
camera/gesture behaviour, real safe-area and keyboard behaviour.

### Better tier definition: by cost, not by kind

The earlier `unit` / `integration` split was category-based and doesn't survive this
stack cleanly. Replace it with a **time-and-services** definition:

- **fast** — ≤ ~60 s, no network, no database, no device. Runs after every step.
- **slow** — everything else. Runs at the milestone boundary, or on demand.

Time-based tiers are language-neutral and stay correct as stacks change. `expo export`
lands in `fast` if it's under budget and in `slow` otherwise — which is the right
behaviour without needing a rule about what "kind" of check it is.

### Shared code across frontends is a contract with a divergence failure mode

`Platform.select`, `.web.tsx` vs `.native.tsx`, and Metro's extension resolution mean
**"it typechecks" ≠ "it resolves on native."** A change to a shared package can break one
platform while the current package stays green. Therefore:

- `downstream:` on a card must list the **sibling platform**, not just the backend.
- The honest cross-platform check is a per-platform export, which belongs to the slow
  tier at the milestone boundary.

### Configuration drift deserves fast-tier checks

A large fraction of failures in this stack are dependency/SDK mismatches, not logic:
`expo-doctor`, frozen-lockfile install, and a clean `node_modules` resolution. These are
cheap, deterministic, and catch a class of failure that no amount of good code prevents.

### Open: backend language

Still unanswered whether the backend in these monorepos is Node/TS or Python. This
decides the contract mechanism (shared types package vs generated OpenAPI client), so it
is the last structural unknown. Working assumption until corrected: **Node/TS backend
with a shared types package**, Python treated as a declared variant.

## The check is a design-time judgement, not a framework feature (2026-12-10)

User: the language mix is already known before design thinking starts, so the architect
should recognise that for a given package — React Native being the obvious case — unit
tests cannot be the passing criterion. The framework therefore does not need to encode
language profiles at all.

Agreed, and it removes something rather than adding it:

- **Drop "profiles" as a schema concept.** Profiles become design-time priors: example
  rows the architect can start from, never a fixed enumeration the framework validates
  against. Language independence stops being a property to engineer and becomes a
  property that falls out.
- **What the framework requires is a property, not a format:** every package states its
  tier, its command, and **why that command is the right criterion for this package**.

### The justification column is the mechanism

An architect model will default to `npm test` for everything, because it is the most
available pattern — "should be smart enough" is a hope, and a pro-tier open model is
often but not reliably smart in exactly this way. So require the argument:

| package | tier | command | why this is the criterion |
|---|---|---|---|
| `api/` | fast | `tsc --noEmit && vitest run` | pure logic, no services needed |
| `mobile/` | slow @ milestone | `expo export --platform ios` + `tsc --noEmit` | behaviour needs a device; export proves it resolves and bundles |
| `web/` | fast | `tsc --noEmit && vitest run` | DOM-testable |
| `db/` | slow | `migrate up` from empty and from current | schema change is irreversible |

Two effects, both useful:

1. An empty or copy-pasted justification is visible at lock time. The owner reads ten
   lines and can see immediately that mobile is gated on something that doesn't test
   mobile — which is a cheap partial answer to S2 ("nothing verifies the plan").
2. It forces the architect to say out loud that a package's criterion is weaker than it
   looks, instead of letting a green check imply coverage that does not exist.

### Consequence for the framework's job

The framework's responsibility narrows to: **make the check table exist, be justified,
be hashed at lock time, and be executed by the harness.** That is language-agnostic by
construction, because it never mentions a language.

## Privileged operations — owner-only (2026-12-10)

User ruling: models must **not** be able to run DB migrations. They may write the SQL
files; the owner runs them, so the owner always holds control of the database.

Generalise rather than special-case "migrations". The real class is **privileged
operations** — irreversible or externally visible actions:

- apply a migration; deploy; rotate a secret; delete or backfill production data;
  publish a package; submit an app-store build; destructive git operations.

Rule: the model may **prepare** any of them (write the file, the script, the command, the
rollback plan); the owner **executes** them. A privileged operation is never part of a
`fast` check.

### The enforcement is credential absence, not instruction

"Models should not have permission" is only true if the credentials are not in their
environment. A shell-capable agent with a `DATABASE_URL` can run a migration no matter
what the file says. So the control is:

- no production credentials in the model's environment, ever;
- the owner applies migrations with their own credentials;
- if a disposable local database is provided, it is explicitly per-project and clearly
  disposable.

### Consequence: a third tier

The two-tier check model (fast / slow) is insufficient, because "apply the migration and
verify it works" cannot be automated without granting the very access that was refused.
So:

- **fast** — as before;
- **slow** — automated, but needs services/time;
- **manual** — the owner executes and records the result.

And the protocol needs a first-class *awaiting owner* state, because otherwise the
harness either waits forever or the mid declares the milestone done. A milestone whose
last step is privileged closes only when the owner's recorded result exists.

### Open sub-question

Does "manual" also cover a **disposable local** database? Argued in favour: migrations
are the worst thing to write blind, and the mid's feedback loop needs a DB somewhere.
Proposed split: local throwaway = automated (the mid may run it); any shared, persistent
or production database = owner-only.

## Access classes — generalised, applies to every model including the architect (2026-12-10)

User ruling: a generalised list of things no model may go near — keys, secrets, env
files — plus files they may write but never execute (SQL). Applies to the architect too.

The distinction that keeps this straight: **authority is delegated, secrecy is not.**
The architect is trusted with decisions, not with credentials. Trust is irrelevant here
anyway — a secret that enters a context is no longer secret: it is in the transcript, in
the session's memory, in any diff the model writes, and in whatever log captures it.

### Four classes

| Class | Contents | Agent may | Enforcement that actually exists |
|---|---|---|---|
| **A — out of reach** | `.env`, `*.pem`, `*.key`, `id_*`, cloud credential files, service-account JSON, registry tokens, keystores | nothing | the material is not in the working tree at all: secrets live in a vault/SSM/1Password, `.env` is generated locally and gitignored; read-deny rules as defence in depth |
| **B — write, never execute** | SQL migrations, deploy scripts, destructive shell, CI jobs that deploy | write the file | execution needs credentials the agent does not have; runners are owner-invoked with owner-supplied env |
| **C — read-only** | lockfiles, generated clients, vendored code, production config, infra definitions | read | write-scope deny rules |
| **D — read/write** | the card's own package source, its tests, its docs | read + write | write scope = `touches:` |

The affordance that makes A workable: the owner maintains `.env.example` with **names
only**. Without it "never read `.env`" gets violated within a day, because the agent
needs to know what variables exist.

### The trap in Class B

A migration must **not** be referenced by anything under `checks/`. If it is, the harness
executes it — the same violation one level removed, and worse, because it now happens
automatically. Class B files are invisible to the check runner by definition.

### The column that keeps these honest

Every access rule gets a third column: *what enforces it*. A rule whose enforcement cell
says "nothing" is a wish, and should be labelled as one rather than assumed to be a
control. Same discipline as the "why this is the criterion" column in the check table —
two tables, both with a column that makes self-deception visible.

## `.env.example` is the exception, and it needs classifications (2026-12-10)

User: the real `.env` is class A, but `.env.example` is **editable by models**, because a
model that introduces a new key must add it to the example. A sample file was supplied
(Expo app, `EXPO_PUBLIC_*` Firebase vars).

The split is right: **the names are a contract, the values are not.** Two consequences.

### 1. "Is this a secret?" cannot be inferred from the name

Their own file contains the counter-example in a comment — the Firebase web API key and
the Google client id are *public by design*, because they ship inside the client bundle;
the security lives in auth rules and authorisation, not in the key. Meanwhile a Stripe
secret key has a nearly identical name shape and is genuinely secret.

So a rule of "no keys in the repo" breaks every Expo app, and a rule of "it's public,
it's fine" leaks a service-account key. The classification has to be **declared per
variable**, not guessed. Cheapest place, and the smallest change to existing habit: a
comment marker beside each entry, e.g. `# class: public` or `# class: secret`, in the
same file the user already maintains.

### 2. Two cheap checks fall out of it

- **Placeholder check** — every variable marked `secret` must have a placeholder value
  (`your_*_here`, empty, or an allowlisted literal like `false`/`localhost`). Catches a
  model pasting a real credential into the example file it is allowed to write.
- **Coverage check** — every env var referenced by the package's code (`process.env.X`,
  `os.environ["X"]`) appears in `.env.example`, and every entry is classified. Catches
  the classic "works on my machine" break where a new key lands in code but not in the
  template.

Both are fast-tier, deterministic, and language-agnostic in spirit (one grep per
ecosystem).

### 3. Definition of done

Introducing an environment variable is three edits, not one: the code, the example file,
and the classification. A card that adds a key without touching `.env.example` is not
done — and the coverage check is what says so.

### 4. The deny list needs a carve-out, stated explicitly

`.env`, `.env.local`, `.env.*` are class A; `.env.example` is class D. Written as a
range, `.env*` would block the one file models are supposed to edit, which is exactly
the kind of over-broad rule that gets disabled wholesale.

## Classification must survive unrenameable, inherited names (2026-12-10)

Constraint: some variable names in the current project were created by the original
developer and **cannot be renamed**. New secret keys should carry an identifiable marker.

Two consequences.

**1. The mechanism cannot be a naming convention.** Renaming is off the table, so
detection must be additive metadata. A marker comment works; a `_SECRET` suffix does not,
because the inherited names lack it. Clean split going forward:

- **convention** (e.g. a `_SECRET` suffix on *new* keys) is for human ergonomics;
- **manifest** is what decides.

Proposed manifest, owner-level, no renaming required:

```yaml
# env.manifest.yaml
vars:
  EXPO_PUBLIC_FIREBASE_API_KEY: { class: public, note: "ships in the client bundle" }
  STRIPE_SECRET_KEY:            { class: secret }
```

**2. The classification is a security control sitting in a model-writable file.** This is
the self-grading problem again, one level up: a model that wants the placeholder check to
pass can simply reclassify a `secret` variable as `public`, and every check goes green.
Therefore the manifest is **owner-authored**: a model may *propose* a new entry, but may
not change an existing `class`. Ratification happens at milestone close (a diff to read),
or by hashing the manifest alongside the checks at lock time.

Rule of thumb: any file that a check reads, and the checked party can write, is a control
that has already been defeated.

### Public vars still have to be listed

They are exempt from the placeholder rule and never redacted, but they still appear — the
app does not build without them, and the coverage check needs to know their names. Two
sections in the file keeps the difference visible to a human without needing the manifest
open.

### Superseded — projects are greenfield (2026-12-10)

User: the projects shown are closed and will not be worked on with the orchestration.
So the unrenameable-name constraint does not apply going forward.

This deletes three pieces:

- the `env.manifest.yaml` sidecar,
- the ratification step at milestone close,
- the carve-out wording for inherited names.

Replaced by **fail-closed naming**, which needs no writable classification file at all:

- **Default class = secret.** Any variable not explicitly marked public is treated as
  secret: placeholder-only, never in the repo, deny-read for agents.
- **Public must be opted into and is visible in the name** — `EXPO_PUBLIC_*` already does
  this for Expo; backend services use a `PUBLIC_` prefix or `_PUBLIC` suffix.
- The check reads the *code* (which variables are referenced) and the *names*, and trusts
  no other file. Nothing model-writable is an input to the classification, so the
  self-grading hole closes without needing a protected file.

A model that forgets to mark a variable gets the safe answer. A model that wrongly marks
something public writes `PUBLIC` into the name, which is visible in a diff.

Fallback, documented not default: if a repo is ever inherited, the manifest + ratification
path is what you fall back to. Keep it written down; don't build it in.


## Skills: defaults + invocation declared in the hierarchy file (2026-12-11)

User: these projects should ship a few skills by default, and their invocation can be
declared in the hierarchy file too.

Mechanics in DSH (established in the `claude_auditor` notes): project skills live at
`<projectRoot>/.agents/skills/<name>/SKILL.md`; discovery is lazy — only `name` +
`description` ride in the prompt, the body loads on invocation. `projectRoot` is the
nearest ancestor with `.git`, hence "git init early".

### The four-way split

| Holds | Goes in | Why there |
|---|---|---|
| Always-true authority, roles, escalation, access classes | `AGENTS.md` | loads every turn; must be small and generic |
| Procedural knowledge needed *sometimes* | `.agents/skills/` | lazy-loaded; only the description costs context |
| Machine-decided gates | `checks/` | must be run by the harness, not by the model |
| Facts about the past (state, evidence, debt) | `docs/` | retrieved on demand, append-only |

Rule of thumb: **needed every turn → `AGENTS.md`; needed sometimes → skill; decided by a
machine → check; a record → `docs/`.**

### Invocation modes to declare per skill

- `auto` — the model may start it on its own.
- `owner-only` — only the owner invokes it (release, deploy, anything with side effects).
- `required-by-card` — a card lists `requires: [skill]` and the task is not done until the
  skill has been applied.

The third belongs on the card, not as a global rule, because it is per-task and therefore
checkable at close. A global "always load skill X" is a prompt, and prompts lose.

### Keep the default set small

Two costs, both real:

1. Every skill's name + description is in the prompt on every turn, so a default set of
   eight is a permanent context tax on work that needs none of them.
2. **Skills rot.** The user's own watch-list already names "KI register rot" as a risk;
   skills rot the same way and worse, because a stale skill is followed confidently. A
   skill describing a procedure that has since changed is more dangerous than no skill.

Therefore **three defaults, not eight**, each with an `owner` and a `last-verified` date,
and one line in the commit checklist asking whether they are still true.

Proposed three:

- `commit` — Conventional Commits + trailer, mirroring the existing §8 checklist.
  Mechanical, language-agnostic, used on every task.
- `env-var-add` — the three-edit rule (code + `.env.example` + placeholder) plus the
  fail-closed `PUBLIC` naming.
- `db-migration` — authoring only, never execution; includes the rollback requirement.

Stack-specific candidates, added per project rather than by default: `contract-sync`
(regenerate the client from OpenAPI/shared types), `browser-test` (they already have
`agent-browser`), `monorepo-nav`.

### One job per skill — overlaps are a routing failure, not just a budget one

User: no two skills may do the same job; that is wasted context.

Sharpen it: a skill's `description` is not documentation, it is an entry in a **routing
table**. Two skills with overlapping triggers do not merely cost tokens — they make the
model choose arbitrarily, and with an open mid-tier model the wrong choice is likely and
silent. Context waste is the smaller half of the problem.

Therefore:

- **Exactly one skill per job.**
- **Every description states a negative** — when *not* to use it. A description that only
  says what it does cannot be discriminated from its neighbour.
- **Compose, never restate.** If skill B needs skill A's rule, B names A; it does not
  repeat it. This is the same rule the user already applies to `docs/memory.md` ("this
  file never duplicates design rationale, only points"). Extend it to skills and the whole
  artifact set becomes consistent.
- Adding a skill adds one line to the commit checklist: compare its description against
  the existing ones for a collision.

### Correction: do not catalogue skills in `AGENTS.md`

My previous message suggested declaring the skill index in the hierarchy file. That is
wrong under this rule and under the mechanics: DSH already injects each skill's `name` +
`description` into the prompt. A catalogue in `AGENTS.md` restates them and **pays the
context cost twice** — exactly the duplication being objected to.

So `AGENTS.md` carries only the **policy and the exceptions**, never the enumeration:

- the default invocation mode;
- the named `owner-only` skills;
- the fact that cards may list `requires: [skill]`.

### Integrity rule: models write records, owners write rules

The mid may write `docs/memory.md` bug rows, KI entries and handoff updates — those are
**evidence**, and the person closest to the evidence should write it.

Skills and checks are **rules**. If the checked party can rewrite them, they are not
controls. The architect authors, the owner ratifies, the mid may only *propose* through
the escalation channel.

## Extraction over installation (2026-12-11)

User: do not bloat the context with whole skill packs; pull out only the parts needed, so
the rules stay current and the session never starts pre-bloated.

Agreed. Refinements below, because extraction has costs that are easy to miss.

### 1. Extraction is a fork, and forks need provenance

Once you lift three lines out of ponytail, you own them: upstream fixes do not reach you.
The trade is real and worth naming — you give up **upstream currency** and gain
**self-relevance**. For this architecture that is the right trade (a rule describing your
actual process beats a current rule describing someone else's), but it must be recorded:

- every extracted block carries `origin: <repo>@<version-or-commit>`;
- and a `last-verified` date, checked from the commit checklist.

"Always up to date" is the part to be careful about: extracted rules are current *with
your process*, and frozen *relative to upstream*. Both halves are true.

### 2. Extract to the smallest home that still loads when needed

The four-way split still governs. Do not funnel everything into `AGENTS.md` just because
the extracted text is short:

- needed every turn → `AGENTS.md` (a 3-line disposition costs a 3-line tax, fine);
- needed sometimes → a small skill (a 4-phase debugging procedure costs nothing until the
  day you're stuck);
- decided by a machine → `checks/`;
- historical → `docs/`.

### 3. Extract the guardrails with the rule

The most common extraction error: keeping the rule and dropping the caveat that makes it
safe. Ponytail's minimalism is explicitly bounded — "lazy, not negligent: trust-boundary
validation, data-loss handling, security and accessibility are never on the chopping
block", and risky logic leaves one small test behind. Lift the ladder without that
sentence and you have built an agent that deletes error handling.

Rule: **a constraint is part of the rule, not a footnote to it.**

### 4. Use the upstreams' own compact forms

Ponytail ships both `AGENTS.md` (compact, for agents that read a rules file) and
`skills/ponytail/SKILL.md` (full). Use the compact artefact as the extraction source
rather than re-summarising the full skill by hand — it is already the author's own answer
to "what must always be present".

### Extraction list (proposed)

| Source | Extract | Home |
|---|---|---|
| karpathy | "Think before coding" (assumptions explicit, surface tradeoffs, stop when confused) | `AGENTS.md` |
| karpathy | "Surgical changes" (touch only what the task needs; never improve adjacent code) | `AGENTS.md` |
| karpathy | "Simplicity first" | skipped — ponytail owns this slot |
| karpathy | "Goal-driven execution" | **adapted** — the card supplies the goal; the mid does not invent one |
| ponytail | the ladder + "lazy not negligent" + the closing "what I did not check" line | `AGENTS.md`, compact form, 3–5 lines |
| superpowers | `systematic-debugging` (4-phase root cause) | one skill |
| superpowers | `using-git-worktrees` | one skill, parallel cards |
| gstack | evidence-carrying close; destructive-command guard (98.1% measured) | check + harness rule, not a skill |
| gstack | Core-10 context bill (~2,180 tokens passive) | evidence, not code |

## Template created (2026-12-11)

Built under `template/` rather than at the repo root, deliberately: a root `AGENTS.md` in
*this* folder would load every session and start applying the hierarchy to the
brainstorming itself.

```
template/
├── AGENTS.md              the contract — roles, authority, phases, escalation,
│                          checks, access classes, skills policy, session protocol,
│                          non-negotiables, ## Project, map
├── docs/
│   ├── design-notes.md    D# ledger (directive + rationale), questions, session log
│   ├── plan.md            done-when, scope in/out, milestones, risks, assumptions
│   ├── cards/M1.1.md      one fully filled card — the conveyor item
│   ├── memory.md          §0 handoff + fingerprint, status, bug log with Guard
│   └── known-issues.md    KI register, seeded with four real limitations
├── checks/README.md       the acceptance contract, tiers, manifest, and why
│                          migrations may never be referenced here
└── .agents/skills/README.md  policy, provenance, extraction rules, three candidates
```

Deliberately absent: `run-all` and `manifest.yaml` are described, not implemented; the two
extracted skills are not vendored; nothing is hashed because nothing is locked.

Seeded `known-issues.md` with the architecture's own limitations (KI-1 mobile has no fast
behaviour check, KI-2 nothing verifies the plan, KI-3 pre-code check churn, KI-4 enforcement
partly manual) — the register demonstrates itself by holding its author's shortcomings.

## README as an adoption guide (2026-12-11)

`README.md` rewritten to be usable by someone other than the author: gate → copy → declare
→ assign roles → design → write checks → lock → build → milestone close, then maintenance
and failure modes.

Two things that emerged while writing it, and belong in the record:

**1. Roles are boundaries, not models.** The thing that must be separated is the *session
and the authorship*, not the model. A single model can fill all four roles through separate
sessions — planner writes decisions/cards/checks in a session that writes no code; builder
works a card in a fresh session that never saw the design reasoning; reviewer reads a diff
it did not write; owner runs anything irreversible. What must never happen is one session
both authoring and satisfying the same check. That single rule carries most of the value;
model tiers are a cost optimisation layered on top. This makes the contract adoptable by
people who do not have four models, which was the point of writing for others.

**2. A check must be made to fail before it is trusted.** Three tests before locking:
break the code and watch it go red; confirm it fails with nothing to check (Go's `go test`
exits 0 with no test files, and any `test` script that echoes does too); and make its
justification name what it does not prove. A check never seen failing is not a check.

## Bootstrap script — built (2026-12-11)

User asked whether a runnable script that creates the default files in a project would be
useful. Yes, with three constraints that keep it from becoming the scaffolder we ruled out.

**Why it earns its place:** `cp -R template/. .` is unsafe in a real repo — it silently
overwrites an existing `docs/` — and it cannot know that the target is a monorepo or which
package manager is in use. A script can refuse, detect, and report.

### Contract of the script

Does:

1. Refuse if the target root already has `AGENTS.md` (unless `--force`), and never overwrite
   an existing file — report each skip.
2. Copy the skeleton: `AGENTS.md`, `docs/`, `checks/`, `.agents/skills/`.
3. Detect packages (`package.json`, `pyproject.toml`, `go.mod`, `app.json`) and the package
   manager from the lockfile, and **propose** the `## Project` block.
4. Write a first `checks/manifest.yaml` whose entries are each marked as heuristic.
5. Warn on three cheap, high-value checks: target is not a git repo (DSH resolves project
   root by nearest `.git`, so skills land in the wrong place); `.env` exists but is not
   gitignored; `.env.example` is missing.
6. Print the short list of things a human must now fill or verify.

Does **not**: run checks, hash anything, `git init`, install dependencies, or create any
application code.

### The danger: auto-detected truth beats an empty slot at looking correct

A detected value is more dangerous than a blank one. A blank `runtime:` forces a decision; a
guessed `runtime: node` on an Expo package gets hashed and trusted, and the check table then
claims coverage it does not have. So every detected value carries a visible marker
(`# detected — verify`) and the script prints a count of them. The unfilled count is the
work remaining.

### Safety

- **Dry-run by default**; `--apply` to write. Writes into someone's repo are not a place for
  optimism.
- Versions: the script carries `hierarchy: h1` and writes `docs/.installed` recording what it
  installed, so a repo can later tell which skeleton it was bootstrapped from.
- The script is the only code in this repository, and it must stay small enough to audit in
  one sitting — it runs before the contract exists to protect anything.

### As built — `template/bin/init.sh`

User rulings that shaped it: no package folders (`backend/`, `web/`, `mobile/`) are ever
created; it targets an **empty repo at the start of a project**; and it must ask before
touching a directory that already has similar paths.

Consequences:

- **All detection was dropped.** Targeting an empty repo makes package detection moot, and
  that removed the whole "guessed value looks finished" hazard. The script now creates nine
  files and prints the human to-do list.
- **One consent gate.** If `AGENTS.md`, `docs/`, `checks/` or `.agents/` already exist: list
  them, then prompt (TTY only), or refuse with exit 1 (no TTY), or proceed with `--force`.
  `--force` means "install alongside", never "overwrite" — existing files are reported and
  skipped.
- **Dry run is the default**; `--apply` writes.
- **`--self-test`** asserts four behaviours in temp directories: ten files created,
  a second run creates nothing, a populated directory without consent fails, and `--force`
  installs while leaving existing docs intact.

The self-test earned its place immediately: it was green while testing the wrong thing. The
idempotency case re-ran without consent, so it died at the consent gate and `grep` found no
`create` line — passing for the wrong reason. That is exactly the "make the check fail
before you trust it" rule, applied to the bootstrap's own check, and it took one run to
catch.

## README rewritten for a public audience (2026-12-11)

Goal: someone who has never met this project, including a "vibe coder", should understand
what it does, why, and whether it applies to them — in the first two screens.

Editorial decisions that carry the most weight:

1. **The headline is one rule, not an architecture.** "The model that writes the code never
   gets to say it's finished." Roles, cards, escalation and memory are all presented as
   consequences of that rule. If a reader retains one sentence, it should be that one.
2. **The README tells most people not to use it.** The gate (§0 of the contract) is
   promoted to the front page, with a "10% that still helps" fallback for single-app
   projects: a `SPEC.md`, one check command, and a fresh session for review. A repo that
   only says "use me" is not trustworthy; one that hands you the free version first is.
3. **"Do I need four models?" is answered explicitly** — no, the boundary is the session,
   not the model. This was the biggest silent objection to adoption.
4. **Limitations are on the front page**, not buried, and point at `KI-1…KI-4`.
5. Length is unconstrained here (~250 lines) because a README is read once. The per-turn
   budget applies only to `AGENTS.md`.

License: **MIT**, added 2026-12-11 as `LICENSE` (copyright Navit Choudhary, 2026). Matches
the provenance — everything borrowed here is MIT. Change the holder or year if this ships
under a company name.

## `--tool` and capability recommendations (2026-12-11)

User asked whether `init.sh` should let the user pick their tool (Claude, DSH, Cursor,
Antigravity) and then pick a model per role, with recommendations but free will.

Split the question, answered differently:

**Tool: yes, as a pointer, not a wizard.** `--tool claude|cursor|dsh|codex|antigravity|other`
writes a three-line pointer file for the two tools that need one (`CLAUDE.md`,
`.cursor/rules/sfo.mdc`); the rest read `AGENTS.md` natively. The contract is unchanged — only
where it has to be announced changes. Written as real files under `template/pointers/` so
they are inspectable before running, and skipped when they already exist like everything
else.

**Model picker: no.** A model id is the one value in this repo that cannot be verified from
here, and a baked-in default is a plausible wrong value that then gets hashed — exactly the
failure that justified dropping package detection. Instead:

- `init.sh` writes no model names at all;
- `AGENTS.md` §1 now carries `<strongest reasoning>` / `<cheap and obedient>` /
  `<fastest>` placeholders, plus a short recommendation per role **by capability** rather
  than by product, since capability wording survives version churn and product names do not;
- an unfilled slot is treated as "a decision not yet made", which is visible, unlike a
  guessed default.

Self-test grew from 4 to 8 checks: default writes no pointer, `claude` writes `CLAUDE.md`,
`cursor` writes the rule file, `dsh` writes neither, plus a rejection test for an unknown
`--tool` value. Also added **KI-5**: skill discovery directories differ per host, so a
canonical `.agents/skills/` may be invisible to a host that reads `.claude/skills/`.

## Discarded ideas

_(none yet)_
