---
name: se-plan-verifiable-units
description: Split work into ordered units that each end in a check you can run. Use when a spec exists and the build needs splitting, or when a task feels too large to start.
---

# Plan verifiable units

Work is a sequence of small units, and each unit ends in a state you can check. This skill produces the plan document and the task list. It is also the rule for how commits and pull requests stack: the order is part of the proof.

## Use when

- A spec exists and the work needs splitting.
- A unit feels too large to start, or needs "and" in its title.
- Work has to be shared across sessions, people or agents.
- The implementation order is not obvious.

## Do not use when

- The change is one file with obvious scope.
- The spec already contains units that meet the rules below.

## Step 1: Read before writing

Planning is read-only. Read the spec, the code the change touches, the neighbouring patterns, and the test setup. Write no code in this step. The output is a plan document and a task list.

## Step 2: Map the dependencies

Draw what depends on what, and order the build from the bottom up. Typical shape:

```
schema  →  repository  →  service  →  endpoint  →  screen
```

Anything that can be built without waiting on another unit is a candidate for parallel work. Anything that changes shared state, a migration or a contract is sequential.

## Step 3: Slice vertically

Build one complete path at a time, not one layer at a time.

| Slice | Good | Bad |
|---|---|---|
| 1 | A user can create an account: schema, endpoint and form for one path | The entire database schema |
| 2 | A user can sign in | The entire API layer |
| 3 | A user can reset a password | The entire UI |

A vertical slice ends in something a person could use, and it fails a check you can run. A horizontal layer ends in "the rest is still missing", which is not a state you can verify.

Contract-first slicing when two sides must move in parallel: unit zero defines the types or the OpenAPI document, both sides build against it.

Risk-first slicing when a unit could invalidate the design: put the riskiest unit first, so a dead end costs one unit instead of five.

## Step 4: Write each unit

Every unit carries the same four fields:

```
## Unit <n>: <title>

Does: <one sentence, one responsibility>
Done when: <observable condition>
Proof: <the exact command that shows the condition>
Touches: <files or modules>
Depends on: <unit ids, or none>
```

Rules:

- "Done when" is a state, not an activity. "Endpoint returns 402 for an expired card" is a state. "Implement card validation" is an activity.
- "Proof" is a command. If there is no command, the unit is not planned yet: it is either a spec gap or a harness gap.
- One responsibility per unit. "And" in the title means two units.
- The unit leaves the repository in a working state. A unit that only works once a later one lands is one unit, not two.

## Step 5: Size the units

| Size | Files | Example |
|---|---|---|
| XS | 1 | Add a validation rule |
| S | 1 to 2 | Add an endpoint |
| M | 3 to 5 | A registration slice |
| L | 5 to 8 | Search with filtering and pagination |
| XL | more than 8 | Not a unit. Split it. |

Split a unit when it would take more than one focused session, when its criteria need more than three bullets, when it touches two unrelated subsystems, or when its title needs "and".

## Step 6: Order, and place checkpoints

- Dependencies first.
- Each unit leaves the system working.
- A checkpoint after every two or three units: run `scripts/verify.sh` and the full suite, and stop if either fails.
- The riskiest unit early, so a wrong assumption is cheap.

## Step 7: Write the files

- Plan: `tasks/plan.md`, holding the approach, the risks, the open questions and the ordered unit index.
- Task list: `tasks/todo.md` as a checklist, unless the project designates a tracker (GitHub Issues, Jira, Linear). With a tracker, one item per unit, criteria and proof in the item body, dependencies through the tracker's own links, and the plan's unit index becomes a list of ids.

**Never overwrite a plan that still has unchecked units.** Same work, revised: update in place. Different work: stop and ask. The unchecked units may be mid-build in another session, and overwriting them destroys state that exists nowhere else.

## Sequence rule

This is the rule that makes the plan a proof rather than a list:

- A unit advances only when its check is green. A red check stops the sequence; it does not get noted and skipped.
- The delivery order is itself evidence: the failing test before the fix, the baseline measurement before the treatment, the subtraction before the reshape, the contract before the two implementations.
- Each unit lands on its own commit. A reviewer reads the sequence and sees the work prove itself, one green step at a time.
- A unit that has to be reverted comes out whole, not surgically.

## Parallel work

| Safe in parallel | Must be sequential | Needs a contract first |
|---|---|---|
| Independent slices, tests for shipped behavior, docs | Migrations, shared state, dependency chains | Two sides of one API |

## Exit criteria

- Every unit has an observable "done when" and a command in "proof".
- Dependencies are mapped and the order follows them.
- No unit touches more than about five files.
- Checkpoints exist every two or three units.
- Units are recorded in `tasks/todo.md` or the designated tracker, not only in a chat message.
- No existing incomplete plan was overwritten.
- The requester approved the plan before the first unit started.

## Red flags

- A unit whose proof is "tests pass" with no command.
- Layers instead of slices: schema, then API, then UI.
- One unit with nine files.
- No checkpoint until the end.
- A plan that lives only in the conversation.
- Starting unit three while unit two's check is red.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I will figure it out as I go" | That is how the tangle happens. Ten minutes of planning saves hours of rework. |
| "The units are obvious" | Writing them surfaces the hidden dependency and the forgotten case. |
| "Planning is overhead" | Planning is the work. Implementation without it is typing. |
| "I can hold it in my head" | Context is finite. A written plan survives a new session. |
| "The old plan is stale, I will replace it" | Unchecked units may be someone's live work. Ask. |
