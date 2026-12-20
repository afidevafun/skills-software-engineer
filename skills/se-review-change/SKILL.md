---
name: se-review-change
description: Judge a change before it merges, with findings proven by a run. Use on any diff, including your own, and on a design before it becomes a diff.
---

# Review a change

Every change gets reviewed before merge, including the one you just wrote. The review has five axes and one rule for findings: a finding that cannot be shown by a run is not a finding, it is an opinion with a severity label.

## Use when

- A change is about to merge.
- Another agent or a person produced code you have to judge.
- A bug fix needs checking, together with its regression test.
- A design needs attacking before it becomes code. Run `se-stress-test-decisions` for that case.

## The approval standard

Approve when the change definitely improves the code, even if it is not how you would have written it. Perfect is not the bar. Blocking a change for style you happen to dislike is the failure mode of the other direction.

## Five axes

**1. Correctness.** Does it do what it claims? Does it match the spec? Are the edge cases handled: null, empty, boundary, concurrent? Do the error paths work, not just the happy path? Do the tests test the right thing?

**2. Readability.** Can someone follow this without the author explaining? Names describe content. Control flow is flat enough to scan. No clever trick that needs a pause. Could it be fewer lines? Is the abstraction earning its complexity? Are there dead artifacts: no-op variables, compatibility shims, `// removed` comments? Is a new conditional bolted onto an unrelated flow? Do repeated conditionals on the same shape point at a missing model?

**3. Architecture.** Does it follow the existing patterns, and if it introduces one, is that justified? Are module boundaries clean? Is there duplication that should be shared? Do dependencies flow one way? Does the refactor reduce the number of concepts a reader holds, or just move them? Is feature logic leaking into a shared module? Are type boundaries explicit, or papered over with `any`, optional fields and silent fallbacks?

**4. Security.** Input validated, secrets out of code and logs, authorization checked, queries parameterized, output encoded, dependencies from trusted sources. `se-harden-security` owns the detail.

**5. Performance.** N+1 queries, unbounded loops, unbounded fetches, synchronous work that should be async, unnecessary re-renders, missing pagination, large objects in hot paths. `se-optimize-performance` owns the detail.

## Structural remedies

When you flag a structural problem, propose the move, not just the complaint. "This is complex" leaves the author guessing.

- Replace a chain of conditionals with a typed model or an explicit dispatcher.
- Collapse duplicate branches into one flow.
- Separate orchestration from business logic.
- Move feature logic out of a shared module into the package that owns the concept.
- Reuse the canonical helper instead of a near-duplicate.
- Make a type boundary explicit so the branching downstream disappears.
- Delete a pass-through wrapper.
- Extract a helper, or split a large file.

Prefer the remedy that removes moving pieces over the one that spreads the same complexity around.

## Size

- Around 100 changed lines is comfortable. Past 400, ask for a split.
- Watch total file size, not only the diff. A small diff that pushes a file past about 1000 lines is the moment to extract first.
- One change does one thing, includes its tests, and leaves the system working.
- Refactoring and feature work are two changes. Submit them separately.
- Large deletions and mechanical renames are the exception: the reviewer checks intent, not every line.

## Process

**1. Understand the intent.** What is this trying to accomplish? Read the description, the linked spec, the issue. If the intent is unclear, say so before reviewing anything else.

**2. Review the tests first.** Do tests exist? Do they assert outcomes or calls? Does a test fail if the behavior breaks? Answer the last one by experiment: invert one condition the change adds, run the suite, restore the file from a copy. A mutation that stays green is a finding, and it names the missing case.

**3. Review the implementation** against the five axes, file by file.

**4. Prove each finding.** For every finding, check it against the callers, guards and tests that reach the changed code, and drop it if they rule it out. Where a finding is behavioral, run it: a failing test, a repro script, a command whose output shows the wrong behavior. Findings that only exist in the reviewer's head get dropped or downgraded to a question.

That is the adversarial pass. Its brief: break this change, prove each finding with a run against the real code, keep repros out of the reviewed tree, report the command, the output it printed, and the output the intent requires. No findings is a valid result. Style, naming and structure that only a future change would make matter do not survive this bar.

**5. Label every comment.**

| Label | Meaning | Author action |
|---|---|---|
| (none) | Required | Must be addressed before merge |
| Critical | Blocks merge | Vulnerability, data loss, broken function |
| Nit | Optional | Formatting, taste |
| Consider | Suggestion | Worth weighing, not required |
| FYI | Context | No action |

Lead with what matters: correctness and security, then structure, then everything else. One structural problem and ten nits is a review about the structural problem.

**6. Verify the verification.** What did the author run? Before you run anything yourself, confirm the checkout is clean and on the reviewed commit: `git status --short` empty, `git rev-parse HEAD` matching. Name that commit in the review. A working copy can hold someone else's uncommitted edits, and evidence from it describes code that is not in the change.

## Dead code

After a refactor, list what became unreachable or unused, and ask before deleting. Do not leave it, and do not silently remove something you are unsure about.

## Disagreements

In order: technical facts beat opinion, the project's style rules beat taste, design is judged on engineering grounds, and consistency is acceptable when it does not degrade health.

Do not accept "I will clean it up later". Deferred cleanup does not happen. If a surrounding problem cannot be fixed in this change, it gets an issue with an owner.

## Honesty

- No approval without evidence of review.
- No softening a production bug into "a minor concern".
- Quantify: "this N+1 adds about 50 ms per row", not "this could be slow".
- Push back on an approach with a real problem. Agreement is not a kindness.
- If the author has full context and overrides with reasons, accept it. Comment on the code, not the person.

## Dependencies

Before adding one: does the existing stack already do this, how large is it, is it maintained, does it have known vulnerabilities, is the licence compatible. The standard library and existing utilities win by default.

Upgrading is a change like any other, and bulk upgrades are the riskiest:

1. Read the changelog, not the version number. A patch can carry a behavior change.
2. One dependency per change, so a broken build names its cause.
3. The suite decides: green before and after. Thin coverage around the dependency is the real finding.
4. Read the lockfile diff. One direct bump can pull in dozens of indirect ones.
5. Commit the lockfile, review its diff, never hand-edit it.

## Exit criteria

- Every Critical finding is resolved.
- Every required finding is resolved or explicitly deferred with a reason and an owner.
- Each behavioral finding has a run behind it, quoted in the review.
- The mutation check ran on at least one condition the change adds, and its result is recorded.
- The reviewed commit is named, and the checkout was clean when it was reviewed.
- The suite and the build pass on that commit.
- The change description states what changed and how it was verified.
- `scripts/verify.sh` exits zero.

## Red flags

- Merged without review.
- A review that only asks whether the tests pass.
- Approval with no evidence of reading.
- A security-sensitive change without a security read.
- A change too large to review, reviewed anyway.
- A bug fix with no regression test.
- Findings with no severity label.
- "I will fix it later" accepted.
- A refactor that moves complexity without reducing it.
- A bulk dependency bump with no changelog read.
- A hand-edited lockfile.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "It works, that is enough" | Unreadable, insecure, wrongly placed code compounds. |
| "I wrote it, I know it is right" | Authors are blind to their own assumptions. |
| "We will clean it up later" | Later does not arrive. The review is the gate. |
| "Generated code is probably fine" | It is confident and plausible whether or not it is right. |
| "The tests pass" | Tests do not catch architecture, security or readability. |
| "The refactor is cleaner" | If the reader holds the same number of concepts, nothing was cleaned. |
| "It is only a version bump" | A bump is a behavior change you did not write. |
