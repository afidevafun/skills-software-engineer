---
name: se-prove-with-evidence
description: Prove a claim about the work with the real artifact, and keep a trail a reviewer can follow. Use before declaring anything done, and for long or unattended runs a person will review later.
---

# Prove with evidence

Two questions, both answered with a run rather than an opinion: is this actually done, and can someone else see how you got here.

## Use when

- Before saying a unit, a feature or a task is finished.
- A long or unattended run that someone will review afterwards.
- A claim that something is safe, faster, or unchanged.

## Before the first claim

Every claim in this skill is measured against one command, `scripts/verify.sh`. If the project does not have it, run `se-build-verify-harness` first. A missing harness is work to finish, not a blocker to record and leave: without the command there is nothing to measure a claim against, and a report written without it is an opinion with a file path in it.

## Part 1: Prove it against the real thing

A proxy is not proof. These are not proof: the file exists, the tool said it succeeded, the build compiled, the code looks right, a summary of what happened, a cached result from before the last change.

Proof is: you ran the feature, you read the actual value, you inspected the diff, you queried the row, you saw the rendered pixels.

When a check fails, suspect the observation method before the system. A broken selector, a stale cache, a wrong port and a wrong path all look like a product bug.

**The certainty ladder.** For each fact the claim depends on, get it as far down this list as is cheap, and say where it stopped:

| Step | What it means |
|---|---|
| 1 | You said so. Worth nothing on its own |
| 2 | You pointed at the line: a real `file:line`, or the library's own source |
| 3 | You showed the bad case cannot happen, by walking the failure path |
| 4 | You ran it: a script or test that calls the real code and fails loudly if you are wrong |
| 5 | You reproduced it in the running app |

Step 4 is usually one small script that imports the same library the app ships and calls the exact function you are worried about. Step 5 is the only step that proves what a user sees.

Script the check when you can. A deterministic script that reruns the comparison beats a one-time look, and its output goes where the requester can see it.

## Part 2: Keep the trail

One file, one row per decision. Cells stay single line. Evidence is a pointer, not a paragraph.

`decisions.tsv`, in the work directory, or `.audit/<task>.tsv` when several efforts run at once. Out of version control by default. Commit it only when a reviewer needs the trail to trust the result.

| Column | Content |
|---|---|
| `ts` | ISO8601 timestamp |
| `phase` | The phase or workstream |
| `decision` | What was chosen or done, one line |
| `why` | The reason, in plain words. If a principle drove it, say the principle, not a tag |
| `evidence` | A link or path that proves it: commit sha, change number, `file:line`, an artifact or a screenshot path |
| `result` | The outcome: `tests green`, `reverted`, `pixel diff 0`, `INCONCLUSIVE`, `open` |

`scripts/log.sh` stamps the timestamp, writes the header on first use, strips stray tabs and newlines, and prefixes any cell starting with `=`, `+`, `-` or `@` so a spreadsheet cannot interpret it. A plain append works too, with the same care about those bytes.

Log decision points, not every action: a fork chosen, a unit finished with its verification result, a pivot or a revert with its trigger, a blocker raised, a gate fixed. For a loop, one row per iteration.

A run is one conversation including its later turns. A pickup or a new session starts a new run, whose first row has phase `start`. That row names the timestamp range of rows before it that this run did not write, and its evidence names this run. Use `start` for nothing else.

Append only. A wrong call gets a new row that supersedes it. Never edit or delete history.

## Part 3: Audit the trail before handing back

At the end of the run, check that the log told the truth. Walk this run's rows against what actually happened:

- Every row maps to a real decision or action.
- Every row's evidence resolves and shows what the row claims.
- A fork, pivot or abandoned approach that shaped the work but is not logged is a gap. Add it.

Correct the log, not the story. The audit never edits or removes a row. A row that records neither a real decision nor a real action, or whose claim is wrong, gets a superseding row with what actually happened.

## Part 4: Have the trail read by someone else

Self-review is not a substitute for review. Before handing back, have the log and the run read by a reviewer in a separate context, on a different model where one is available. Not a redo of the work: a scan for what the requester should notice.

- Decisions logged with weak or no evidence.
- Verification claimed without proof in the transcript.
- Choices that look risky in hindsight: premature, scope-creeping, papering over a symptom.
- Gaps a reader would miss on a skim.

Every report for a run with a trail ends with an `Attention` section: the reviewer's model on its own line, then each flag pointing at specific rows. "No flags" is a valid value. Omitting the section is not.

## Exit criteria

- Every claim in the report names the step on the ladder it reached.
- At least one claim per unit reached step 4 or 5.
- `decisions.tsv` exists, with a `start` row for this run.
- Every row's evidence pointer resolves: open each one.
- The audit ran, and any gap got a superseding row.
- The `Attention` section exists, with a reviewer and either flags or an explicit none.
- The instrument itself was checked before the zero exit was written:
  - `test -f scripts/verify.sh` passes. The file exists.
  - `test -x scripts/verify.sh` passes. The file can be executed.
  - `grep -n "smoke" scripts/verify.sh` finds the harness smoke stage. A script that only runs unit tests fails this check.
- `scripts/verify.sh` exits zero, and the run came from the instrument checked above.

If any of the three instrument checks fails, the zero exit is not valid and cannot be reported. The work is to repair the harness with `se-build-verify-harness`, not to record an exception. A zero from a script that does not exist, cannot run, or never drives the app proves nothing about the app.

## Red flags

- "Done" with no run in the transcript.
- Evidence that is a paragraph of explanation instead of a pointer.
- A trail with no `start` row, or two runs' rows mixed without one.
- A row edited after it was written.
- The audit that found nothing, on a run that clearly changed direction.
- An `Attention` section with a verdict and no model name.
- A check that failed once and passed on retry with no note about why.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The tool said it worked" | The tool said it exited zero. That is not the same as the thing working. |
| "It compiles, so it runs" | Compiling proves the types line up. |
| "I saw it work earlier" | Earlier was a different tree. Run it again after the change. |
| "The trail is overhead on a short task" | Then it is three rows. On a long task it is the only thing that survives. |
| "I will fix the log at the end" | Then it becomes a story rather than a record. Write the row when the decision happens. |
| "Nobody reads the log" | The reviewer does, and the audit is what stops a plausible summary from replacing the work. |
