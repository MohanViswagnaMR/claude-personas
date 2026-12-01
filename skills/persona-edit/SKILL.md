---
name: persona-edit
description: Add, remove or change rules, identity, writing/understanding style, job notes and information in a persona — in the main file (~/.claude/personas/<name>.md), in its Per project section, or in a project add-on file (<project>/.claude/personas/<name>.md). Use when the user types /persona-edit, or says "add a rule to Alex's persona", "only in this project…", "remove that rule", "Alex now works at…".
argument-hint: <name> [--here | --project <folder>] <add|remove|change> <what>   e.g.  alex --here add rule: show prices in USD
---

# /persona-edit — add / remove / change persona rules and info

Arguments: `$ARGUMENTS`

## 1. Which persona
First word = name (match slug, `name:` or `aliases:`, case-insensitive). No name and a persona is active → use it. None → list personas and ask.

## 2. Which layer (where the change goes)
- **Default (no flag)** → main file `~/.claude/personas/<slug>.md`, applies everywhere.
- **`--project <folder>`** or "for the my-shop project" → a bullet `- <folder>: <change>` in the main file's `## Per project` section (create the section at the end if missing). Good for small per-project tweaks kept in one place.
- **`--here`** or "only in this project / in this repo" → the project add-on file `<project root>/.claude/personas/<slug>.md` (project root = `git rev-parse --show-toplevel`, else the working directory). If it doesn't exist, create it from `~/.claude/personas/_PROJECT_TEMPLATE.md` with `extends: <slug>`, `project: <folder name>`, today's date. Tell the user this file sits inside the project, so it will be committed with the repo unless they add `.claude/personas/` to `.gitignore` — offer to do that.
- To switch off a main rule just in this project → add it under `## Ignore from main persona (here)` in the add-on.
- If the user said "only here" but gave no flag, ask which of the two project options they want (recommend `--here` for many rules, `--project` for one or two).

## 3. Read every file you will touch, in full.

## 4. Work out the change (natural language is fine)
- `add rule: …` → Rules · `add never: …` → Never do · `add info: …` → Background (Project background in an add-on) · `add term: X — meaning` → Glossary
- name / what to call them / DOB / location / languages → Identity + frontmatter (`name`, `call_me`, `dob` as YYYY-MM-DD) · `alias: X` → `aliases:` · `default job: X` → `default_jobs:` (main file only)
- education → Education · work history → Experience · routine, family, interests, limits → Life & lifestyle
- how answers should be written (length, tone, format, language) → Writing style
- how they understand things (examples, visuals, analogies, step-by-step, jargon) → Understanding style
- `job <job>: …` → `## Job notes` bullet `- <job-slug>: …` (how THIS person wants that job done; the shared job file is changed with `/job-edit`)
- `task <task>: …` → `## Task notes` bullet `- <task-slug>: …` (create the section before `## Per project` if missing; the shared task is changed with `/task-edit`)
- `remove …` → find matching bullet(s), fuzzy is fine; several candidates → show numbered and ask.
- `change …` / `replace … with …` → edit in place.
- Nothing specified → briefly show the sections of that layer and ask.

## 5. Conflicts
If the change contradicts another bullet in the same layer, show both and ask whether to replace. If it contradicts a main rule while editing a project layer, that's expected (project wins) — just mention it.

## 6. Apply
Show `layer · section | old → new` (`—` for add/remove). Explicit, unambiguous request → apply with Edit/Write; if you had to interpret, ask first. Bump `updated:` in the edited file. If the persona is active in this chat, use the change immediately. Confirm in one line naming the file.
