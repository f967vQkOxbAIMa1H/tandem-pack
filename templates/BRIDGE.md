# BRIDGE
Shared handoff file between {{DUET_NAME}} (Duet agent) and {{MANAGER_NAME}} (manager agent in Claude chat).
Drive has no edit-in-place: to update, create a new copy with the same title in this folder, verify the size, then trash the old one. Always find it by title, never by a remembered id. Re-read right before writing.

## How this file works
- **Request lines** carry a claim: `- <date time> | <ask> | owner: <agent or -> | claimed: <time or -> | expires: <time or ->`. Times are `YYYY-MM-DD HH:MM` in the same time zone for both agents.
- **Pick up only** requests with `owner: -`, or whose `expires` time has passed. Never take a request another agent holds a live claim on.
- **To claim:** set your name as owner, set `claimed` to now and `expires` to now plus 2 hours (longer only for a job you know is long), and append a CLAIM status line in the same write.
- **Append-only status log:** add new lines at the top. Never edit, reorder or delete an existing status line. The only change to a request line is its claim fields (or removing it when done, with a DONE status line).
- **Finishing:** remove the request line and append `DONE <short request name>` to the status log. If you give up, reset the claim to `owner: -` and append `RELEASED`.

## Logs
- {{MANAGER_NAME}}: {{DRIVE_FOLDER}}/MANAGER_LOG.md. {{DUET_NAME}}: {{DRIVE_FOLDER}}/DUET_LOG.md.
- Each agent reads the other's newest session note at startup and writes only its own log.

## Roles
- {{DUET_NAME}}: {{DUET_ROLE}} (example: daily brief, check-ins, inbox and calendar triage, quick errands, research).
- {{MANAGER_NAME}}: {{MANAGER_ROLE}} (example: long builds, file and code work, bulk edits, continuity logs).

## Requests for {{MANAGER_NAME}} ({{DUET_NAME}} writes here)
- (none)

## Requests for {{DUET_NAME}} ({{MANAGER_NAME}} writes here)
- (none)

## Status log (append-only, newest first, one line each: date time - who - what)
- {{DATE}} {{TIME}} - {{MANAGER_NAME}} - bridge created from template.
