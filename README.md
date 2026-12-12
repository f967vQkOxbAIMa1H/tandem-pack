# tandem-kit

Run Claude Duet and a regular Claude chat agent as a two-agent team that shares memory through one Google Drive file.

One agent lives on your phone and in the cloud (Duet): it runs your morning brief, check-ins and errands. The other is a "manager" you open in Claude chat when there is real work to do: builds, long research, bulk edits. They never talk to each other directly. They share state through a single bridge file and one continuity log each, so a fresh session on either side can pick up where the last one stopped.

<!-- TODO: demo GIF (30 seconds: request queued by Duet, picked up by the manager) -->

## The problem

- Each agent forgets everything between sessions.
- Two agents with no shared notes duplicate work, contradict each other, or ask you the same question twice.
- Long chats get slow and expensive, and nobody tells you when to start over.

## How it works

```mermaid
flowchart LR
    D["Duet agent"] <-->|reads and writes| B[("BRIDGE.md in Drive")]
    M["Manager chat agent"] <-->|reads and writes| B
    D -->|owns| DL["DUET_LOG.md"]
    M -->|owns| ML["MANAGER_LOG.md"]
    D -.reads newest note.-> ML
    M -.reads newest note.-> DL
```

- **Bridge:** one file with a "Requests for" section per agent and a one-line status log.
- **Continuity logs:** each agent writes only its own. Each reads the other's newest session note at startup.
- **Cheap:** agents read short sections, not whole files. If nothing changed, nobody writes or messages.

## Quick start

1. Install the skills (see Install below). Start with `bridge`, `continuity-log` and `session-meter`.
2. Create a Drive folder. Copy `templates/BRIDGE.md` into a `_state` subfolder, and `templates/MANAGER_LOG.md` and `templates/DUET_LOG.md` into the main folder. Replace the `{{PLACEHOLDERS}}`.
3. Paste the manager startup prompt from `templates/STARTUP_PROMPTS.md` into a new chat. Paste the Duet rule block into your Duet agent's rules/settings.
4. Ask each agent to read the bridge and report back. You are done when both find the same single copy.

## Skills

| Skill | What it does | Status |
|---|---|---|
| bridge | Shared handoff file protocol | Available |
| continuity-log | Per-agent log, versioning, archive | Available |
| session-meter | Estimates chat length, says when to hand off | Available |
| duet-budget | Usage rules for Duet runs and routines | Available |
| routine-auditor | Finds duplicate or costly routines | Available |
| retire | One-command handoff to a fresh manager chat | Available |
| desktop-status (Linux) | Writes a machine status file Duet can read | Coming soon |

### Install

- Download the `.skill` files from `dist/` and add them as skills in your Claude account (in the skills section of settings), or
- copy the folders in `skills/` into wherever your setup keeps skills.

Each `.skill` file is a zip with one folder, `<skill>/SKILL.md`.

Status: v0.1 - early, feedback welcome.

## FAQ

**Does this cost more?** It should cost less. Agents read small slices, skip empty check-ins, and the meter tells you when a thread is too long. Duet runs count against your plan's limits, so check your plan's usage settings and keep routines few.

**Why Drive?** Both agents can already reach it, files are visible to you, and there is nothing to host. Any shared file store both agents can read and write would work in principle.

**Why no edit-in-place?** The Drive tools these agents use create files rather than patch them. So the protocol is: create a new copy, verify its size, then trash or archive the old one. It also gives you a safety net: if a write fails, the old copy is still there.

**Why one log per agent?** Two writers on one file means lost updates. One writer per file, plus a shared bridge for requests, avoids that.

**Is anything in the cloud besides Drive?** No. It is plain markdown and skills.

## Contributing and license

See CONTRIBUTING.md. MIT licensed.
