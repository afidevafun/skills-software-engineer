---
name: se-simplify-code
description: Remove complexity from working code without changing what it does. Use after tests pass and the code is heavier than it needs to be, or when a change left a function hard to follow.
---

# Simplify code

Working code that is hard to read is hard to fix. Simplification is the pass that makes the next change cheaper. The measure is not fewer lines, it is how fast someone understands what this does.

## Use when

- A feature works and the implementation is heavier than the problem.
- A review flagged readability or nesting.
- Code was written under time pressure and shows it.
- Related logic is scattered and should be one thing.

## Do not use when

- The code is already clear. Simplifying for its own sake is churn.
- You do not yet understand what it does. Comprehend first.
- It is on a hot path and the simpler version measures slower. Measure, then decide.
- The module is about to be rewritten. Simplifying throwaway code wastes the effort.

## Five principles

**1. Preserve behavior exactly.** Same inputs, outputs, side effects, errors, edge cases. If you are not sure the change preserves behavior, do not make it. The suite is the check, and tests do not change to accommodate a refactor.

**2. Follow the project's conventions.** Simplifying means making code more consistent with this codebase, not with your taste. Read `AGENTS.md` and the neighbouring files first. A simplification that breaks consistency is churn.

**3. Clarity beats cleverness.** Explicit beats compact when compact costs a mental pause. A chained ternary, a reduce with inline branching, a one-liner that needs a comment: all worse than five plain lines.

**4. Watch for over-simplification.** The failure mode of this skill.

- Inlining a helper that gave a concept a name makes the call site harder.
- Merging two simple functions into one complex one is not simpler.
- Removing an abstraction that exists for testability or extension is not simpler.
- Optimizing for line count is not the goal.

**5. Scope to what changed.** Default to the code this change touched. A drive-by refactor of unrelated code adds noise to the diff and risk to the review.

## Step 1: Understand before removing

Chesterton's fence: if you do not know why it is there, do not tear it down. Before touching a piece, answer:

- What calls this, and what does it promise them?
- What breaks if it disappears?
- Why does the branch exist? Check the blame and the test that covers it.

If you cannot answer, you are not ready. Read more context.

## Step 2: Find the opportunities

**Structure**

| Signal | Move |
|---|---|
| Nesting three levels or deeper | Guard clauses, or extract a predicate |
| A function past about 50 lines | Split by responsibility |
| Nested ternaries | `if`/`else`, a switch, or a lookup table |
| Boolean parameter flags | An options object, or separate functions |
| The same condition in several places | One well-named predicate |

**Naming**

| Signal | Move |
|---|---|
| `data`, `result`, `temp`, `val`, `item` | Name the content: `validationErrors`, `userProfile` |
| `usr`, `cfg`, `btn` | Full words, unless the abbreviation is universal (`id`, `url`, `api`) |
| A `get` that also mutates | Rename to what it does |
| A comment explaining what | Delete it, the code says it |
| A comment explaining why | Keep it. It carries intent the code cannot |

**Redundancy**

| Signal | Move |
|---|---|
| The same five lines in several places | One function |
| Unreachable branches, unused variables, commented-out blocks | Remove, after confirming they are dead |
| A wrapper that adds nothing | Call the thing it wraps |
| A factory for a factory, a strategy with one strategy | The direct version |
| A cast to a type already inferred | Delete the cast |

## Step 3: Change one thing at a time

Run the suite after each simplification. Batching several into one untested change means you cannot tell which one broke it.

Refactoring ships separately from a feature or a fix. A change that both refactors and adds behavior is two changes.

**The rule of 500.** Past about 500 touched lines, use a codemod, a script or an AST transform instead of hand edits. Manual edits at that scale are error-prone and miserable to review.

## Step 4: Check the result

Compare before and after on the thing that matters: can someone understand this faster? If the simplified version is harder to follow or to review, revert it. Not every attempt succeeds.

## Exit criteria

- The suite passes without a single test change.
- The build has no new warnings.
- Lint and format pass.
- Each simplification is a separate, reviewable change.
- The diff contains nothing unrelated.
- The code follows the project's conventions, checked against `AGENTS.md` and the neighbouring files.
- No error handling was removed or weakened.
- No dead code left behind: unused imports, unreachable branches.
- `scripts/verify.sh` exits zero.

## Red flags

- A test had to change to make the simplification pass. That is a behavior change.
- The simplified version is longer and harder to follow.
- Things renamed to your taste rather than the project's.
- Error handling removed because it read as noise.
- Code simplified before it was understood.
- Many simplifications batched into one large change.
- Unrelated files touched.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "It works, leave it alone" | Code that is hard to read is hard to fix, and it will be fixed. |
| "Fewer lines is simpler" | A one-line nested ternary is not simpler than five plain lines. |
| "I will simplify this other file too" | Noise in the diff and risk in code you were not asked to touch. |
| "The types document it" | Types document shape, not intent. |
| "This abstraction might be useful later" | Unused abstraction is complexity with no payoff. |
| "The author must have had a reason" | Maybe. Check the blame. Often it is just residue from pressure. |
| "I will refactor while adding this feature" | Then neither is reviewable and neither reverts cleanly. |
