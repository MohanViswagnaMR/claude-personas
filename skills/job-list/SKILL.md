---
name: job-list
description: List all job definitions in ~/.claude/personas/jobs/ (and project-level job copies) with their mindset in one line. Use when the user types /job-list or asks "which jobs can personas do".
---

# /job-list

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/_TASK_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/task-examples/` into `_task-examples/`, **without overwriting** existing files. Then continue.

1. List `~/.claude/personas/jobs/*.md` (skip `_JOB_TEMPLATE.md`) and any `<project root>/.claude/personas/jobs/*.md` (project root = `git rev-parse --show-toplevel`, else working directory).
2. Table: Job | Aliases | Mindset (first bullet) | Steps (count) | Where (global / project override) | Updated. Mark jobs active in this chat with ●.
3. End with: `/persona <name> <job, job>` to use, `/create-job <job>` to add, `/job-edit <job>` to change.
