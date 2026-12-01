---
name: persona-export
description: Export personas — people, their own tasks, jobs, templates and the persona skills themselves — into ONE portable .zip file to move to another computer or back up. Use when the user types /persona-export or says "export my personas", "back up my personas", "give me the persona file".
argument-hint: [person, person] [--to <folder or file>] [--no-jobs]
---

# /persona-export — everything in one file

Arguments: `$ARGUMENTS`

The helper is `<this skill's base directory>/personas_sync.py` (call it `SYNC`). Run it with `python3`.

1. **What to export.** Names in the arguments → only those people (match slug / `name:` / `call_me:` / `aliases:`). No names → ask with one AskUserQuestion (multiple choice):
   - **Who?** — `Everyone (default)` · up to 3 people by name · Other (type names)
   - **Include** (multiSelect) — `Shared jobs (default)` · `Persona skills, so a new computer can be set up from this file alone (default)`
   Skip the question if the user said "everything" / "all".
2. **Where.** `--to` if given (a folder → file goes inside it); else `~/Downloads/personas-export-<YYYY-MM-DD>.zip`. Never overwrite — the helper adds `-2`, `-3`.
3. **Run:** `python3 SYNC export [--out <file>] [--people a,b] [--no-jobs] [--no-skills]`. It prints JSON: file, size, people, tasks per person, jobs, skills.
4. **Report** in a short table: Person | Tasks · then Jobs, Skills included, file path and size.
5. **Warn in one line:** the file holds personal information (names, DOB, study/work details) — keep it private; don't post it publicly or commit it to a public repo.
6. Say how to use it: on the new computer run `/persona-import <file>` — or, if the persona skills aren't installed there yet, unzip it and run
   `python3 skills/persona-export/personas_sync.py apply <file> --skills yes`, then restart Claude Code.

## Rules
- Never upload, email or share the file yourself; just create it locally.
- What's included: `~/.claude/personas/` person files, `<person>/tasks/`, `jobs/`, templates and `_task-examples/` — never `.trash/`. Project add-ons inside other repos (`<project>/.claude/personas/`) are not included; mention this if the user has any in the current project.
