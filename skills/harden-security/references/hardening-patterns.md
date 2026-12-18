# Hardening patterns

The smallest correct version of each control. Adapt to the stack; the shape is the point.

## Parameterized query

```ts
// Wrong: the input is code
db.query(`SELECT * FROM tasks WHERE id = '${id}'`);

// Right: the input is data
db.query("SELECT * FROM tasks WHERE id = $1", [id]);
```

## Authorization on the resource

```ts
// Wrong: authenticated, not authorized
const task = await tasks.get(id);
return task;

// Right: ownership is checked on the row that is returned
const task = await tasks.getForUser(id, session.userId);
if (!task) return notFound(); // 404, not 403, so existence does not leak
return task;
```

## Session cookie

```ts
res.cookie("sid", token, {
  httpOnly: true,
  secure: true,
  sameSite: "lax",
  maxAge: 60 * 60 * 1000,
  path: "/",
});
```

## Headers

```ts
res.setHeader("Content-Security-Policy", "default-src 'self'; img-src 'self' data:; frame-ancestors 'none'");
res.setHeader("Strict-Transport-Security", "max-age=31536000; includeSubDomains");
res.setHeader("X-Content-Type-Options", "nosniff");
res.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
```

## Boundary parse

```ts
const Body = z.object({
  title: z.string().min(1).max(200),
  status: z.enum(["pending", "done"]),
});

const parsed = Body.safeParse(await req.json());
if (!parsed.success) {
  return res.status(422).json({ error: { code: "INVALID_BODY", details: parsed.error.issues } });
}
// only parsed.data is used below
```

## SSRF guard

```ts
import { isIP } from "node:net";
import { lookup } from "node:dns/promises";

const ALLOWED_HOSTS = new Set(["api.partner.example"]);

async function assertFetchable(raw: string): Promise<URL> {
  const url = new URL(raw);
  if (url.protocol !== "https:") throw new Error("scheme");
  if (!ALLOWED_HOSTS.has(url.hostname)) throw new Error("host");

  const addresses = await lookup(url.hostname, { all: true });
  for (const { address } of addresses) {
    if (isPrivate(address)) throw new Error("private address");
  }
  return url;
}
```

`isPrivate` must cover IPv4 loopback, link-local (169.254.0.0/16), private ranges, and IPv6 loopback, link-local and unique-local. Redirects stay off; a permitted host that redirects is not a permitted host. The lookup-then-fetch gap is real: for high-risk surfaces, connect to the resolved address and pin it.

## Destructive path guard

```ts
import { realpath } from "node:fs/promises";
import { sep } from "node:path";

async function assertDeletable(target: string, root: string, ownedBy: string) {
  const resolvedRoot = await realpath(root);
  const resolved = await realpath(target); // symlinks resolved before the check

  if (!resolved.startsWith(resolvedRoot + sep)) throw new Error("outside root");
  if (resolved.slice(resolvedRoot.length + 1).includes(sep) === false) {
    throw new Error("at the root itself");
  }
  if (await ownerOf(resolved) !== ownedBy) throw new Error("not owned");
  return resolved;
}
```

Refusal logs the rejected target and stops. There is no fallback path.

## Rate limit with a shared store

```ts
// One process: an in-memory map is a different limit per instance.
// Any multi-instance deployment: the counter lives in the shared store.
const key = `rl:login:${ip}`;
const hits = await store.incr(key);
if (hits === 1) await store.expire(key, 900);
if (hits > 10) return res.status(429).json({ error: { code: "TOO_MANY_ATTEMPTS" } });
```

## Secret rotation

A secret that reached a remote is compromised. Rotate it first, then purge history. Purging alone leaves the value valid everywhere it was copied.
