---
name: se-encode-corrections
description: Turn a repeated correction into something the repository enforces. Use the second time the same mistake happens, and after any review comment that will recur.
---

# Encode corrections

A rule in a document is a wish. The second time the same mistake happens, the fix is not another line of guidance: it is a change to the repository so the mistake cannot be made again.

Assume every contributor is an agent that sees only the files it opened, copies the nearest example, and takes the shortest path that compiles. Design the repository so that a change which looks right from one file is right for the whole repository.

## Use when

- The same mistake has happened twice.
- A review comment would apply to code that has not been written yet.
- An instruction file has rules nobody enforces.
- A new contributor (human or agent) repeats something the docs already say.

## Step 1: Find the classes

Read recent commits, reverts, review comments, the instruction file, and any comment that explains a workaround. Group the mistakes into classes.

A class counts once it has happened twice. One occurrence is an incident. Two is a pattern, and patterns are what the repository should stop.

## Step 2: Fix each class at the highest level that works

In this order. Stop at the first level that makes the mistake impossible.

**1. Architecture.** Give each piece of state one owner. Give each task one supported way. Hide internals so the wrong import fails to resolve. Replace hand-synced lists with one source of truth. Delete the old way and the dead code an agent would copy. Most repeated mistakes are a repository that offers two ways to do the same thing.

**2. Types.** Make the bad state impossible to write, following `se-apply-typescript-discipline`. If bad code still compiles, this level did not work.

**3. A lint or CI check whose error names the fix.** Not "unexpected pattern": name the file, the type, or the function to use instead. If the pattern is already common, fail only when a change adds more, so the check lands without a cleanup first.

**4. A test.** Fix or delete any test that passes while the behavior it checks is broken, or that fails when only internals change. A test that never fails is documentation with a green tick.

**5. A document or an agent rule.** Last, and only for judgement calls, because nothing fails when it is skipped. If a rule in `AGENTS.md` has no enforcement behind it and its mistake recurs, that is the signal to climb back up this list.

## Step 3: Prove each check catches the real mistake

For every new check, run it against a real past mistake and confirm it fails. Then run it against a clean control and confirm it passes. Then run the same command in CI, not a different one.

An exception goes on the offending line, with a reason, an expiry date, and a named person who approved it.

## Step 4: Fix the most frequent classes now

One commit per class. Each commit contains the check and the fix that makes the existing code pass it.

## Step 5: Keep the rule table

Keep a table in `AGENTS.md` pairing each rule with what enforces it:

| Rule | Enforced by |
|---|---|
| No component imports from another feature | `depcruise` boundary rule |
| Every external input parsed once | `parseAtBoundary` in `src/lib/parse.ts`, plus the lint rule |
| No unhandled promise in a route | `no-floating-promises` lint |

When a correction arrives, fix the mistake and add the rule. If the rule was already there and nothing enforces it, that is a repeat, so climb the ladder in the same change. Drop a rule once its mistake cannot happen.

## Reporting

For each class: the evidence, the level chosen, and why a higher level did not work.

```
Class: a new endpoint validates its body inline instead of parsing at the boundary.
Evidence: 3 review comments in the last 5 changes, all different authors.
Level: types. The handler type now takes a parsed input, so an unparsed body does not compile.
Higher level: architecture was considered. One route factory would remove the choice entirely, but
the two route styles differ enough that it would need a design change first. Recorded as follow-up.
```

## Exit criteria

- Every class has at least two pieces of evidence.
- Each class has a level, and a reason the level above did not work.
- Each new check fails on a real past mistake and passes on a clean control.
- The same command runs locally and in CI.
- Every exception has a reason, an expiry and an approver.
- The rule table in `AGENTS.md` pairs every rule with its enforcement, and has no rule with an empty column.
- `scripts/verify.sh` exits zero.

## Red flags

- A third paragraph added to the instruction file as the fix.
- A rule that no check enforces, still there after a repeat.
- A lint message that does not say what to do instead.
- A check that has never failed on the mistake it targets.
- An exception with no expiry.
- A rule table where most rows say "review".
- Fixing the instance and not the class.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I will add a line to the rules file" | Nothing fails when a rule is skipped. The mistake returns. |
| "Writing a lint rule is slower" | Slower once, against every future occurrence. |
| "It only happened once" | Then wait. The second time is when this skill applies. |
| "People will read the docs" | Agents read the files they opened. Make the wrong thing not compile. |
| "A test covers it" | A test that never fails covers nothing. Prove it fails on the real mistake. |
| "Architecture change is too big" | Then say so, pick the next level down, and record the architectural fix as follow-up. |
