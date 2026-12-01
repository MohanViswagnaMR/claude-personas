---
name: persona-list
description: List all saved personas in ~/.claude/personas/ with a one-line summary each, and show which have project rules for the current project. Use when the user types /persona-list or asks "which personas do I have".
---

# /persona-list

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md`, `~/.claude/personas/tasks/_TASK_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/tasks/` into `tasks/`, **without overwriting** existing files. Then continue.

1. List `~/.claude/personas/*.md`, skipping `_TEMPLATE.md`, `_PROJECT_TEMPLATE.md`, `README.md`.
2. For each, read the frontmatter (`call_me`, `default_jobs`) and first lines of **Identity**, **Writing style** and **Understanding style**, and note which project names appear in its `## Per project` section.
3. Find the current project root (`git rev-parse --show-toplevel`, else working directory) and list any add-on files in `<root>/.claude/personas/`.
4. Show a compact table: Name | Call | Default jobs | Writing style | Understanding style | Project rules (e.g. `here: add-on file`, `here: per-project section`, `also: my-shop, my-app`) | Updated.
5. Mark the active persona with ●. Flag any add-on whose `extends:` has no main file.
6. End with: `/persona <name> [job]` to load, `/job-list` for jobs, `/create-persona <name>` to add one, `/persona-edit <name> --here …` for project rules.
No personas → say so and suggest `/create-persona <name>`.
