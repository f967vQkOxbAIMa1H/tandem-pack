---
name: retire
description: Use when {{USER_NAME}} types /retire or asks to retire the current manager chat. Finishes the current step, writes the new continuity log first, verifies it, archives the old one (never deletes), writes the next startup prompt, and tells the user to start a fresh chat.
---

# /retire: hand off to the next manager chat

One command to close this chat cleanly so the next one starts with full context.

## 0. Version numbers
- Current version N: from this session's startup prompt ("You are {{MANAGER_NAME}} vN") or, if absent, the newest session note in the log plus one if needed.
- Next version: N+1.

## 1. Finish the current step
Complete it, or pause at a clean point. If a sequence is unfinished, note exactly which step comes next. Do not start new work after /retire.

## 2. Write the new continuity log first
Follow the `continuity-log` skill:
1. Build the new log from the live one: keep the structure, carry section 0 forward, update open items, add a dated session note, bump the ordinal.
2. Create it in `{{DRIVE_FOLDER}}` with the title `{{LOG_TITLE}}`.
3. Carry the "What we tried / rejected" section forward and add what this session tried or ruled out (one line each: the idea, why it was dropped).
4. Verify its size is plausible (not empty, not far smaller than the old one unless you rolled up notes) and the version header is right.
5. Run the validator before archiving: `scripts/validate-handoff.sh <new log> <old log>`. It checks required sections, a minimum length and that the version number is exactly one higher. Fix and re-run until it passes. No shell: check the same three things by hand. If it still fails, do not archive; tell {{USER_NAME}}.

## 3. Archive the old log
Only after step 2 is verified and the validator passes: move the old copy to `{{DRIVE_FOLDER}}/Old Logs/` and rename it `ARCHIVED_<LOG_TITLE>_<date>.md`. Never delete. If the move fails, leave both copies, tell {{USER_NAME}}, and say which is newer.

## 4. Check the bridge
Re-read `{{BRIDGE_TITLE}}`. If anything you finished or started is not reflected, add a status line (see the `bridge` skill). If nothing changed, write nothing.

## 5. Write the next startup prompt
The first line must tell the new agent which skills to load, for example:
`Load the bridge, continuity-log and session-meter skills first.`
Then:
- `You are {{MANAGER_NAME}} vN+1.`
- The log title and folder, and which sections to read.
- The first focus, and any pending question for {{USER_NAME}}.
Keep it under about 15 lines. See `templates/STARTUP_PROMPTS.md`.

## 6. Housekeeping, if your app supports it
If your chat app lets you rename or pin chats, suggest {{USER_NAME}} rename this one "{{MANAGER_NAME}} vN - retired" and unpin it, and name the new one "{{MANAGER_NAME}} vN+1". Do not attempt UI automation unless {{USER_NAME}} asks. If your app cannot do this, skip it.

## 7. Report (3 lines max)
- New log written and verified, old log archived as `ARCHIVED_<LOG_TITLE>_<date>.md`.
- The next startup prompt, in one copyable block.
- "This chat is retired. Start a fresh chat and paste the prompt."

## Rules
- Order is fixed: new log, verify, validate, then archive. Never archive first.
- Always use this skill and `session-meter` for a handoff. Never write a freeform handoff instead.
- Never delete a log or a chat.
- Never put secrets in the log or the prompt.
- If something fails, stop, keep what exists, and tell {{USER_NAME}} what is left to do by hand.
