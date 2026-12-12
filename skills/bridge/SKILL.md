---
name: bridge
description: Use when two agents (a Duet agent and a manager chat agent) need to hand work to each other through the single shared bridge file in Drive, at startup, when queuing a request, or when logging a status line.
---

# Bridge: shared handoff file

The bridge is one Drive file both agents read and write. It is a queue plus a short status log. It holds pointers and one-line facts, not content. Long material goes in its own file and the bridge links to it by title.

## Rules
1. Exactly one copy exists, in `{{DRIVE_FOLDER}}/_state/`, titled `{{BRIDGE_TITLE}}` (default `BRIDGE.md`). If you find two, the newer one wins: trash the older and add a status line saying so.
2. Find it by title, never by a remembered id. Ids change every time the file is rewritten.
3. Drive has no edit-in-place. To update: read the live copy, create a new copy with the same title in the same folder, check its size, then trash the old one. Order matters: never trash first.
4. Re-read the bridge right before you write. The other agent may have changed it since startup. Merge their lines into your new copy; never overwrite them.
5. Write only your own section and your own status lines. Do not edit the other agent's requests except to mark one done.
6. Never run both agents on the same task at once. If a request is yours, claim it with a status line first.

## Layout
```
# BRIDGE
## Roles            (one line per agent: what it owns)
## Requests for {{MANAGER_NAME}}   (the Duet agent writes here)
## Requests for {{DUET_NAME}}      (the manager writes here)
## Status log       (newest first, one line each)
```
Use `templates/BRIDGE.md` as the starter.

## Requests
- One request per bullet, one or two lines, with the date: `- 2026-01-05 - do X; details in <file title>`.
- Be specific enough that the other agent can act without asking you.
- When you finish a request addressed to you, delete the bullet and add a status line. Do not leave done items in the queue.
- "(none)" is a valid state. Keep that line so readers know the queue was checked.

## Status log
- Format: `date - who - what`, newest first, one line each.
- Log things the other agent needs to know: something shipped, something broke, a rule changed, a machine is offline.
- Do not log chatter or step-by-step progress.
- Keep about 15 lines. Roll older lines into the agent's own continuity log, then delete them here.

## Update procedure
1. Search Drive for the bridge by title. Read it.
2. Do your work.
3. Re-read it (rule 4). Build the new text: other agent's lines untouched, yours added.
4. Create the new copy (same title, same folder).
5. Verify the new file's size is plausible (not 0, not much smaller than the old one unless you rolled up lines).
6. Trash the old copy. Search once more to confirm exactly one copy remains.

## Startup use
At the start of each conversation or scheduled run: read the bridge, do any request addressed to you, add a status line only if something changed. If nothing changed, write nothing.

## Failure cases
- Size check fails or the new copy is empty: keep the old copy, tell the user, do not trash anything.
- Two copies found: see rule 1.
- Bridge not found: do not recreate it silently. Ask the user, then create it from the template.
