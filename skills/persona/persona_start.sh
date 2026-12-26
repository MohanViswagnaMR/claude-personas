#!/bin/bash
# SessionStart hook: tell Claude which saved personas exist so it loads one (or asks which) at the start of a chat.
dir="$HOME/.claude/personas"
names=()
for f in "$dir"/*.md; do
  n=$(basename "$f" .md)
  case "$n" in _*|README|'*') continue ;; esac
  names+=("$n")
done
case ${#names[@]} in
  0) exit 0 ;;
  1) echo "Personas plugin: one saved persona, '${names[0]}'. Before answering the user's first message, load it with the personas:persona skill (args: ${names[0]}), then answer as usual. Skip if the user says not to." ;;
  *) list=$(IFS=,; echo "${names[*]}")
     echo "Personas plugin: saved personas: ${list//,/, }. Before answering the user's first message, ask which person is asking (AskUserQuestion, with a 'no persona' option), then load the pick with the personas:persona skill. Skip the question if the message already names one." ;;
esac
