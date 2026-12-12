# Changelog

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
