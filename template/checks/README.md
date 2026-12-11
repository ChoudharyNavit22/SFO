# `checks/` — acceptance, authored by the architect

This directory holds the only thing that can declare work finished. It is the one place a
model may **run** and may not **write**.

## Contract

1. **Authored by the architect**, at design time, from `docs/plan.md` and the ledger.
2. **Hashed at lock.** The verdict step compares the hash against the value recorded at
   lock; a mismatch is a *tamper event*, not a failure. The architect's version is restored
   and the owner is told.
3. **Run by the harness, not reported by the model.** A model's "it passes" is a claim.
   Only captured exit code and output count.
4. **Never executed from inside the mid's own turn as a completion signal** — the mid may
   run a check for its own feedback loop, and should, but the record comes from the
   harness.
5. **A migration is never referenced here.** If it were, the runner would execute it, which
   is the privileged operation the whole access model forbids.

## Tiers

| Tier | Budget | Runs | Contents |
|---|---|---|---|
| `fast` | under ~60 s | after every step | typecheck, unit tests, lint — no network, no database, no device |
| `slow` | minutes | milestone boundary | builds, bundles, integration, contract gate |
| `manual` | — | owner, recorded | privileged operations: apply a migration, deploy |

## Layout

```
checks/
├── run-all            # the language-neutral entry point
├── manifest.yaml      # package -> commands; authoritative
└── README.md
```

`run-all` is the only file that knows about toolchains, and it should be thin: read the
manifest, run what it says, return the worst exit code.

```yaml
# manifest.yaml
packages:
  backend:
    fast: [npm run typecheck, npm run test]
    slow: [npm run build]
  mobile:
    fast: [npx tsc --noEmit]
    slow: [npx expo export --platform ios]
  db:
    manual: ["migrate up from empty", "migrate up from current"]
```

```bash
./checks/run-all --tier fast
./checks/run-all --tier fast --package backend
./checks/run-all --tier slow
```

## The column that keeps this honest

Every entry in `AGENTS.md` §5 carries a justification saying what the check proves **and
what it does not**. A check that proves nothing but is called `test` is worse than no
check, because it buys false confidence. `KI-1` is the standing example.
