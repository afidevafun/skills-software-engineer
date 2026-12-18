#!/usr/bin/env bash
# Diff-scoped guard for the floor in CONSTRAINTS.md.
# Exit 0: clean. Exit 1: violation found. Exit 2: could not determine.
# Usage: bash scripts/bar-guard.sh [base-ref]   (diffs base against the working tree)
set -uo pipefail

base="${1:-}"
if [ -z "$base" ]; then
  if git rev-parse --verify --quiet origin/HEAD >/dev/null; then
    base="$(git merge-base HEAD origin/HEAD)"
  elif git rev-parse --verify --quiet HEAD~1 >/dev/null; then
    base="HEAD~1"
  else
    echo "bar-guard: no base ref to diff against" >&2
    exit 2
  fi
fi

diff="$(git diff "$base")" || { echo "bar-guard: git diff failed" >&2; exit 2; }
added="$(printf '%s\n' "$diff" | grep '^+' | grep -v '^+++')"

status=0
fail() { printf 'VIOLATION: %s\n' "$1"; status=1; }
note() { printf 'NOTE: %s\n' "$1"; }

# 1. A test was made easier.
if printf '%s\n' "$added" | grep -qE '\b(it|test|describe)\.(skip|only)\(|\bxit\(|\bxdescribe\(|\btest\.todo\('; then
  fail "skipped or exclusive test added; unskip it or get an exception recorded"
fi

# 2. A checker was silenced.
if printf '%s\n' "$added" | grep -qE '@ts-(ignore|nocheck)|eslint-disable|istanbul ignore|stryker disable|nosemgrep|gitleaks:allow'; then
  fail "suppression added; record a reason, an owner and an expiry in CONSTRAINTS.md"
fi

# 3. A test file was deleted.
if printf '%s\n' "$diff" | grep -qE '^deleted file mode'; then
  if printf '%s\n' "$diff" | grep -E '^--- a/' | grep -qE '(^|/)(test|tests|__tests__|spec)/|\.(test|spec)\.[a-z]+$'; then
    fail "test file deleted; confirm this was intended and approved"
  fi
fi

# 4. The bar itself was weakened.
if printf '%s\n' "$diff" | grep -qE '^\+\+\+ b/CONSTRAINTS\.md'; then
  if printf '%s\n' "$diff" | grep -qE '^-[^-].*(>=|at least|at most|%)'; then
    fail "CONSTRAINTS.md threshold changed in this change; review it as its own change"
  fi
fi

# 5. Work is unfinished.
if printf '%s\n' "$added" | grep -qE '^\+.*\b(TODO|FIXME)\b'; then
  note "TODO or FIXME added; confirm it is not standing in for the implementation"
fi
if printf '%s\n' "$added" | grep -qE '^\+\s*catch\s*\([^)]*\)\s*\{\s*\}'; then
  fail "empty catch block added; a swallowed failure is an unfinished unit"
fi

[ "$status" -eq 0 ] && echo "bar-guard: clean"
exit "$status"
