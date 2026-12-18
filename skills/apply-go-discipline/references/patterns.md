# Go patterns

The smallest correct version of each rule in `SKILL.md`.

## Wrap and unwrap

```go
// Wrong: the chain stops here
if err := load(path); err != nil {
    return fmt.Errorf("cannot load config: %v", err)
}

// Right
if err := load(path); err != nil {
    return fmt.Errorf("cannot load config: %w", err)
}

// Caller
if errors.Is(err, os.ErrNotExist) {
    return defaults()
}
```

## A typed error when the caller must branch

```go
type ValidationError struct {
    Field string
    Why   string
}

func (e *ValidationError) Error() string {
    return fmt.Sprintf("invalid %s: %s", e.Field, e.Why)
}

// Caller
var ve *ValidationError
if errors.As(err, &ve) {
    respond(422, ve.Field)
}
```

## The interface belongs to the consumer

```go
// In package report, which needs to read rows
type RowSource interface {
    Rows(ctx context.Context) ([]Row, error)
}

func Build(ctx context.Context, src RowSource) (Report, error) { ... }
```

The package that provides rows does not import the package that consumes them.

## Zero value ready to use

```go
type Counter struct {
    mu sync.Mutex
    n  int
}

func (c *Counter) Inc() {
    c.mu.Lock()
    defer c.mu.Unlock()
    c.n++
}
```

`var c Counter` works. No constructor needed.

## Context first, and a goroutine with an owner

```go
func (s *Service) Run(ctx context.Context) error {
    g, ctx := errgroup.WithContext(ctx)
    g.Go(func() error { return s.poll(ctx) })
    g.Go(func() error { return s.flush(ctx) })
    return g.Wait()
}
```

Every goroutine has a context that can cancel it, and `Wait` gives it an exit.

## No hidden init

```go
// Wrong: runs before anything can report a failure
func init() {
    db, _ = sql.Open("postgres", os.Getenv("DATABASE_URL"))
}

// Right
func New(ctx context.Context, dsn string) (*Store, error) {
    db, err := sql.Open("postgres", dsn)
    if err != nil {
        return nil, fmt.Errorf("open database: %w", err)
    }
    return &Store{db: db}, nil
}
```
