---
name: se-harden-security
description: Treat every external input as hostile and every authorization check as mandatory. Use for input handling, auth, sessions, uploads, outbound fetches, dependencies, personal data, or any AI feature.
---

# Harden security

Security is a constraint on every line that touches user data, authentication or an outside system, not a phase at the end. Controls added without a threat model are guesses, so this skill starts by asking how the thing would be attacked.

## Use when

- Building anything that accepts input from outside.
- Implementing authentication or authorization.
- Storing or transmitting personal or payment data.
- Integrating with an external service, a webhook or a callback.
- Adding file uploads.
- Auditing dependencies, or adding one.
- Adding an AI feature that takes untrusted text.

## Step 1: Threat model, five minutes

1. **Map the trust boundaries.** Where does untrusted data cross in: requests, form fields, uploads, webhooks, third-party responses, queue messages, model output. Also the values that look internal because the operating system handed them over: another process's command line or environment, a filename on a shared volume, a path in a job payload. Trust follows who wrote a value, not which channel delivered it.
2. **Name the assets.** Credentials, personal data, payment data, admin actions, money movement.
3. **Run STRIDE over each boundary.**

| Threat | Ask | Mitigation |
|---|---|---|
| Spoofing | Can someone impersonate a user or a service? | Authentication, signature verification |
| Tampering | Can data be altered in transit or at rest? | Integrity checks, parameterized queries, HTTPS |
| Repudiation | Can an action be denied later? | Audit log of security events |
| Information disclosure | Can data leak? | Encryption, field allowlists, generic errors |
| Denial of service | Can it be overwhelmed? | Rate limits, size caps, timeouts |
| Elevation of privilege | Can a user gain rights they should not have? | Authorization checks, least privilege |

4. **Write the abuse case next to the use case.** "How would I misuse this?" is the first test.

If the trust boundaries cannot be named, the feature is not ready to be secured.

## Three tiers

**Always.**

- Validate all external input at the boundary.
- Parameterize every query. Never build SQL, NoSQL or a shell command from a string.
- Encode output. Use the framework's auto-escaping and do not bypass it.
- HTTPS for all external traffic.
- Hash passwords with bcrypt (12 rounds or more), scrypt or argon2. Never store plaintext.
- Set security headers: CSP, HSTS, X-Frame-Options, X-Content-Type-Options.
- Session cookies are `httpOnly`, `secure`, `sameSite` lax or strict, with a bounded `maxAge`.
- Run the package manager's native audit against the committed lockfile before every release.

**Ask first.**

- A new authentication flow, or a change to auth logic.
- A new category of sensitive data.
- A new external integration.
- A change to CORS.
- A file upload handler.
- A change to rate limiting.
- Elevated permissions or a new role.

**Never.**

- Commit a secret.
- Log a password, a token, or a full card number.
- Treat client-side validation as a security boundary.
- Disable a security header for convenience.
- `eval` or `innerHTML` with user data.
- Keep an auth token in client-accessible storage.
- Expose a stack trace or an internal error to a user.

## Controls

**Injection and XSS.** Parameterized queries everywhere. Output through the framework's escaping. Where raw HTML is unavoidable, an allowlist sanitizer runs first.

**Authorization.** Check it on every request, not only authentication. The authenticated user must own or be permitted on this specific resource. An id in a path is not proof of access.

**Sessions.** Secret from the environment, never from code. `sameSite: none` sends the cookie cross-site, so it needs its own CSRF story.

**Headers and CORS.** Security headers on every response. CSP starts at `default-src 'self'` and gets tightened, never loosened. CORS is an explicit origin list from configuration, never `*` with credentials.

**Responses.** Strip sensitive fields before serializing: password hashes, reset tokens. Error bodies are generic; internals go to server logs.

**Validation.** One schema at the boundary: allowlisted shape, lengths, enums, formats. Reject with 422 and structured details. Downstream code uses only the parsed value, following `se-apply-typescript-discipline`.

**Uploads.** Allowlist MIME types, cap size, verify content by magic bytes where it matters. The extension proves nothing.

**Server-side fetches (SSRF).** Any URL a user influences can be aimed at an internal service: webhooks, import-from-URL, image proxies, link previews. Allowlist scheme and host, resolve every DNS record and reject private and reserved addresses (loopback, link-local `169.254.169.254`, private, unique-local, IPv4 and IPv6), and forbid redirects. That check still has a rebinding gap; for a high-risk surface, pin the resolved address or put a filtering proxy in front.

**Destructive operations on derived paths.** A delete, move or overwrite is only as safe as the value naming its target. A shape check proves the path is well formed, not that it is allowed. Before the call, require all three: the resolved target, with symlinks resolved, sits under an allowlisted root; it is at least one level below that root; and ownership evidence was read before the operation. On refusal, log the rejected target and stop. Never fall back to a broader default path.

**Rate limiting.** Limit the API generally and auth endpoints tightly, around ten attempts per fifteen minutes. Past one process, an in-memory counter silently becomes the limit times the instance count, or never fires at all on serverless. Back it with a shared store.

**Secrets.** From the environment. `.env.example` committed with placeholders, real `.env*` and key material gitignored, the staged diff grepped before every commit. A secret that reaches a remote is compromised the moment it lands: rotate first, then purge history.

**Dependencies.**

1. Find the installation boundary: the workspace root that owns the lockfile. A nested project only counts when it is outside that workspace. Corroborate the package manager field, the lockfile and CI, and stop on disagreement or competing lockfiles. Pin the manager version.
2. Block dependency install scripts before they first run. Bootstrap with scripts disabled or a documented fail-closed policy, read the pending script source, approve the minimum, commit the policy, and verify with a clean frozen install. Never blanket-approve.
3. Run the native audit against the committed lockfile before every release. Triage critical and high by reachability (runtime, build, test, deploy) and fix availability. Never apply forced remediation automatically: preview it, read the changelogs, test each upgrade. Every deferral gets a reason and a review date.
4. An audit matches known advisories. It does not catch a newly malicious or typosquatted package. Review a new dependency, the lockfile diff and the script policy together: ownership, maintenance, release age, provenance, transitive graph. Verify registry signatures where the tool supports it, and treat their absence as a reason to look, not proof of compromise.

**Personal data.** Hardening asks whether an attacker can read it. Privacy asks whether you should hold it at all.

- Classify each field as you add it: non-personal, personal, sensitive.
- Collect against a stated purpose. "Might be useful later" is breach scope, not a purpose. No personal data in telemetry.
- Set retention up front, then delete for real: stores, backups, caches, search indexes, analytics copies.
- Support export, correction and deletion for the jurisdictions that require it. Design the schema so one user's data is findable and erasable.
- Consent gates collection and third-party sharing, and is auditable. Sending personal data to an analytics, ad or model vendor is sharing, and needs an agreement. Region is configuration, not an assumption.

**AI features.** Calling a model adds a surface.

- Model output is untrusted input. Never into `eval`, a query, a shell, `innerHTML` or a file path. Parse defensively, validate against a schema, then encode.
- Prompts get hijacked. Text in the context can carry instructions. The system prompt is not a security boundary; permissions are enforced in code.
- Keep secrets, other tenants' data and the full system prompt out of the context. Scope tool permissions, validate every tool argument, confirm destructive actions. Cap tokens, request rate and recursion depth. Partition retrieval per tenant and validate documents before indexing.

`references/hardening-patterns.md` holds the smallest correct implementation of the patterns above, in framework-neutral form. Adapt it to the stack, and check the framework's own docs with `se-ground-in-sources`.

## Exit criteria

- The native audit has no unmitigated reachable critical or high finding, and CI preserves the lockfile and blocks unreviewed install scripts.
- `git log -p | grep -iE "api[_-]?key|secret|password\s*=" ` finds nothing new, and the staged diff is clean.
- Every external input is parsed at a boundary.
- Destructive filesystem operations resolve symlinks, then check root, depth and ownership.
- Every protected endpoint checks authentication and authorization.
- Security headers are present on a real response, checked in the browser.
- Error responses carry no internal detail.
- Rate limiting is active on auth endpoints and backed by a shared store where more than one instance serves traffic.
- Server-side fetches are allowlisted.
- Model output is validated and encoded where an AI feature exists.
- Personal data is classified, minimized and has a retention limit, and a deletion request works end to end.
- `scripts/verify.sh` exits zero.

## Red flags

- Input passed straight to a query, a shell or rendered HTML.
- A delete or overwrite whose target came from a payload or another process, guarded only by a path shape check.
- A secret in source or in history.
- An endpoint with no authorization check.
- Wildcard CORS, or CORS with credentials.
- An in-memory limiter behind more than one instance.
- A stack trace shown to a user.
- Competing lockfiles, non-reproducible installs, blanket-approved scripts.
- A user-supplied URL fetched without an allowlist.
- Model output in a query, the DOM, a shell or `eval`.
- Personal data with no purpose, no retention and no deletion path.
- "Delete my account" that flips a flag while the data lives on in five stores.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "It is an internal tool" | Internal tools get compromised, and they sit inside the perimeter. |
| "We will add security later" | Retrofitting costs ten times more, and the schema is already wrong. |
| "Nobody would try" | Scanners try automatically. |
| "The framework handles it" | The framework provides tools. Using them correctly is still the work. |
| "It is only model output, it is text" | That text can be a query, a script tag or a shell command. |
| "The audit passed" | Audits match known advisories. |
| "Collect it now, we might need it" | Data you do not hold cannot leak, be subpoenaed, or be mis-deleted. |
| "Deletion is a manual process" | Manual erasure misses backups, caches and analytics. |
