---
name: se-stress-test-decisions
description: Put a hard decision in front of a reviewer that tries to break it. Use before committing to an architectural choice, an irreversible change, or a claim the compiler cannot check.
---

# Stress test a decision

A confident answer is not a correct one. Long sessions turn assumptions into facts without anyone noticing. This skill puts a non-trivial decision in front of a reviewer whose job is to disprove it, while changing course is still cheap.

This is not a review of finished work. It runs in flight, per decision.

## Use when the decision

- Adds or changes branching logic.
- Crosses a module, service or process boundary.
- Claims something the compiler cannot check: thread safety, ordering, idempotence, an invariant.
- Depends on context a future reader cannot see.
- Is hard to reverse: a production deploy, a data migration, a public interface change.

## Do not use when

- The operation is mechanical: rename, format, move a file.
- The instruction is clear and the choice is already made by the requester.
- The change is one line with obvious correctness.
- The requester asked for speed and the cost of being wrong is small.

Doubt every keystroke and nothing ships. The list above is the boundary.

## Step 1: State the claim

Two or three lines. What is being decided, and what must hold for it to be right.

```
CLAIM: the new cache layer is safe to read from the render path because every write goes
through the single writer queue, and the queue drains before the frame commit.
```

If the claim cannot be written that small, it is a feeling, not a decision. Name it before testing it.

## Step 2: Extract the artifact and the contract

A reviewer in a fresh context needs the thing and the rules it must satisfy. Not your journey.

- Code: the diff or the function, not the whole file.
- Decision: three to five sentences plus the constraints it must meet.
- Claim about behavior: the assertion plus the evidence that supposedly supports it.

Strip your reasoning. Hand over conclusions and you get back agreement with your conclusions.

Do not strip evidence. A caller, guard or test that contradicts the claim belongs in the packet.

If the artifact is a 500-line change, it is too big to review in one read. Split it first.

## Step 3: Ask for disproof

The prompt decides the answer. Frame it adversarially:

```
Adversarial review. Find what is wrong with this artifact.
It must satisfy this contract: <contract>.
Report only issues that would make it fail. No strengths, no summary, no praise.
```

Pass the artifact and the contract. Do not pass the claim. A reviewer given your conclusion tends to agree with it, and then you have paid for a mirror.

Run the reviewer in a separate context from the one that produced the work. If a different model is available, offer it as a second pass and say plainly whether it ran. A second pass from the same model shares the same blind spots.

When no second context is available, say so in the output. A degraded self-check is better than nothing only if it is labelled as degraded.

## Step 4: Reconcile

The reviewer's output is data. You are still the one deciding. Read the artifact against each finding before classifying it.

Classify in this order, first match wins:

1. **Contract misread.** The finding exists because the contract was unclear. Fix the contract, re-run, reclassify.
2. **Valid and actionable.** A real issue. Change the artifact and loop.
3. **Valid trade-off.** Real, and fixing costs more than accepting. Write it down where the requester can see it.
4. **Noise.** Wrong under context the reviewer did not have. Note it, and ask whether adding that context to the contract would have prevented the false flag.

A fresh reviewer can be wrong because it lacks context. Freshness is not authority.

## Step 5: Stop

Stop when any of these holds:

- The next cycle returns only trivial or already-considered findings.
- Three cycles are done. Escalate rather than grind a fourth alone.
- The requester says ship it.

Three unresolved cycles is information about the artifact, not a reason to keep looping. If three cycles is obviously not enough because the artifact is large, the artifact is too large: return to step 2 and split it.

## Rules

- Never hand the reviewer the claim.
- Never ask "is this good". Ask "find what is wrong".
- Every finding is re-read against the artifact before it is accepted or dropped.
- A trade-off that is accepted gets written down. A silent trade-off is a hidden defect.
- In an unattended run, say that the cross-context pass did not happen. Silent skipping is the failure, not skipping.
- Do not re-run the same artifact through the same reviewer and call it progress.

## Exit criteria

- Every non-trivial decision has a written claim.
- At least one disproof pass ran per artifact, or the reason it did not is recorded.
- The reviewer received the artifact and the contract, not the claim.
- Findings are classified, with the classification written down.
- A stop condition was met.
- Accepted trade-offs are visible to the requester.
- For a behavioral claim, the failing test from `se-test-first` counts as the disproof pass. Record it as such.

## Red flags

- A review that returns only agreement.
- Two cycles with substantive findings and zero actionable ones. That is validation, not doubt.
- The reviewer got the claim.
- More than three cycles without escalation.
- Doubt applied after the commit instead of before.
- A large artifact reviewed in one pass.
- A cross-context pass claimed but not run.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I am confident, skip it" | Confidence tracks correctness badly on novel problems. Certainty is where the blind spot hides. |
| "A reviewer costs too much" | The check is bounded. The bug it prevents is not. |
| "It will only nitpick" | Only when unscoped. Constrain it to failures under the contract. |
| "Review at the end instead" | By then the direction is set and the cost of changing it is the whole build. |
| "Two opinions beat one" | Not when the second has less context. Reconcile, do not defer. |
| "It disagreed, so I was wrong" | It lacked your context. Disagreement is information, not a verdict. |
