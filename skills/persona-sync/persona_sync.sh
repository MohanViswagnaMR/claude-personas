#!/usr/bin/env bash
# Keep ~/.claude/personas in sync across computers through a PRIVATE GitHub repo.
#   setup [repo-name]     first computer: make the personas folder a git repo, create a private GitHub repo, push
#   join  <owner/repo>    another computer: connect to the existing repo (local files are kept, nothing lost)
#   pull  [--hook]        get the latest (quiet; used by the SessionStart hook)
#   push  [--hook] [msg]  save + upload changes, if any (quiet; used by the Stop hook)
#   status                show repo, last sync, pending changes
#   hooks on|off          turn automatic pull/push on or off (edits ~/.claude/settings.json)
#   disconnect            stop syncing on this computer (removes .git, keeps every file)
set -uo pipefail
CLAUDE="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
DIR="$CLAUDE/personas"
SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
HOST="$(hostname -s 2>/dev/null || echo computer)"
G() { git -C "$DIR" "$@"; }
synced() { [[ -d "$DIR/.git" ]] && G remote get-url origin >/dev/null 2>&1; }
say() { [[ "${HOOK:-0}" == 1 ]] || echo "$@"; }
note() { echo "$@"; }   # always shown (hooks: becomes context for Claude)

write_gitignore() {
  cat > "$DIR/.gitignore" <<'GI'
.trash/
_imported-*/
_local-*/
*.zip
.DS_Store
GI
}

do_pull() {
  synced || { say "Not synced yet. Run: /persona-sync setup"; return 0; }
  if ! timeout 20 git -C "$DIR" pull --rebase --autostash -q >/dev/null 2>&1; then
    if [[ -d "$DIR/.git/rebase-merge" || -d "$DIR/.git/rebase-apply" ]]; then
      G rebase --abort >/dev/null 2>&1
      note "persona-sync: the same persona file was changed on two computers — nothing was lost. Run /persona-sync to fix it."
    else
      say "persona-sync: offline or GitHub unreachable — using the local copy."
    fi
    return 0
  fi
  say "Personas up to date."
}

do_push() {
  synced || { say "Not synced yet. Run: /persona-sync setup"; return 0; }
  local msg="${1:-Update personas}"
  if [[ -n "$(G status --porcelain)" ]]; then
    G add -A && G commit -q -m "$msg ($HOST)" || return 0
  fi
  [[ -z "$(G log --oneline @{u}..HEAD 2>/dev/null)" ]] && { say "Nothing to upload."; return 0; }
  if ! timeout 20 git -C "$DIR" pull --rebase --autostash -q >/dev/null 2>&1; then
    if [[ -d "$DIR/.git/rebase-merge" || -d "$DIR/.git/rebase-apply" ]]; then
      G rebase --abort >/dev/null 2>&1
      note "persona-sync: the same persona file was changed on two computers — nothing was lost. Run /persona-sync to fix it."
      return 0
    fi
    say "persona-sync: offline — changes saved locally, will upload next time."; return 0
  fi
  timeout 20 git -C "$DIR" push -q 2>/dev/null && say "Uploaded." || say "persona-sync: upload failed (offline?) — will retry next time."
}

do_setup() {
  local name="${1:-claude-personas-data}"
  command -v gh >/dev/null || { echo "Needs the GitHub CLI (gh). Install it and run: gh auth login"; exit 1; }
  gh auth status >/dev/null 2>&1 || { echo "Not logged in to GitHub. Run: gh auth login"; exit 1; }
  gh auth setup-git >/dev/null 2>&1
  synced && { echo "Already synced with $(G remote get-url origin)"; exit 0; }
  local owner; owner="$(gh api user -q .login)"
  if gh repo view "$owner/$name" >/dev/null 2>&1; then
    echo "Repo $owner/$name already exists — joining it instead."; do_join "$owner/$name"; return
  fi
  mkdir -p "$DIR"; write_gitignore
  [[ -d "$DIR/.git" ]] || G init -q -b main
  G add -A && G commit -q -m "Personas from $HOST" || true
  gh repo create "$name" --private --source "$DIR" --remote origin --push \
     --description "My Claude personas (private, synced by claude-personas)" >/dev/null || { echo "Could not create the repo."; exit 1; }
  [[ "$(gh repo view "$owner/$name" --json visibility -q .visibility)" == "PRIVATE" ]] || echo "WARNING: repo is not private!"
  echo "Synced: https://github.com/$owner/$name (private)"
}

do_join() {
  local repo="$1"
  command -v gh >/dev/null && gh auth setup-git >/dev/null 2>&1
  synced && { echo "Already synced with $(G remote get-url origin)"; exit 0; }
  local tmp; tmp="$(mktemp -d)"
  if [[ "$repo" == *://* || "$repo" == /* || "$repo" == git@* ]]; then   # any git URL or path
    git clone -q "$repo" "$tmp/r" || { echo "Could not clone $repo"; exit 1; }
  else
    [[ "$repo" == */* ]] || repo="$(gh api user -q .login)/$repo"
    gh repo clone "$repo" "$tmp/r" -- -q 2>/dev/null || git clone -q "https://github.com/$repo.git" "$tmp/r" || { echo "Could not clone $repo (no access?)"; exit 1; }
  fi
  local stamp; stamp="$(date +%Y%m%d-%H%M%S)"
  local localonly=0 differ=0
  if [[ -d "$DIR" ]]; then
    # keep every local file: local-only files are added; files that differ are kept in _local-<time>/
    while IFS= read -r -d '' f; do
      rel="${f#$DIR/}"
      case "$rel" in .trash/*|_imported-*|_local-*|*.zip|.git/*) continue;; esac
      if [[ ! -e "$tmp/r/$rel" ]]; then
        mkdir -p "$(dirname "$tmp/r/$rel")"; cp -p "$f" "$tmp/r/$rel"; localonly=$((localonly+1))
      elif ! cmp -s "$f" "$tmp/r/$rel"; then
        mkdir -p "$tmp/r/_local-$stamp/$(dirname "$rel")"; cp -p "$f" "$tmp/r/_local-$stamp/$rel"; differ=$((differ+1))
      fi
    done < <(find "$DIR" -type f -print0)
    [[ -d "$DIR/.trash" ]] && mkdir -p "$tmp/r/.trash" && cp -rp "$DIR/.trash/." "$tmp/r/.trash/"
    mv "$DIR" "$CLAUDE/personas.before-sync-$stamp"
  fi
  mv "$tmp/r" "$DIR"; rmdir "$tmp" 2>/dev/null
  [[ -f "$DIR/.gitignore" ]] || write_gitignore
  echo "Joined $repo."
  echo "Added from this computer: $localonly file(s). Different here than online: $differ (online version kept; this computer's copies are in personas/_local-$stamp/)."
  echo "Old folder kept at: $CLAUDE/personas.before-sync-$stamp"
  do_push "Add files from $HOST"
}

do_status() {
  if ! synced; then echo "Not synced. Run /persona-sync setup (first computer) or /persona-sync join <repo>."; return; fi
  echo "Repo: $(G remote get-url origin)"
  echo "Last change: $(G log -1 --format='%cr — %s')"
  timeout 10 git -C "$DIR" fetch -q 2>/dev/null && echo "Behind GitHub: $(G rev-list --count HEAD..@{u}) · Not uploaded: $(G rev-list --count @{u}..HEAD)" || echo "(offline)"
  local n; n="$(G status --porcelain | wc -l)"; echo "Unsaved local changes: $n"
  python3 - "$CLAUDE/settings.json" "$SELF" <<'PY'
import json,sys
try: d=json.load(open(sys.argv[1]))
except Exception: d={}
on=any("persona_sync.sh" in h.get("command","") for ev in d.get("hooks",{}).values() for m in ev for h in m.get("hooks",[]))
print("Automatic sync:", "on" if on else "off (or via plugin)")
PY
}

do_hooks() {
  # "off" is remembered per computer so a reinstall doesn't turn it back on; "default" = on unless turned off
  local mode="$1" marker="$CLAUDE/.persona-sync-off"
  case "$mode" in
    off) touch "$marker";;
    on) rm -f "$marker";;
    default) [[ -e "$marker" ]] && { echo "Automatic sync stays off (turned off earlier — /persona-sync auto on to enable)"; return 0; }; mode=on;;
  esac
  python3 - "$CLAUDE/settings.json" "$SELF" "$mode" <<'PY'
import json,os,sys
path,script,mode=sys.argv[1:4]
d=json.load(open(path)) if os.path.exists(path) else {}
hooks=d.setdefault("hooks",{})
def strip(ev):
    keep=[]
    for m in hooks.get(ev,[]):
        m["hooks"]=[h for h in m.get("hooks",[]) if "persona_sync.sh" not in h.get("command","")]
        if m["hooks"]: keep.append(m)
    if keep: hooks[ev]=keep
    else: hooks.pop(ev,None)
strip("SessionStart"); strip("Stop")
if mode=="on":
    hooks.setdefault("SessionStart",[]).append({"hooks":[{"type":"command","command":f'bash "{script}" pull --hook',"timeout":30}]})
    hooks.setdefault("Stop",[]).append({"hooks":[{"type":"command","command":f'bash "{script}" push --hook "Update personas" >/dev/null 2>&1 &',"timeout":5}]})
if not hooks: d.pop("hooks",None)
json.dump(d,open(path,"w"),indent=2); open(path,"a").write("\n")
print("Automatic sync", mode)
PY
}

cmd="${1:-status}"; shift || true
[[ "${1:-}" == "--hook" ]] && { HOOK=1; shift; }
case "$cmd" in
  setup) do_setup "$@";;
  join) [[ -n "${1:-}" ]] || { echo "Usage: join <owner/repo>"; exit 1; }; do_join "$1";;
  pull) do_pull;;
  push) do_push "$@";;
  status) do_status;;
  hooks) do_hooks "${1:-on}";;
  unhook) HOOK=1; python3 - "$CLAUDE/settings.json" <<'PY'
import json,os,sys
p=sys.argv[1]
if os.path.exists(p):
    d=json.load(open(p)); h=d.get("hooks",{})
    for ev in list(h):
        h[ev]=[m for m in h[ev] if not any("persona_sync.sh" in x.get("command","") for x in m.get("hooks",[]))]
        if not h[ev]: h.pop(ev)
    if not h: d.pop("hooks",None)
    json.dump(d,open(p,"w"),indent=2); open(p,"a").write("\n")
PY
  ;;
  disconnect) synced && rm -rf "$DIR/.git" && echo "Stopped syncing on this computer. All files kept." || echo "Not synced.";;
  *) echo "Unknown command: $cmd"; exit 1;;
esac
