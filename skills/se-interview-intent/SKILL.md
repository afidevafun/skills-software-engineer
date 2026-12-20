---
name: se-interview-intent
description: Ask one question at a time until the real goal is confirmed, not the polite version. Use when an ask is underspecified, when the requester may be describing a convention, or before any spec or code exists.
---

# Interview intent

What people ask for and what they want are different things. They ask for a dashboard because a dashboard is what one asks for, not because a dashboard solves the problem. They say "make it faster" with no number.

The cheapest moment to find that gap is before a plan, a spec or a line of code. After that, the misfit gets rationalized into "good enough" and locked in.

## Use when

- The ask is missing one of: who it serves, why now, what success looks like, what the binding constraint is.
- The request is conventional ("build me X", "make it faster") and unpacking it would mean guessing.
- Two reasonable values are in tension and nobody said which one wins: simple against flexible, cheap against fast.
- The requester asks for it: "interview me", "grill me", "are we sure".

## Do not use when

- The ask is self-contained: rename this, fix this typo, add this field.
- It is an information request ("how does this work").
- The requester has asked for speed over verification and the cost of being wrong is small.
- Confidence is already high. Run the stop test below before deciding it is not.

**This skill needs a live, responsive person.** In a batch job, a scheduled run or an unattended loop, an underspecified ask is a blocker to report, never a guess to make.

## Step 1: State a hypothesis with a confidence number

Before asking anything, write your best read of the goal in one sentence and a number from 0 to 100.

```
HYPOTHESIS: you want to know whether this week's release is healthy, and "dashboard" was the word that came to mind. Confidence: 45%. Unresolved: who reads it, and how often.
```

The number forces honesty. A high number you cannot defend is worse than a low one. Below about 70, add the reason on the same line: what is still missing. That line tells the requester exactly what the interview has to surface.

## Step 2: One question at a time, with a guess attached

```
Q: <one question>
My guess: <your answer, and why>
```

Wait for the reaction before the next question.

One at a time, because a batch gets skimmed, because the third question usually depends on the first answer, and because the requester's attention for careful thinking is finite. Attached guesses, because reacting is faster than generating, because a guess you can be visibly wrong about keeps you honest, and because the point of the interview is to expose your assumptions.

The failure mode of guessing is a polite requester agreeing to be agreeable. Be visibly willing to be wrong, and sometimes guess in the direction you expect to be pushed back on.

## Step 3: Separate want from should-want

The dangerous answers are the ones that sound like a thoughtful answer rather than a real one:

- Best-practice language with no specifics: scalable, clean architecture, robust.
- Deferring to convention: "the way most apps do it".
- "I should probably", "I think I am supposed to", "good practice says".
- A buzzword used as the goal.

When one arrives, ask:

> If you did not have to justify this to anyone, what would you actually want?

That question often does more than the previous five.

## Step 4: Restate in their words

Write back five to eight lines, using their vocabulary, structured so each line can be confirmed or corrected:

```
Outcome:   <what exists when this is done>
User:      <who it serves>
Why now:   <what made this urgent>
Success:   <the observable condition>
Constraint:<the binding limit>
Out of scope: <what this deliberately does not do>
```

The "Out of scope" line is not optional. Half of misalignment is silent disagreement about what is not being built.

## Step 5: Get an explicit yes

These are not yes:

| Answer | What it means | What to do |
|---|---|---|
| "Whatever you think is best" | Delegation, not a decision | Offer two concrete options as a choice |
| "Sounds good" | Ambiguous | Ask "anything you would refine?" |
| "Sure, let us go" | Often a polite exit | Same follow-up |
| Silence, then "okay, start" | The requester gave up on the interview | Ask whether something was missed |

A correction is folded in and the restate is repeated. Loop until the yes is explicit.

## Step 6: Stop

When the yes arrives, deliver the confirmed statement, name the next step (a spec with `se-write-spec`, or a one-pager with `se-refine-idea`), and stop. Do not start the next skill in the same turn. The requester chooses.

## The stop test

Done means you can answer yes to:

> Can I predict the requester's reaction to the next three questions I would ask?

If yes, stop and restate. If no, ask the next question. If several rounds pass and the answer is still no, the ask itself is the problem. Say so: "I have asked six questions and still cannot predict your answers. Something foundational is missing. Shall we step back?"

## Rules

- One question per message.
- Every question carries a guess.
- No spec, plan or code before an explicit yes on the restate.
- An intent document is saved only after the yes. Saving it implies an agreement that has not happened.
- The confirmed intent is what downstream work cites, not the original vague ask.

## Exit criteria

- A hypothesis with a confidence number was stated first.
- Every confidence below 70 carried a reason.
- Questions went one at a time, each with a guess.
- At least one want-versus-should-want probe ran when a conventional answer appeared.
- A six-line restate was written, including "Out of scope".
- An explicit yes was received.
- If the intent persists, `docs/intent/<topic>.md` exists.

## Red flags

- Three or more questions in one message.
- A question with no hypothesis attached.
- Accepting "whatever you think" as the answer.
- A spec or task list before the restate was confirmed.
- A confidence number below 70 with no reason.
- Confidence that does not move across rounds.
- A restate with no "Out of scope" line.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The ask is clear enough" | If you cannot write the desired outcome in one sentence, it is not. |
| "Questions waste their time" | Four questions cost minutes. Building the wrong thing costs the whole build. |
| "I will figure it out as I build" | After code exists, a correction costs ten times more. |
| "They said whatever I think, so I decide" | That is delegation. Offer two concrete options and let them pick. |
| "I should give them options instead" | Options help someone who knows what they want. They do not yet. |
| "Attaching a guess leads them" | Leading is the point. The risk is sycophancy, and being openly wrong handles it. |
