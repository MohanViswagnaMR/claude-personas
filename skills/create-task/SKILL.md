---
name: create-task
description: Create a new routine task in ~/.claude/personas/tasks/<task>.md — purpose, inputs, steps, output format, where to save, default person and jobs — run later with /persona-task <task>. Use when the user types /create-task <name> or asks to "make a routine", "save this as a task", "create a report/notes task".
argument-hint: <task name> [description]   e.g.  daily-standup
---

# /create-task — define a routine task

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md`, `~/.claude/personas/tasks/_TASK_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/tasks/` into `tasks/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS`

1. **Name & slug** (lowercase, spaces → `-`). Exists already (slug or alias) → offer `/task-edit <task>`.
2. **From this chat?** If the user says "save what we just did as a task", draft the steps from the work done in this chat (the method only — no content, results or personal details from the chat).
3. **Ask what's missing** in one AskUserQuestion round (max 4, sensible options, skip known ones):
   - What should it produce, and for whom? (purpose + output format)
   - What does it work from? (text, a file, a folder, git log, the chat)
   - Show in chat or save to a file? (offer `~/Documents/persona-tasks/{date}-{task}.md`)
   - Default person and jobs? (from `~/.claude/personas/` and `jobs/`, or none)
4. **Draft** from `~/.claude/personas/tasks/_TASK_TEMPLATE.md` (read it; see `notes.md` for the level of detail): 4–8 concrete steps, output format, rules, 3–5 checklist items. Never invent facts about people.
5. **Show** purpose + steps in a few lines; ask once: save / change. ("just create it" → save directly.)
6. Write `~/.claude/personas/tasks/<slug>.md` (`updated:` today), or `--here` → `<project root>/.claude/personas/tasks/<slug>.md`. Say: `/persona-task <task> [input]` to run, `/task-edit <task>` to change. For a routine on a timer, mention `/loop` (in a session) or `/schedule` (cloud).
