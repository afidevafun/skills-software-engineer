---
name: se-test-first
description: Write the failing check first, then the code that passes it. Use for any new behavior, any bug fix and any change to existing logic, including when the request never mentions tests.
---

# Test first

Every behavior change starts as a check that fails. The check states what the code must do. The code exists to make it pass. Nothing counts as done because it looks right.

This is the base rule of the repository. Every other skill here orders its work around it: the check comes before the change, and a unit is finished only when the check that was failing now passes.

## Use when

- Adding logic, a branch, a validation, an endpoint, a component behavior.
- Fixing a bug.
- Changing behavior that already has tests.
- Adding a case to existing code.

## Do not use when

- The change cannot change behavior: formatting, a comment, a config value that no test can observe, a dependency bump the suite already covers. The suite is still the proof, and `scripts/verify.sh` still runs.

## Step 0: Find out how this repository tests

The loop is universal. The commands are not. Before the first test, answer these from the repository, not from habit:

- **Build system.** `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `Gemfile`, `pom.xml`, `build.gradle`, `Makefile`.
- **Wrappers.** Prefer the checked-in one: `./gradlew`, `./mvnw`, `make test`, `pnpm test`, a script under `scripts/`.
- **Runner and config.** Which framework, which config file, how to run one file, how to run one test by name.
- **Conventions.** Where tests live, how files are named, what the neighbouring tests import.
- **Documented commands.** README, CONTRIBUTING and CI workflows show the command that actually gates merges.

Never assume `npm test`. A Gradle, Cargo or pytest repository has its own equivalent, and a guessed command produces a run you cannot trust.

Record the three commands you will use for the rest of the work: the single-test command, the suite command, and the type check or lint command. They become the exit criteria of this skill and of every unit that follows.

## Step 1: RED, write the failing check

Write the smallest test that expresses the behavior you are about to build. It must fail, and it must fail for the reason you expect.

```
RED      write one test that states the behavior
         run it
         it fails, and the failure message names the missing behavior
```

Rules for the RED step:

- One behavior per test. If the name needs "and", split it.
- The test encodes intent, not the current implementation.
- Run it before writing production code. A test that passes on the first run proves nothing: either the behavior already exists or the test is not reaching the code.
- If it fails for the wrong reason (a syntax error, a missing import, a broken fixture), fix the test until the failure is the one you expected.

## Step 2: GREEN, the smallest change that passes

Write the minimum production change that makes the check pass. Not the general solution, not the version that handles the next three cases. The next case gets its own test.

- Keep the rest of the suite green. A green new test with a broken neighbour is not green.
- If the minimal change is ugly, leave it ugly. Cleanup is step 3 and it happens with the suite green.
- A type is part of the change. When the work involves types, the failing test comes first, then the type that makes the intended shape possible, then the implementation. `se-apply-typescript-discipline` governs what the type must look like, not when it is written.

## Step 3: REFACTOR, with the suite green

Now change the shape without changing behavior: extract, rename, remove duplication, simplify. Run the suite after each move.

If a refactor makes a test fail, the refactor changed behavior. Revert it and take a smaller step.

## The bug loop

A bug report is a missing test, not a repair job.

1. Write a test that reproduces the reported behavior. Run it. It must fail.
2. If it does not fail, the report is wrong, the reproduction is wrong, or the bug lives somewhere else. Find out which before touching production code.
3. Fix the cause. `se-debug-to-root-cause` owns finding it.
4. Rerun the reproduction. It passes.
5. Run the suite. Nothing else broke.

A bug fixed without a failing reproduction is a bug that comes back. The reproduction test is the only durable part of the fix.

## Test sizes

Spend effort where tests are cheap and fast.

| Size | Resources | Time | Examples |
|---|---|---|---|
| Small | One process, no network, no disk, no database | Milliseconds | Pure functions, parsers, reducers, transforms |
| Medium | Several processes, localhost only | Seconds | API tests against a test database, component tests |
| Large | Multiple machines or real services | Minutes | End-to-end flows, benchmarks, staging checks |

Most of the suite should be small. Large tests cover the few paths where the cost of a break is high.

Decision guide:

- Pure logic, no side effects: small test.
- Crosses a boundary (HTTP, database, filesystem): medium test.
- A critical user path that must work end to end: large test, and only that path.

## Writing tests that survive a refactor

**Assert on outcomes, not on calls.** A test that checks which internal methods ran breaks on every refactor, including correct ones. Assert the returned value, the written row, the rendered text, the emitted event.

**Prefer real code over doubles.** In order: the real implementation, then a fake (an in-memory version of the dependency), then a stub, then a mock that asserts calls. Mock only what you cannot run: a third party, a payment provider, a clock, a network you do not control. A suite built on mocks passes while production breaks.

For crash and rollback behavior, exercise the real boundary. An injected exception is not a killed process. A mocked transaction is not a rollback.

**DAMP beats DRY in tests.** Each test reads as a complete statement of one behavior. Duplicated setup that makes a test readable is fine. A shared helper that hides what the test asserts is not.

**Arrange, act, assert.** Setup, one action, the assertions that follow from it. Keep the three visually separate.

**One concept per test.** Three assertions on one behavior are fine. Three behaviors in one test are three tests.

**Name the behavior.** `it('rejects an expired card with 402 and no charge')`, not `it('works')`. The name is what a failing suite shows you at 2am.

## Anti-patterns

| Anti-pattern | Why it hurts | Instead |
|---|---|---|
| Asserting on internal calls | Breaks on every refactor | Assert the outcome |
| Order-dependent tests | Pass alone, fail together | Each test sets up its own state |
| Timing-dependent assertions | Flakes erode trust in the suite | Fake the clock, wait on a condition |
| Snapshot sprawl | Nobody reviews a 2000-line snapshot | Snapshot small output, review every change |
| Testing the framework | Wastes a run on someone else's bug | Test your code |
| A test that mirrors the implementation | Two copies of the same mistake | State the behavior in domain words |
| Skipping or `.only` left behind | A suite that lies about coverage | The exit criteria check for it |

## When a unit test is impractical

Some behaviors have no cheap unit test: a browser-only path, a migration against real data, a third-party callback. That does not remove the requirement to fail first. It changes the check.

Use the closest executable check you can run before the change: a script, a request against a local server, a browser automation step, a log assertion, a diff of real output. Run it before the fix and watch it fail.

Two things stay true in every case: the check runs before the change, and its output is captured. "I could not test it" is not an exit. "No unit test is practical, so the failing check is this command, here is its output before the change" is.

Prefer no test over a bad test. A bad test asserts mocks, encodes implementation detail, depends on timing, needs heavy infrastructure for a small fix, or will be deleted as soon as it goes green.

## Exit criteria

Run these. Paste the output where the work is reported.

- `git status --short` shows the new test file and the change, nothing else unrelated.
- The single-test command on the new test: fails on the parent commit, passes on this one. Show both runs.
- The full suite command: exits zero.
- The type check and lint commands named in step 0: exit zero.
- `grep -rn "\.only\|\.skip\|xit(\|xdescribe(" <test dir>` returns nothing new.
- `scripts/verify.sh` exits zero.

If `scripts/verify.sh` does not exist yet, run `se-build-verify-harness` before reporting done. A project without one has no shared finish line.

## Red flags

- Production code written before a failing test.
- A new test that passed the first time it ran.
- "Tests pass" with no command and no output in the report.
- A test that asserts a mock was called and nothing about the result.
- The default command guessed instead of read from the repository.
- The same suite run twice with no change in between and called extra confidence.
- A bug fix with no reproduction test and no explanation of why none was possible.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I will add tests once it works" | Tests written after the code test the code you wrote, not the behavior you needed. |
| "This is too simple to test" | Simple code grows. The test is the record of what it was supposed to do. |
| "Manual testing is enough" | Manual checks leave nothing behind for the next change. |
| "The test is hard to write here" | Then the design is hard to test. That is a design signal, not a reason to skip. |
| "I already know it passes" | Run it. A run you did not do is not evidence. |
| "Tests slow me down" | They slow this change and speed up every later one. |
