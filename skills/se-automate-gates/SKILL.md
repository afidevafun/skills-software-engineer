---
name: se-automate-gates
description: Put the quality gates in CI so no change skips them. Use when setting up a pipeline, adding a check, or when a gate only runs on someone's laptop.
---

# Automate the gates

CI is the enforcement mechanism for every other skill in this repository. A rule that lives in a document is a wish. A rule that fails a pipeline is a rule.

Two principles decide the design:

- **Shift left.** A defect caught by lint costs minutes. The same defect in production costs hours. Static checks before tests, tests before staging, staging before production.
- **Faster is safer.** Small batches and frequent releases reduce risk. Three changes in a deploy are easier to diagnose than thirty, and frequent releases build confidence in the release process itself.

## Use when

- Setting up a project's pipeline.
- Adding or changing an automated check.
- A gate exists but only runs locally.
- A CI failure needs triage.

## The pipeline

Every change passes these before merge, in this order, stopping at the first failure:

```
install (frozen lockfile, scripts blocked)
  → bar guard
  → type check
  → lint and format check
  → unit tests
  → integration tests
  → build
  → accessibility and bundle budgets
  → security scan
  → deploy to a preview
  → end-to-end smoke against the preview
```

Each stage is the same command a person runs locally, not a different one written for CI. A stage that only exists in CI is a stage nobody can reproduce.

**No stage is skipped.** A failing lint gets fixed, not disabled. A failing test gets fixed, not skipped. `CONSTRAINTS.md` says which stages block a merge; this skill puts them in the pipeline.

## Rules

- The lockfile is frozen and dependency install scripts are blocked, per `se-harden-security`.
- Credentials come from the secrets manager, never from the workflow file. CI gets its own credentials, never production ones.
- Caches are keyed on the lockfile, so a cache never hides a dependency change.
- The pipeline runs on every pull request and every push to the default branch.
- Failures block merge through branch protection: required checks, at least one approval, no force-push to the default branch.
- The test suite finishes in under ten minutes. Past that, fix it in this order: cache dependencies, split independent jobs to run in parallel, shard the slow suite, move slow end-to-end tests to a post-merge job.
- A flaky test is fixed or deleted with a reason. Re-running until green teaches everyone that red means nothing.
- Production deploys go through staging or a preview, and there is a rollback path before the first deploy.

## Feeding failures back

The value of CI with an agent is the loop. A failure should carry enough to act on without a human reading the log:

```
CI fails
  → read the failing stage name and the first error
  → reproduce locally with the same command
  → fix the cause, not the symptom
  → push, and confirm the same stage now passes
```

A lint failure is usually auto-fixable: run the project's fix command, review the diff, commit it. A type failure is a real change. A test failure is `se-debug-to-root-cause`.

Never respond to a red pipeline by weakening it. If a check is genuinely wrong, fix the check in its own change, with a reason, and say so.

## Deployment

**Preview per change.** Every pull request gets a preview deployment, so review happens against something running. `se-test-in-browser` and the accessibility audit use that URL.

**Feature flags** separate deploy from release. Merge incomplete work behind a flag that is off, enable it when ready, canary it, then remove the flag and its dead code. A flag with no removal date is debt: set the date when you create it.

**Staged rollout.** Default branch to a canary slice, then the rest, with the metric that decides it named in advance.

**Rollback** before the first deploy: the previous artifact is available, the database change is backward compatible, and the person on call knows the command. `se-ship-release` owns the release checklist; this skill owns the pipeline that makes the rollback possible.

## Maintenance

- **Dependency updates** come as individual changes, per the rules in `se-review-change`. A bulk bump that breaks the build names no cause.
- **A build owner.** Someone is responsible for keeping the pipeline green, and their job is to fix or revert, not to wait for whoever caused the break. Without this, red builds accumulate while everyone assumes someone else is on it.

## Exit criteria

- Every gate from `CONSTRAINTS.md` runs in CI.
- The pipeline runs on every pull request and every push to the default branch.
- Branch protection requires the pipeline and one approval, and blocks force-push.
- Install is frozen and install scripts are blocked.
- No credential appears in a workflow file.
- The suite finishes under ten minutes, or the pipeline carries a recorded plan to get there.
- A deliberately broken stage fails the pipeline, verified once by breaking it.
- A preview deployment exists for a change, and a rollback was performed once as a drill.
- `scripts/verify.sh` runs the same commands the pipeline does.

## Red flags

- No pipeline.
- A red pipeline that stays red.
- A test disabled to make the pipeline pass.
- A deploy straight to production with no staging step.
- No rollback path.
- A credential in the workflow file.
- A different command in CI than on a laptop.
- A pipeline nobody can reproduce locally.
- A flag older than its removal date.
- Re-running a flaky job until it goes green.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "CI is too slow" | Optimize it. A five-minute pipeline prevents hours of debugging. |
| "This change is trivial, skip CI" | Trivial changes break builds, and CI is fast for them anyway. |
| "The test is flaky, just re-run" | Flakiness hides real defects and trains people to ignore red. |
| "We will add CI later" | Projects without it accumulate broken states. |
| "Manual testing is enough" | It does not scale and it is not repeatable. |
| "The check is wrong, disable it" | Fix the check in its own change, with a reason. |
