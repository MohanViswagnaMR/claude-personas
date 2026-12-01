---
name: job-edit
description: Add, remove or change parts of a job definition in ~/.claude/personas/jobs/<job>.md (mindset, skills, thinking format steps, output format, rules, checklist), or delete a job. Use when the user types /job-edit or says "add a step to the marketer job", "the coding job should also…".
argument-hint: <job> <add|remove|change|delete> <what>   e.g.  marketer add rule: always include a WhatsApp version
---

# /job-edit — change a job

Arguments: `$ARGUMENTS`

1. Match the job (slug / `name:` / `aliases:`). None → list jobs, offer `/create-job`.
2. Read the whole job file.
3. Map the request to a section: mindset → Mindset · skill → Skills to apply · step → Thinking format (keep numbering; place the step where it belongs) · output → Output format · rule / never → Rules / Never do · check → Quality checklist · tool/skill → Tools · alias → `aliases:`. Remove/change: fuzzy match; ask if several candidates.
4. If the change is only about how ONE person wants this job done, suggest putting it in that person's `## Job notes` instead (`/persona-edit <name> job <job>: …`) and ask which.
5. **delete** → show the file summary and confirm with AskUserQuestion (Delete / Cancel); never delete `_JOB_TEMPLATE.md`.
6. Show `section | old → new`; apply directly if explicit, ask if you interpreted. Bump `updated:`. If the job is active in this chat, use the change now.
