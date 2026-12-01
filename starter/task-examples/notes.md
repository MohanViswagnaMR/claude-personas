---
name: Notes
slug: notes
owner: <person-slug>       # the persona this task belongs to
aliases: [note, meeting-notes, summary-notes]
jobs: []
save_to:
updated: 2026-12-02
---

# Task: Notes

## Purpose
- Turn raw material (a meeting, a call, an article, a video transcript, the chat so far) into clean notes the person can act on.

## Inputs (what the task works from)
- Text after the command, a pasted transcript, or a file path (required — one of these)
- If none is given: the current conversation

## Ask before starting (only if missing)
- What the source is, if nothing was given and the chat is empty

## Steps
1. Read all of the source; note who/what/when if present.
2. Pull out the main points, decisions, numbers and names — exactly as stated, nothing invented.
3. Group related points under short headings.
4. List action items with owner and due date when they're stated.
5. List open questions or things that were unclear.
6. Write a 2–3 line summary on top.

## Output format
- **Summary** (2–3 lines) → **Key points** (grouped bullets) → **Decisions** → **Action items** (`- [ ] who — what — when`) → **Open questions**
- Skip any section that has nothing in it.

## Rules
- Only what's in the source; mark guesses with "(?)".
- Keep the person's writing and understanding style.

## Quality checklist (check before finishing)
- [ ] Nothing invented
- [ ] Every action item has a clear "what"
- [ ] Short enough to read in 1 minute
