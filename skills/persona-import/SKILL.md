---
name: persona-import
description: Import a personas export .zip (made with /persona-export) on this computer — sets up the people, their tasks, jobs and, if missing, the persona skills, asking before anything is replaced. Use when the user types /persona-import <file> or says "import my personas", "set up my personas from this file", "restore my persona backup".
argument-hint: <path to personas-export-*.zip>
---

# /persona-import — set up personas from an export file

Arguments: `$ARGUMENTS`

The helper is `<this skill's base directory>/../persona-export/personas_sync.py` (call it `SYNC`). Run it with `python3`. It only ever writes inside `~/.claude/personas/` and `~/.claude/skills/<persona skills>/`, blocks unsafe paths in the zip, and never runs anything from the zip.

1. **Which file.** The path in the arguments. None → look for `~/Downloads/personas-export-*.zip`; offer the newest ones as a multiple-choice question (+ Other to type a path). Nothing found → ask for the path.
2. **Look before writing:** `python3 SYNC plan <file>` → JSON with the export's people, tasks and jobs, files that are `new`, `same` and `conflict` (differ from what's here), and persona skills `installed` / `missing`.
3. **Show the plan** briefly: people (with their task names) · jobs · N new files · N already identical · conflicts listed by name · skills that will be installed.
4. **Ask once** (one AskUserQuestion, multiple choice; skip questions that don't apply):
   - **Who to import?** (only if the export has more than one person) — `Everyone (default)` · each person · Other
   - **When a file already exists here and differs** (only if there are conflicts) — `Keep mine (default)` · `Take the imported one (mine is backed up first)` · `Keep both (imported copies saved in ~/.claude/personas/_imported-<date>/ to compare)`
   - **Shared jobs** — `Import jobs (default)` · `Skip jobs`
5. **Apply:** `python3 SYNC apply <file> --conflicts keep|take|both [--people a,b] [--no-jobs]`. Missing persona skills are installed from the file automatically; existing ones are left alone.
6. **Report:** what was written, kept, saved as copies, unchanged; skills installed; backup path (if any). If skills were installed, say: restart Claude Code (or start a new chat) to use them. Suggest `/persona-list` and `/persona <name>` to check.

## Rules
- Never delete anything. "Take the imported one" backs up the whole personas folder to `~/.claude/personas/.trash/before-import-<time>.zip` first.
- The export contains personal information — don't print whole files, just names and counts.
- A file that isn't a personas export (no `manifest.json` / wrong format) → stop and say so.
