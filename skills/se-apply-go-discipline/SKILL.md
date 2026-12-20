---
name: se-apply-go-discipline
description: Handle every error, wrap it with context, and leak no goroutine. Use for any .go change, in a service or a library.
---

# Go discipline

Go makes the discipline visible: an ignored error, a goroutine with no owner and a copied mutex are all in the source, and the toolchain will find most of them. This skill is the set of rules that the tools enforce plus the few they cannot.

It applies to every `.go` change. It does not relax when a test already covers the behavior: the rules are part of the change, and they follow `se-test-first` ordering. The failing test comes first, then the code.

## Use when

- Reading or editing any `.go` file.
- Adding a function that can fail, which in Go means most of them.
- Starting a goroutine, or handing a value to another one.
- Defining or consuming an interface.
- Passing a `context.Context` through a call chain.

## Do not use when

- **The project does not use Go.** This skill does not apply at all. Nothing in it is a requirement for a TypeScript, Python, Rust or any other codebase.
- The change is generated code that the project regenerates. Fix the generator, not the output.
- In a project without Go, the workflow still runs: `se-test-first` writes the failing check, `se-design-interfaces` owns the contract, and `se-simplify-code` owns readability.

## The rules

| Rule | What it means | Source |
|---|---|---|
| Every error is checked | A returned error is handled, returned, or logged with a decision. `_ =` on an error is a defect unless the comment says why nothing can be done. | Go Code Review Comments, staticcheck |
| Wrap with context | `fmt.Errorf("loading config: %w", err)` adds what the caller needs and keeps the chain. Unwrap with `errors.Is` and `errors.As`, never with string matching. | Go 1.13 errors |
| Error strings are lowercase, no punctuation | They get composed into other messages. `"open config: permission denied"`, not `"Failed to open config."`. | Go Code Review Comments |
| No panic for expected failure | `panic` is for a programmer error the program cannot continue past. A library that panics on bad input takes the caller's process with it. | Effective Go, Go Code Review Comments |
| Interfaces belong to the consumer | Define the interface where it is used, with the methods that call site needs. Return concrete types from constructors. | Effective Go, Google Go Style, Uber guide |
| Small interfaces | One or two methods. An interface with eight methods is a class in disguise and cannot be faked in a test. | Google Go Style, Uber guide |
| The zero value is useful | Design a type so its zero value works: `var b bytes.Buffer` is ready. A constructor is for the cases where it cannot. | Uber guide, Effective Go |
| `context.Context` first, never in a struct | It is the first parameter, named `ctx`. Storing it in a struct hides the cancellation lifetime from every caller. | `context` docs, Go Code Review Comments |
| Every goroutine has an owner and an exit | Something waits for it, and something can cancel it. A goroutine started with no way to stop is a leak the race detector will not catch. | Uber guide, Effective Go |
| Naked returns only in short functions | A named return with a bare `return` in a long function makes the reader scroll to find what is returned. | Effective Go |
| No hidden setup in `init` | `init` runs before anything can report a failure and cannot be tested in isolation. Pass dependencies in. | Google Go Style |
| Do not copy a type that holds a mutex | Pass a pointer. `sync.Mutex` must not be copied after first use. | `sync` docs, Uber guide |
| `gofmt` decides formatting | No argument, no style debate. `gofmt -l` is the check. | gofmt docs |
| Race-free under `-race` | Any test that touches shared state runs with the detector. A race found once is fixed, not noted. | race detector |

## Where this skill stops

This skill owns language-level discipline only.

- The order of work, and the failing check before the code, is `se-test-first`.
- The shape of an interface across a package boundary, and its error semantics, is `se-design-interfaces`.
- Whether a change should merge is `se-review-change`.

## Exit criteria

- `gofmt -l .` prints nothing.
- `go vet ./...` exits zero.
- `staticcheck ./...` exits zero.
- `go test -race ./...` exits zero.
- `grep -rn "_ = " --include="*.go" .` shows only lines with a stated reason.
- `grep -rn "panic(" --include="*.go" .` shows only cases that are genuinely unrecoverable.
- `grep -rn "context.Context" --include="*.go" .` finds no context field inside a struct.
- `scripts/verify.sh` exits zero.

## Red flags

- An error returned and dropped.
- `fmt.Errorf("...: %v", err)` where `%w` was meant, so the chain is lost.
- A capitalized error string with a full stop.
- `panic` in a library, or on input the caller controls.
- An interface declared next to its only implementation, with the implementation's full method set.
- `context.Context` stored in a struct field.
- A goroutine started in a handler with no `errgroup`, `WaitGroup` or cancel.
- `init()` that opens a connection, reads a file, or sets a package-level variable another package reads.
- A `sync.Mutex` embedded by value in a struct that gets copied.
- A race that is known and left.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The error cannot happen here" | Then return it, or write the one line that says why it cannot, and let the next reader check. |
| "Wrapping is noise" | The chain is the only thing that tells a caller which layer failed. |
| "Panic is simpler" | It is simpler for the library and fatal for the process. |
| "The interface will be reused" | Define it at the second consumer, with the methods that consumer needs. |
| "A context in the struct is convenient" | It hides cancellation from every caller and outlives the request that created it. |
| "The goroutine exits eventually" | Eventually is not a lifetime. Give it a cancel and a wait. |
| "The race only shows under load" | That is what the detector is for. Run it. |
| "We can fix formatting later" | `gofmt` costs one command now and a diff review later. |

## Sources

Every rule above comes from one of these. A rule that cannot be traced here does not belong in this skill.

- Effective Go: https://go.dev/doc/effective_go
- Go Code Review Comments: https://go.dev/wiki/CodeReviewComments
- Google Go Style, the guide: https://google.github.io/styleguide/go/
- Google Go Style, decisions: https://google.github.io/styleguide/go/decisions
- Google Go Style, best practices: https://google.github.io/styleguide/go/best-practices
- Uber Go Style Guide: https://github.com/uber-go/guide/blob/master/style.md
- Working with Errors in Go 1.13: https://go.dev/blog/go1.13-errors
- `context`: https://pkg.go.dev/context
- `sync`, including the mutex copy rule: https://pkg.go.dev/sync
- `go vet`: https://pkg.go.dev/cmd/vet
- `gofmt`: https://pkg.go.dev/cmd/gofmt
- staticcheck checks: https://staticcheck.dev/docs/checks/
- The race detector: https://go.dev/doc/articles/race_detector
