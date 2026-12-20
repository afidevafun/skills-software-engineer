---
name: se-deprecate-and-migrate
description: Remove an old system without breaking its users, and change a live schema without downtime. Use when replacing, sunsetting or consolidating something, or when renaming or dropping a column.
---

# Deprecate and migrate

Code is a liability. Every line carries tests, docs, patches, dependency updates and the cost of the next person reading it. Most teams are good at building and poor at removing, and the gap is where the maintenance bill comes from.

## Use when

- Replacing a system, an API or a library.
- Sunsetting a feature nobody needs.
- Consolidating two implementations of one thing.
- Removing dead code that nobody owns and everybody depends on.
- Planning the lifecycle of something new, which is when removal gets cheap.
- Changing a live database schema.

## Decide first

1. Does this still provide unique value?
2. What depends on it, measured rather than assumed?
3. What does maintaining it cost over two years, against the cost of migrating?
4. Is there a replacement that covers the critical cases and runs in production?

A deprecation with no working replacement is an outage with a notice.

## Advisory or compulsory

| Type | When | Mechanism |
|---|---|---|
| Advisory | Migration is optional, the old system is stable | Warnings, docs, nudges, the consumer's own timeline |
| Compulsory | Security risk, blocked progress, unsustainable cost | A hard date, plus migration tooling and support |

Default to advisory. Compulsory means you owe the tooling, the documentation and the support: a deadline on its own is not a plan.

## The migration

**1. Build the replacement.** Covers the critical use cases, documented, running in production.

**2. Announce and document.** A notice with the reason, the replacement, the deadline if any, and the exact steps.

**3. Migrate one consumer at a time.** For each: find every touchpoint, change it, verify it, watch the old system's usage drop.

**The churn rule.** If you own the thing being deprecated, you own migrating its users, or you provide a compatible update that needs no migration. Announcing and leaving is not deprecation.

**4. Remove.** Only after zero active usage, verified by metrics or logs, not by a search. Then delete the code, the tests, the docs, the config and the notice.

## Patterns

**Strangler.** Run old and new side by side, route traffic gradually, remove the old one at zero.

**Adapter.** Keep the old interface, put the new implementation behind it, migrate consumers at leisure.

**Feature flag.** Switch consumers one at a time, per the flag rules in `se-ship-release`.

## Schema migrations: expand, contract

A schema change is the riskiest migration, because data is the one thing a revert does not fix. The failure comes from coupling the schema change to the code change: rename a column in the release that starts using the new name, and during the rollout old and new code run together, and one of them queries a column that does not exist.

Never change a column in place. Move in additive phases, so old and new code are both valid at every step.

```
EXPAND → MIGRATE → CONTRACT
```

Renaming `name` to `full_name`:

1. **Expand.** Add `full_name`, nullable. Deploy. Old code ignores it.
2. **Dual write.** Write both columns on every insert and update. Deploy.
3. **Backfill.** Copy `name` into `full_name` for existing rows, in throttled batches.
4. **Switch reads.** Read `full_name`, keep writing both. Deploy, and let it bake.
5. **Contract.** Stop writing `name`, then drop it in a separate, later deploy.

Each step is deployable and reversible. If step 4 misbehaves, roll the code back and `full_name` is still being written. Each step is a thin slice, per `se-implement-in-slices`.

Rules:

- Additive first, destructive last and alone.
- Every migration has a tested down path, run before merge. A migration you cannot reverse is a deploy you cannot roll back.
- Backfill in batches, off the hot path. One `UPDATE` across millions of rows locks the table.
- Build large indexes without blocking writes, for example `CREATE INDEX CONCURRENTLY` on Postgres.
- Decouple a risky cutover with a flag.

## Zombie code

Code nobody owns and everybody depends on. Signs: no commits in six months with active consumers, no maintainer, failing tests nobody fixes, vulnerable dependencies nobody updates, docs pointing at systems that no longer exist.

It gets an owner and real maintenance, or a deprecation with a migration plan. Limbo is not a state to leave it in.

## Exit criteria

- The replacement is production-proven and covers the critical cases.
- A migration guide exists with concrete steps.
- Every active consumer is migrated, verified by metrics or logs rather than a search.
- The old code, tests, docs, config and notices are gone.
- No reference to the deprecated system remains: `grep -rn "<old name>"` is clean.
- For a schema change: additive phases, old and new code valid at every step, a tested down path, throttled backfill, and destructive steps in their own deploy.
- `scripts/verify.sh` exits zero.

## Red flags

- A deprecation with no replacement.
- A notice with no tooling and no docs.
- Advisory for years with no movement.
- A zombie system with consumers and no owner.
- New features added to a deprecated system.
- Removal without measuring usage.
- A schema change and the code that depends on it in one deploy.
- A column renamed in place.
- A migration merged with no tested down path.
- A backfill that locks the table.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "It still works, why remove it" | Unmaintained code accumulates security debt silently. |
| "Someone might need it later" | Then rebuild it. Keeping it costs more than rebuilding. |
| "The migration is too expensive" | Compare it with two or three years of maintenance. |
| "We will deprecate after the new system lands" | By then there are new priorities. Plan removal at design time. |
| "Users will migrate on their own" | They will not. Tooling, docs, or do it yourself. |
| "We can maintain both" | Two systems is double the tests, docs and onboarding. |
| "Just rename the column, it is one line" | During the rollout one of the two code versions queries a column that is gone. |
| "I will write the rollback if I need it" | Then you cannot reverse the deploy. |
