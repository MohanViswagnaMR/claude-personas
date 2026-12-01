---
name: create-job
description: Create a new job definition in ~/.claude/personas/jobs/<job>.md — the mindset, skills, thinking format, output format, rules and quality checklist Claude uses when a persona is loaded with that job (e.g. /persona alex accountant). Use when the user types /create-job <job> or asks to "create a job", "add a role for personas".
argument-hint: <job name> [optional description]   e.g.  accountant
---

# /create-job — define a new job

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/_TASK_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/task-examples/` into `_task-examples/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS`

1. **Name & slug** (lowercase, spaces → `-`). If `~/.claude/personas/jobs/<slug>.md` or a job with that alias exists → stop, offer `/job-edit <job>`.
2. **Draft it** from `~/.claude/personas/jobs/_JOB_TEMPLATE.md` (read it; look at one existing job such as `coding.md` for the level of detail). Fill every section from real professional practice for that role:
   - Mindset — 3 bullets on how a strong professional in this role thinks
   - Skills to apply — the concrete skills
   - Thinking format — 4–7 numbered steps to structure any task in this role
   - Output format, Rules, Never do, Quality checklist (4–6 checks)
   - Tools / Claude skills — matching skills available in this session, if any
   - `aliases:` — common other names for the role
   Use anything the user wrote in the arguments.
3. **Show a short summary** (mindset + thinking steps) and ask once: save as is, or change something? If the user said "just create it", save directly.
4. Write `~/.claude/personas/jobs/<slug>.md` with today's date. Say `/persona <name> <job>` to use it, `/job-edit <job>` to change it, and that per-person tweaks go in the person's `## Job notes` via `/persona-edit <name> job <job>: …`.
