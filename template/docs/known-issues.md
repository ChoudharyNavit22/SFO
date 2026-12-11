# Known issues

Limitations that are **known, accepted for now, and scheduled**. Not the bug log — fixed
defects with their guards live in `docs/memory.md` §6.

These are gaps in coverage or capability that will produce misleading results if left
unaddressed. A green check does not imply these are absent.

**Rules**

1. Add an entry when the limitation is *understood*, not when a user reports it.
2. Never delete an entry. Mark it `closed` with the milestone that closed it.
3. Every entry names its **impact** (what a person sees that is wrong), its **cause** (so
   the fix is not guesswork), and its **planned** milestone.
4. Code that works around an issue cites the id: `(see KI-1)`.
5. Where a run measured the impact, record the numbers. An issue with evidence gets
   prioritised; an issue without it gets forgotten.

| ID | Found | Issue | Impact | Cause | Workaround today | Planned |
|---|---|---|---|---|---|---|
| KI-1 | — | `mobile/` has no behaviour check in the fast tier | A mobile change can be green while the screen is broken; only bundling is proven | Behaviour needs a device or simulator, which the fast tier forbids | Mobile cards are `slow` tier and close at the milestone boundary, where the owner runs one manual pass | M3 — evaluate a headless component-test harness; keep the manual pass either way |
| KI-2 | — | Nothing verifies the plan | An architect can produce a plausible design that is wrong; the mid builds it faithfully and every check passes | Checks verify code, not decisions; no gate reads the ledger | The owner reads the **directive column only** at lock — about five minutes — and rejects what cannot be obeyed | permanent mitigation; revisit only if designs get much larger |
| KI-3 | — | Checks written before the code churn on first contact | The first failure is a signature mismatch, not a wrong behaviour, and the mid may not fix the check | A check is authored against an imagined interface | The first card of each milestone is explicitly "reconcile skeleton with checks", where amendments are diffed and approved | M2 — record every amendment and see whether a pattern suggests a better check style |
| KI-4 | — | Enforcement is partly manual until the harness parses this contract | Checks are hashed and run by hand; "the mid may not edit a check" is a convention plus a diff review, not a wall | No parser for `AGENTS.md` yet; v1 is prose with fixed field names | Hash checks at lock; review the diff at milestone close | M4 — a manifest reader and a hash check in `run-all` |
| KI-5 | — | Skill discovery directories differ per tool | A skill written for `.agents/skills/` is invisible to a tool that only looks in `.claude/skills/`, and the mid silently proceeds without the procedure it was supposed to load | Each host reads its own directory; the contract names one canonical location and cannot enforce the others | Keep one copy under `.agents/skills/` and link or copy it per host; the pointer file written by `init.sh --tool` says so | revisit if a host gains a configurable skills root |
