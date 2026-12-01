---
name: persona-sync
description: Keep personas (people, their tasks, jobs) the same on every computer through a PRIVATE GitHub repo — set it up on the first computer, join it from others, and sync automatically (pull when Claude Code starts, upload after changes). Use when the user types /persona-sync or asks "sync my personas", "use my persona on another computer", "personas on every computer", or after a sync-conflict notice.
argument-hint: [setup [repo-name] | join <owner/repo> | status | pull | push | auto on|off | disconnect]
---

# /persona-sync — your personas on every computer

Arguments: `$ARGUMENTS`

The helper is `<this skill's base directory>/persona_sync.sh` (call it `SYNC`); run it with `bash`. It keeps `~/.claude/personas/` in a **private** GitHub repo (default name `claude-personas-data`), using the GitHub CLI (`gh`) login.

## No argument
Run `bash SYNC status`.
- **Not synced** → explain in 2 lines, then ask one multiple-choice question: `This is my first computer — create the private repo (default)` · `I already set it up on another computer — join it` · `Not now`. Then follow **setup** or **join**.
- **Synced** → show the status lines. If a conflict was reported (or pull/push says so), follow **Conflicts**.

## setup [repo-name] — first computer
1. Check `gh auth status`; not logged in → tell the user to run `! gh auth login`, then stop.
2. Say what will happen in one line ("Create a PRIVATE GitHub repo <name> and upload ~/.claude/personas — your profile, tasks and jobs") and ask to confirm (multiple choice: `Create it (default)` · `Use a different name` · `Cancel`). This uploads personal data, so always confirm.
3. `bash SYNC setup [name]`. It refuses to continue silently if the repo isn't private — if it prints a WARNING, stop and tell the user.
4. Automatic sync is **on by default**: run `bash SYNC hooks default` to make sure (it respects an earlier `auto off`) — skip for plugin installs (base directory inside `~/.claude/plugins/`), which ship the hooks.
5. Tell the user how to add another computer (see below).

## join <owner/repo> — every other computer
1. Persona skills must be installed there first (`git clone https://github.com/MohanViswagnaMR/claude-personas && ./install.sh`, or the plugin), and `gh auth login` done.
2. No repo given → `gh repo list --json name,visibility` and offer the private repos whose name contains "persona" as multiple choice (+ Other).
3. `bash SYNC join <owner/repo>`. Nothing on this computer is lost: files only here are added and uploaded; files that differ keep the online version and this computer's copy goes to `personas/_local-<time>/`; the old folder is kept as `~/.claude/personas.before-sync-<time>/`. Report those numbers; if `_local-…` has files, offer to compare and merge them (then delete that folder).
4. `bash SYNC hooks default` (on by default; skip for plugin installs, as above). Say: restart Claude Code.

## Everyday
- Automatic: on every Claude Code start the latest personas are pulled; after every reply that changed a persona file, the change is committed and uploaded in the background. Offline → works from the local copy and uploads later.
- `pull` / `push` → run `bash SYNC pull` / `bash SYNC push "<short message>"` and report.
- `auto on|off` → `bash SYNC hooks on|off` (default is on; "off" is remembered on this computer, even across reinstalls).
- `disconnect` → confirm first, then `bash SYNC disconnect` (stops syncing here; keeps all files and the GitHub repo).

## Conflicts
Happens when the same file was changed on two computers before they synced. Nothing is lost.
1. `git -C ~/.claude/personas fetch` and `git -C ~/.claude/personas diff HEAD @{u} --stat` to see which files differ.
2. For each file show both versions' differing lines briefly and ask (multiple choice): `Merge both (default)` · `Keep this computer's` · `Keep the online one`.
3. Apply: merge by hand-editing the file (keep every rule/fact from both, newer wins on direct contradictions) → `git -C ~/.claude/personas pull --rebase` resolving with the chosen content, `git add`, `git rebase --continue`; then `bash SYNC push "Resolve sync conflict"`.

## Rules
- The data repo must be **private**. Never make it public, never push personas to the public `claude-personas` code repo.
- Never force-push and never delete the GitHub repo.
