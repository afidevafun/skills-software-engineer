---
name: se-ship-release
description: Take a change to production with a rollback and a way to see it worked. Use before any deploy, any first release of a feature, and any migration that carries risk.
---

# Ship a release

Deploying is the easy half. This skill makes a deploy reversible, observable and incremental, and decides in advance what would make you stop.

## Use when

- A feature goes to production for the first time.
- A significant change reaches users.
- Data or infrastructure moves.
- A beta or early access opens.
- Any deploy with risk, which is all of them.

## Before: the checklist

**Code**

- The suite, the build, the type check and lint all pass.
- The change was reviewed and approved, per `se-review-change`.
- No `TODO` that should be resolved before launch, no debug logging, no commented-out code.
- Error handling covers the failure modes the feature actually has.

**Security**

- No secret in code or history.
- The package manager's audit shows nothing reachable at critical or high.
- Every user-facing endpoint validates its input.
- Authentication and authorization are checked on every protected path.
- Security headers, rate limiting on auth endpoints, and an explicit CORS origin list.

**Performance**

- The metrics that matter are within their thresholds, measured with `se-optimize-performance`.
- No N+1 query on a critical path.
- Bundle within budget.

**Accessibility**

- Keyboard navigation works everywhere.
- The accessibility audit reports no critical or serious violation.
- Contrast meets 4.5:1 for body text.
- Error messages are associated with their fields.

**Infrastructure**

- Environment variables set in production.
- Migrations applied, or ready and reversible, per `se-deprecate-and-migrate`.
- Health check exists and answers.
- Logging and error reporting configured, per `se-instrument-service`.

**Documentation**

- The change description, the changelog and the ADR exist where they apply.
- Setup instructions updated if anything about setup changed.

## Feature flags

Deploy and release are separate events. Ship behind a flag that is off, then enable it.

```
1. Deploy with the flag off. Code is in production, inactive.
2. Enable for the team.
3. Canary a small share.
4. Full rollout.
5. Remove the flag and its dead code.
```

Every flag has an owner and an expiry date, and is removed within about two weeks of full rollout. Do not nest flags, the combinations multiply. Both states are tested in CI.

## Staged rollout

```
staging → canary (1 to 5%) → partial (25 to 50%) → full
```

Decide the thresholds before the deploy, not during it.

| Metric | Advance | Hold and investigate | Roll back |
|---|---|---|---|
| Error rate | within 10% of baseline | 10 to 100% above | over 2x baseline |
| p95 latency | within 20% of baseline | 20 to 50% above | over 50% above |
| Client errors | no new type | new type under 0.1% of sessions | new type over 0.1% |
| Business metric | neutral or better | down under 5% | down over 5% |

An error budget, the share of requests the objective allows to fail, is the objective gate. Above 20% remaining, ship and watch. Below it, ship only fixes. Exhausted, stop feature work until it recovers. A canary burning budget faster than baseline is a hold, even when each individual threshold is green.

## The first hour

```
1. Health check returns 200.
2. Error rate matches the baseline.
3. Latency matches the baseline.
4. The critical user path works, driven in the real environment.
5. Logs are flowing, with correlation ids.
6. No new alert firing.
```

Someone is watching during this hour. Not "the dashboard exists": a person, named, for the window.

## Rollback

Before the deploy, write it down:

```
## Rollback plan: <release>

Trigger:      <the threshold from the table above>
Command:      <exact command, or the revert>
Time:         <how long it takes, measured once>
Data:         <what happens to writes made after the deploy>
Verification: <how you confirm the rollback worked>
```

A rollback that takes longer than the incident it prevents is not a plan. Rehearse it once before you need it.

Rolling back is responsible engineering. Shipping a broken feature and leaving it is the failure.

## Exit criteria

- Every checklist section is green, or has a recorded exception with an owner.
- The flag exists, is off, and has an owner and an expiry.
- The rollout thresholds are written down before the deploy.
- The rollback plan exists, with a command and a measured time.
- The dashboards and alerts for this feature exist and have fired once in staging.
- After the deploy: the six first-hour checks passed, and the result is recorded.
- `scripts/verify.sh` exited zero on the commit that shipped.

## Red flags

- A deploy with no rollback plan.
- No monitoring, so users become the alert.
- Everything at once, no staging.
- A flag with no owner or expiry.
- Nobody watching for the first hour.
- Production config set by memory.
- Shipping on a Friday afternoon with nobody around.
- An exhausted error budget while feature work continues.
- A rollback plan nobody has ever run.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "It works in staging" | Production has different data, traffic and edges. Watch it. |
| "We do not need a flag for this" | Every change benefits from a kill switch. |
| "Monitoring is overhead" | Without it you learn about problems from complaints. |
| "We will add monitoring later" | You cannot debug what you cannot see. Add it before. |
| "Rolling back is admitting failure" | Shipping a broken feature is the failure. |
| "The error rate looks fine" | Check the burn rate. Budget leaving faster than baseline is a hold. |
