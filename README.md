<img src=".claude-plugin/icon.png" width="96" align="right" alt="">

# Claude Personas

Skills for [Claude Code](https://claude.com/claude-code) that let Claude answer **for a specific person**:
it knows who they are, writes the way they like, explains the way they understand, follows their rules —
thinks in the **job** you give it (coding, marketer, video editor, or your own) and runs each person's own
**routine tasks** (report, notes, or anything you define).

```
/persona alex                         → Claude answers for Alex (with Alex's default jobs)
/persona alex coding                  → ...thinking like a developer
/persona alex video-editor, marketer  → ...both jobs combined into one expert
```

## Install

**Option A — script (recommended, gives the short `/persona` commands)**
```bash
git clone https://github.com/MohanViswagnaMR/claude-personas.git
cd claude-personas
./install.sh
```
Restart Claude Code. Update later with `git pull && ./install.sh`. Remove with `./install.sh uninstall`
(your personas are kept).

**Option B — Claude Code plugin**
```
/plugin marketplace add MohanViswagnaMR/claude-personas
/plugin install personas@claude-personas
```
Plugin commands are namespaced, e.g. `/personas:persona alex coding`. Starter templates and jobs are
copied to `~/.claude/personas/` the first time you use a command.

## Quick start
```
/create-persona Alex      ← short interview: who they are, writing style, understanding style
/persona alex coding      ← use it
```

## How it works

### WHO — the person · `~/.claude/personas/<name>.md`
| Section | What it's for |
|---|---|
| Identity | Full name, **what to call them** (Claude addresses them by name), date of birth |
| Education · Experience | Optional — helps judge what they already know |
| Life & lifestyle | Routine, budget, time limits — keeps advice realistic |
| **Writing style** | How answers are written: length, tone, format, language |
| **Understanding style** | How they take things in: examples first, diagrams, step-by-step, jargon explained… |
| Rules · Never do | Always / never |
| Background · Glossary | Their world and their shorthand |
| Job notes | How *this* person wants a job done (`- coding: Python only`) |
| Per project | Rules only for one project folder |

### JOB — the role · `~/.claude/personas/jobs/<job>.md`
Mindset · Skills · **Thinking format** (the steps to structure any task) · Output format · Rules ·
Quality checklist · Tools. Shared by every persona. Starter jobs: `coding`, `video-editor`, `marketer`.
Several jobs → the first one leads, the others merge in. Unknown job → Claude offers to create it.

### TASK — a person's own routine · `~/.claude/personas/<person>/tasks/<task>.md`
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

### Project rules (later wins)
1. Main persona file
2. `## Per project` lines in it, matched by folder name
3. Add-on file inside the project: `<project>/.claude/personas/<name>.md`
   (add `.claude/personas/` to that project's `.gitignore` if you don't want it committed)

### Auto-learn
While a persona is active Claude picks up **lasting rules and facts** from the chat (things you say,
corrections, patterns seen twice) and saves them to the right section, tagged `_(auto)_`, with a
`📝 Saved to …` line. **No chat memory** — never conversation history, summaries or task details.
Contradictions always ask first. Set per person: `auto_learn: auto | ask | off`.

**Priority:** safety > person's rules > person's job notes > job file > Claude defaults.
Writing & understanding style come from the person; task structure comes from the job.

## Commands
| Command | What it does |
|---|---|
| `/persona <name> [job, job]` | Load a person (+ jobs). `/persona` alone shows what's active |
| `/persona-job <job>` · `+job` · `-job` | Switch / add / drop jobs mid-chat |
| `/create-persona <name>` | New person (short interview) |
| `/persona-edit <name> <change>` | Change a person — `--here` (project add-on), `--project <folder>`, `job <job>: …` |
| `/persona-remember` | Sweep the chat for new rules/facts and save the ones you approve |
| `/persona-remember auto on\|ask\|off` · `review` · `undo` | Auto-learn mode · review auto entries · undo last |
| `/persona-list` · `/job-list` | List people / jobs |
| `/create-job <job>` · `/job-edit <job> <change>` | New job · change or delete a job |
| `/persona <name> <task> [input]` | Load the person and run their task in one go |
| `/persona-task <task> [input]` | Run a task of the loaded person (no task = list theirs) · `--save` · name only needed if none is loaded |
| `/create-task [person] <name>` · `/task-edit [person] <task> <change>` | New task for a person (from an example or "what we just did") · change, rename, `copy-to <person>`, delete |
| `/persona-export [person…]` | Everything (people, tasks, jobs, skills) in one `.zip` → `~/Downloads` |
| `/persona-import <file.zip>` | Set up a new computer from that file (asks before replacing anything) |
| `/persona-sync` | Same personas on every computer via a **private** GitHub repo (auto pull on start, auto upload after changes) |
| `/persona-off` | Back to normal answers |
| `/persona-delete <name>` | Delete a person (asks first) |

## Same personas on every computer
```
/persona-sync              → first computer: creates a PRIVATE repo (claude-personas-data) and uploads your personas
/persona-sync join <repo>  → every other computer (after installing the skills and `gh auth login`)
```
After that it's automatic: the latest personas are pulled when Claude Code starts, and changes are uploaded
after each reply. Offline is fine — it catches up later. If the same file changed on two computers,
`/persona-sync` helps you merge them; nothing is lost.

## Move to a new computer (one-off, no GitHub)
```
/persona-export                    → ~/Downloads/personas-export-<date>.zip  (people, tasks, jobs + the skills)
/persona-import ~/personas-export-<date>.zip    → on the new computer
```
No skills on the new computer yet? Unzip the export and run
`python3 skills/persona-export/personas_sync.py apply <the zip> --skills yes`, then restart Claude Code.
The export holds personal details — keep it private.

## Privacy
Everything stays in plain markdown files on your machine (`~/.claude/personas/`). Nothing is uploaded
by these skills. Passwords, card numbers and other secrets are never saved. Claude answers *for* the
person — it never pretends to be them.

## License
MIT
