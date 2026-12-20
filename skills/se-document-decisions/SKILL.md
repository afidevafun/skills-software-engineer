---
name: se-document-decisions
description: Record why a decision was made, and notice when a doc has drifted from the code. Use for an architectural choice, a public interface change, or a document that may be stale.
---

# Document decisions

Code shows what was built. The valuable document says why this way, what was rejected, and what constraint made the choice. That is the part a future reader cannot recover from the diff.

## Use when

- A decision would be expensive to reverse.
- A framework, library or major dependency is chosen.
- A data model, an auth strategy or an API style is decided.
- A public interface changes.
- A doc may no longer match the code it describes.

## Do not use when

- The code already says it. A comment that restates the code is noise, per `se-remove-slop`.
- The work is a throwaway prototype.

## Match the existing convention first

Before writing an ADR, look for the project's own convention: existing ADRs, an `.adr-dir` file, a decision directory, project instructions. An established convention wins over the default below.

Match the location, the file format, the numbering and the section headings. Do not restart at 001 and do not introduce a second scheme. If the evidence conflicts, say so rather than adding a third convention.

## The ADR

Default location `docs/decisions/`, sequential numbering.

```markdown
# ADR-004: Use a queue for outbound webhooks

## Status
Accepted

## Context
Webhook delivery blocks the request that triggers it, and a slow endpoint
holds a worker for up to 30 seconds. At 40 deliveries a second this saturates
the pool during a partner outage.

## Decision
Outbound webhooks go through the existing job queue, one job per delivery,
with exponential backoff and a dead-letter queue after 8 attempts.

## Alternatives considered
- Inline delivery with a timeout: still holds a worker, and a partner outage
  turns into our outage.
- A dedicated worker pool: a second queueing system to operate for one
  producer, when the job queue already exists.

## Consequences
Delivery is no longer synchronous, so a caller cannot report success per
endpoint. The dead-letter queue needs an owner and an alert.
```

Lifecycle: proposed, accepted, then superseded or deprecated. Never delete an old ADR. When a decision changes, write a new one that names what it supersedes.

An ADR is worth ten minutes because it ends the same debate six months later.

## What else to document

**README.** What the project is, how to run it, the commands, the structure. If a new person cannot start from it, it is incomplete.

**Public interfaces.** Types with doc comments, or an OpenAPI document for a REST surface, committed next to the implementation. `se-design-interfaces` owns the contract; this skill keeps it readable.

**Known gotchas, inline.** The trap that costs a day: a timing assumption, a third-party quirk, a migration that must run first. Where it will be read, which is next to the code that hits it.

**The changelog.** Consumer-facing, curated by impact, written in the change that makes the change. `se-commit-and-branch` owns the format.

## Drift

A document that was true when written still reads as authoritative after the code moves on. Decide from version control, not from how confident the doc sounds.

```
code=$(git log -1 --format=%H -- src/rate-limiter.js)
doc=$(git log -1 --format=%H -- docs/rate-limiter.md)
```

If the code changed after the doc, the doc is a candidate for drift. If they moved together, it is probably current.

Three cases where the answer is "cannot tell", and you say so rather than reporting it as current:

- The history is not linear where you are looking: a rebase, divergent branches, a pair cut apart.
- The clone is shallow and both commits sit below the boundary. A shallow clone treats the oldest fetched commit as a root, so unrelated paths resolve to the same commit and compare equal. `git fetch --unshallow` before answering when the answer matters. CI checkouts are shallow by default.
- One of the two answers is empty: a renamed path, a typo, an untracked file. Two empty answers are not evidence of anything.

## Editing a document

Clearer wording must not change the decision or its limits.

1. Mark what must survive: names, numbers and units, commands, paths, links, conditions, trade-offs, and any stated uncertainty. Check each against the code and the decision record.
2. Replace stock introductions, promotional adjectives and repeated summaries with the concrete information the reader needs. Do not replace an unsupported claim with an invented example or a stronger guarantee. Keep necessary technical repetition and the project's own terms.
3. Compare the result with the original and its sources. Restore a lost qualifier, confirm the commands still work, and explain an unresolved factual question rather than polishing it away.

When you correct a document that has a change log, append a dated entry saying why. Never rewrite or collapse earlier entries. Git keeps the old text; the log is the only record of the reasons.

## Exit criteria

- An ADR exists for each decision that would be expensive to reverse, in the project's own format.
- Each ADR has context, decision, alternatives, consequences and a status.
- The README covers what the project is and how to run it.
- Public interfaces carry types or a committed contract.
- Known gotchas are documented where they are hit.
- No commented-out code and no TODO older than the change.
- Every doc edit preserves the numbers, commands, conditions and caveats.
- A doc whose staleness could not be determined is reported as "cannot tell", not as current.
- A change log was appended to, never rewritten.
- `scripts/verify.sh` exits zero.

## Red flags

- A significant architectural choice with no written reason.
- A public interface with no types and no docs.
- A README that does not say how to run the project.
- Commented-out code instead of deletion.
- TODOs that have outlived two releases.
- A second ADR numbering scheme.
- A change log that was rewritten.
- A doc called current when the commit order could not be established.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The code documents itself" | It shows what. It never shows what was rejected or which constraint forced the choice. |
| "We will document once the API settles" | Documenting is how it settles. The doc is the first test of the design. |
| "Nobody reads docs" | The next agent does, and so does the next person, and so do you in three months. |
| "ADRs are overhead" | Ten minutes now against the same argument in six months. |
| "Comments go stale" | Comments about why stay true. Comments about what go stale, which is why you do not write them. |
| "I will tidy the change log while I am here" | Git has the old text. The log has the reasons, and rewriting destroys the only copy. |
