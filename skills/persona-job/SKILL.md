---
name: persona-job
description: Switch, add or drop the job(s) of the active persona mid-chat without reloading the person (e.g. from coding to marketer, or add video-editor). Use when the user types /persona-job or says "now think as a marketer", "add video editor too", "drop the coding job".
argument-hint: <job> | +<job> | -<job>     e.g.  marketer   |  +video-editor  |  -coding
---

# /persona-job — change jobs for the active persona

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/_TASK_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/task-examples/` into `_task-examples/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS`

1. No persona active → ask which persona to load, or offer to run the job alone (no person).
2. No argument → show the current jobs and the list in `~/.claude/personas/jobs/` (skip `_JOB_TEMPLATE.md`). Stop.
3. Parse: plain names → **replace** all jobs; `+job` → add; `-job` → drop. Match by slug / `name:` / `aliases:`. Unknown job → same offer as in `/persona` (create it, or use a drafted version for this chat only).
4. Read the new job file(s) in full (project copy in `<project root>/.claude/personas/jobs/` wins) and the person's `## Job notes` for them.
5. Apply the `/persona` job rules from now on (first job leads; merge thinking formats and checklists).
6. Confirm in one line addressed to the person: `Alex — now Marketer (lead) + Video Editor.`
