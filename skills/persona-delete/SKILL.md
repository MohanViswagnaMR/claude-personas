---
name: persona-delete
description: Delete a saved persona file from ~/.claude/personas/. Only when the user types /persona-delete <name> or explicitly asks to delete a persona.
argument-hint: <name>
disable-model-invocation: true
---

# /persona-delete

Argument: `$ARGUMENTS`

1. Find the persona file (slug, `name:` or `aliases:`, case-insensitive). If none, list personas and stop.
2. Show its name, path, and section sizes (number of rules, info bullets, job notes) and their tasks in `~/.claude/personas/<slug>/tasks/`.
3. Ask for confirmation with AskUserQuestion: "Delete" / "Keep a backup and delete" / "Cancel".
4. On "Keep a backup", first move the file to `~/.claude/personas/.trash/<slug>-<YYYYMMDD>.md` and the `<slug>/` folder (tasks) to `~/.claude/personas/.trash/<slug>-<YYYYMMDD>/`; on "Delete", remove both. Never delete `_TEMPLATE.md`, `_PROJECT_TEMPLATE.md`, `_TASK_TEMPLATE.md`, `_task-examples/` or `README.md`.
5. If the current project has an add-on `<project root>/.claude/personas/<slug>.md`, ask separately whether to delete that too (add-ons in other projects are left alone — mention that). If it was active in this chat, turn it off. Confirm in one line.
