---
name: persona-task
description: Run a saved routine task (~/.claude/personas/tasks/<task>.md — e.g. report, notes, or any task the user created) for the active persona or the task's default person, following the task's steps and output format in that person's style. With no argument, lists the tasks. Use when the user types /persona-task <task> [input], or says "run my report task", "do the notes routine".
argument-hint: <task> [input / topic / file] [--for <name>] [--save]   e.g.  notes meeting.txt
---

# /persona-task — run a routine task

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md`, `~/.claude/personas/tasks/_TASK_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/tasks/` into `tasks/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS`

## Where tasks live
`~/.claude/personas/tasks/<slug>.md` (skip `_TASK_TEMPLATE.md`). A project copy `<project root>/.claude/personas/tasks/<slug>.md` replaces it (project root = `git rev-parse --show-toplevel`, else the working directory).

## Steps
1. **No argument** → list tasks as a table: Task | Aliases | Purpose | Default person | Jobs | Saves to. End with `/persona-task <task> …` to run, `/create-task <name>` to add. Stop.
2. **Match the task** (first word) by slug / `name:` / `aliases:`, case-insensitive, close spellings ok. Not found → show the list and offer `/create-task <name>`. The rest of the arguments = the input.
3. **Read the task file in full.**
4. **Who it's for**: `--for <name>` > the persona active in this chat > the task's `persona:` > no persona. Load the person the `/persona` way (main file + project layers) if not already active. Their `## Task notes` bullets for this task (`- <task-slug>: …`) apply on top of the task file.
5. **Jobs**: think in the task's `jobs:` for this task only (merged with any active jobs, task's jobs lead). After the task, go back to the jobs that were active before.
6. **Inputs**: use the input given; read files/paths named in it; for inputs the task says to collect (e.g. git log, a folder), collect them. Ask only what the task's "Ask before starting" lists and is still missing — one AskUserQuestion round at most.
7. **Run the Steps in order.** Follow Rules; write in the Output format, in the person's writing and understanding style, addressed by their name. Run the Quality checklist silently before finishing.
8. **Save**: if `save_to:` is set or `--save` is given, write the result there (`{date}` = today `YYYY-MM-DD`, `{topic}` = short slug of the input, `{task}` = task slug; `--save` with no `save_to:` → ask where). Never overwrite an existing file — add `-2`, `-3`. Show the result in chat too (or a short summary + the path if it's long).
9. End with one line: `Done — <task> for <name>` (+ path if saved).

## Rules
- The task file is a recipe: never write results, inputs or chat content into it.
- If a step can't be done (missing access, empty input), say which and continue with the rest.
- Never send, post or publish anything as part of a task unless the task's steps say so **and** the user confirms in this chat.
