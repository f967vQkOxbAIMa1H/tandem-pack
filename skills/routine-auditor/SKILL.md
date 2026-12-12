---
name: routine-auditor
description: Use when asked to review recurring work or when a routine list may have grown. Lists the Duet agent's routines and the manager's scheduled tasks, flags duplicates and overlaps, estimates rough relative weekly cost, proposes cuts, and asks before changing or deleting anything.
---

# Routine auditor

Recurring jobs pile up: a brief here, a check-in there, and soon two agents are doing the same thing at the same time and burning the weekly limit. This skill finds that. It is read-only until {{USER_NAME}} says otherwise.

## Rule zero
Never change, pause or delete a routine or scheduled task without {{USER_NAME}}'s explicit yes for that specific item. Propose, then ask. Each agent may only edit its own routines; for the other agent's, add a line to the bridge.

## 1. Collect
List everything recurring, from both sides:
- {{DUET_NAME}}'s routines (briefs, check-ins, progress logs, anything scheduled in Duet).
- {{MANAGER_NAME}}'s scheduled tasks (anything the manager chat or its tools run on a timer).
For each, record: name, owner, what it does in one phrase, schedule (days and time), and whether it normally produces a message.
If you cannot list one side with your tools, say so and ask {{USER_NAME}} to paste it. Do not guess.

## 2. Flag
- **Duplicate:** same job done by two routines, or by both agents (for example two morning summaries).
- **Overlap:** similar jobs within about 2 hours of each other, or a check-in that repeats what a brief just said.
- **Empty runner:** runs often but usually has nothing new to say. Candidate to drop or make less frequent.
- **Heavy for its value:** reads big files or does research on a timer.
- **Orphan:** no clear owner or purpose, or it references something that no longer exists.

## 3. Estimate cost (relative only)
You cannot see real usage, so label every number "~" and treat it as a ranking, not a measurement.
- Runs per week: count from the schedule.
- Size: S = reads little, short output; M = reads several sources or writes a note; L = research, builds or big reads.
- Score: runs per week x size weight (S=1, M=3, L=8).
Show a table sorted by score, highest first, with the total. Point {{USER_NAME}} to the plan's own usage page for real numbers.

## 4. Propose
For each flagged item give one concrete option: merge into X, drop, move to a lower frequency, or hand to the other agent. Show the estimated score saved. Prefer fewer, bigger routines over many small ones. Keep the budget from `duet-budget` in mind: one brief, at most 2 check-ins a day.

## 5. Ask
End with a numbered list of proposed changes and ask which to apply. Wait for the answer. Apply only approved items, one at a time, and confirm each in one line.

## 6. Record
If anything changed, add a short session note to your own log (see `continuity-log`). If a change belongs to the other agent, add a line to the bridge instead. If nothing changed, write nothing.

## Output format
Keep it short: the table, the flagged list, the numbered proposals, one question.
