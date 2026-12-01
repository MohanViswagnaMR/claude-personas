---
name: create-persona
description: Create a new persona file in ~/.claude/personas/ for a person — identity (full name, what to call them, DOB), optional education and experience, lifestyle, writing style, understanding style, rules and background — by interviewing the user. Use when the user types /create-persona <name> or asks to "create a persona", "add a new person profile".
argument-hint: <name> [optional description of the person]
---

# /create-persona — create a new person's persona

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/_TASK_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/task-examples/` into `_task-examples/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS` (first word(s) = the name; anything after = free-text description).

1. **Name & slug.** Slug = short lowercase name (`alex`), only `a-z0-9-`. If a file with that slug / name / alias exists → stop, offer `/persona-edit <name>` or another name.
2. **Collect what the user already gave** (arguments + chat). Then ask what's missing in at most TWO AskUserQuestion rounds (max 4 questions each, sensible options, Other always available). Skip anything already known; skip all questions if they said "just create it".
   - Round 1 — **who they are**: full name & what to call them · date of birth (accept any format; if ambiguous like 04/05/1990 ask DD/MM or MM/DD) · education & experience (optional — "skip" is fine) · lifestyle (routine, work hours, family, interests, budget/time limits)
   - Round 2 — **how to talk to them**: writing style (length, tone, format, language mix) · understanding style (examples first, visuals/diagrams, analogies, step-by-step, one idea at a time, numbers, jargon explained) · rules / never-do · default jobs (from `~/.claude/personas/jobs/`, optional)
3. **Write** `~/.claude/personas/<slug>.md` from `~/.claude/personas/_TEMPLATE.md` (read it first). Frontmatter: `name` (full name), `slug`, `call_me`, `aliases`, `dob` as `YYYY-MM-DD`, `default_jobs`, `auto_learn: auto` (unless the user wants ask/off), `created`/`updated` = today. Concise bullets; `- ` placeholder for empty sections; mark optional sections "(skipped)" if the user skipped them. Never invent facts.
4. **Show** the path and a short summary (name, how they'll be addressed, writing + understanding style in one line each), then: `/persona <name> [job]` to use it, `/persona-edit <name> …` or edit the file to change it, `/job-list` to see jobs.
5. If the user wants to use it right away, continue with the `/persona` steps.
