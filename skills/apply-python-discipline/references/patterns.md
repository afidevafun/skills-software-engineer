# Python patterns

The smallest correct version of each rule in `SKILL.md`.

## Annotate the boundary

```python
# Wrong: the shape is a comment
def load_config(path):
    ...

# Right: the shape is checked, and the caller knows what comes back
from pathlib import Path

def load_config(path: Path) -> dict[str, str]:
    ...
```

## No implicit Optional

```python
# Wrong under mypy strict: the default is not the annotation
def find(user_id: str = None) -> User | None: ...

# Right
def find(user_id: str | None = None) -> User | None: ...
```

## A closed set is an enum

```python
# Wrong: any string compiles, and a typo is a runtime bug
def set_status(task_id: str, status: str) -> None: ...

# Right
from enum import Enum

class Status(Enum):
    PENDING = "pending"
    DONE = "done"

def set_status(task_id: str, status: Status) -> None: ...
```

## A value is a frozen dataclass

```python
from dataclasses import dataclass

@dataclass(frozen=True)
class Money:
    amount_cents: int
    currency: str
```

Frozen means it cannot be mutated after construction, and two instances with the same fields compare equal.

## A dependency is a Protocol

```python
from datetime import datetime
from typing import Protocol

class Clock(Protocol):
    def now(self) -> datetime: ...

def is_expired(expires_at: datetime, clock: Clock) -> bool:
    return expires_at < clock.now()
```

A test passes a fake clock without inheriting anything.

## Exceptions

```python
# Wrong: swallows everything, including Ctrl-C
try:
    cfg = load(path)
except:
    cfg = {}

# Right: narrow, wrapped, with the cause attached
class ConfigError(Exception):
    pass

try:
    cfg = load(path)
except (OSError, ValueError) as err:
    raise ConfigError(f"cannot load config from {path}") from err
```

## No mutable default

```python
# Wrong: one list shared by every call
def add_tag(tag: str, tags: list[str] = []) -> list[str]:
    tags.append(tag)
    return tags

# Right
def add_tag(tag: str, tags: list[str] | None = None) -> list[str]:
    tags = [] if tags is None else tags
    tags.append(tag)
    return tags
```

## `assert` is not validation

```python
# Wrong: disappears under python -O
assert "email" in payload

# Right
if "email" not in payload:
    raise ValueError("payload is missing email")
```

## `Any` at the edge only

```python
def handle(raw: Any) -> None:
    data = parse_payload(raw)   # returns a typed value or raises
    process(data)               # everything below here is typed
```
