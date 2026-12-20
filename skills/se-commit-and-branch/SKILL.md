---
name: se-commit-and-branch
description: Turn work into a history someone can read, review and revert. Use whenever you commit, branch, split a messy tree, or prepare a change for review.
---

# Commit and branch

Git is the safety net. Commits are save points, branches are sandboxes, and history is documentation for whoever reads it next, which is usually an agent with no memory of today.

## Use when

- Any change, always.
- A working tree has accumulated several unrelated changes.
- A branch is about to be opened for review.
- A conflict needs resolving.

## Trunk

Keep the default branch deployable. Work in a short-lived branch that merges back within one to three days.

```
main ──●──●──●──●──●──●──●──  always deployable
        \___/  feature branch, short
```

Every day a branch lives, it accumulates merge risk. Prefer a flag over a branch for work that will take weeks: deploy it dark, enable it when it is ready.

## Commits

**One logical thing each.** A commit that fixes a bug, renames a variable and reformats a file is three commits.

**Commit at each verified slice.** Not at the end of the feature. Each slice ends green, per `se-implement-in-slices`, and that is the moment to commit. If the next slice goes wrong, `git reset --hard` returns to a known-good state.

**Message format:**

```
<type>: <short description in the imperative>

Why this change exists, in two or three lines. What it does that the diff
cannot show: the constraint, the decision, the trade-off accepted.

Refs: <spec section, issue, benchmark>
```

| Type | Use |
|---|---|
| `feat` | New behavior |
| `fix` | A bug |
| `refactor` | Shape changed, behavior did not |
| `test` | Tests only |
| `docs` | Documentation only |
| `chore` | Tooling, dependencies, config |
| `perf` | Measured performance change |

The first line stands alone: someone searching history should understand it without the diff. "Fix bug" and "update" fail that test. `se-remove-slop` owns the writing rules.

**Keep concerns apart.** Formatting separate from behavior. A refactor separate from a feature. Each reverts cleanly on its own or neither does.

**Size.** Around 100 changed lines per commit is comfortable. Past about 1000, split it, using the strategies in `se-review-change`.

## Splitting a messy tree

When the working tree has several unrelated changes:

1. `git status --short` and `git diff` to see everything.
2. Group the hunks by intent, not by file.
3. Stage one group with `git add -p`, review what is staged with `git diff --cached`.
4. Commit that group. Repeat.
5. If a group cannot stand alone, it belongs with the group it depends on.

Never `git add -A` on a tree you have not read.

## Branches

```
feature/<short-description>     feature/task-creation
fix/<short-description>         fix/expired-card-charge
chore/<short-description>       chore/bump-vitest
```

Branch from the default branch, keep it short-lived, delete it after merge.

**Worktrees for parallel work.** `git worktree add ../task-b feature/task-b` gives a second directory on its own branch, so two efforts do not fight over one working tree. If an experiment fails, delete the worktree and nothing is lost.

## Before every commit

```
git status --short           what is about to be committed
git diff                     what changed, read it
git diff --cached            what is staged, read it again
```

Then:

- No secret in the diff. `git diff --cached | grep -iE "api[_-]?key|secret|password|token"` is a cheap check.
- No formatting-only change mixed into a behavior change.
- No build output, no `.env`, no editor config that is not shared.
- `.gitignore` covers `node_modules/`, `dist/`, `.env`, `.env.local`, `*.pem`.
- The suite passes on the staged tree.
- Generated files that the project expects are committed: lockfiles, migrations. Build output is not.

## Versioning, when anything consumes this code

A commit is how you track change. A version is how a consumer tracks it. Once another team, a package consumer or a deployed client depends on this code, "latest on main" stops answering "what am I running, and is it safe to upgrade".

**Semantic versioning.** Major for a breaking change, minor for additive, patch for a fix. The number is a promise, so make the code match it. A behavior change a consumer relied on is a major, whatever the diff size. When unsure, assume breaking.

**Tag the release, and derive the version from the tag.** A release is an immutable point, not a moving branch. A version hand-edited in four files disagrees with the tag eventually.

**Changelog for consumers, not for you.** Grouped by Added, Changed, Fixed, Deprecated, Removed, Security, newest first, each entry phrased by user impact. Write the entry in the same change that makes the change, while the impact is fresh. Breaking changes carry a migration note and a deprecation window, per `se-deprecate-and-migrate`. Shipping it is `se-ship-release`.

## Resolving a conflict

Read both sides. Understand what each was trying to do before choosing. Then run the suite: a conflict resolved by picking one side often deletes the other side's behavior silently, and only a test notices.

## Exit criteria

- Each commit does one logical thing, and the message says why.
- The first line stands alone.
- No secret in the diff.
- No unrelated formatting or refactor mixed in.
- The suite passed on the tree as committed.
- `.gitignore` covers the standard exclusions.
- For a release: the bump matches the change, the tag exists, the changelog entry exists, and the version is derived from the tag.
- `scripts/verify.sh` exits zero.

## Red flags

- One giant commit at the end.
- Messages like "fix", "update", "misc", "wip".
- Formatting mixed with behavior.
- No `.gitignore`.
- `node_modules/`, `.env` or build output committed.
- A long-lived branch that has drifted far from the default branch.
- Force-push to a shared branch.
- A breaking change under a patch bump.
- A release with no tag.
- A changelog that is a dump of commit subjects.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I will commit when the feature is done" | One commit is impossible to review, debug or revert. |
| "The message does not matter" | It is the only documentation that survives. |
| "I will squash it later" | Squashing destroys the development narrative. Commit cleanly from the start. |
| "Branches add overhead" | Short-lived ones are free. Long-lived ones are the cost. |
| "I will split this later" | Splitting before submitting is cheap. After is a rewrite. |
| "I do not need a .gitignore" | Until a production secret gets committed. |
| "It is a small fix, bump the patch" | Check what a consumer can observe. |
| "The changelog is the commit log" | Commits are for you. The changelog is curated by impact for them. |
