#!/usr/bin/env bash
# scrub-check.sh - look for personal details before you publish a fork.
# Usage: scripts/scrub-check.sh [path]   (default: the repo root)
# Exits 1 if anything suspicious is found. It's a safety net, not a guarantee:
# read your files too.
set -uo pipefail

TARGET="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
found=0

check() { # check "label" "regex" [extra grep flags]
  local hits
  hits="$(grep -rnIE ${3:-} "$2" "$TARGET" \
      --exclude-dir=.git --exclude-dir=build \
      --exclude=scrub-check.sh --exclude=scrub-words.txt 2>/dev/null || true)"
  if [ -n "$hits" ]; then
    echo "== $1"
    echo "$hits"
    echo
    found=1
  fi
}

check "Email addresses"        '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
check "Google Drive ids/links" '(drive|docs)\.google\.com/[^ )]*|/d/[A-Za-z0-9_-]{20,}|\b1[A-Za-z0-9_-]{27,43}\b'
check "Claude ids"             '\b(trig|cmsg|chan|cse|session|task)_[A-Za-z0-9]{10,}'
check "IP addresses"           '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b'
check "Phone numbers"          '\(?\b[0-9]{3}\)?[-. ][0-9]{3}[-. ][0-9]{4}\b'
check "Secrets / tokens"       '(api[_-]?key|secret|token|password)[[:space:]]*[:=][[:space:]]*[^[:space:]<{]+'
check "Home paths"             '/home/[a-z][a-z0-9_-]+/|/Users/[A-Za-z][A-Za-z0-9_-]+/'

# Add your own words (your name, school, server names) to scripts/scrub-words.txt,
# one per line. That file is ignored by git so it never gets published.
WORDS="$(dirname "$0")/scrub-words.txt"
if [ -f "$WORDS" ]; then
  while IFS= read -r w; do
    [ -z "$w" ] && continue
    check "Your word: $w" "$(printf '%s' "$w" | sed 's/[][\.*^$/]/\\&/g')" -iw
  done < "$WORDS"
fi

if [ "$found" -eq 0 ]; then
  echo "Clean: nothing suspicious found in $TARGET"
else
  echo "Review the lines above before you publish."
fi
exit "$found"
