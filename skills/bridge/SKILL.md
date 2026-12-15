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
6. Never run both agents on the same task at once. Claim a request before you start it (see Claims).
7. The status log is append-only. Never rewrite, reorder or delete an old status line.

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
- One request per bullet, with the date and time and claim fields:
  `- 2026-01-05 14:05 | do X; details in <file title> | owner: - | claimed: - | expires: -`
- Be specific enough that the other agent can act without asking you.
- When you finish a request addressed to you, remove the bullet and append a `DONE` status line. Do not leave done items in the queue.

## Claims
- Times are `YYYY-MM-DD HH:MM`, same time zone for both agents.
- Pick up only a request with `owner: -` or whose `expires` time is in the past. A live claim held by the other agent is off limits.
- To claim: set `owner: <your name>`, `claimed: <now>`, `expires: <now + 2 hours>` (longer only for a job you know is long), and append a status line `<date time> - <you> - CLAIM <short request name> until <expires>`. Do both in the same write.
- If you cannot finish: set the claim fields back to `-` and append a `RELEASED` line. If a claim has expired, you may take it over; say so in the CLAIM line (`took over from <agent>`).
- An agent that is still working near its expiry extends `expires` and appends an `EXTENDED` line.
- "(none)" is a valid state. Keep that line so readers know the queue was checked.

## Status log
- Format: `date time - who - what`, newest first, one line each. Append-only: add new lines at the top, never edit or delete an existing line.
- Log things the other agent needs to know: something shipped, something broke, a rule changed, a machine is offline.
- Do not log chatter or step-by-step progress.
- Keep about 15 lines. When it grows past that, copy the oldest lines verbatim into your own continuity log first, then drop them from the bridge. That roll-up is the only time lines leave the log.

## Update procedure
1. Search Drive for the bridge by title. Read it.
2. Do your work.
3. Re-read it (rule 4). Build the new text: other agent's lines untouched, yours added at the top of the status log.
4. Create the new copy (same title, same folder).
5. Verify the new file's size is plausible (not 0, not much smaller than the old one unless you rolled up lines).
6. Trash the old copy. Search once more to confirm exactly one copy remains.

## Startup use
At the start of each conversation or scheduled run: read the bridge, do any open or expired-claim request addressed to you, add a status line only if something changed. If nothing changed, write nothing.

To read less, use the startup brief: download the bridge and run `scripts/startup-brief.sh <bridge file> {{MANAGER_NAME}} 5` (use your own agent name as the second argument). It prints only requests you can pick up and the newest 5 status lines. Without a shell, scan the same two things by hand: your section's unclaimed or expired lines, and the top 5 status lines. Open the full file only if the brief points at something you need.

## Failure cases
- Size check fails or the new copy is empty: keep the old copy, tell the user, do not trash anything.
- Two copies found: see rule 1.
- Bridge not found: do not recreate it silently. Ask the user, then create it from the template.
