# tandem-pack

![tandem-pack banner](images/banner.png)

Run Claude Duet and a regular Claude chat agent as a two-agent team that shares memory through one Google Drive file.

One agent lives on your phone and in the cloud (Duet): it runs your morning brief, check-ins and errands. The other is a "manager" you open in Claude chat when there is real work to do: builds, long research, bulk edits. They never talk to each other directly. They share state through a single bridge file and one continuity log each, so a fresh session on either side can pick up where the last one stopped.

<p align="center">
  <img src="assets/tandem-signal.gif" alt="tandem-pack demo: a request moves through the shared bridge file between the two agents" width="720">
  <br>
  <a href="assets/tandem-signal.mp4">Watch the full-quality MP4</a>
</p>

## The problem

- Each agent forgets everything between sessions.
- Two agents with no shared notes duplicate work, contradict each other, or ask you the same question twice.
- Long chats get slow and expensive, and nobody tells you when to start over.

## How it works

![How the two agents share files](images/diagram.png)

- **Bridge:** one file with a "Requests for" section per agent and a one-line status log.
- **Continuity logs:** each agent writes only its own. Each reads the other's newest session note at startup.
- **Claims with expiry:** each request can carry `owner | claimed | expires`, so two agents never grab the same job and a stalled claim frees itself.
- **Append-only status log:** old lines are never rewritten.
- **Handoff standard:** every log has a "What we tried / rejected" section, and `scripts/validate-handoff.sh` checks sections, length and version number before the old log is archived.
- **Short startup:** `scripts/startup-brief.sh` prints only the open requests and the newest few status lines.
- **Cheap:** agents read short sections, not whole files. If nothing changed, nobody writes or messages.

## Quick start

1. Clone the repo and run `./scripts/personalize.sh`. It asks for your names and Drive folder, fills in the `{{PLACEHOLDERS}}`, and writes ready-to-upload `.skill` files plus filled-in templates to `build/` (nothing else is changed).
2. Upload the `.skill` files from `build/skills/` (see Install below). Start with `manager`, `duet-budget`, `bridge`, `continuity-log` and `session-meter`.
3. Create a Drive folder. Upload `build/templates/BRIDGE.md` into a `_state` subfolder, and `MANAGER_LOG.md` and `DUET_LOG.md` into the main folder. Keep them as plain `.md`, not Google Docs.
4. Paste the manager startup prompt from `templates/STARTUP_PROMPTS.md` into a new chat. Paste the Duet rule block into your Duet agent's rules/settings.
5. Ask each agent to read the bridge and report back. You are done when both find the same single copy.

Another way is to paste the GitHub link into the Claude chat and talk through it with him. Simply state that you would like Claude to use the link and read the repository, then implement it into your Claude. Work through setting it up with Claude's help, and tell it to ask any questions about the process. I personally feel this the most stress-free way to apply it, and talking through it with Claude gives you a better understanding of the way it works.

## Screenshots

Sample content: names and details are made up.

<p align="center"><img src="images/morning-brief.png" width="360" alt="Duet morning brief"></p>

![Bridge file mid-handoff](images/bridge-handoff.png)

![personalize.sh and scrub-check.sh](images/setup-run.png)

## Skills

| Skill | What it does | Status |
|---|---|---|
| manager | Manager-agent operating loop: do small work, dispatch sub-agents for big work, report back | Available |
| bridge | Shared handoff file protocol | Available |
| continuity-log | Per-agent log, versioning, archive | Available |
| session-meter | Estimates chat length, says when to hand off | Available |
| duet-budget | Usage rules for Duet runs and routines | Available |
| routine-auditor | Finds duplicate or costly routines | Available |
| retire | One-command handoff to a fresh manager chat, with a validator check before archiving | Available |
| desktop-status (Linux) | Writes a machine status file Duet can read | Coming soon |

### Install

- Run `./scripts/personalize.sh`, then add the `.skill` files from `build/skills/` as skills in your Claude account (in the skills section of settings), or
- copy the folders in `skills/` into wherever your setup keeps skills and fill in the `{{PLACEHOLDERS}}` by hand.

Each `.skill` file is a zip with one folder, `<skill>/SKILL.md`. `personalize.sh` builds them with your names already filled in.

### Before you publish a fork

Run `./scripts/scrub-check.sh`. It flags emails, Drive ids, Claude ids, IPs, phone numbers, tokens and home paths. Put your own words (name, school, server names) in `scripts/scrub-words.txt`, one per line; that file is git-ignored.

Full walkthrough with folder layout and troubleshooting: [docs/SETUP.md](docs/SETUP.md).

Status: v0.4 - early, feedback welcome.

## FAQ

**Does this cost more?** It should cost less. Agents read small slices, skip empty check-ins, and the meter tells you when a thread is too long. Duet runs count against your plan's limits, so check your plan's usage settings and keep routines few.

**Why Drive?** Both agents can already reach it, files are visible to you, and there is nothing to host. Any shared file store both agents can read and write would work in principle.

**Why no edit-in-place?** The Drive tools these agents use create files rather than patch them. So the protocol is: create a new copy, verify its size, then trash or archive the old one. It also gives you a safety net: if a write fails, the old copy is still there.

**Why one log per agent?** Two writers on one file means lost updates. One writer per file, plus a shared bridge for requests, avoids that.

**Is anything in the cloud besides Drive?** No. It is plain markdown and skills.

## Contributing and license

See CONTRIBUTING.md. MIT licensed.
