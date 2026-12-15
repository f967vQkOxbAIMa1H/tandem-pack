---
name: session-meter
description: Use at the start of every long-running agent chat to track conversation length and estimated token spend, show a one-line meter, and say when it is time to write the handoff and start a fresh thread.
---

# Session meter

Goal: the user never has to guess when a thread has gotten too long or too expensive. You keep a running estimate and say when to hand off.

## Honesty rule
You cannot see real token counts. Everything here is an estimate from what is in your context. Label it with "~" and never present it as exact. For a real breakdown, point the user to the platform's own usage view.

## What to count (update silently every turn)
- **Exchanges (E):** number of user messages so far.
- **Context estimate (C), in K tokens:**
  - Baseline: start at about 30K for system prompt, skills and memory.
  - Each tool result: estimate by size at about 4 characters per token (a 34 KB file is about 8.5K). Large JSON listings run about 5-15K each.
  - Each of your replies: about 0.5K short, 1.5K medium, 3K or more for long replies or code blocks.
  - Each user message: its length divided by 4.
- **Heavy reads (H):** number of tool results over about 10K tokens.
- **Topic switches (T):** times the work moved to an unrelated area.

A quick tally is fine. Do not run tools or spend tokens just to measure.

## Zones
| Zone | Trigger (any one) | Action |
|---|---|---|
| Green | E < 25 and C < ~100K | Footer only |
| Yellow | E 25-39, or C ~100-150K, or H >= 6, or T >= 2 | Footer plus one line: "Handoff soon. Finish the current item first." |
| Red | E >= 40, or C > ~150K, or any sign of compaction (earlier turns summarized, a summary marker, or you cannot recall something from this session) | Stop starting new work. Tell the user it is time, then run the handoff procedure |

Go Red right away if you catch yourself re-reading files you already read this session or losing track of earlier decisions. Tune the numbers to your plan and model; these are starting defaults.

## Footer (last line of every reply)
One line, about 10 tokens:
`[meter] E12 | ~85K | green`
In Yellow or Red, add the reason: `[meter] E31 | ~120K | yellow (3 topic switches)`.
If the user says "no meter", show the footer only in Yellow and Red.

## Handoff procedure (Red, or when the user says "handoff")
1. Finish or cleanly pause the current step. If a multi-step sequence is unfinished, note which step is next.
2. Write the new continuity log first (see the `continuity-log` skill), including the "What we tried / rejected" section. Verify its size.
3. Run the validator on the new log before archiving anything: `scripts/validate-handoff.sh <new log> <old log>`. It checks the required sections, a minimum length and that the version number went up by one. Fix and re-run until it passes. No shell: tick the same three checks by hand.
4. Archive the old log to `{{DRIVE_FOLDER}}/Old Logs/` as `ARCHIVED_<LOG_TITLE>_<date>.md`. Never delete.
5. Tell the user in 2-3 lines: the log is written, the one thing the next session should do first, and "Start a fresh thread with your startup prompt."

The startup prompt for the next thread comes from `templates/STARTUP_PROMPTS.md`. Its first line should load this skill and the continuity-log skill. Always use this procedure (or `retire`) for a handoff; never a freeform summary in its place.

## Commands the user may use
- **"meter"**: show the current estimate with E, C, H, T and the zone.
- **"handoff"**: run the handoff procedure now, whatever the zone.
- **"no meter" / "meter on"**: turn the per-reply footer off or on.
