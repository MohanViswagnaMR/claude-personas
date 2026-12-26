#!/bin/bash
# SessionStart hook: show the user which persona is on (systemMessage) and tell Claude to load it or ask which (additionalContext).
dir="$HOME/.claude/personas"
names=()
for f in "$dir"/*.md; do
  n=$(basename "$f" .md)
  case "$n" in _*|README|*[!A-Za-z0-9._\ -]*) continue ;; esac   # skip templates and names that would break the JSON below
  names+=("$n")
done
case ${#names[@]} in
  0) exit 0 ;;
  1) show="👤 Persona ${names[0]} is on. It loads with your first message. /persona-off to stop."
     ctx="Personas plugin: one saved persona, '${names[0]}'. Before answering the user's first message, load it with the personas:persona skill (args: ${names[0]}), then answer as usual. Skip if the user says not to." ;;
  *) list=$(IFS=,; echo "${names[*]}"); list=${list//,/, }
     show="👤 Personas: $list. I will ask who is asking with your first message."
     ctx="Personas plugin: saved personas: $list. Before answering the user's first message, ask who is asking as a multiple-choice question with the AskUserQuestion tool, never as plain text: one option per persona plus 'No persona' (more than 3 personas: the first 3, the rest go under Other). Then load the pick with the personas:persona skill. Skip the question if the message already names one." ;;
esac
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$show" "$ctx"
