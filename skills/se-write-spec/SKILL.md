---
name: se-write-spec
description: Write the requirements and success criteria before any code exists. Use when starting a feature or change that is not yet specified, or when a request bundles several capabilities.
---

# Write a spec

A spec is the shared source of truth for what is being built, why, and how anyone will know it is done. Code without one is guessing with a compiler.

## Use when

- A new project, feature or significant change has no written requirements.
- Requirements are ambiguous, or exist as one sentence.
- The change touches more than one module, or takes more than half an hour.
- An architectural decision is about to be made.

## Do not use when

- The change is a one-line fix or a typo, with no decisions inside it.
- A spec exists and the change is small enough to be a delta (see below).

## Phase 0: Scope check

Most requests describe one capability. Skip this phase when they do.

Decompose first when one request bundles several capabilities that can each ship and be verified on their own: the requirement names separate consumers or separate data (identity, billing, notifications, reporting), the acceptance criteria cluster into groups, or one capability could be cut without rewriting the others.

Propose a capability map before any spec is written. Ten lines, reviewed by a human:

```
# Capability map: <initiative>

| Module id | Responsibility | Depends on | Build order |
|-----------|----------------|------------|-------------|
| identity  | ...            | -          | 1           |
| billing   | ...            | identity   | 2           |
```

Rules for the map:

- Module ids are stable and kebab-case. They are chosen once and never renamed mid-initiative.
- Arrows point one way. Two modules that each need the other are one module.
- The map records that billing depends on identity. The contract between them belongs in the provider's spec.

Then recurse per module: specify, plan, build, in dependency order. Save the approved map at `spec/capability-map.md` and each module spec beside it, named by module id (`spec/SPEC-identity.md`).

## Phase 1: Specify

Surface assumptions before writing anything:

```
ASSUMPTIONS I AM MAKING:
- <assumption>, and what would change if it is wrong
```

A silent assumption in a spec is the most expensive kind, because it looks like agreement.

Write six sections.

**1. Objective.** What is being built, for whom, and what success looks like.

**2. Commands.** Real commands with flags, read from the repository:

```
Build:  npm run build
Test:   npm test -- --coverage
Lint:   npm run lint -- --fix
Verify: scripts/verify.sh
```

**3. Structure.** Where source, tests and docs live.

**4. Style.** One real snippet from the codebase beats three paragraphs about conventions. Include naming and formatting rules the repository actually follows.

**5. Testing strategy.** Framework, where tests live, which level for which concern, and what "covered" means here.

**6. Boundaries.** Three tiers:

| Tier | Meaning |
|---|---|
| Always | Run tests before a commit, follow naming, validate input at the boundary |
| Ask first | Schema changes, new dependencies, CI config, public interface changes |
| Never | Commit secrets, edit vendor code, delete a failing test to go green |

**Turn vague requirements into success criteria.** "Make the dashboard faster" becomes "the release page renders its first row in under 400 ms at p95 on the 60k-row dataset, measured by `scripts/verify.sh --perf`". A number you can test is a requirement. A feeling is not.

**Save the spec, then stop.** Summarize it, list open questions, ask for approval, and end the turn. Planning and code start in a later turn, after the approval exists.

## Phase 2 and 3: Plan and split

Planning and task splitting belong to `se-plan-verifiable-units`. Save the plan to `tasks/plan.md` and the units to the project task list. Do not restate that skill's rules here.

## Phase 4: Build

Each unit runs through `se-test-first`. The spec section that the unit implements is the context to load, not the whole document.

## Keeping the spec alive

- A decision that changes updates the spec first, then the code.
- Scope that changes updates the spec in the same change.
- The spec lives in version control next to the code.
- A change description links the spec section it implements.

## Versions and delta specs

A spec describes one version. Label it in the title: `# Spec: Invoice pipeline, V1`.

Ideas that will not make this version go under **Out of scope (deferred)**. During the build, anything outside the requirements is out, including the deferred list. New ideas that arrive mid-build go into that list and the build continues. Re-scoping happens between versions, not inside one.

A change to something already shipped gets its own small delta spec, not a hand-edit of the shipped one:

```
# Spec delta: <change name>
## Objective
## What changes
## What stays
## Success criteria
## Boundary changes
```

Save it beside the original (`SPEC-postgres-migration.md`), run it through the same gates, and one change per delta. After it ships, fold the outcome into the original spec and mark the delta `Status: implemented`. The original always describes the current system. A delta describes a transition.

## Exit criteria

- The spec covers objective, commands, structure, style, testing strategy and boundaries.
- Success criteria are numbers or observable states, not adjectives.
- Assumptions are listed with what would change if each is wrong.
- Out of scope is written down.
- The spec is committed to the repository.
- The requester approved it in a turn after the one that wrote it.
- For a shipped feature, the change is a delta spec, not a rewrite.
- For a multi-capability request, a capability map was approved before any module spec.

## Red flags

- Code started in the same turn as the spec.
- "It is obvious what to build" used as a reason to skip the spec.
- Requirements that grew mid-build without a version bump.
- A spec whose criteria cannot be checked by a command.
- A rewrite of a shipped spec instead of a delta.
- One spec covering four independently shippable capabilities.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "This is simple, no spec needed" | Simple work needs a short spec, not no spec. Two lines of criteria is enough. |
| "I will write it after the code" | That is documentation. The value was in deciding before. |
| "The spec slows us down" | Fifteen minutes now against hours of rework. |
| "Requirements will change anyway" | That is why it is a living document, with versions and deltas. |
| "This new idea fits, I will fold it in" | That is how a version slips. Park it as deferred. |
| "The feature has a spec, I will edit it" | Then the change has no reviewable boundary and the original stops describing what exists. |
