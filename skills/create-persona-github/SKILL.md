---
name: create-persona-github
description: Create (or refresh) a persona from a public GitHub profile — reads the person's public profile, repos, languages, topics, READMEs and commit messages and drafts who they are, their skills, projects, coding style and default jobs, for the user to approve. Use when the user types /create-persona-github <username or URL>, or says "make a persona from this GitHub", "build a persona from my GitHub".
argument-hint: <github username or profile URL> [as <persona name>] [--refresh]
---

# /create-persona-github — persona from a GitHub profile

> **First run:** if any of `~/.claude/personas/_TEMPLATE.md`, `~/.claude/personas/_TASK_TEMPLATE.md`, `~/.claude/personas/jobs/_JOB_TEMPLATE.md` is missing, set up first: copy every file from `<this skill's base directory>/../../starter/` into `~/.claude/personas/`, `starter/jobs/` into `jobs/` and `starter/task-examples/` into `_task-examples/`, **without overwriting** existing files. Then continue.

Arguments: `$ARGUMENTS`

The helper is `<this skill's base directory>/github_profile.py` (call it `GH`).

## Steps
1. **Who.** Username or `github.com/<user>` URL from the arguments. Missing → ask (multiple choice: `My own GitHub (<gh api user -q .login>)` · Other: type a username).
2. **Not your own profile?** Ask once (multiple choice) what the persona is for: `Someone I work with / for (default)` · `A client or audience I write for` · `Cancel`. Only public GitHub data is used; don't look the person up anywhere else.
3. **Read the profile:** `python3 GH <user>` → JSON: name, bio, company, location, blog, joined, languages %, topics, top repos (description, language, topics, stars, updated), README excerpts, recent commit messages. Not found → say so and stop.
4. **Existing persona?** If a persona has `github: <user>` in its frontmatter (or the user named one with `as <name>` / `--refresh`), this is a **refresh**: only update lines tagged `_(from GitHub)_` / `_(inferred from GitHub)_` and add new ones — never touch anything the user wrote. Otherwise create a new one (slug from the first name, or `as <name>`; if that slug exists, ask: refresh it / pick another name).
5. **Draft the persona** from `~/.claude/personas/_TEMPLATE.md`. Facts get `_(from GitHub)_`; guesses get `_(inferred from GitHub)_`.
   - Frontmatter: `name` (GitHub name, else login), `slug`, `call_me` (first name), `github: <login>`, `default_jobs` (e.g. `coding`; add `video-editor` / `marketer` only if repos clearly point there), `auto_learn: auto`, dates. **No `dob`** — GitHub doesn't have it.
   - **Identity:** full name, location (if public), languages only if READMEs show them.
   - **Experience:** a short line from bio / company / what the repos show (e.g. "Builds Linux desktop tools and web apps"), joined year, rough activity.
   - **Background knowledge:** their main projects, 1 line each (what it is, language) — top 5–8 by relevance, with repo name.
   - **Job notes → coding:** main languages (with %), frameworks/tools seen in topics and READMEs, project style (e.g. "ships install scripts", "Linux / Hyprland setups").
   - **Writing style (inferred):** from READMEs and commit messages — length (terse vs detailed), tone, use of emoji, headings/tables. Mark as inferred.
   - **Glossary:** project names and their own shorthand found in READMEs.
   - **Understanding style, Life & lifestyle, Rules, Never do:** GitHub can't tell — leave placeholders.
   - Never include e-mail addresses, follower names or anything about private life, even if public.
6. **Ask what GitHub can't tell** in ONE AskUserQuestion round (multiple choice, as in `/create-persona` round 2): understanding style (multiSelect) · writing style (confirm the inferred one or change) · default jobs (multiSelect from `~/.claude/personas/jobs/`) · anything to drop from the draft. Skip on "just create it".
7. **Show** a short summary (name, call_me, top skills, 3–5 projects, inferred style) as `section | entry`, and ask: save / change. Then write `~/.claude/personas/<slug>.md` (refresh: edit only GitHub-tagged lines, bump `updated:`).
8. Say: `/persona <name>` to use it, `/create-persona-github <user> --refresh` later to pull in new projects, `/persona-edit` to change anything. If sync is on, it uploads automatically.

## Rules
- Public GitHub data only; it's a starting point — the user approves everything before it's saved.
- Never present inferences as facts; keep the tags so `/persona-remember review` and refreshes can find them.
