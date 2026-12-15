#!/bin/sh
# startup-brief.sh - print only what an agent needs from the bridge at startup.
# Usage: scripts/startup-brief.sh BRIDGE_FILE AGENT_NAME [N] [NOW]
#   AGENT_NAME  the agent reading (matches "## Requests for <AGENT_NAME>")
#   N           how many newest status lines to show (default 5)
#   NOW         "YYYY-MM-DD HH:MM" (default: current local time)
# Prints requests for AGENT_NAME that are unclaimed, expired, or already yours,
# then the newest N status lines. Read-only; changes nothing.
# Inspired by the compact-restore idea in REMvisual/claude-handoff.

FILE="$1"
AGENT="$2"
N="${3:-5}"
NOW="${4:-$(date '+%Y-%m-%d %H:%M')}"

if [ -z "$FILE" ] || [ -z "$AGENT" ] || [ ! -f "$FILE" ]; then
  echo "usage: startup-brief.sh BRIDGE_FILE AGENT_NAME [N] [NOW]" >&2
  exit 2
fi

awk -v agent="$AGENT" -v n="$N" -v now="$NOW" '
function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
/^## / {
  sec = 0
  if (index($0, "## Requests for " agent) == 1) sec = 1
  else if (index($0, "## Status log") == 1) sec = 2
  next
}
sec == 1 && /^- / {
  if ($0 ~ /^- \(none\)/) next
  owner = "-"; expv = "-"
  if (match($0, /owner:[ \t]*[^|]*/)) owner = trim(substr($0, RSTART + 6, RLENGTH - 6))
  if (match($0, /expires:[ \t]*[^|]*/)) expv = trim(substr($0, RSTART + 8, RLENGTH - 8))
  if (owner == "-" || owner == "" || (expv != "-" && expv != "" && expv < now)) {
    reqs[++nr] = $0
    if (owner != "-" && owner != "") reqs[nr] = reqs[nr] "   <- claim expired, you may take over"
  } else if (owner == agent) {
    reqs[++nr] = $0 "   <- your own live claim, resume"
  } else held++
  next
}
sec == 2 && /^- / { if (ns < n) st[++ns] = $0 }
END {
  printf "Open requests for %s (unclaimed or expired): %d\n", agent, nr
  for (i = 1; i <= nr; i++) print reqs[i]
  if (held) printf "(%d request(s) held by a live claim: skip them)\n", held
  printf "Newest %d status line(s):\n", ns
  for (i = 1; i <= ns; i++) print st[i]
}
' "$FILE"
