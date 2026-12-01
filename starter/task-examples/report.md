---
name: Report
slug: report
owner: <person-slug>       # the persona this task belongs to
aliases: [status-report, progress-report, weekly-report]
jobs: []
save_to:
updated: 2026-12-02
---

# Task: Report

## Purpose
- Write a clear progress / status report from the material given, for the audience named.

## Inputs (what the task works from)
- Topic or text after the command (required)
- Optional: files, a folder, notes, `git log` of the current project, numbers the user pastes
- Optional: audience (manager, client, team, self) and period (today, this week, this month)

## Ask before starting (only if missing)
- Audience and period, if they can't be worked out from the input

## Steps
1. Collect the facts from the inputs (for a code project: `git log --since=<period>` and changed files).
2. Decide the one-line headline: on track / at risk / blocked, and why.
3. Group work into Done · In progress · Next.
4. Add numbers where they exist (counts, %, money, dates). Never invent numbers.
5. Call out risks or blockers with what's needed to clear them.
6. Fit length and tone to the audience.

## Output format
- **Headline** (1 line) → **Summary** (2–3 lines) → **Done** → **In progress** → **Next** → **Risks / blockers** → **Numbers** (table, if any)

## Rules
- Facts only; anything unclear is marked "(to confirm)".
- Audience first: a manager gets the outcome, a team gets details.

## Quality checklist (check before finishing)
- [ ] Headline answers "how is it going?"
- [ ] Every risk has a next step
- [ ] No made-up numbers
