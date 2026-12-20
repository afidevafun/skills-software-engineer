---
name: se-apply-python-discipline
description: Make wrong states unrepresentable in Python, with a strict type check. Use for any .py change, and for a new module in a typed codebase.
---

# Python discipline

The type system is the cheapest place to make a bug impossible. Python's is optional, which means the discipline is a choice the project makes once, in its tool configuration, and every change then follows.

This applies to every `.py` change in a project that runs a strict type checker. It does not relax when a test already covers the behavior: the types are part of the change, and they follow `se-test-first` ordering. The failing test comes first, then the type that makes the intended shape possible, then the implementation.

## Use when

- Reading or editing any `.py` file.
- Data crosses into the program from outside: a request, a file, an environment variable, a message.
- A value has a small closed set of possibilities, and the code uses strings or integers to mean them.
- A module boundary is about to be defined between two packages.

## Do not use when

- **The project does not use Python.** This skill does not apply at all. Nothing in it is a requirement for a TypeScript, Go, Rust or any other codebase.
- **The project does not run a type checker.** The typing rules here depend on `mypy` or `pyright` failing the build. Without one, half of them are unenforceable prose. Add the checker first, as a unit of its own, then apply this skill.
- In a project without a type checker, the workflow still runs: `se-test-first` writes the failing check, `se-design-interfaces` owns the contract at the boundary, and `se-simplify-code` owns readability.

## The rules

| Rule | What it means | Source |
|---|---|---|
| Annotate every public function | Parameters and return types on every function, method and module-level constant that other modules import. | PEP 484, PEP 526, Google pyguide |
| Strict checker, clean | `mypy --strict` or pyright in strict mode exits zero. The setting lives in the project config, not in a command someone remembers. | mypy docs, pyright docs |
| No implicit `Optional` | `x: str = None` is wrong. Write `x: str | None = None`. The checker rejects the first under strict settings. | PEP 484, mypy `no_implicit_optional` |
| `Any` only at the edge, narrowed at once | A parsed boundary value may arrive as `Any`; the next statement narrows it. When you mean "any object", write `object`, which is not a free pass. | PEP 484 |
| Enums for a closed set | A parameter that accepts three strings is an `Enum`, or a `Literal` for a small closed set. No magic strings, no magic integers. | enum docs, Google pyguide |
| Frozen records for value data | A value with fields is a `@dataclass(frozen=True)` or a `NamedTuple`, so it cannot be mutated after construction and compares by value. | dataclasses docs |
| Protocols at the boundary | Type a dependency by the methods you call, not by the class it inherits. `Protocol` keeps the boundary structural and lets a test double pass without inheriting anything. | PEP 544 |
| Never a bare `except:` | Catch the narrowest exception that can actually be raised. A bare except also swallows `KeyboardInterrupt` and `SystemExit`. | PEP 8, exceptions docs |
| Re-raise with context | `raise ConfigError(path) from err` keeps the original traceback attached. `raise ... from None` only when the original is genuinely noise, and say why. | PEP 3134 |
| No mutable default arguments | `def f(items=[])` shares one list across every call. Use `None` and create the value inside. | Python FAQ |
| No mutable module state | Module-level constants are `UPPER_CASE` and never rebound. A module-level list that functions append to is a hidden global. | PEP 8, Google pyguide |
| `assert` is not validation | `assert` disappears under `python -O`. Validate external input with an explicit check that raises. | simple statements reference |
| Names and layout from PEP 8 | `snake_case` functions and variables, `CapWords` classes, `UPPER_CASE` constants, four-space indent, the project's configured line length. | PEP 8 |

Examples for each rule are in `references/patterns.md`.

## Where this skill stops

This skill owns language-level discipline only.

- The order of work, and the failing check before the code, is `se-test-first`.
- The shape of a contract between two modules, and its error semantics, is `se-design-interfaces`.
- Whether a change should merge is `se-review-change`.

A rule that belongs to one of those does not get restated here.

## Exit criteria

- `ruff check .` exits zero, and `ruff format --check .` exits zero.
- `mypy --strict <package>` or the project's pyright strict command exits zero.
- `pytest -q` exits zero.
- `grep -rn "except:" --include="*.py" .` returns nothing new.
- `grep -rnE "def .*=(\[\]|\{\})" --include="*.py" .` returns nothing new.
- `grep -rn "type: ignore" --include="*.py" .` shows only lines with a reason and a link, or nothing new.
- `grep -rn "Any" --include="*.py" .` shows only boundary uses, each narrowed within a few lines.
- `scripts/verify.sh` exits zero.

## Red flags

- A bare `except:` or an `except Exception: pass`.
- A mutable default argument.
- `# type: ignore` added to make the checker quiet, with no reason.
- `Any` at a boundary that then flows through the module untouched.
- `Optional[str]` used to mean "unset" and also "empty", so callers cannot tell them apart.
- A parameter typed `str` that accepts four known values, checked by an `if` chain.
- `assert` guarding a request field.
- A module-level list that several functions mutate.
- Tests that construct a value the production constructor would reject.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Types slow me down" | They slow this change and shorten every later one. |
| "This file is too dynamic to type" | Then the file is doing too much. Split it, or isolate the dynamic part behind a typed boundary. |
| "It is only a script" | Scripts become cron jobs and imports. The annotation costs one line. |
| "`Any` is fine here" | At a boundary, briefly. Everywhere else it silently disables the checker for everything downstream. |
| "We validate at runtime anyway" | Then the validation produces a typed value, and the type is what the rest of the module trusts. |
| "The tests cover it" | Tests cover the cases someone thought of. The checker covers the shapes. |
| "Mypy is too strict for this codebase" | Then the strictness is a ratchet: turn it on for the package being changed, and let it grow. |

## Sources

Every rule above comes from one of these. A rule that cannot be traced here does not belong in this skill.

- PEP 8, Style Guide for Python Code: https://peps.python.org/pep-0008/
- PEP 484, Type Hints: https://peps.python.org/pep-0484/
- PEP 526, Syntax for Variable Annotations: https://peps.python.org/pep-0526/
- PEP 544, Protocols: https://peps.python.org/pep-0544/
- PEP 3134, Exception Chaining: https://peps.python.org/pep-3134/
- Google Python Style Guide: https://google.github.io/styleguide/pyguide.html
- `dataclasses`: https://docs.python.org/3/library/dataclasses.html
- `enum`: https://docs.python.org/3/library/enum.html
- `typing`, including `Any` and `object`: https://docs.python.org/3/library/typing.html
- Built-in exceptions: https://docs.python.org/3/library/exceptions.html
- The `assert` statement: https://docs.python.org/3/reference/simple_stmts.html
- Python FAQ, shared default values: https://docs.python.org/3/faq/programming.html
- mypy command line, including `--strict` and `no_implicit_optional`: https://mypy.readthedocs.io/en/stable/command_line.html
- Ruff, rules and formatter: https://docs.astral.sh/ruff/ and https://docs.astral.sh/ruff/rules/
- pytest: https://docs.pytest.org/en/stable/
