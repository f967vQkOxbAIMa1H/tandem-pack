# Changelog

## v0.4.0 - 2026-12-14

- Bridge: requests can carry claims, `owner: <agent> | claimed: <time> | expires: <time>`. An agent picks up only unclaimed or expired requests. The status log is append-only (new `Claims` section in the `bridge` skill; `manager` and `duet-budget` updated to match).
- Handoff standard: log templates and the `continuity-log` skill gain a "What we tried / rejected" section. `retire` and `session-meter` run `scripts/validate-handoff.sh` (required sections, minimum length, version incremented) before archiving the old log.
- Short startup: new `scripts/startup-brief.sh` prints only open requests and the newest N status lines. `personalize.sh` copies both scripts to `build/scripts/`.
- Startup prompts: anti-shadowing rule, always use the retire/session-meter skills, never a freeform handoff.
- Inspired by angwdev/project-handoff (handoff quality checks) and REMvisual/claude-handoff (compact restore at startup).
- Note: no `dist/` packages exist (they are git-ignored); `personalize.sh` builds the `.skill` files.

## v0.3.0 - 2026-12-12

- Renamed the project to tandem-pack (repo, banner, README, scripts).
- New skill: `manager`, the manager agent's operating loop (small work inline, sub-agents for big work, dispatch brief template, escalation rules).
- `docs/SETUP.md`: step-by-step setup with Drive folder layout and troubleshooting.
- Startup prompts now load `manager` (manager chat) and `duet-budget` (Duet agent).

## v0.2.0 - 2026-12-12

- Banner, architecture diagram and sample screenshots (`images/`).
- `scripts/personalize.sh`: asks for names and Drive folder, fills placeholders, builds `.skill` files into `build/`.
- `scripts/scrub-check.sh`: flags personal details before you publish a fork.
- `docs/VIDEO_OUTLINE.md`: draft outline for the walkthrough video.
- Fixed: README pointed to `dist/`, which was never committed. Use `personalize.sh` instead.

## v0.1.0 - 2026-12-12

First public release.

- Skills: bridge, continuity-log, session-meter, duet-budget, routine-auditor, retire.
- Templates: bridge, manager log, Duet log, startup prompts.
- Packaged `.skill` files in `dist/`.
- Planned: desktop-status (Linux).
