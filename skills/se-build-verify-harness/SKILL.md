---
name: se-build-verify-harness
description: Give the project one scripted way to prove the app works, then keep it honest. Use when there is no verify command, when proof is manual, or when the app has changed under an existing harness.
---

# Build the verification harness

Every serious project needs a scripted way to drive the real app and prove behavior: launch it, exercise a feature the way a user would, capture the evidence. Without it, "done" means "the suite passed", and the suite does not know what the user sees.

This skill has two passes. **Build** creates the harness and its feature map. **Maintain** keeps them honest as the app changes.

Write the output for the next agent, not for a person. It will be read cold, mid-task, by something that has never seen this app.

## Use when

- The project has no `scripts/verify.sh`, or it only runs unit tests.
- Proof of behavior is manual, and nobody can repeat it.
- A feature map exists but has drifted from the app.

## Build pass

### 1. Interview the repository, not the person

Answer from the code, and ask only what the code cannot tell you.

| Question | What to look for |
|---|---|
| What does a user touch? | A web UI, a CLI, a desktop app, an API, a mobile app. A repository can have several. Pick the primary one and note the rest |
| How does it start? | The documented dev command: package scripts, Makefile, README quickstart. Ports, env vars, seed data, auth |
| How can it be driven? | Existing harnesses first: Playwright or Cypress specs, expect scripts, a debug port, curl-able endpoints. Then a generic recipe: browser automation for web, a PTY or tmux session for a CLI, plain HTTP for a service |
| What can be captured? | Screenshots, terminal transcripts, response bodies, logs, exit codes, database rows |
| Can two instances run side by side? | Separate ports and data dirs. If not, say so in the harness: refusing to double-drive a shared instance beats corrupting someone's session |

If the checkout does not build or start as it stands, fix that first, or report it precisely. A harness written against a broken base teaches the wrong steps. When an irrelevant missing asset blocks startup, the harness may create it, marked as verification scaffolding, and remove it in cleanup.

### 2. Write `scripts/verify.sh`

One entry point. Every other skill in this repository names it, so it must exist and it must be honest.

It runs, in order, and stops at the first failure:

1. The bar guard, if `CONSTRAINTS.md` exists: `bash scripts/bar-guard.sh`.
2. Type check.
3. Lint.
4. The full test suite.
5. The harness smoke: launch, doctor, drive one mapped feature, capture evidence, tear down.

It exits non-zero with the name of the stage that failed. It runs the same way on a laptop and in CI, and it takes no arguments that change what it checks.

### 3. Write the harness itself, under `.verify/`

`.verify/README.md` carries the sections below, each grounded in what the interview found. No placeholders.

- **Launch.** The exact command, and how to tell it is ready: a log line, a prompt. Launch must reach a usable state from an empty data directory, including migrations and seed data. Ready means usable, not that a process answers: a database health check can pass while its init scripts are still running. Include teardown. A short-lived CLI has no server to keep alive: launch means build the binary once, then start each drive in its own session.
- **Doctor.** One read-only check answering "is this instance worth driving": process up, right version, port owned by us, auth valid. Run it before the first drive and after any failed drive.
- **Drive.** The recipe with this repository's real selectors and commands, not examples. Stable handles: accessible names, data attributes, prompt strings, route paths. Never coordinates or tab order.
- **Evidence.** What to capture for a proof, and where it goes. The standards: exercise the real user path, not internal setters or test-only endpoints; capture the action and the resulting state, not only the final screen; verify side effects (files written, rows inserted, messages sent) alongside what is visible; mock only where a production boundary already isolates the external system. When the safe path is a dry run, verify what it actually skips by observing files, network and refs, because some dry runs still touch the network.
- **Cleanup.** How to tear down what the run created. Never kill by process name; kill what you started. Cleanup removes instances and scratch state, never evidence: proofs survive teardown, in the location the harness names.
- **Helpers.** Any script the harness ships is executable, and its invocation is written in the body. A helper the reader has to reverse engineer is not a helper.

### 4. Seed the feature map

`.verify/features/README.md` plus one file per user-facing feature, three to five to start, taken from routes, commands, menus or docs. Each file answers, from the user's point of view:

- `Sub-features`
- `How to get to it (user POV)`
- `Driving it with <harness>`
- `Gotchas`

If the seed data lacks a precondition a journey needs, the journey reports a failure and the reason goes in that feature's Gotchas. Never weaken the journey to make it pass.

The map is the maintained source of truth for verification. A proof that drives one convenient entry point is incomplete when the map lists others.

### 5. Prove the harness before handing it over

Run its own instructions end to end once: launch, doctor, drive one mapped feature, capture evidence, clean up. After cleanup, confirm the evidence still exists where the harness says it does. A cleanup that eats the proof fails this step.

Fix what fails, and run cleanup after every failed iteration too, so broken attempts do not strand processes and ports.

A harness that was never executed is a draft, not a deliverable. If you proved it against a stand-in for the real target, list every setup step the stand-in did that the target will not.

### 6. Prove the harness can fail

A harness that always exits zero is not a check, it is a rubber stamp. Prove it fails before you rely on it.

1. Pick one mapped feature: the one the smoke stage drives.
2. Break it deliberately, in the smallest way that changes what a user sees.
3. Run `scripts/verify.sh`. It must exit non-zero, and its output must name the stage that failed and the feature that broke.
4. Record the proof in `.verify/README.md`: the date, the feature name, the command, and the first lines of the failing output.
5. Restore the breakage, run `scripts/verify.sh` again, and confirm it exits zero.

If `scripts/verify.sh` still exits zero while the feature is broken, the harness is hollow. It cannot be used as proof of anything until the smoke stage actually drives the app and fails when the app is wrong.

**The record expires.** It is only evidence while the harness has not changed underneath it. Compare the record's date with the last commit that touched the harness:

```
git log -1 --format=%cs -- scripts/verify.sh .verify/
```

If that date is later than the date in the record, the record is expired: the harness changed and nothing has proven the new one can fail. An expired record is re-proven before anything else, and a maintain pass is not complete while it is expired.

## Maintain pass

Run when the app has changed and the map may have rotted. The unit of rigor is the feature, not every sentence.

Pick one outcome and say which:

- **Clean.** Every feature got source and live coverage, nothing worth shipping. No branch.
- **Changed.** One change ships proven corrections to the docs, the harness, or the map.
- **Blocked.** Coverage could not finish, or a proven fix could not ship safely. Say what blocked it.

**Edit scope.** Only the harness's own directory: `.verify/`, and the helper scripts it owns. Never edit product code during this pass. Behavior the map describes that the app no longer does is either doc drift (fix the map) or a product regression (report it, do not paper over it in the docs).

1. **Index hygiene.** Read the map README, glob its siblings, fix missing, extra, duplicate and dead entries.
2. **Source wave.** One reader per feature file, concurrently, each answering "how does this user-facing feature work" from source, flagging likely drift with citations, and returning one live-verification recipe. Readers never drive the app and never edit files.
3. **Reconcile.** Every feature file has a summary. Merge overlapping recipes into as few app states as practical. Spot-check cited drift. Sweep recent churn for user-facing surfaces missing from the map, and require a concrete source path before calling one missing.
4. **Live pass.** Required even when the source looks clean. One owner drives everything, following the harness's own launch model: one long-lived instance driven serially, or a fresh isolated session per drive for a short-lived CLI. Exercise every feature at least once, and hold three invariants: doctor before the first drive and after any failed drive; evidence survives every cleanup, checked at its location; nothing a drive started outlives its usefulness.
5. **Triage.** A wrong user-POV description is doc drift: fix it. Working behavior the harness cannot drive is a harness gap: fix it. Broken app behavior is a product gap: record it for the requester and keep it out of this change.
6. **Ship or stop.** Before naming the outcome, check the mutation record against the command above. An expired record means this pass is not complete: re-prove the harness can fail, record it, then name the outcome. For changed: one change with proven corrections, every changed file re-read first. For clean or blocked: no change, and an honest coverage report.

Keep run notes in a scratch location, not in the repository.

## Exit criteria

Build:

- `scripts/verify.sh` exists, is executable, and exits zero on the current code.
- It fails, loudly and by stage name, when a stage is broken. Verified by breaking one deliberately.
- `.verify/README.md` has launch, doctor, drive, evidence, cleanup and helpers, all grounded.
- `.verify/features/` has a README index and three to five feature files.
- The harness was run end to end once, and its evidence still exists after cleanup.
- `.verify/README.md` records a mutation proof with a date, the feature name, the command, and the failing output.
- With that feature deliberately broken, `scripts/verify.sh` exits non-zero and names the failing stage and the feature.

Maintain:

- Every feature file has source coverage and a live drive, or an explicit `verified-unreachable` with the prerequisite and the route attempted.
- Evidence from the pass still exists after teardown.
- The mutation record is current: `git log -1 --format=%cs -- scripts/verify.sh .verify/` is not later than the date in the record.
- The outcome is named: clean, changed, or blocked.
- No product code was edited.

## Red flags

- A verify script that only runs unit tests.
- A harness that was written but never run.
- A verify script that has never failed on a deliberately broken feature.
- A mutation record older than the last change to the harness.
- Selectors by coordinates or tab order.
- A drive that uses a test-only endpoint and calls it proof.
- Cleanup that deletes the evidence.
- Instances killed by process name.
- A feature map with entries nobody can drive.
- A maintain pass that edited product code.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The suite is the proof" | The suite proves logic. It does not prove the app starts, renders, or reaches the database. |
| "Manual checks are fine for now" | They leave nothing repeatable, and the next change has no baseline. |
| "The harness is obvious, it does not need a run" | An unexecuted harness is a draft. Half of them fail on the first launch. |
| "I will map the rest later" | Three to five features is the start. The map is what later work extends. |
| "The dry run is safe" | Verify what it skips. Some dry runs still hit the network. |
| "Cleanup should clear everything" | Everything except the proof. |
