---
name: persona-remember
description: Save what was learned in the current chat about the active persona (new preferences, facts, corrections) into its main file or the current project's add-on, so future chats know it. Use when the user types /persona-remember or says "remember this for Alex", "save this to the persona".
argument-hint: [note] [--to <name>] [--here] | auto on|ask|off | review | undo
---

# /persona-remember — save learnings into the persona

Arguments: `$ARGUMENTS`

## Sub-commands (check these first)
- `auto` (same as `auto on`) / `auto on` / `auto ask` / `auto off` → set `auto_learn: auto|ask|off` in the persona frontmatter (add the line if missing), bump `updated:`, confirm in one line. Applies from now on in this chat too.
- `review` → list every entry tagged `_(auto …)_` (main file + project add-on), numbered with their section, `inferred` ones marked. Ask with AskUserQuestion (multiSelect): which to **keep** (tag removed → becomes a normal entry), the rest are deleted. Offer "keep all".
- `undo` → remove the most recent auto-saved entry (or the ones saved in the last reply), show what was removed.
Otherwise — a full sweep of the chat:

1. **Which persona**: `--to <name>` if given, else the active one; neither → ask.
2. **Read** the main file and, if it exists, the project add-on `<project root>/.claude/personas/<slug>.md` (root = `git rev-parse --show-toplevel`, else working directory).
3. **What to save**: the given note; otherwise scan this conversation for lasting things about the person — stated preferences, corrections to your answers, facts about their work/life/projects, new shorthand. Skip one-off task details and anything already saved.
4. **Where each item goes**:
   - About the person in general → main file.
   - Only true for this project → project add-on (`--here` forces this for all items), creating it from `~/.claude/personas/_PROJECT_TEMPLATE.md` if needed.
   - Only about how they want one job done → `## Job notes` (`- <job-slug>: …`); about one of their routine tasks → that task's Rules in `~/.claude/personas/<slug>/tasks/<task>.md`.
   - Then the section: clear rule/preference → Rules / Never do / Writing style / Understanding style (e.g. "didn't get it until you showed an example") / Life & lifestyle / Background / Glossary. Anything that is not a lasting rule or fact is dropped.
   **No chat memory.** Persona files hold only rules and facts about the person — never what was discussed: no conversation summaries, task details, questions asked, dates of chats or quotes. Something that isn't a lasting rule or fact is not saved.
5. **Show the list** as `everywhere|this project|job · section | new entry` and ask with one AskUserQuestion (multiSelect, so they can untick). Write only what's approved. Never store passwords, card numbers or other secrets.
6. Bump `updated:`. Confirm in one line.
