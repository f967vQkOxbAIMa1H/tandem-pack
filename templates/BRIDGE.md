# BRIDGE
Shared handoff file between {{DUET_NAME}} (Duet agent) and {{MANAGER_NAME}} (manager agent in Claude chat).
Drive has no edit-in-place: to update, create a new copy with the same title in this folder, verify the size, then trash the old one. Always find it by title, never by a remembered id. Re-read right before writing.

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

## Status log (newest first, one line each: date - who - what)
- {{DATE}} - {{MANAGER_NAME}} - bridge created from template.
