---
name: continuity-log
description: Use at the start and end of any agent session to read your own continuity log, add a dated session note, and rewrite the log safely (new copy first, archive the old one, never delete).
---

# Continuity log

Each agent keeps exactly one log. A fresh session has no memory, so the log is how the next session picks up. Each agent writes only its own log.

## Files
- Live log: `{{DRIVE_FOLDER}}/{{LOG_TITLE}}` (one per agent, for example `MANAGER_LOG.md` and `DUET_LOG.md`).
- Archive folder: `{{DRIVE_FOLDER}}/Old Logs/`. Archived copies are named `ARCHIVED_<LOG_TITLE>_<date>.md`.
- Find files by title, never by remembered id.

## Structure
```
# {{AGENT_NAME}} - CONTINUITY LOG (read first)
**{{AGENT_NAME}} the 7th** - written <date time> - supersedes <the 6th> (<time>)
## 0. RULES (carry forward)
## 1. OPEN ITEMS (priority order)
## 2. WHAT WE TRIED / REJECTED (idea - why dropped)
## 3. SESSION NOTES (newest first, 3-6 lines each)
```
- **Version header:** each rewrite adds 1 to the ordinal ("the 7th", "the 8th"). Tell the user the new number when you write it. The ordinal tells the next session which copy is newest and shows if a rewrite was skipped.
- **Section 0, rules carried forward:** standing rules the user gave that must survive every handoff. Keep them short and numbered. Add a rule only when the user states one; never invent rules.
- **Open items:** what is unfinished, most important first, each with an owner and a next step. Remove items when done.
- **What we tried / rejected:** one line per dead end or ruled-out option, with the reason. It stops the next session from re-trying the same thing. Carry it forward on every rewrite; add to it, and roll old entries up rather than dropping them silently.
- **Session notes:** one per session that changed something. Date, 3-6 lines: what was decided, what changed, what is pending. Facts, not narrative.

## Startup (every session)
1. Read your own log: section 0, open items, newest session note.
2. Read the other agent's newest session note and their section 0 (read only, never write there).
3. Read the bridge (see the `bridge` skill) and act on requests addressed to you.
Do not pull a large log whole into the conversation. Slice out the parts above.

## End of session (only if something changed)
1. Add a 3-6 line dated session note at the top of the session notes section.
2. Update open items and the "What we tried / rejected" section.
3. Bump the version ordinal in the header.
4. Write-new-then-archive-old:
   - Create the new log (same title, same folder).
   - Verify its size is plausible and the version header is right.
   - Run the validator: `scripts/validate-handoff.sh <new log> <old log>`. It checks the required sections, a minimum length and that the version is exactly one higher. If it fails, fix the new log and re-run; do not archive. No shell: check those three things by hand.
   - Move the old copy to the archive folder and rename it `ARCHIVED_<LOG_TITLE>_<date>.md`.
   - Never delete a log. Never archive before the new copy is verified.
5. Tell the user the new version number in one line.

## Size cap and roll-up
- Keep the live log under about 10 KB.
- When there are more than 10 session notes, merge the oldest ones into a single summary line per week or topic. The full detail stays in the archived copies.
- Move bulky reference material into its own file and leave a one-line pointer in the log.

## Rules
- Write only your own log. Read the other agent's log, never edit it. Ask through the bridge.
- Never store secrets, passwords or tokens in a log.
- If you cannot recall something from earlier in the session, check the log before guessing.
- If a read shows two live copies of a log, use the one with the higher ordinal, archive the other, and note it in the bridge.
