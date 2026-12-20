# Rust patterns

The smallest correct version of each rule in `SKILL.md`.

## Newtype with a checked constructor

```rust
// Wrong: any f64 is a Meters, and a Feet value type-checks as one
fn distance(m: f64) -> f64 { m }

// Right: the invariant is in the type, and the only way in is checked
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Meters(f64);

impl Meters {
    pub fn new(value: f64) -> Result<Self, InvalidDistance> {
        if !value.is_finite() || value < 0.0 {
            return Err(InvalidDistance(value));
        }
        Ok(Self(value))
    }

    pub fn get(self) -> f64 { self.0 }
}
```

The field is private. A `pub` field would let anyone construct `Meters(-1.0)`.

## Result instead of panic

```rust
// Wrong: a library takes the process down
pub fn parse_port(raw: &str) -> u16 {
    raw.parse().unwrap()
}

// Right: the caller decides
pub fn parse_port(raw: &str) -> Result<u16, PortError> {
    raw.parse().map_err(|_| PortError::NotANumber)
}
```

## An error the caller can match

```rust
use std::error::Error;
use std::fmt;

#[derive(Debug)]
pub enum PortError {
    NotANumber,
    OutOfRange(u32),
}

impl fmt::Display for PortError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::NotANumber => write!(f, "port is not a number"),
            Self::OutOfRange(n) => write!(f, "port {n} is out of range"),
        }
    }
}

impl Error for PortError {}
```

## Exhaustive match

```rust
// Wrong: a new variant is silently ignored
match event {
    Event::Open => handle_open(),
    _ => {}
}

// Right: the compiler fails when a variant is added
match event {
    Event::Open => handle_open(),
    Event::Close => handle_close(),
    Event::Error(e) => handle_error(e),
}
```

## Slices in parameters

```rust
// Wrong: forces the caller to own a String or a Vec
fn join(parts: &Vec<String>) -> String { parts.join(",") }

// Right: accepts both, borrows only
fn join(parts: &[String]) -> String { parts.join(",") }
```

## `unsafe` with a stated invariant

```rust
/// Returns the first element.
///
/// # Safety
///
/// The caller must guarantee `items` is not empty. The slice is indexed at 0
/// without a bounds check, so an empty slice is undefined behavior.
pub unsafe fn first_unchecked<T>(items: &[T]) -> &T {
    items.get_unchecked(0)
}
```
