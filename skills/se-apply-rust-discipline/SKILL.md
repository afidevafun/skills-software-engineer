---
name: se-apply-rust-discipline
description: Encode invariants in types, return Result, avoid panic. Use for any .rs change, in a library or a binary.
---

# Rust discipline

Rust hands you a type system strong enough to make whole classes of bug unwritable, and then lets you defeat it in one line with `unwrap`. This skill is the set of rules that keep the compiler's guarantees intact.

It applies to every `.rs` change. It does not relax when a test already covers the behavior: the rules are part of the change, and they follow `se-test-first` ordering. The failing test comes first, then the type that makes the intended shape possible, then the implementation.

## Use when

- Reading or editing any `.rs` file.
- A value has an invariant that the current type does not carry: a validated id, a unit, a non-empty list.
- Writing a public function that can fail.
- Adding an `unsafe` block.
- Defining an error type that callers must be able to branch on.

## Do not use when

- **The project does not use Rust.** This skill does not apply at all. Nothing in it is a requirement for a TypeScript, Python, Go or any other codebase.
- The code is inside a `#[test]`, a benchmark, or an example. `unwrap` and `expect` are for tests, where a panic is the failure report.
- In a project without Rust, the workflow still runs: `se-test-first` writes the failing check, `se-design-interfaces` owns the contract, and `se-simplify-code` owns readability.

## The rules

| Rule | What it means | Source |
|---|---|---|
| Newtype for an invariant | A validated id, a unit, a range: wrap the primitive so the wrong value cannot be passed. `struct Meters(f64)` cannot be handed where `Feet` is expected. | API Guidelines |
| Validate once, at construction | A private field plus a constructor or `TryFrom` impl is the only way in. After that the type is the proof, and no function below re-checks it. | API Guidelines, `TryFrom` |
| Return `Result`, do not panic | A library that panics on bad input takes the caller's process with it. `panic!` is for a broken invariant the type system could not express. | Rust Book, chapter 9 |
| No `unwrap` or `expect` on a path that ships | Use `?`, `ok_or`, `unwrap_or`, or a match that handles the failure. The lints that catch this are opt-in, so the discipline is the rule. | Clippy `unwrap_used`, `expect_used` |
| Errors are types, not strings | A public error implements `std::error::Error`, and callers can match on it. `Box<dyn Error>` in a public signature stops them branching. | API Guidelines, `std::error::Error` |
| Every `match` covers every variant | No `_ =>` that silently swallows a variant added later. The compiler's exhaustiveness check is the point; a catch-all throws it away. | Rust Book, chapter 6 |
| Ownership and lifetimes live in the signature | If a comment is needed to explain who owns a value or how long it lives, the signature is wrong. Express it in the type. | Rust Book, chapter 10 |
| `&str` and `&[T]` in parameters | Not `&String` and `&Vec<T>`. The slice accepts both, and the caller is not forced to give up ownership. | Clippy `ptr_arg` |
| `unsafe` needs a `# Safety` section | State the invariant the caller must uphold, and why the block maintains it. An `unsafe` block with no such section is undocumented risk. | Clippy `missing_safety_doc`, Rustonomicon |
| Derive the traits a public type should have | `Debug` on anything public, and `Clone`, `PartialEq`, `Eq`, `Hash` where the semantics genuinely hold. A public type with no `Debug` cannot be printed in a failure report. | API Guidelines |
| `#[must_use]` where ignoring the result is a bug | A function whose only effect is its return value says so in the type. | API Guidelines |
| Public items are documented | A library denies `missing_docs`, so a new public item cannot land undocumented. | rustc lints |
| `rustfmt` decides formatting | No style debate. `cargo fmt --check` is the gate. | rustfmt |
| Clippy clean at deny | `cargo clippy -- -D warnings`. A warning that is genuinely wrong for this code gets an allow with a reason on the same line. | Clippy |

## Where this skill stops

This skill owns language-level discipline only.

- The order of work, and the failing check before the code, is `se-test-first`.
- The shape of a trait or a module boundary, and its error semantics, is `se-design-interfaces`.
- Whether a change should merge is `se-review-change`.

## Exit criteria

- `cargo fmt --check` exits zero.
- `cargo clippy --all-targets -- -D warnings` exits zero.
- `cargo test` exits zero.
- `grep -rn "\.unwrap()\|\.expect(" src/` shows only tests, examples, or lines with a stated reason that the value cannot be absent.
- Every `unsafe` block has a `# Safety` section above it: `grep -rn "unsafe" src/` reviewed against `grep -rn "# Safety" src/`.
- `grep -rn "Box<dyn Error>" src/` finds none in a public signature.
- `scripts/verify.sh` exits zero.

## Red flags

- `unwrap()` in a request path, a parser, or anything a user can reach.
- `panic!` in a library, or `todo!()` left in a path that ships.
- `_ =>` in a match over a public enum.
- A comment explaining a lifetime instead of a signature that states it.
- `unsafe` with no `# Safety` section, or a safety note that restates the code.
- `&String` or `&Vec<T>` in a function signature.
- A public type with no `Debug`.
- A public error that is a `String` or a `Box<dyn Error>`.
- An `#[allow(clippy::...)]` with no reason.
- A newtype whose field is `pub`, so the invariant can be bypassed.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The value is always present here" | Then the type should say so, and the `unwrap` disappears. |
| "`expect` documents the assumption" | It documents it at the crash. A type documents it at compile time. |
| "This is an application, not a library" | A panic in a worker still takes the process. Applications fail, they do not crash. |
| "The catch-all arm is harmless" | It hides the variant someone adds next quarter, silently, at runtime. |
| "The comment explains the lifetime" | The next caller reads the signature, not the comment. |
| "`unsafe` is fine, I checked it" | Then the check belongs in a `# Safety` section where the next person can verify it. |
| "Clippy warnings are noise" | They are the compiler's second opinion, and `-D warnings` is what makes it binding. |
| "`Box<dyn Error>` is simpler" | Simpler for the writer, unusable for the caller who needs to know which error it is. |

## Sources

Every rule above comes from one of these. A rule that cannot be traced here does not belong in this skill.

- Rust API Guidelines: https://rust-lang.github.io/api-guidelines/
- Rust API Guidelines, checklist: https://rust-lang.github.io/api-guidelines/checklist.html
- Rust API Guidelines, naming: https://rust-lang.github.io/api-guidelines/naming.html
- Google Rust Style Guide: https://google.github.io/styleguide/rustguide.html
- The Rust Programming Language, error handling: https://doc.rust-lang.org/book/ch09-00-error-handling.html
- The Rust Programming Language, `match`: https://doc.rust-lang.org/book/ch06-02-match.html
- The Rust Programming Language, ownership: https://doc.rust-lang.org/book/ch04-00-understanding-ownership.html
- The Rust Programming Language, lifetimes: https://doc.rust-lang.org/book/ch10-03-lifetime-syntax.html
- Clippy lint list: https://rust-lang.github.io/rust-clippy/master/
- The Rustonomicon, what safe and unsafe mean: https://doc.rust-lang.org/nomicon/safe-unsafe-meaning.html
- `std::error::Error`: https://doc.rust-lang.org/std/error/trait.Error.html
- `std::convert::TryFrom`: https://doc.rust-lang.org/std/convert/trait.TryFrom.html
- rustc lint list, including `missing_docs`: https://doc.rust-lang.org/rustc/lints/listing/allowed-by-default.html
- rustfmt: https://docs.rs/rustfmt
