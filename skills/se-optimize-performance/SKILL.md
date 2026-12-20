---
name: se-optimize-performance
description: Measure before changing speed, and keep only what beats the noise. Use for a slow path, a performance budget, or any claim that something got faster.
---

# Optimize performance

Performance work without a measurement is guessing, and guessing adds complexity that buys nothing. Measure, find the limiter, fix that one thing, measure again, and revert anything that did not beat the noise.

## Use when

- A spec carries a budget: load time, response time, bundle size.
- Users or monitoring report slowness.
- Core Web Vitals sit below their thresholds.
- A change may have regressed a number.
- Someone claims a speedup and it is about to be believed.

## Do not use when

- There is no evidence of a problem. Premature optimization costs more than it gains.

## Targets

| Metric | Good | Needs work | Poor |
|---|---|---|---|
| LCP | at most 2.5s | at most 4.0s | over 4.0s |
| INP | at most 200ms | at most 500ms | over 500ms |
| CLS | at most 0.1 | at most 0.25 | over 0.25 |

## Step 1: Measure

Two views, both useful:

- **Synthetic**: a controlled run, repeatable, good for catching a regression in CI.
- **Field**: real users, real networks, the only proof that a fix helped anyone.

Before any run, write down the claim you expect to make, in the words you would ship: "export is 30% faster at p50 on the 60k-row dataset". The questions below test that sentence.

Read the measurement script. Note what it times, what it counts, and what it ignores. Check the machine: `uptime` and `nproc`. If the machine is busy, find what is running; if you cannot stop it, interleave the two sides so both see the same noise, and say so.

## Step 2: Find the limiter

Name what bounds the number. Profile in a run you do not report, because profilers slow the work down: CPU per process, a runtime profiler, I/O wait, syscall counts. Then map the hot spot to source.

Watch the load generator too. If it saturates first, you measured the load generator.

Common causes:

| Symptom | Likely cause |
|---|---|
| Slow LCP | Large images, render-blocking resources, a slow server |
| High CLS | Images without dimensions, late content, font shift |
| Poor INP | Heavy main-thread work, large DOM updates |
| Slow API | N+1 queries, a missing or unusable index, connection waits |
| Memory growth | Leaked references, unbounded caches, large payloads |
| CPU spikes | Synchronous heavy work, regex backtracking |

## Step 3: Fix the one thing

**Backend**

- **N+1 queries.** Fetch the relation in the same query, not in a loop.
- **Unbounded fetching.** Every list endpoint paginates with a limit and a stable order.
- **Queries that ignore their index.** "Add an index" is the guess; the query plan is the measurement. A sequential scan where you expected an index, a row estimate off by an order of magnitude, and a sort above the scan each call for a different fix. A bad estimate usually means stale statistics, so run `ANALYZE` before adding anything. Index for the shape of the query: equality columns first, then the range or sort column. A plain index does not help a low-selectivity dominant value (a partial index serves the rare one), a leading wildcard (trigram or full text), or a function on the column (index the expression). Every index taxes every write, and an index that did not change the plan is a revert.
- **Connection pool exhaustion.** The signature: every endpoint slows at once, time goes to waiting for a connection, the database shows mostly idle sessions. One pool per process, sized so instances times max stays under the database ceiling. Bigger is not faster, it moves the queue somewhere less visible. With unbounded instances, multiplex through a proxy instead of raising the maximum.
- **Caching.** Cache what is expensive to produce and read far more often than it changes. Caching an already-cheap call buys a network hop and a staleness bug. Pick the layer deliberately: in-process, shared, or a CDN. Every input that changes the response belongs in the key, including tenant, locale, permissions and flags: a key that omits the viewer is how one user sees another's data. Choose one invalidation strategy and state the acceptable staleness window. Guard hot keys: serve stale while one request recomputes, or coalesce concurrent misses. Never cache what must be fresh: balances, permissions, inventory at checkout.

**Frontend**

- **Images.** Every image declares width and height. The LCP image gets high fetch priority, a modern format and a responsive source set. Below-the-fold images lazy load and decode async.
- **Re-renders.** An object or function created during render is a new reference every time and re-renders every child that receives it. Hoist constants. Reserve memoization for work the profile shows is expensive, since overusing it is its own cost.
- **Bundle size.** Modern bundlers tree-shake named imports. The real gains are route-level splitting and lazy-loading heavy, rarely used features. Profile before changing import styles.

## Step 4: Verify, keep or revert

A fix is a hypothesis until it is re-measured, the same way the baseline was taken: same command, same conditions, same budget. A baseline on a cold cache against a result on a warm one measures the cache.

One change at a time. Three optimizations landed together produce one number nobody can attribute.

Beat the noise, not the mean. Repeat, and compare the delta with the run-to-run variance. A 3% gain inside a 5% spread is a different sample.

| Result | Action |
|---|---|
| Past the threshold, suite green | Keep, with before and after in the commit message |
| Inside the noise | Revert |
| Worse | Revert |
| Better, but a test went red | Revert. That is a regression wearing a win's clothing |

Neutral is a revert. This is the step people skip: the change is already written, discarding it feels wasteful, so it lands unmeasured and the codebase keeps complexity that never paid for itself.

Correctness gates the number. An "optimization" that wins by skipping validation, caching something that must be fresh, or dropping a load-bearing await is a regression.

## The seven questions

Run these before you report a number, and answer each with evidence from a run. For a quick ballpark the requester asked for, one run is enough: still check 4 and 7, and say it is one run.

1. **Why not double?** Name the limiter. If a change did not move the number, the limiter explains why, so find it before calling the change useless.
2. **Was it tuned?** Run both sides the way production runs them: release builds, production flags, pooling, caches as warm or cold as production sees them, the same versions and data. If one side runs on defaults, you compared configurations, not implementations.
3. **Did it break a limit?** Do the arithmetic against bandwidth, cores and cost per operation. Removing a piece that took 10% of the run makes the run at most about 11% faster. A result past a physical limit measured something else: a cache, a no-op, or a bug.
4. **Did it error?** Count failures and non-success responses, and check that outputs are correct, not merely present. Rejections are fast, timeouts and retries are slow. If the script does not count errors, add the count.
5. **Does it reproduce?** Run each side at least five times, alternating, so warmup, lazy initialization and drift favour neither. Report the median and the range.
6. **Does it matter?** Next to a micro result, measure the end-to-end path a person waits on, and report the micro result as a share of it.
7. **Did it even happen?** Confirm the work ran inside the timed region: the request arrived, the rows were written, the bytes were read, the result was used. Lazy code and timeouts produce numbers for work that never happened.

Call the verdict inconclusive when you claim a difference but cannot name the limiter, when a side ran untuned, or when you could not check 4 and 7. Name the gap.

## Keep a ledger

Reverted work leaves no trace in history, which is why the same dead idea returns next quarter. Keep a short table in the change description or in `PERF.md`:

| Idea | Baseline to result | Verdict | Why |
|---|---|---|---|
| Memoize the row component | INP 240 to 235ms | reverted | Inside noise |
| Virtualize the list | INP 240 to 90ms | kept | Long tasks gone from the trace |

## Guard against regression

Guard the metric a person feels, not every number available. A synthetic budget in CI catches a reproducible regression; field monitoring alerts on a real movement at p75. When either fires, take a fresh baseline before proposing a fix.

## Exit criteria

- Before and after numbers exist, with units, run count and range.
- The limiter is named.
- The result was re-measured the same way as the baseline.
- The gain exceeds the run-to-run variance.
- Changes that did not beat the baseline were reverted, not kept as neutral.
- The ledger includes the reverted attempts.
- Every new index has a plan before and after, and its write cost was considered.
- Every new cache states what it keys on and how it goes stale.
- The measured metric has a CI budget or a field monitor.
- `scripts/verify.sh` exits zero.

## Red flags

- An optimization with no profile behind it.
- A number quoted without a run count or range.
- Several optimizations measured together.
- A "win" that needed a test changed, skipped or deleted.
- An index added without a plan.
- A cache key that omits an input the response depends on.
- A pool size raised without finding what holds connections.
- The same failed experiment run again because nobody wrote it down.
- "It does not help but it does not hurt" kept.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "We will optimize later" | Obvious anti-patterns cost now; micro-optimizations can wait. |
| "It is fast on my machine" | Your machine is not the user's. |
| "This optimization is obvious" | Without a measurement you do not know. |
| "The query is slow, add an index" | Read the plan. The index may exist and be unusable, and every index taxes writes. |
| "Just cache it" | Caching a cheap call adds a hop and a staleness bug. |
| "Raise the pool size" | That moves the queue where you cannot see it. |
| "It did not help much but it does not hurt" | Neutral is a revert. You maintain it forever. |
| "We already wrote it, might as well keep it" | Sunk cost. The measurement does not care how long it took to write. |
