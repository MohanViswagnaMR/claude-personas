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

## TASK — a person's own routine · `~/.claude/personas/<person>/tasks/<task>.md`
Each person has their own tasks — not shared. A task is a saved recipe: Purpose · Inputs · Steps · Output
format · Rules · Checklist, plus optional jobs and a `save_to:` file (`{date}`, `{topic}`, `{task}`, `{person}`).
It runs in that person's style. `_task-examples/` has `notes` and `report` to start from.
```
/create-task alex notes                 → give Alex a notes task (from the example)
/persona alex notes meeting.txt         → load Alex and run his notes task in one go
/persona alex                           → or load Alex first…
/persona-task notes meeting.txt         → …then run tasks without repeating the name
```
Several at once, run in order (a later task can use the earlier result):
```
/persona alex
jobs
- marketer
tasks
- notes meeting.txt
- report this week
```

## Commands
| Command | What it does |
|---|---|
| `/persona alex` | Load Alex (with their default jobs, if any) |
| `/persona alex coding` | Load Alex as a coder |
| `/persona alex video-editor, marketer` | Two jobs combined (video-editor leads) |
| `/persona-job marketer` · `+coding` · `-coding` | Switch / add / drop jobs mid-chat |
| `/create-persona <name>` | New person (short interview) |
| `/create-persona-github <user>` | Draft a persona from a GitHub profile (projects, languages, coding & writing style) — you approve it; `--refresh` later. Your own profile: can include your **private** repos too |
| `/persona-edit <name> <change>` | Change the person (`--here`, `--project <folder>`, `job <job>: …`) |
| `/persona-remember [--here]` | Save what this chat learned |
| `/persona-remember auto on\|ask\|off` · `review` · `undo` | Auto-learn mode / review auto entries / undo last |
| `/persona-list` · `/job-list` | List people / jobs |
| `/create-job <job>` · `/job-edit <job> <change>` | New job / change or delete a job |
| `/persona <name> <task> [input]` | Load the person and run their task in one go |
| `/persona-task <task> [input]` | Run a task of the loaded person (no task = list theirs) |
| `/create-task [person] <name>` · `/task-edit [person] <task> <change>` | New task for a person / change, copy or delete |
| `/persona-export [person…]` | Everything (people, tasks, jobs, skills) in one `.zip` → `~/Downloads` |
| `/persona-import <file.zip>` | Set up a new computer from that file (asks before replacing anything) |
| `/persona-sync` | Same personas on every computer via a **private** GitHub repo (auto pull on start, auto upload after changes) |
| `/persona-off` | Back to normal |
| `/persona-delete <name>` | Delete a person (asks first) |
