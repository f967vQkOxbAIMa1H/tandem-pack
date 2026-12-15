#!/bin/sh
# validate-handoff.sh - check a new continuity log before the old one is archived.
# Usage: scripts/validate-handoff.sh NEW_LOG [OLD_LOG]
# Checks: required sections present, minimum length, version ordinal is
# exactly one higher than the old log's (when OLD_LOG is given).
# Exit 0 = pass, 1 = fail. Env: MIN_BYTES (default 1000).
# Inspired by the handoff-quality checks in angwdev/project-handoff.

NEW="$1"
OLD="${2:-}"
MIN="${MIN_BYTES:-1000}"
fail=0

if [ -z "$NEW" ] || [ ! -f "$NEW" ]; then
  echo "usage: validate-handoff.sh NEW_LOG [OLD_LOG]" >&2
  exit 2
fi

need() { # need "label" "regex"
  if grep -qiE "$2" "$NEW"; then
    echo "ok    section: $1"
  else
    echo "FAIL  missing section: $1"
    fail=1
  fi
}

need "RULES" '^##[[:space:]]+[0-9]*\.?[[:space:]]*RULES'
need "OPEN ITEMS" '^##[[:space:]]+[0-9]*\.?[[:space:]]*OPEN ITEMS'
need "WHAT WE TRIED / REJECTED" '^##[[:space:]]+[0-9]*\.?[[:space:]]*WHAT WE TRIED'
need "SESSION NOTES" '^##[[:space:]]+[0-9]*\.?[[:space:]]*SESSION NOTES'

size="$(wc -c < "$NEW" | tr -d ' ')"
if [ "$size" -ge "$MIN" ]; then
  echo "ok    length: $size bytes (min $MIN)"
else
  echo "FAIL  length: $size bytes is under the minimum of $MIN"
  fail=1
fi

# Version header looks like: **Name the 7th** - written ...
ordinal() { # ordinal FILE -> number, or empty
  grep -m1 -E '^\*\*.* the [0-9]+(st|nd|rd|th)\*\*' "$1" \
    | sed -E 's/.* the ([0-9]+)(st|nd|rd|th)\*\*.*/\1/'
}

newv="$(ordinal "$NEW")"
if [ -z "$newv" ]; then
  echo "FAIL  no version header like: **Name the 7th** - written <date>"
  fail=1
else
  echo "ok    version header: $newv"
  if [ -n "$OLD" ]; then
    if [ ! -f "$OLD" ]; then
      echo "FAIL  old log not found: $OLD"
      fail=1
    else
      oldv="$(ordinal "$OLD")"
      if [ -z "$oldv" ]; then
        echo "FAIL  old log has no version header"
        fail=1
      elif [ "$newv" -eq $((oldv + 1)) ]; then
        echo "ok    version incremented: $oldv -> $newv"
      else
        echo "FAIL  version is $newv but the old log is $oldv (expected $((oldv + 1)))"
        fail=1
      fi
    fi
  fi
fi

if [ "$fail" -eq 0 ]; then
  echo "PASS: safe to archive the old log."
else
  echo "FAILED: do not archive the old log yet." >&2
fi
exit "$fail"
