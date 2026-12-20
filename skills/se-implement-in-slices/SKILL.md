---
name: se-implement-in-slices
description: Build a change in thin slices, each one verified before the next. Use when a feature touches more than one file, or when a unit is large enough to hide its own bugs.
---

# Implement in slices

One slice at a time: build it, prove it, commit it, then take the next. Every slice leaves the repository working. This is the discipline that keeps a large change from becoming one unreadable diff.

## Use when

- A change touches more than one file.
- A feature is being built from a plan with several units.
- You are about to write more than about 100 lines before running anything.
- A refactor spans several modules.

## Do not use when

- The change is one file and one function, and `se-test-first` already covers the whole of it.

## The slice cycle

1. **Write the failing check** for this slice, following `se-test-first`.
2. **Implement** the smallest complete piece that makes it pass.
3. **Verify**: the slice's check, then the suite, the build and the type check.
4. **Commit** one slice, one message, following `se-commit-and-branch`.
5. **Next slice.** Carry the state forward. Do not restart.

If a slice cannot be verified on its own, it is not a slice. Merge it with the slice it needs, or split it differently.

## Slicing strategies

**Vertical, by default.** One complete path through the stack.

| Slice | Good |
|---|---|
| 1 | A user can create a task: table, endpoint, form, one path |
| 2 | A user can complete a task |
| 3 | A user can filter the list |

Not this: slice 1 the whole schema, slice 2 the whole API, slice 3 the whole UI. That order produces three slices that cannot be verified until all three land.

**Contract first**, when two sides build in parallel: slice 0 is the types or the OpenAPI document, and both sides build against it.

**Risk first**, when a slice could invalidate the design: prove the risky piece before investing in the rest. If the risky slice fails, it fails after one slice instead of five.

## Rules

**Simplicity before cleverness.** Before writing, ask what the simplest thing that works is. After writing, check:

- Can this be done in fewer lines?
- Is this abstraction earning its complexity?
- Would a senior engineer ask why you did not just do the obvious thing?
- Is this built for a requirement that exists, or one imagined for later?

Three similar lines beat a premature abstraction. Write the naive, obviously correct version first. Optimize after tests prove correctness.

**Scope discipline.** Touch only what the unit requires. Do not clean up adjacent code, refactor imports in files you are only reading, remove comments you do not understand, modernize syntax you were not asked to touch, or add features that "seem useful".

Something worth improving outside the unit goes in a note, not in the diff:

```
NOTICED BUT NOT TOUCHING: src/legacy/date.ts duplicates the parser in src/lib/date.ts.
Worth removing, out of scope for this unit.
```

**One thing per slice.** A slice that adds a component, refactors an existing one and updates the build config is three slices.

**Keep it building.** After every slice the build passes and the existing suite is green. A repository left broken between slices blocks everyone else and loses you the ability to tell which slice broke what.

**Feature flags for incomplete work.** If a slice must merge before the feature is usable, put it behind a flag that is off by default. The flag is added in the same slice, not later.

**Safe defaults.** New behavior defaults to off, or to the conservative option. An accidental enable should be harmless.

**Rollback friendly.** Additive changes revert cleanly. Modifications stay small and focused. A migration ships with its rollback. Do not delete something and replace it in the same slice; separate the removal from the addition.

## Exit criteria per slice

- The slice's own check passes, and it failed before the change.
- The suite passes with the repository's own command.
- The build passes.
- The type check and lint pass, where the stack has them.
- `scripts/verify.sh` exits zero.
- The slice is committed alone, with a message that says what and why.
- `git status --short` is empty afterwards.

At the end of the plan:

- Every slice was verified and committed on its own.
- The feature works end to end as specified.
- `scripts/verify.sh` exits zero on the final commit.

## Red flags

- More than 100 lines written without running anything.
- Several unrelated changes in one slice.
- "Let me just quickly add this too".
- The build or the suite red between slices.
- Large uncommitted changes piling up.
- An abstraction built before the third use case.
- Files outside the unit touched "while I was here".
- A new utility file created for a one-time operation.
- The same command run twice with no change in between and called extra confidence.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I will test it all at the end" | A bug in slice 1 makes slices 2 to 5 wrong. |
| "Doing it all at once is faster" | It feels faster until 500 changed lines hide the cause. |
| "These changes are too small to commit separately" | Small commits are free. Large commits hide bugs and make reverts painful. |
| "I will add the flag later" | If the feature is not complete, it is not user-visible. Add the flag now. |
| "This refactor is small enough to include" | Mixed refactor and feature makes both harder to review and to revert. |
| "Let me run the build again to be sure" | After a clean run, repeating it adds nothing unless the code changed. |
