# Setup walkthrough

About 15 minutes, once.

## What you need
- A Claude plan that includes **Claude Duet**
- The **Google Drive** connector turned on, in Claude Duet and in regular Claude chats
- **Skills** turned on for your account
- A computer with `bash` and `python3` for the setup script (macOS, Linux, or WSL on Windows)

## 1. Pick names
Named agents make the bridge and logs easy to read ("Requests for Foreman"). Pick something short for each:
- **Duet agent:** the one in Claude Duet that's with you all day
- **Manager agent:** the one in regular Claude chats that does builds and long research

## 2. Run the setup script
```bash
git clone https://github.com/f967vQkOxbAIMa1H/tandem-pack.git
cd tandem-pack
./scripts/personalize.sh
```
Answer the questions or press Enter for the defaults. The script only writes to `build/`:
- `build/skills/*.skill`: one file per skill, ready to upload
- `build/skills/<name>/SKILL.md`: the same skills as readable text
- `build/templates/`: bridge, both logs and the startup prompts with your names filled in
- `build/scripts/`: `validate-handoff.sh` and `startup-brief.sh` (optional; the skills also say how to do each check by hand)

## 3. Make the Drive folders
```
Tandem/                  <- main folder (your name for it)
├── DUET_LOG.md
├── MANAGER_LOG.md
├── _state/
│   └── BRIDGE.md
└── Archive/             <- old copies of logs land here
```
Upload the three `.md` files from `build/templates/`. **Don't convert them to Google Docs.** Plain markdown is cheaper for agents to read, and the "new copy, check size" method needs exact file sizes.

## 4. Install the skills
In Claude's settings, open the Skills section and upload every `.skill` file from `build/skills/`. Account skills show up in both Claude Duet and regular chats.

## 5. Brief the Duet agent
Paste the Duet rule block from `build/templates/STARTUP_PROMPTS.md` into your Duet agent's rules. Then add your own rules to section 0 of `DUET_LOG.md`, in your own words: "Ask before sending any email." "Never touch my bank accounts."

## 6. Start the manager
Open a new regular Claude chat and paste the manager startup prompt from `build/templates/STARTUP_PROMPTS.md`. Pin the chat so it's easy to find. When the session meter turns red, or you type `/retire`, the manager writes its log and sets up the next chat.

## 7. Try a handoff
Tell the Duet agent: "Ask the manager to write me a one-paragraph summary of how this setup works." It should queue the request in the bridge. Open the manager chat and say "check the bridge". It should do the work and add a status line. On its next run, the Duet agent sees the status line.

## 8. Optional: the helper scripts
If your agent can run a shell, give it `build/scripts/`. `startup-brief.sh <bridge file> <agent name> 5` prints only the requests that agent can pick up (unclaimed or expired) and the newest 5 status lines. `validate-handoff.sh <new log> <old log>` runs before an old log is archived and checks the required sections, a minimum length and that the version number went up by one. Both are plain POSIX `sh`.

## Troubleshooting
- **A request nobody picks up:** check its `owner` and `expires` fields. A live claim blocks the other agent until the expiry time; clear it by hand (set owner back to `-`) if the claiming agent is gone.
- **Validator fails:** read the FAIL lines. Usual causes are a missing "What we tried / rejected" heading or a version number that was not bumped.
- **Two copies of the bridge or a log:** an update was interrupted between steps. Keep the newer one and move the older one to `Archive/`.
- **The connector can't trash the old copy:** many Drive connectors can only change files they created. The skills fall back to moving it into `Archive/`.
- **The Duet agent uses too much:** cut check-ins (see `duet-budget`) or run `routine-auditor`.
- **The manager forgets things mid-chat:** that's the meter's red zone. Hand off to a fresh chat.
- **Before you publish your own fork:** run `./scripts/scrub-check.sh`.
