# Personas & jobs

`/persona <name> [job, job]` → Claude answers as if that person is asking, addresses them by name,
writes in their **writing style**, explains in their **understanding style**, and thinks/structures
the work the way each **job** says. Works in every project.

## WHO — the person (`~/.claude/personas/<slug>.md`)
Identity (full name, what to call them, DOB) · Education & Experience (optional) · Life & lifestyle ·
Writing style · Understanding style · Rules · Never do · Background · Glossary · Job notes · Per project

**No chat memory:** files hold only rules and facts about the person — never conversation history,
summaries or task details.

Project layers (later wins): main file → `## Per project` lines → `<project>/.claude/personas/<slug>.md` add-on.

## JOB — the role (`~/.claude/personas/jobs/<job>.md`)
Mindset · Skills · Thinking format (steps) · Output format · Rules · Never do · Quality checklist · Tools.
Shared by all personas; a person's own tweaks go in their `## Job notes`. A project can override a job
with `<project>/.claude/personas/jobs/<job>.md`. Several jobs → the first one leads, the rest merge in.

Starter jobs: coding, video-editor, marketer.

## Auto-learn
While a persona is active, Claude picks up lasting things from the chat (things you say, corrections,
patterns seen 2+ times) and saves them to the right section, tagged `_(auto)_`, with a
`📝 Saved to …` line. Set per person with `auto_learn: auto | ask | off`. Contradictions always ask first.
`/persona-remember review` keeps/deletes auto entries; `undo` removes the last one; `/persona-off` does a final sweep.

## TASK — a routine · `~/.claude/personas/tasks/<task>.md`
A saved recipe you run on demand: Purpose · Inputs · Steps · Output format · Rules · Checklist, plus an
optional default person, jobs and `save_to:` file (`{date}`, `{topic}`, `{task}`). It runs in the person's
style and the task's jobs. Starter tasks: `notes`, `report`. A person's tweaks go in their `## Task notes`.
```
/persona-task notes meeting.txt        → clean notes from a transcript
/persona-task report this week --save  → status report, saved to a file
```

## Commands
| Command | What it does |
|---|---|
| `/persona alex` | Load Alex (with their default jobs, if any) |
| `/persona alex coding` | Load Alex as a coder |
| `/persona alex video-editor, marketer` | Two jobs combined (video-editor leads) |
| `/persona-job marketer` · `+coding` · `-coding` | Switch / add / drop jobs mid-chat |
| `/create-persona <name>` | New person (short interview) |
| `/persona-edit <name> <change>` | Change the person (`--here`, `--project <folder>`, `job <job>: …`) |
| `/persona-remember [--here]` | Save what this chat learned |
| `/persona-remember auto on\|ask\|off` · `review` · `undo` | Auto-learn mode / review auto entries / undo last |
| `/persona-list` · `/job-list` | List people / jobs |
| `/create-job <job>` · `/job-edit <job> <change>` | New job / change or delete a job |
| `/persona-task <task> [input]` | Run a routine task (no argument = list) |
| `/create-task <name>` · `/task-edit <task> <change>` | New routine / change or delete one |
| `/persona-off` | Back to normal |
| `/persona-delete <name>` | Delete a person (asks first) |
