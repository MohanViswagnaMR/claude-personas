---
name: create-task
description: Create a routine task for ONE persona (~/.claude/personas/<person>/tasks/<task>.md) — purpose, inputs, steps, output format, save location and jobs — run later with /persona-task. Can start from an example (notes, report) or from what was just done in the chat. Use when the user types /create-task [person] <name> or asks to "make a routine for Alex", "save this as a task".
argument-hint: [person] <task name> [description]   e.g.  alex daily-standup
---

# /create-task — add a routine task to a person

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/_TASK_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/task-examples/` into `_task-examples/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS`

1. **Which person.** First word matching a persona → that person; else the active persona; else ask (list personas). The task belongs only to them.
2. **Name & slug** (lowercase, spaces → `-`). That person already has it (slug or alias) → offer `/task-edit <task>`. Another person having the same task name is fine.
3. **Starting point** (pick automatically when obvious, otherwise ask in the round below):
   - an example from `~/.claude/personas/_task-examples/` whose slug/aliases match (e.g. notes, report) → copy and adapt it;
   - "save what we just did as a task" → draft the steps from the method used in this chat (no content, results or private details from the chat);
   - otherwise start from `~/.claude/personas/_TASK_TEMPLATE.md`.
4. **Ask what's missing** in one AskUserQuestion round (max 4, sensible options, skip known ones): what it produces and for whom · what it works from (text, file, folder, git log, the chat) · show in chat or save to a file (offer `~/Documents/persona-tasks/{person}/{date}-{task}.md`) · jobs to think in (from `~/.claude/personas/jobs/`, or none).
5. **Draft**: in "Ask before starting", write each missing input as a multiple-choice question (options + default) so `/persona-task` can ask it as an MCQ. 4–8 concrete steps, output format, rules, 3–5 checklist items, shaped to this person's writing/understanding style and background. Set `owner: <person-slug>`, `updated:` today. Never invent facts about people.
6. **Show** purpose + steps briefly; ask once: save / change ("just create it" → save directly).
7. Write `~/.claude/personas/<person-slug>/tasks/<task-slug>.md` (create the folders), or with `--here` → `<project root>/.claude/personas/<person-slug>/tasks/<task-slug>.md`. Say: `/persona-task <person> <task> [input]` to run, `/task-edit` to change. For a timer, mention `/loop` (in a session) or `/schedule` (cloud).
