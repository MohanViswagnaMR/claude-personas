#!/usr/bin/env bash
# Install (or update) the persona skills into ~/.claude for the current user.
#   ./install.sh            install / update skills, add starter files that are missing
#   ./install.sh --no-auto-sync   same, but don't turn on automatic persona sync
#   ./install.sh uninstall  remove the skills (your personas in ~/.claude/personas are kept)
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILLS=(persona create-persona create-persona-github persona-edit persona-list persona-remember persona-off persona-delete persona-job create-job job-edit job-list persona-task create-task task-edit persona-export persona-import persona-sync)

if [[ "${1:-}" == "uninstall" ]]; then
  [[ -f "$CLAUDE/skills/persona-sync/persona_sync.sh" ]] && bash "$CLAUDE/skills/persona-sync/persona_sync.sh" unhook
  for s in "${SKILLS[@]}"; do rm -rf "$CLAUDE/skills/$s"; done
  echo "Removed the persona skills. Your personas are still in $CLAUDE/personas."
  exit 0
fi

mkdir -p "$CLAUDE/skills" "$CLAUDE/personas/jobs" "$CLAUDE/personas/_task-examples"
for s in "${SKILLS[@]}"; do
  rm -rf "$CLAUDE/skills/$s"
  cp -r "$SRC/skills/$s" "$CLAUDE/skills/$s"
done

# Starter files: templates, examples and README are refreshed; your personas, jobs and tasks are never overwritten.
cp "$SRC/starter/_TEMPLATE.md" "$SRC/starter/_PROJECT_TEMPLATE.md" "$SRC/starter/README.md" "$CLAUDE/personas/"
cp "$SRC/starter/jobs/_JOB_TEMPLATE.md" "$CLAUDE/personas/jobs/"
cp "$SRC/starter/_TASK_TEMPLATE.md" "$CLAUDE/personas/"
cp "$SRC"/starter/task-examples/*.md "$CLAUDE/personas/_task-examples/"   # examples, refreshed
for d in jobs; do
  for f in "$SRC"/starter/$d/*.md; do
    [[ -e "$CLAUDE/personas/$d/$(basename "$f")" ]] || cp "$f" "$CLAUDE/personas/$d/"
  done
done

# Automatic sync is ON by default: two Claude Code hooks (pull on start, push after changes).
# They do nothing until /persona-sync is set up. Opt out with --no-auto-sync or /persona-sync auto off.
if [[ "${1:-}" != "--no-auto-sync" ]]; then
  bash "$CLAUDE/skills/persona-sync/persona_sync.sh" hooks default
fi

echo "Installed ${#SKILLS[@]} skills into $CLAUDE/skills"
echo "Personas folder: $CLAUDE/personas"
echo "Restart Claude Code, then try:  /create-persona <your name>"
