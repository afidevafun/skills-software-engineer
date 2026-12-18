#!/usr/bin/env bash
# Append one row to a decision log.
# Usage: log.sh <logfile> <phase> <decision> <why> <evidence> <result>
set -euo pipefail
[ "$#" -eq 6 ] || { echo "usage: log.sh <logfile> <phase> <decision> <why> <evidence> <result>" >&2; exit 2; }
log="$1"; shift

clean() {
  local v
  v="$(printf '%s' "$1" | tr '\t\n' '  ')"
  case "$v" in
    [=+@-]*) v="'$v" ;;
  esac
  printf '%s' "$v"
}

if [ ! -f "$log" ]; then
  printf 'ts\tphase\tdecision\twhy\tevidence\tresult\n' > "$log"
fi

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
{
  printf '%s\t' "$ts"
  clean "$1"; printf '\t'
  clean "$2"; printf '\t'
  clean "$3"; printf '\t'
  clean "$4"; printf '\t'
  clean "$5"; printf '\n'
} >> "$log"
