---
name: se-remove-slop
description: Cut generated tells from comments, docs and change descriptions. Use on any prose a person will read, and on any comment in a change about to be committed.
---

# Remove slop

Three surfaces, one standard: comments, written documents, and the description attached to a change. Each has a habit that makes text look generated, and each habit has a replacement.

## Use when

- Writing or reviewing a comment, a doc, a README, a change description or a commit message.
- A change is about to be committed and its comments have not been read since they were written.
- A document reads as though a model produced it.

## 1. Comments

A comment earns its place by carrying something the code cannot: a reason, a constraint, a link to why.

| Signal | Action |
|---|---|
| Restates the line below it | Delete it |
| Explains what the code does | Delete it, and fix the name instead |
| Explains why, with a date, an incident or a link | Keep it |
| `do not remove`, `do not change the wording`, `talk to X first` | Keep only with the constraint named and a way to verify it |
| A suppression (`@ts-ignore`, `eslint-disable`, `istanbul ignore`, `nosemgrep`) | Needs the reason on the same line, an owner, and an expiry |
| Commented-out code | Delete it. Version control is the archive |
| Dead code behind a flag nobody sets | Delete both |

Rules:

- A suppression with no reason is a defect, not a comment. Fix the cause, or record why it cannot be fixed.
- A constraint comment that only says "do not remove" is a wish. Name what breaks, or encode it as a type, a test or a lint rule and delete the comment.
- A comment that describes a bug is not a fix. Fix it, then decide whether anything still needs saying.
- Do not restate a rule from this repository in a comment. Link to it.

A comment that exists because the code is unclear is a signal about the code. `se-simplify-code` is the better tool, and this skill catches the comments nobody meant to keep.

## 2. Written documents

### Pick the mode first

One document, one mode. Mixing them is the most common reason a doc helps nobody.

| Mode | Purpose | Rule |
|---|---|---|
| Tutorial | Learning by doing | Every step produces a visible result, and you say what the reader should see. Explanation gets one clause and a link |
| How-to | Steps to a goal | Assume competence. Action only. Allow forks. Name it by the task |
| Reference | Lookup | Only describe. Dry, complete, certain. Mirror the structure of the thing described |
| Explanation | Understanding and why | One bounded topic. Context, decisions, constraints, alternatives. Opinion belongs here and nowhere else |

### Sentences

- Talk to the reader as "you", in the present tense.
- Say who does what. Passive only when the actor is unknown or irrelevant.
- Write instructions as commands. Condition first, common case first.
- No buzzwords, no figurative language, no "please", and never "simply", "easy" or "quickly" in a procedure.
- Do not pre-announce. Do not start consecutive sentences the same way.
- Link with words that say where the link goes.
- Headings carry the point, in sentence case. One `h1` per page, no skipped levels.
- Numbered lists for sequences, bullets otherwise. Introduce a list with a complete sentence. Keep items parallel.
- Code in code font. Interface elements in bold. Serial commas. No "etc".

### Load one statement at a time

- One instruction per sentence, one thought per sentence elsewhere.
- Split an instruction past about 20 words, and any other sentence past about 25.
- Put a warning or a condition before the step it guards.
- Keep "the" and "a".
- One word per action, one name per thing.
- Write procedures as direct commands, never as narration, never in the passive.

### Leave no sentence open to two readings

- Keep "only" and "not" next to the word they change.
- Break up long noun strings.
- Make every "it", "they" and "this" point at one obvious thing. Never use "this" or "which" for a whole clause.
- Do not drop verbs or structural words such as "that".
- Repeat the article in a series when it prevents a misread.
- Periods, not semicolons or dashes. No slashes. No "(s)". Parentheses hold a complete grammatical unit.
- One name per thing, everywhere.
- Skip idioms, colloquialisms, Latin abbreviations and metaphors.

### The generated tells

- No trailing "-ing" phrase that adds no fact ("highlighting the importance of").
- No vague attribution ("experts believe"). Name the source or delete the sentence.
- No inflated vocabulary: additionally, crucial, delve, enhance, foster, landscape, pivotal, showcase, testament, underscore, vibrant.
- Say "is" or "has", not "serves as", "stands as", "boasts", "features".
- No "not just X but Y". State the point.
- Do not force ideas into threes.
- One name per thing, repeated.
- No "from X to Y" unless both ends sit on a real scale.
- No em dashes, en dashes or hyphens used as dashes, and no parentheses standing in for one. Use a period or a comma.
- A colon introduces a list or an example, never joins two clauses mid-sentence.
- Do not bold every proper noun.
- No bold label that restates its own line.
- Sentence case headings.
- No decorative emoji.
- Straight quotes.
- No assistant phrasing: "I hope this helps", "let me know if".
- No praise or agreement opener. Answer directly.
- Cut filler: "in order to" becomes "to"; delete "it is important to note that".
- One hedge at most.
- No generic conclusion. State the specific fact or plan.
- No abstract metaphor nouns: substrate, wedge, vector, nexus, primitive, harness, surface, scaffolding, paradigm, ratchet, north star, flywheel. Use the concrete word.
- Say what it does, not how it feels. Name the mechanism or the number. Cut any sentence that could appear unchanged in another project's docs.
- One idea per sentence. Split anything the reader has to reread.
- Active voice. Name the actor unless it is unknown or irrelevant.
- Cut adverbs or use a stronger verb. Give the number.
- Plain word: "use", not "utilize" or "leverage".
- No metaphor, aphorism, personified code or figurative verb where a literal one exists.
- Whole sentences with their articles and verbs. Spell out arrows and abbreviations.

## 3. Change descriptions and commit messages

Both are writing. Every rule above applies except the document modes.

- First line: imperative, standalone, informative enough that a search finds it. "Delete the FizzBuzz RPC", not "Deleting the FizzBuzz RPC" and not "Fix bug".
- Body: what changes and why. The context, the decision, the reasoning the diff cannot show. Link the spec section, the issue, the benchmark.
- Acknowledge a shortcoming when there is one.
- A change description is a briefing a reviewer reads in under a minute. Do not paste logs, sha lists or metric tables. Link them.
- Not: "fix build", "add patch", "phase 1", "moving code from A to B", "update stuff".

## Exit criteria

- `git diff` contains no comment that restates its code.
- No commented-out code and no dead flag in the diff.
- Every suppression has a reason, an owner and an expiry, or the cause was fixed.
- Every document states its mode and stays in it.
- The change description's first line stands alone.
- A read of the diff and the description finds none of the tells listed above.
- `scripts/verify.sh` exits zero.

## Red flags

- Comments explaining what, where a rename would do it.
- A suppression added to get to green.
- A document that mixes tutorial, reference and opinion.
- Em dashes, inflated vocabulary, three-item lists for their own sake.
- A change description that repeats the diff.
- A README that describes a version that no longer exists.
- Prose that would fit unchanged in any other project.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The comment helps" | It helps only if it carries a reason the code cannot. Otherwise it is a second, staler copy of the code. |
| "Removing comments loses knowledge" | Dead code and restatements are not knowledge. The reason is, and it stays. |
| "The reader will understand from context" | Then the sentence does not need saying. If they will not, say it plainly. |
| "Formal wording sounds more professional" | It sounds generated. Plain wording reads as competent. |
| "The description is obvious from the title" | The title says what changed. The body says why, which is the part nobody can recover later. |
