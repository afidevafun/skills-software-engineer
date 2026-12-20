---
name: se-route-work
description: Route a request to the right workflow, its finish line and its proof. Use when work starts, when a request could take two paths, or when scope, risk or evidence changes mid-work.
---

# Route work

One entry point for every request. It matches the goal, the finish line and the proof the request needs to one workflow, then writes the steps into the task list before any code exists.

## Use when

- A request arrives and the phase is not obvious.
- Two workflows could apply and picking the wrong one costs a redo.
- Scope, risk or required proof changes while work is running.

## Do not use when

- This request is already routed and nothing changed. Go to the routed skill.
- There is an existing failing check for the work. Go to `se-test-first`.

## Step 1: Restate the request in one sentence

Write what the requester will have when this is done, not what to type. If the sentence needs "and also", you have two requests. Split them.

## Step 2: Name the finish line and the proof

Answer both, in one line each:

- **Finish line:** the state that ends the work, as an observable condition. "Checkout rejects an expired card with a 402 and no charge."
- **Proof:** the command or artifact that shows the condition holds. "`scripts/verify.sh` exits zero and `tests/checkout.test.ts` fails without the change."

If the proof cannot be named yet, the first step is not implementation. Route to `se-build-verify-harness` when the project has no verify entry point, or to `se-write-spec` when nobody has decided what correct means.

## Step 3: Pick the phase and the skill

| The request is | Phase | Skill |
|---|---|---|
| A fuzzy idea, an option to weigh | Frame | `se-refine-idea` |
| A goal that is clear but the constraints are not | Frame | `se-interview-intent` |
| A change nobody has specified | Frame | `se-write-spec` |
| Specified work that needs splitting | Frame | `se-plan-verifiable-units` |
| Work with no agreed quality floor | Frame | `se-set-quality-bar` |
| A session that is drifting, or a fresh start on a large repo | Ground | `se-manage-context` |
| A library, API or framework behavior to confirm | Ground | `se-ground-in-sources` |
| A decision that would be expensive to reverse | Ground | `se-stress-test-decisions` |
| New behavior, or a bug with a reachable check | Build | `se-test-first` |
| A feature larger than one file | Build | `se-implement-in-slices` |
| A module boundary, an endpoint, a public type | Build | `se-design-interfaces` |
| Any `.ts` or `.tsx` change | Build | `se-apply-typescript-discipline` |
| Any `.py` change | Build | `se-apply-python-discipline` |
| Any `.go` change | Build | `se-apply-go-discipline` |
| Any `.rs` change | Build | `se-apply-rust-discipline` |
| A screen, a component, a layout, a theme | Build | `se-build-ui` |
| Working code that is hard to read | Build | `se-simplify-code` |
| No scripted way to prove the app works | Prove | `se-build-verify-harness` |
| A claim that something is done | Prove | `se-prove-with-evidence` |
| Anything that runs in a browser | Prove | `se-test-in-browser` |
| A failure whose cause is unknown | Prove | `se-debug-to-root-cause` |
| A diff to judge before merge | Review | `se-review-change` |
| A small diff that touches shared code | Review | `se-assess-blast-radius` |
| Comments, prose, PR summaries | Review | `se-remove-slop` |
| The same correction arriving twice | Review | `se-encode-corrections` |
| Untrusted input, auth, secrets, dependencies | Ship | `se-harden-security` |
| A performance claim or a slow path | Ship | `se-optimize-performance` |
| A feature that will run in production | Ship | `se-instrument-service` |
| A gate that should run without a human | Ship | `se-automate-gates` |
| A change to commit | Ship | `se-commit-and-branch` |
| A release to prepare | Ship | `se-ship-release` |
| A system, API or flag to remove | Ship | `se-deprecate-and-migrate` |
| A decision worth preserving | Ship | `se-document-decisions` |
| An existing interface to audit for WCAG 2.2 AA | Review | `se-audit-accessibility` |

Route to one primary skill. Add a gate only when the request trips it: a public interface change adds `se-design-interfaces`, a security-relevant path adds `se-harden-security`, a schema change adds `se-deprecate-and-migrate`.

## Step 4: Write the steps into the task list

One line per unit of work. Each line carries three parts:

```
<unit> | done when <observable condition> | proof <command>
```

Rules for the list:

- Every line names a command. "Implement the parser" is not a step. "Parser rejects a truncated header | done when the new test fails without the change | proof `npx vitest run tests/parser.test.ts`" is.
- A line that cannot name a proof command is either a spec gap (go back to `se-write-spec`) or a harness gap (go to `se-build-verify-harness`).
- The last line is always the full project gate: `scripts/verify.sh`.
- Order the list so each unit leaves the repository in a state you can check. A unit that only works once a later unit lands is one unit, not two.

## Step 5: Run the routed skill

Open the routed skill and follow it. Return here when the request changes shape, when a unit finishes and the next one needs a different skill, or when a gate fails and the failure is not in the current skill's scope.

## Rules

- No implementation before a restated request and a named proof.
- One primary skill per request. A list of five skills for one small change is a sign the request was not restated tightly enough.
- A request that needs a new dependency, a public interface change or a schema change routes through `se-write-spec` first.
- A request that cannot fail a check is not ready to build. Say what is missing.
- Assumptions go in the task list, marked as assumptions. An assumption that drives a step the requester would care about gets asked, not assumed.

## Exit criteria

The routing is done when all of these hold:

- The request is restated in one sentence.
- The finish line and the proof are named.
- The task list has one line per unit, each with a condition and a command.
- The routed skill is named, and its own exit criteria are now the definition of done for the first unit.

## Red flags

- Code written before the proof was named.
- A step whose proof is "tests pass" with no command.
- The whole feature as a single line in the task list.
- A route chosen because the skill was familiar, not because the phase matched.
- Re-routing on every turn instead of working the list.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "It is obvious what to do, routing is overhead" | The proof is the part that is not obvious. Naming it takes one line and prevents a redo. |
| "I will write the plan after I explore the code" | Exploration is a unit. Route it, then plan from what it found. |
| "This touches five phases, so I will run five skills" | Run one, finish its exit criteria, then route again. |
| "The proof is that it looks right" | That is not a proof. Run something or read the actual value. |
