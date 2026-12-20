---
name: se-assess-blast-radius
description: Find what a change could break somewhere else, before it ships. Use on a small diff that touches shared code, a dependency bump, or a change you do not fully trust.
---

# Assess the blast radius

Listing the callers is not the job. A search finds those in a second. The job is the breakage a search will not show you: the caller in another language, the consumer of a JSON field, the code path three hops downstream, the library behavior nobody wrote down.

A written assessment that sounds right is worthless. It reads as convincing whether or not it is true. So the assessment ends with one fact, proven by running code.

## Use when

- A change touches shared code, a public type, a schema, a wire format or a config.
- A dependency is upgraded.
- The diff is small and something about it feels wrong.
- A release is about to include a change nobody fully reviewed.

## Step 1: Read the change

The diff, the symbols it adds, changes and deletes, and what it now does differently. Include the part the diff does not spell out: the behavior that follows from the change rather than appearing in it.

## Step 2: Find the one fact it is safe because of

Most changes that look risky are safe because of a single fact. "This call only drops entries that are already dead." "This field is only read by the export job, which ignores unknown values." "The old path is behind a flag that is off in production."

Find that fact. If it holds, most of the scary cases clear at once. Spend the time here rather than on a long list of maybes.

## Step 3: Look where a search stops

- Read the source of the library you call, at the pinned version, including any local patch.
- Work out when things run: microtasks, teardown order, render timing, shutdown hooks.
- Follow what a symbol search misses: the JSON an API returns, a database column, a file format, another language reading the same bytes, a feature flag, a queue message, a cached value, an external consumer.
- Check the version constraints. A change that is safe at the installed version may not be safe at the range the manifest allows.

## Step 4: Be honest about each risk

Give each one a real chance of happening and a real cost if it does. Keep the ones you confirmed. List the ones you checked and cleared, separately. Cite a real `file:line`. A search that finds nothing is still an answer, and an invented caller is worse than no assessment.

## Step 5: Prove the one fact

Write the smallest script or test that calls the real code and fails loudly if the fact is false. Run it. Paste what happened.

For a fact about the running system, reproduce it in the app.

**How sure are you.** Get each load-bearing fact as far down this list as is cheap, and say where it stopped:

| Step | What it means |
|---|---|
| 1 | You said so. Worth nothing |
| 2 | You pointed at the line: a real `file:line`, or the library's own source |
| 3 | You walked the failure path and showed it does not reach |
| 4 | You ran it: a script that calls the real code and fails if you are wrong |
| 5 | You reproduced it in the running app |

## Step 6: Widen when the change is wide

For a change that crosses several areas, ask more than one reviewer in parallel, in separate contexts, on different models where available. Different models catch different real bugs. Merge the findings, and prove each one the same way.

## What to hand back

- **What it does.** The change, including the part that is not obvious from the diff.
- **The one fact it is safe because of.** Stated, with the step on the ladder it reached and the proof. If it could not be proven, say unproven.
- **Risks.** Each with how it breaks, a `file:line`, how likely, how bad, and how to check. Paste the proof for the ones that matter.
- **Cleared.** What was checked and why it is fine.
- **Before merge.** The cheapest test or repro that catches the real bug, including the script you wrote.

Write it through `se-remove-slop`. Cite real code. Strip anything private before it goes anywhere public.

## Exit criteria

- The change is described, including its non-obvious effect.
- The one safety fact is stated and either proven at step 4 or 5, or marked unproven.
- Every risk names a `file:line` and a way to check it.
- The cleared list exists, so the reader knows what was ruled out.
- The repro script exists in the repository or is attached to the change.
- A fact that stayed at step 1 or 2 is labelled as such, not presented as known.
- `scripts/verify.sh` exits zero.

## Red flags

- An assessment with no run behind its main claim.
- A list of callers presented as analysis.
- "Should be fine" for the one fact everything depends on.
- A library assumed rather than read at its pinned version.
- A search that found nothing and was treated as proof of nothing.
- A cross-language or cross-service consumer never considered.
- A conclusion that would read the same if the change were different.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I grepped the callers, it is contained" | The dangerous consumer is the one a grep cannot see. |
| "The types cover it" | Types do not cross a wire format, a database column or a language boundary. |
| "The writeup is thorough" | A thorough writeup reads as convincing either way. Prove the one fact. |
| "It is a small diff" | Small diffs in shared code break the most. |
| "The tests would catch it" | Only if a test covers the path you did not think of. |
| "It worked in staging" | Staging has one consumer and no long tail. |
