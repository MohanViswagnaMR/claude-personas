---
name: task-edit
description: Change, rename, copy or delete one of a person's routine tasks (~/.claude/personas/<person>/tasks/<task>.md) — add/remove/reorder steps, inputs, output format, save location, jobs. Use when the user types /task-edit or says "add a step to Alex's report task", "save my notes somewhere else", "copy Alex's report task to Sam", "delete the standup task".
argument-hint: [person] <task> <add|remove|change|move|rename|copy-to <person>|delete> <what>   e.g.  alex report add step: include a numbers table
---

# /task-edit — change a person's task

Arguments: `$ARGUMENTS`

1. **Person**: first word matching a persona, else the active persona, else ask. **Task**: matched among that person's tasks only (slug / `name:` / `aliases:`); none → list theirs, offer `/create-task`. A project copy (`<project root>/.claude/personas/<person>/tasks/`) is edited only with `--here`.
2. Read the whole task file.
3. Map the request: step → Steps (keep numbering; `move step 4 to 2` reorders) · input → Inputs / Ask before starting · format → Output format · rule → Rules · check → Quality checklist · save location → `save_to:` · jobs → `jobs:` · alias → `aliases:` · `rename <new>` → new slug/file name + `name:`. Remove/change: fuzzy match; ask if several candidates.
4. **copy-to <person>** → copy the task into that person's `tasks/` folder with `owner:` changed and personal details removed; ask before overwriting if they already have one. (Tasks are never shared — copying makes an independent copy.)
5. **delete** → show purpose + step count, confirm with AskUserQuestion (Delete / Cancel).
6. Show `section | old → new`; apply directly if explicit, ask if you interpreted. Bump `updated:`. Confirm in one line.
