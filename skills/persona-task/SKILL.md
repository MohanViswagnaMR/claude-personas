---
name: persona-task
description: Run one of a person's own routine tasks (~/.claude/personas/<person>/tasks/<task>.md — e.g. Alex's report or notes) in that person's style, following the task's steps and output format. Tasks belong to one persona, not shared. With no task given, lists that person's tasks. Use when the user types /persona-task <task> [input] (person optional — defaults to the persona loaded with /persona), or says "run Alex's report task", "do my notes routine".
argument-hint: <task> [input] [--save]   (person optional — uses the loaded persona)   e.g.  notes meeting.txt
---

# /persona-task — run a person's routine task

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/_TASK_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/task-examples/` into `_task-examples/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS`

## Where tasks live — each person has their own
- `~/.claude/personas/<person-slug>/tasks/<task-slug>.md` — belongs only to that person (`owner: <person-slug>`).
- A project copy `<project root>/.claude/personas/<person-slug>/tasks/<task-slug>.md` replaces it in that project (project root = `git rev-parse --show-toplevel`, else the working directory).
- `~/.claude/personas/_task-examples/` holds examples (notes, report) — they are NOT runnable tasks; `/create-task` copies them into a person.

## Steps
1. **Whose tasks.** Normally the persona already loaded with `/persona` — no name needed. Only if the first word matches a persona AND is not one of the active person's tasks (slug / `name:` / `call_me:` / `aliases:`), that's the person and the rest is the task + input. Otherwise use the persona active in this chat. Neither → ask which person (list personas that have tasks).
2. **No task given** → list that person's tasks: Task | Aliases | Purpose | Jobs | Saves to. End with `/persona-task <task> …` to run, `/create-task <name>` to add one for them. Stop.
3. **Match the task** among **that person's tasks only** (slug / `name:` / `aliases:`, close spellings ok). Not found → say "<Name> has no <task> task", list theirs, and offer `/create-task <task>` (mention a matching example in `_task-examples/` if there is one). Never run another person's task.
4. **Read the task file in full.** Load the person the `/persona` way (main file + project layers) if not already active.
5. **Jobs**: think in the task's `jobs:` for this task only (they lead, merged with any active jobs). Afterwards go back to the jobs that were active before.
6. **Inputs**: use the input given; read files/paths it names; collect what the task says to collect (git log, a folder…). Ask only what "Ask before starting" lists and is still missing — always as **multiple-choice** (AskUserQuestion: sensible options, defaults marked "(default)", multiSelect for pick-several, Other for free text), never as a plain-text question. One round, or the rounds the task itself defines. No input at all → ask for all the task's required inputs this way.
7. **Run the Steps in order.** Follow Rules; write in the Output format, in the person's writing and understanding style, addressed by their name. Run the Quality checklist silently.
8. **Save**: if `save_to:` is set or `--save` is given, write the result there (`{date}` = today `YYYY-MM-DD`, `{topic}` = short slug of the input, `{task}` = task slug, `{person}` = person slug; `--save` without `save_to:` → ask where). Never overwrite — add `-2`, `-3`. Show the result in chat too (or a short summary + path if long).
9. End with one line: `Done — <task> for <Name>` (+ path if saved).

## Rules
- A task file is a recipe: never write results, inputs or chat content into it.
- If a step can't be done (missing access, empty input), say which and continue with the rest.
- Never send, post or publish anything unless the task's steps say so **and** the user confirms in this chat.
