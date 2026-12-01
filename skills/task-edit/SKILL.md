---
name: task-edit
description: Change or delete a routine task in ~/.claude/personas/tasks/<task>.md — add/remove/reorder steps, change inputs, output format, save location, default person or jobs. Use when the user types /task-edit or says "add a step to my report task", "save notes to a different folder", "delete the standup task".
argument-hint: <task> <add|remove|change|move|delete> <what>   e.g.  report add step: include a numbers table
---

# /task-edit — change a task

Arguments: `$ARGUMENTS`

1. Match the task (slug / `name:` / `aliases:`); none → list tasks, offer `/create-task`. A project copy in `<project root>/.claude/personas/tasks/` is edited only if the user says `--here`.
2. Read the whole file.
3. Map the request: step → Steps (keep numbering; `move step 4 to 2` reorders) · input → Inputs / Ask before starting · format → Output format · rule → Rules · check → Quality checklist · save location → `save_to:` · default person → `persona:` · jobs → `jobs:` · alias → `aliases:`. Remove/change: fuzzy match; ask if several candidates.
4. If the change is only about how ONE person wants this task done, offer to put it in that person's `## Task notes` (`- <task-slug>: …`) instead.
5. **delete** → show purpose + step count, confirm with AskUserQuestion (Delete / Cancel). Never delete `_TASK_TEMPLATE.md`.
6. Show `section | old → new`; apply directly if explicit, ask if you interpreted. Bump `updated:`. Confirm in one line.
