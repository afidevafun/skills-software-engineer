---
name: se-set-quality-bar
description: Write the project's quality floor down as numbers a check can enforce. Use when no bar exists, when checks get argued per change, or when work is produced faster than anyone reads it.
---

# Set the quality bar

Prose about good practice does not survive the session. This skill produces one file, `CONSTRAINTS.md`, holding this project's bar with numbers, the command that checks each number, and where that check runs.

The reason is arithmetic. An agent writes more in an afternoon than a person reads that week. The judgement has to move out of someone's head and into checks that run close enough to the work that the agent fixes its own output.

Specs say what to build. Tests prove it works. This skill decides what "good enough to ship" means, before anyone argues about it in a review.

## Use when

- A project or significant feature has no written quality bar.
- The requester asks for constraints, gates or standards.
- Checks exist but nobody can say which ones block a merge.
- Coverage, performance or accessibility numbers get argued per change.
- An autonomous loop is about to run, and the only thing between it and the main branch is a suite the agent also wrote.

## Do not use when

- `CONSTRAINTS.md` exists and the requester is not changing it. Read it and follow it.
- The work is a spike or a throwaway script.
- The requester wants a review now (`se-review-change`) or a pipeline built (`se-automate-gates`).

**The intake needs a live person.** In a batch or autonomous run, apply the floor, say that you did, and report the rest as a decision for a human.

## Step 1: Read before asking

| What | Where |
|---|---|
| Stack | `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml` |
| Test runner | dev dependencies, the `test` script, existing test files |
| Linters | `eslint.config.*`, `biome.json`, `.ruff.toml` |
| Coverage today | the `coverage/` output, or one suite run |
| CI | `.github/workflows/`, `.gitlab-ci.yml` |
| Agent rules | `AGENTS.md` |

Report what you found in two lines. Ask only what is left.

## Step 2: Four questions, each with a default

One at a time, each with a proposed answer, so "I do not know" is a complete answer that still produces a working config.

1. Beyond the floor, which of these do you want enforced: types, lint, coverage, security, performance, accessibility, architecture?
2. When a check fails mid-task, does it block or warn?
3. Do you have target numbers, or should I measure today and hold that line?
4. What is the slowest check you will tolerate before work is handed back?

Stop at four. A twelve-question intake produces a config nobody understands.

## Step 3: Write `CONSTRAINTS.md`

One file at the repository root, readable by any agent on any harness, and reviewed like code.

```markdown
# Constraints

## Floor (always on)
| Check | Command | Runs at | Fails on |
|---|---|---|---|
| No added skip or only | `bash scripts/bar-guard.sh` | build | any |
| No new suppression | `bash scripts/bar-guard.sh` | build | any |
| No deleted test file | `bash scripts/bar-guard.sh` | build | any |

## Dimensions
| Dimension | Command | Runs at | Fails on | Why this number |
|---|---|---|---|---|
| Types | `tsc --noEmit` | build | any error | ... |
| Coverage of changed lines | `vitest run --coverage` plus diff | verify | under 80% | ... |

## Measured, not enforced
| Metric | Today | Direction |
|---|---|---|
| Project coverage | 62% | must not fall |

## Exceptions
| Check | Owner | Expires | Reason |
|---|---|---|---|
```

Then add one line to `AGENTS.md`: `Read CONSTRAINTS.md before writing code. Do not weaken it to make a change pass.`

Every number carries its reason. A threshold with no rationale is deleted by the first person it blocks.

## Step 4: Install a mechanism per dimension

Do not leave a number with no command behind it, and do not hand-roll a checker when a standard one exists.

| Dimension | Tool | Run | Fails on |
|---|---|---|---|
| Types (TS) | `tsc` | `tsc --noEmit` | any error |
| Types (Python) | `mypy` | `mypy .` | any error |
| Lint | the existing config | `eslint .`, `biome check`, `ruff check` | any error |
| Coverage | the test runner's coverage mode | `vitest run --coverage`, `pytest --cov` | coverage of changed lines |
| Code security | Semgrep | `semgrep scan --config auto` | high or critical |
| Secrets | gitleaks | `gitleaks dir . --redact --no-banner` | any finding |
| Dependencies | osv-scanner | `osv-scanner scan source -r .` | high or above |
| Page performance | Lighthouse | `lighthouse $URL --output=json --quiet` | LCP over 2500 ms, CLS over 0.1 |
| Bundle size | size-limit | `size-limit --json` | over the byte budget |
| Accessibility | axe-core | `axe $PREVIEW_URL` | critical or serious |
| Architecture | dependency-cruiser | `depcruise src` | any violation |
| Assertion quality | Stryker | `stryker run --mutate <changed files>` | mutation score |

Five things that break this if skipped:

1. **`--redact` on gitleaks is not optional.** Without it the matched secret lands in the transcript, which is how a key ends up in a log or a commit message. Report the rule and the line, never the value.
2. **Lighthouse and axe need a URL.** They run against a preview deploy or a local server started first. A CLI or a library has no URL, so drop the dimension instead of inventing a check that cannot run.
3. **Scope the expensive checks to the diff.** Mutation testing on a whole repository takes hours and gets switched off. On the changed files it takes under a minute.
4. **Coverage needs no second suite run.** Read the report the suite already writes and intersect it with `git diff`.
5. **A scanner can exit zero with findings.** Wrap it in a command that enforces the threshold, and keep the scan before the `&&` so a failed scan stops the chain.

Before calling a row enforced, run its command against a known violation and against a clean control. The violation must fail, the control must pass, and a scanner error must fail too.

## Step 5: Place each check in the lifecycle

The biggest mistake is running everything everywhere. A check that stalls the work gets switched off, and a gate people disabled is worse than no gate, because the bar still looks like it exists.

| Stage | What runs | Budget |
|---|---|---|
| Build, after each edit | Types, lint, secrets, the floor, on the changed files | under 5 seconds |
| Verify, when a unit is done | Related tests, coverage of changed lines | under 90 seconds |
| Review, before merge | Everything, plus the bar guard | minutes |
| Ship, in CI | Full suite, security, budgets, no regressions | as long as CI allows |

Two rules keep this tolerable: scope to the diff, and let cost decide placement.

## Step 6: Guard the bar itself

If the agent writes the code and the checks, the checks can prove nothing. Agents do not craft clever loopholes. They hit a red check and take the cheapest road to green. Five moves show up in the diff:

1. **The number moved.** A budget lowered, a severity dropped, a check removed from the fast stage. Diff `CONSTRAINTS.md` against the branch point.
2. **A test got easier.** `.skip` added, a test file deleted, assertions pulled out of tests that stayed.
3. **A checker got silenced.** A new `@ts-ignore`, `eslint-disable`, `istanbul ignore`, `Stryker disable`, `nosemgrep` or `gitleaks:allow`.
4. **Work is unfinished.** A stub that throws, an empty `catch` that turns a failure into silence, a `TODO` where the implementation belongs.
5. **An exception appeared.** A new row in the Exceptions table nobody discussed.

Tightening the bar should be silent. Loosening it should be loud.

`references/bar-guard.sh` implements the floor checks against a diff. Copy it to the project's `scripts/` and wire it into the build stage. Exit 0 clean, 1 for a violation, 2 when it cannot tell.

**Not all checks are equally circular.** Rank them by one question: can the agent make this pass by writing code that does not work?

- External: axe-core encodes WCAG, osv-scanner reads a vulnerability database, Lighthouse drives a real browser. The agent cannot argue with these.
- Project: your lint rules and layer boundaries. A human owns the file.
- Suite: your own tests. The most useful, and the only genuinely circular one.

A bar made only of the third kind is worth less than one with an outside opinion in it. At least one external constraint must be present.

## Step 7: Ratchet when there is no number

Setting 80% coverage on a codebase at 62% produces a permanently red build, then a team that ignores red builds.

Record where you are and refuse to get worse. Put it in the measured table with today's number and a direction. Every check compares against the recorded value. When the number improves, update it. When it drops, that is the finding.

## Defaults when nobody has an opinion

| Constraint | Default | Why |
|---|---|---|
| Coverage of changed lines | at least 80% | High enough to force a test, low enough to allow a config line |
| Project coverage | today's value, must not fall | Adoptable without an argument |
| Mutation score, if used | at least 60% | Typical for a suite never mutated before |
| Dependency vulnerabilities | none at high or above | Below that is mostly noise |
| LCP | at most 2500 ms | Core Web Vitals "good" |
| CLS | at most 0.1 | Same |
| Accessibility | zero critical or serious axe violations | Moderate and minor are debatable |
| Exception lifetime | 90 days | Long enough to plan, short enough to remember |
| Ratchet tolerance | 0.5% | Absorbs drift from unrelated files |

## Levels of enforcement

1. **Written only.** The file exists and agents read it. Costs nothing, catches honest mistakes, relies on compliance.
2. **Scripted.** A `make check` or `npm run check` that runs the fast checks, wired into the build stage and CI. Deterministic, no new dependency.
3. **Tool-backed.** A runner that handles diff scoping, budgets and ratchets. Move here when the check shell passes about thirty lines.

Most projects stop at 2. A first pass can be floor-only: the guard is diff-only and installs nothing, so the floor holds from the first commit while dimensions arrive one tool at a time.

## Exit criteria

- `CONSTRAINTS.md` exists and every number has a stated reason.
- The floor passes on the current codebase with no changes.
- Every chosen dimension has a tool installed and a command that runs today.
- Every row names where it runs, and the build stage stays under a few seconds.
- At least one constraint is external to the project's own tests.
- Measured-only metrics record today's value and a direction.
- Exceptions have an owner and an expiry.
- `AGENTS.md` points at the file.
- Each enforced command fails on a deliberate violation, passes a clean control, and honours its severity threshold.
- `scripts/bar-guard.sh` exits 0 on the current branch.
- `scripts/verify.sh` runs the floor as its first stage, and exits zero.

## Red flags

- More than four intake questions.
- A budget the codebase fails today with no plan to reach it.
- A dimension with a number and no tool.
- A hand-rolled checker where a standard one exists.
- Every constraint judged by the project's own suite.
- `CONSTRAINTS.md` edited in the same change that was failing it.
- An exception with no owner, or an expiry a year out.
- Relaxing a threshold instead of fixing the code.
- Slow checks in the edit loop, and someone reaching for `--no-verify`.
- Nobody has opened the file since it was written.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "We will add constraints once the code settles" | Code settles around whatever was allowed while it was moving. |
| "The tests are the constraints" | Tests you wrote prove you agree with yourself. They say nothing about coverage, dependency risk or bundle growth. |
| "We cannot hit 80%" | Then do not set 80. Set today's number and hold it. |
| "This slows the agent down" | Only if slow checks sit in the fast loop. That is a placement error, not an argument. |
| "I will remember our standards" | The agent will not, and it is writing most of the code. |
| "Constraints block shipping" | An exception with an owner and a date unblocks you. Deleting the constraint unblocks everyone forever. |
