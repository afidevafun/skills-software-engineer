---
name: se-apply-typescript-discipline
description: Make wrong states impossible to write in TypeScript, not just unlikely. Use for any .ts or .tsx change, especially at a boundary where outside data becomes a trusted type.
---

# TypeScript discipline

The type system is the cheapest place to make a bug impossible. Every rule here exists to remove a state that should not be representable, or to make the compiler catch what a test would only catch sometimes.

This applies to every `.ts` and `.tsx` change. It does not relax when a test already covers the behavior: the types are part of the change, and they follow `se-test-first` ordering. The failing test comes first, then the type that makes the intended shape possible, then the implementation.

## Use when

- Reading or editing any `.ts` or `.tsx` file.
- Data crosses into the program from outside: a request, a file, an environment variable, a message.
- A union grows a variant, or a boolean flag starts multiplying.

## Do not use when

- **The project does not use TypeScript.** This skill does not apply at all. Nothing in it is a requirement for a JavaScript, Python, Go, Rust or any other codebase, and none of its rules should be translated into another language's idioms here.
- In a project without TypeScript, the workflow still runs: `se-test-first` writes the failing check, `se-design-interfaces` owns the contract at the boundary, and `se-simplify-code` owns readability. Those three carry the same intent without the type system.
- The change is a `.js` file in a project that also uses TypeScript. The rules apply to the `.ts` and `.tsx` files the change touches, and to a `.js` file only when the project's own configuration type-checks it.

## The rules

| Rule | What it means |
|---|---|
| Discriminated unions | Model variants with a literal discriminant (`kind`) so impossible states cannot be represented. No bags of optional fields. |
| Branded types | Brand a primitive with `& { readonly __brand: "X" }` so two ids cannot be swapped. Validate once at the boundary. A brand comes from a verifying type guard (`input is AgentId`), never from `as`. |
| Constructive modeling | Build the shape so the illegal value cannot be constructed. `[T, ...T[]]` for non-empty, `[T, T][]` for pairs, `start` plus `duration` for a range. |
| Simplest total type | Keep `T[]` while every operation on it stays total. Strengthen to `NonEmpty<T>` only where the loose type forces `!`, a cast, or a "cannot happen" throw. |
| `unknown` over `any` | External data is `unknown`. Narrow before use. |
| Schemas before guards | Before hand-writing a property-by-property guard, use the repository's runtime schema library and infer the type from the schema (`z.infer`). One schema, one type, no drift. |
| No `as` casts | Every `as` is a runtime crash waiting. Cast only after validation has proven the claim. |
| Narrowing hierarchy | Discriminant switch, then `in`, then `typeof`/`instanceof`, then a user-defined guard, then `as` as last resort. |
| Type guards | A guard must verify what it claims. A lying guard is worse than `as`, because the bug hides behind a name that says it is safe. Name them `isX` or `hasX`. |
| Exhaustiveness | In the default arm, `const _exhaustive: never = x;` so a new variant is a compile error, not a silent fall-through. |
| `satisfies` over `as` | Validates the value without widening literal types. |
| Boundary validation | Parse where data crosses in, into a named domain type. `Record<string, unknown>` stops at that parse. Trust types inside. |
| Schema-derived types | Reach for `Pick`, `Omit`, `Parameters`, `ReturnType`, `Awaited`, `typeof` before declaring a new interface. |
| Object arguments | Pass an object, not positional arguments, so order is self-documenting. Skip on hot paths: per-frame render, tokenizers, parsers. |
| Real tests | Do not mock what you can run. Prefer the framework's real primitives and verify UI in a running build. Mock only what cannot run locally. |
| Structured telemetry | Use the structured logger with enough context to debug from an id. No `console.log` in shipped code. |

Worked examples for every rule are in `references/patterns.md`.

## Boundary rule

Data from outside is `unknown` until it is parsed. Outside means: a request body, a query string, a header, `JSON.parse`, `postMessage`, IPC, a file, an environment variable, a database row, a third-party response.

```
unknown  →  schema.parse  →  named domain type  →  trusted everywhere inside
```

One parse, at the edge. Not a re-validation in every call chain. If a function deep inside needs a branded id, the brand came from the edge, not from a cast in the middle.

When the parse fails, the failure is data too: a typed error the caller can branch on, not a thrown string.

## Working with `as`

`as` appears when TypeScript cannot infer something. Before reaching for it, find out which case you are in:

| Cause | Fix |
|---|---|
| Missing discriminant | Add one, and switch to a discriminated union |
| Source type too wide (`Record<string, unknown>`) | Narrow it at the boundary |
| Untyped boundary | Parse with the schema that owns the shape |
| Genuinely inexpressible | A branded type, or `satisfies` |

An `as` that survives gets a comment saying what proved the claim. An `as` with no proof is a defect.

## Rules that interact with tests

- A test that needs an `as` to build its input is testing the wrong type. Fix the type or the factory.
- A test that mocks the schema parse is not testing the boundary.
- A branded type with no test for its guard is a brand with no proof. The guard is the test.

## Exit criteria

- `tsc --noEmit` exits zero, or the project's equivalent type command does.
- `grep -rn " as [A-Z]" <changed files>` shows only casts with a stated proof.
- `grep -rn ": any\|<any>" <changed files>` returns nothing new.
- Every external input is parsed once, at its boundary, into a named type.
- Every union switch has an exhaustiveness check in its default arm.
- No `console.log` in shipped code.
- `scripts/verify.sh` exits zero.

## Red flags

- `as` used to make an error go away.
- `any` at a boundary.
- Optional fields standing in for a variant.
- A type guard that returns true without checking the shape it claims.
- A new interface duplicating a generated or schema-derived type.
- Two branded ids of the same primitive that can be swapped.
- A boolean parameter that changes behavior (`doThing(true, false)`).
- A `!` non-null assertion added to satisfy the compiler.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The type is annoying, I will cast it" | The cast moves the failure from compile time to production. |
| "`any` is fine here, it is temporary" | Temporary types outlive the people who wrote them. |
| "The guard works, I tested it" | Then the guard has a test and a shape it actually checks. |
| "Optional fields are simpler than a union" | They allow the impossible combination, and every consumer has to guess which ones travel together. |
| "Branding is overkill" | Two ids of the same primitive get swapped once, in production, and it costs a day. |
| "The compiler is being pedantic" | The compiler is the cheapest reviewer in the pipeline. |
