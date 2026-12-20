---
name: se-refine-idea
description: Sharpen a vague idea into one direction with its trade-offs written down. Use when the idea is still fuzzy, when options need exploring before a plan, or when a plan needs its assumptions named.
---

# Refine an idea

Turn a raw idea into one chosen direction with its assumptions and its refusals written down. The output is a one-page document, not a conversation.

## Use when

- The idea exists but its shape does not: who it serves, what winning looks like, what it refuses to do.
- Several directions are plausible and none has been chosen.
- A plan is about to start and nobody has named what it bets on.

## Do not use when

- The requester cannot say what they want at all. That is `se-interview-intent`, which produces the intent this skill refines.
- A direction is chosen and only the requirements are missing. Go to `se-write-spec`.

## Phase 1: Open it up

**Restate as a problem, not a feature.** Write one "How might we ..." sentence. A feature statement ("add a dashboard") hides the problem. The problem statement ("how might we let the team see release health without opening four tools") makes the wrong solutions visible.

**Ask 3 to 5 sharpening questions.** No more.

- Who is this for, specifically?
- What does success look like, in something observable?
- What are the real constraints: time, stack, people, money?
- What has been tried, and why did it stop?
- Why now?

Do not move on until the target user and the success condition are answered.

**Generate 5 to 8 variations.** Not 20. Each one names the lens it came from:

- Inversion: what if we did the opposite?
- Constraint removal: what if the budget, the stack or the deadline were not factors?
- Audience shift: what if this were for a different user?
- Combination: what if this merged with the adjacent idea?
- Simplification: what is the version that is ten times simpler?
- Scale: what would this look like at a hundred times the volume?
- Expert lens: what would a practitioner in this domain find obvious that an outsider would not?

Inside an existing codebase, read it first. Existing architecture is both a constraint and a source of cheap variations. Name the files and patterns you are building on.

## Phase 2: Converge

Cluster what resonated into two or three directions that are genuinely different, not three spellings of one.

Stress-test each direction on three questions:

| Question | What a weak answer sounds like |
|---|---|
| User value: who benefits, how much, is it a painkiller or a vitamin? | "Developers will like it" |
| Feasibility: what is the hardest part and what does it cost? | "It should be straightforward" |
| Differentiation: why would someone switch from what they use now? | "It will be nicer" |

Then name, for each direction:

- **Betting on:** what must be true and has not been checked.
- **Could kill it:** the fact that would end the direction.
- **Choosing to ignore:** what is being deferred, and why that is acceptable now.

This list is the part most ideation skips, and the part that saves the project.

Be honest, not encouraging. A weak idea gets said so, with the specific reason. Agreeing with everything produces a plan nobody should build.

## Phase 3: Write the one-pager

Save it only after the requester confirms the direction. Structure:

```
# <Idea name>

## Problem
One paragraph, the problem in the requester's words.

## Direction
The chosen direction, in three sentences.

## Key assumptions
Each with how it gets checked and when.

## MVP scope
The smallest version that tests the main assumption.

## Not doing
What this refuses, and what that costs.
```

The "Not doing" list is the most valuable section. Focus is a decision about which good ideas to drop.

## Rules

- No plan before the assumptions are written. An untested assumption is the most common way a good idea dies.
- Every variation carries the reason it exists. A bare list of ideas is not ideation.
- The codebase is evidence. Inside a project, variations that ignore the existing architecture are fiction.
- One document, one direction. Two recommended directions means the convergence did not happen.

## Exit criteria

- A "How might we" statement exists.
- The target user and the observable success condition are written.
- At least five variations were generated, each with its lens.
- Two or three directions were stress-tested on value, feasibility and differentiation.
- Assumptions are listed with a check for each.
- The "Not doing" list exists.
- The requester confirmed the direction in their own words.
- `docs/ideas/<name>.md` exists, or the requester declined to save it.

## Red flags

- Twenty shallow variations instead of five considered ones.
- No answer to "who is this for".
- A direction with no assumptions and no refusals.
- The first idea, dressed up, as the output.
- A document written before the requester agreed to the direction.
- Praise in place of a verdict.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "More options means a better choice" | More shallow options delay the choice. Five considered variations beat twenty. |
| "They need encouragement" | They need the weak part named now, while changing it is free. |
| "The user is obvious" | Then writing one line about them costs nothing and prevents designing for nobody. |
| "We will surface assumptions while building" | By then the assumptions are load-bearing and expensive to drop. |
| "A not-doing list can wait" | The refusals are what make the scope finite. |
