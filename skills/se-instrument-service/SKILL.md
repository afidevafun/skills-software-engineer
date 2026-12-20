---
name: se-instrument-service
description: Emit the telemetry that makes production behavior answerable. Use when adding logs, metrics, traces or alerts, or when shipping anything that will run in production.
---

# Instrument the service

Code nobody can observe is code nobody can operate. Observability is the ability to answer "what is this doing and why" from outside, using what the code emits. Instrumentation is written alongside the feature, the same way tests are. A feature that ships without it turns its first bug report into archaeology.

## Use when

- A feature will run in production.
- Adding a service, an endpoint, a background job or an integration.
- An incident took too long to diagnose because nobody could see what happened.
- Writing or reviewing alert rules.
- Reviewing a change that adds I/O, retries, a queue or a cross-service call.

## Do not use when

- A failure is happening right now. That is `se-debug-to-root-cause`; this skill is what makes the next one fast.
- The work is profiling measured slowness. That is `se-optimize-performance`.

## Step 1: Write the questions first

Telemetry without a question is noise. Before adding any, write two to four questions an on-call engineer will ask about this feature:

```
FEATURE: checkout payment retry
- When a retry succeeds, which provider error caused it?
- When a retry fails, is it the provider or our timeout?
- What share of checkouts need a retry, and did that change this week?
- For one slow checkout, which hop took the time?
```

If the questions cannot be named, you are not ready. You will log everything and learn nothing.

## Step 2: One signal per question

| Signal | Answers | Cost |
|---|---|---|
| Structured log | What happened in this specific case | Per event, grows with traffic |
| Metric | How often, how fast, in aggregate | Fixed per series, cheap to query |
| Trace | Where the time went across services | Per request, usually sampled |

Metrics tell you that something is wrong. Traces tell you where. Logs tell you why.

## Step 3: Logs

Log events, not prose. One JSON object per line, a stable event name, machine-readable fields.

```
wrong:  "Payment failed for user " + id + " with " + err
right:  { "event": "payment_failed", "provider": "stripe", "code": "card_expired",
          "attempt": 2, "request_id": "req_8f2c" }
```

Levels, used consistently:

| Level | Meaning | On-call action |
|---|---|---|
| error | An invariant broke, someone may need to act | Investigate |
| warn | Degraded but handled: a retry succeeded, a fallback ran | Watch the trend |
| info | A significant business event | None |
| debug | Diagnostic detail, off in production by default | None |

**A correlation id on every line.** Generate or accept a request id at the boundary and carry it through every log line, span and outbound call. Without it, interleaved logs cannot be reassembled into one request.

**An entry-point field when several things write to one sink.** A correlation id identifies a run; it does not say what started it. A job reached by a scheduler, a replay endpoint and a manual run produces interchangeable lines. Stamp the entry point where the run starts, next to the correlation id, and propagate both the same way, through queue metadata and headers. A field that merely correlates with the entry point is a hint, not an attribution.

**Never log a secret, a token, a password, or full personal data.** Allowlist fields, never log a whole request body. `se-harden-security` owns the rule; telemetry pipelines are a classic leak path.

## Step 4: Metrics

For request-driven services, instrument every endpoint and every external dependency with rate, errors and duration. For resources (queues, pools, hosts): utilization, saturation, errors.

Duration is a histogram, never an average. An average hides the 1% having a terrible time. Read p50, p95 and p99.

**Cardinality is the failure mode.** Every unique label combination is a separate series. Labels come from small fixed sets: the route template, the status class, the provider name.

```
fine as a label:  route="/api/tasks/:id"  status_class="5xx"  provider="stripe"
never:            user_id, raw URL, error message text
```

## Step 5: Traces

Use the vendor-neutral instrumentation standard the project already has, and let auto-instrumentation cover HTTP, gRPC and the common database clients. Add a manual span only around a meaningful internal unit of work, with the attributes on-call will filter by.

Propagate context across every async boundary: headers, queue metadata, a job payload. A gap ends the trace. Sample a low rate by default and keep every error where the backend supports tail sampling.

## Step 6: Alerts

Alert on what a user feels, not on causes.

```
symptom, page-worthy:  checkout error rate above 2% for 5 minutes
cause, dashboard:      CPU above 80%, queue depth growing
```

A cause-based alert fires when nothing is wrong and misses what you did not predict. A symptom-based alert fires exactly when people are hurt.

Every alert:

1. Is actionable. If the answer is "ignore it, it self-heals", delete it.
2. Links a runbook, even three lines: what it means, the first query to run, who to escalate to.
3. Has a threshold and a duration justified by the objective or by history, not by a guess.
4. Uses two severities: page (user-facing, act now) and ticket (degradation, act this week). A third tier becomes noise that teaches people to ignore all of them.

Runbooks live in `docs/runbooks/`, named after the alert, and are updated as part of closing every incident they were used in. A stale runbook builds false confidence.

## Step 7: Verify the telemetry itself

Instrumentation is code and can be wrong. Trigger the paths and look at the output.

- Force an error in staging, find it by correlation id, confirm the fields are structured and not `[object Object]`.
- Send test traffic, confirm the series appear with the expected labels and sane values.
- Follow one request across services, confirm no broken spans.
- Fire each new alert once by lowering its threshold, confirm the channel and the runbook link.

## Exit criteria

- The on-call questions exist, and each signal maps to one.
- All log output is structured, with stable event names and a correlation id on every line.
- Every sink written by more than one entry point carries an entry-point field, set where the run starts.
- A spot check of real output finds no secret, token or unredacted personal data.
- Rate, errors and duration exist for every new endpoint and dependency, with bounded labels.
- Latency is a histogram and p95 is queryable.
- One request can be followed end to end in the tracing view.
- Every new alert is symptom-based, links a runbook, and was fired once.
- An induced failure in staging was located from telemetry alone, without reading the source.
- `scripts/verify.sh` exits zero.

## Red flags

- A change adding retries, a queue or an external call with no new telemetry.
- Log lines built by string concatenation.
- No correlation id, so every line is an orphan.
- A metric labelled with a user id, a raw URL or an error message.
- Latency averaged.
- An alert that fires daily and gets acknowledged without action.
- A cause-based page while the user-facing error rate is unmonitored.
- Secrets or request bodies in logs.
- "It works on my machine" as the only evidence a production feature is healthy.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I will add logging once it works" | That becomes "after the first incident", the most expensive moment to find out you are blind. |
| "More logs means more observability" | Unstructured noise slows an incident down. Three queryable events beat three hundred prose lines. |
| "A print statement is fine for now" | It cannot be filtered, correlated or alerted on. |
| "We will read the dashboards when it breaks" | A dashboard built without a question shows everything except the answer. |
| "Alert on everything, tune later" | Tuning never happens. The noisy pager trains people to ignore the real page. |
| "User id as a label helps debugging" | It also takes down the metrics backend. |
| "Tracing is overkill for two services" | Two services already means latency questions logs cannot answer. |
