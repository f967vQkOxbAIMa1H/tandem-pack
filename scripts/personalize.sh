#!/usr/bin/env bash
# personalize.sh - fill in your names and folder, then package each skill.
# Reads skills/ and templates/, writes personalized copies to build/.
# Nothing outside build/ is changed. Safe to run again.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/build"

ask() { # ask VAR "Question" "default"
  local reply
  read -r -p "$2 [$3]: " reply || true
  printf -v "$1" '%s' "${reply:-$3}"
}

echo "tandem-pack setup. Press Enter to keep the default in brackets."
ask USER_NAME      "Your first name"                            "Alex"
ask DUET_NAME      "Name for your Duet agent (phone/cloud)"     "Scout"
ask MANAGER_NAME   "Name for your manager agent (Claude chat)"  "Foreman"
ask DRIVE_FOLDER   "Main Drive folder"                          "Tandem"
ask QUIET_HOURS    "Quiet hours for the Duet agent"             "11 PM-8 AM"
ask FIRST_FOCUS    "Manager's first focus"                      "read the bridge and report what is open"

DUET_ROLE="daily brief, check-ins, inbox and calendar triage, quick errands, research"
MANAGER_ROLE="long builds, file and code work, bulk edits, continuity logs"
HANDOFF_TOPICS="long builds, bulk file changes, anything needing a computer"
SAFETY_RULES=""
BRIDGE_TITLE="BRIDGE.md"
TODAY="$(date +%Y-%m-%d)"
NOW="$(date +%H:%M)"

# Values go into sed replacements; reject characters that would break them.
for v in "$USER_NAME" "$DUET_NAME" "$MANAGER_NAME" "$DRIVE_FOLDER" "$QUIET_HOURS" "$FIRST_FOCUS"; do
  case "$v" in *[\|\\\&]*) echo "Please avoid | \\ and & in answers: $v" >&2; exit 1;; esac
done

rm -rf "$BUILD"
mkdir -p "$BUILD/skills" "$BUILD/templates" "$BUILD/scripts"
cp -R "$ROOT/skills/." "$BUILD/skills/"
cp "$ROOT/scripts/validate-handoff.sh" "$ROOT/scripts/startup-brief.sh" "$BUILD/scripts/"
cp -R "$ROOT/templates/." "$BUILD/templates/"

# {{AGENT_NAME}} and {{LOG_TITLE}} stay as they are: they differ per agent,
# and each agent fills them in from its own log at run time.
find "$BUILD" -type f -name '*.md' -print0 | while IFS= read -r -d '' f; do
  sed -i.bak \
    -e "s|{{USER_NAME}}|$USER_NAME|g" \
    -e "s|{{DUET_NAME}}|$DUET_NAME|g" \
    -e "s|{{MANAGER_NAME}}|$MANAGER_NAME|g" \
    -e "s|{{DRIVE_FOLDER}}|$DRIVE_FOLDER|g" \
    -e "s|{{QUIET_HOURS}}|$QUIET_HOURS|g" \
    -e "s|{{FIRST_FOCUS}}|$FIRST_FOCUS|g" \
    -e "s|{{DUET_ROLE}}|$DUET_ROLE|g" \
    -e "s|{{MANAGER_ROLE}}|$MANAGER_ROLE|g" \
    -e "s|{{HANDOFF_TOPICS}}|$HANDOFF_TOPICS|g" \
    -e "s|{{SAFETY_RULES}}|$SAFETY_RULES|g" \
    -e "s|{{BRIDGE_TITLE}}|$BRIDGE_TITLE|g" \
    -e "s|{{DATE}}|$TODAY|g" \
    -e "s|{{TIME}}|$NOW|g" \
    "$f"
  rm -f "$f.bak"
done

# Package each skill folder as <name>.skill (a zip holding <name>/SKILL.md).
for dir in "$BUILD"/skills/*/; do
  name="$(basename "$dir")"
  python3 -I -c '
import sys, zipfile, pathlib
src = pathlib.Path(sys.argv[1]); out = sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for p in sorted(src.rglob("*")):
        if p.is_file():
            z.write(p, pathlib.Path(src.name) / p.relative_to(src))
' "$dir" "$BUILD/skills/$name.skill"
done

left="$(grep -rhoE '\{\{[A-Z_]+\}\}' "$BUILD" --include='*.md' \
  | grep -vE '\{\{(AGENT_NAME|LOG_TITLE|PLACEHOLDERS)\}\}' | sort -u || true)"
if [ -n "$left" ]; then
  echo "Warning: some placeholders were not filled in:" >&2
  echo "$left" >&2
fi

echo
echo "Done. Upload these to Claude (Settings, Skills section):"
(cd "$ROOT" && ls -1 build/skills/*.skill | sed 's/^/  /')
echo "Templates for Drive are in build/templates/"
echo "Helper scripts (validate-handoff.sh, startup-brief.sh) are in build/scripts/"
