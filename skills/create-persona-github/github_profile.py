#!/usr/bin/env python3
"""Summarise a PUBLIC GitHub profile as compact JSON for building a persona.

  github_profile.py <username or profile URL> [--repos 12] [--readmes 4] [--private]

Uses `gh api` when available (higher rate limit), else the public REST API.
Public data only, unless --private: then ALSO your own private repos — allowed only when
<username> is the account `gh` is logged in as. E-mail addresses are never included.
"""
import base64, collections, json, re, shutil, subprocess, sys, urllib.request

def api(path):
    if shutil.which("gh"):
        r = subprocess.run(["gh", "api", path], capture_output=True, text=True)
        if r.returncode == 0:
            return json.loads(r.stdout)
        if "Not Found" in r.stderr:
            return None
    req = urllib.request.Request("https://api.github.com/" + path.lstrip("/"),
                                 headers={"Accept": "application/vnd.github+json", "User-Agent": "claude-personas"})
    try:
        with urllib.request.urlopen(req, timeout=20) as f:
            return json.load(f)
    except Exception:
        return None

def readme(owner, repo, limit=2500):
    d = api(f"repos/{owner}/{repo}/readme")
    if not d or "content" not in d:
        return None
    txt = base64.b64decode(d["content"]).decode("utf-8", "replace")
    txt = re.sub(r"<[^>]+>", " ", txt)                 # drop html
    txt = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", txt)      # drop images/badges
    txt = re.sub(r"[ \t]+", " ", txt)
    txt = re.sub(r"\n{3,}", "\n\n", txt).strip()
    return txt[:limit]

def main():
    if len(sys.argv) < 2:
        sys.exit("usage: github_profile.py <username|url> [--repos N] [--readmes N]")
    login = re.sub(r"^https?://(www\.)?github\.com/", "", sys.argv[1]).strip("/@ ").split("/")[0]
    nrepos = int(sys.argv[sys.argv.index("--repos") + 1]) if "--repos" in sys.argv else 12
    nread = int(sys.argv[sys.argv.index("--readmes") + 1]) if "--readmes" in sys.argv else 4
    private = "--private" in sys.argv
    u = api(f"users/{login}")
    if not u or "login" not in u:
        sys.exit(f"GitHub user not found: {login}")
    if private:
        if not shutil.which("gh"):
            sys.exit("--private needs the GitHub CLI (gh) logged in as you.")
        me = subprocess.run(["gh", "api", "user", "-q", ".login"], capture_output=True, text=True).stdout.strip()
        if me.lower() != u["login"].lower():
            sys.exit(f"--private only works for your own profile (gh is logged in as {me or 'nobody'}, not {u['login']}).")
        repos = []
        page = 1
        while True:
            batch = api(f"user/repos?per_page=100&page={page}&affiliation=owner&visibility=all&sort=pushed") or []
            repos += batch
            if len(batch) < 100:
                break
            page += 1
    else:
        repos = api(f"users/{login}/repos?per_page=100&sort=pushed") or []
    # skip forks, archived repos and the persona sync repo itself (it holds the personas)
    own = [r for r in repos if not r.get("fork") and not r.get("archived")
           and "synced by claude-personas" not in (r.get("description") or "")]
    own.sort(key=lambda r: (r.get("stargazers_count", 0) * 3 + (1 if r.get("description") else 0), r.get("pushed_at", "")), reverse=True)
    top = own[:nrepos]
    langs = collections.Counter()
    for r in own[:30]:
        for k, v in (api(f"repos/{login}/{r['name']}/languages") or {}).items():
            langs[k] += v
    total = sum(langs.values()) or 1
    commits = []
    for r in top[:5]:
        for c in (api(f"repos/{login}/{r['name']}/commits?per_page=8&author={login}") or [])[:8]:
            m = c.get("commit", {}).get("message", "").split("\n")[0]
            if m:
                commits.append(m[:120])
    out = {
        "login": u["login"], "name": u.get("name"), "bio": u.get("bio"), "company": u.get("company"),
        "location": u.get("location"), "blog": u.get("blog") or None, "twitter": u.get("twitter_username"),
        "hireable": u.get("hireable"), "joined": (u.get("created_at") or "")[:10],
        "public_repos": u.get("public_repos"), "followers": u.get("followers"),
        "profile_readme": readme(login, login, 3000),
        "languages_pct": {k: round(v * 100 / total) for k, v in langs.most_common(10)},
        "topics": collections.Counter(t for r in own for t in r.get("topics", [])).most_common(15),
        "includes_private": private,
        "private_repos": sum(1 for r in repos if r.get("private")),
        "repos": [{"name": r["name"], "private": bool(r.get("private")), "description": r.get("description"), "language": r.get("language"),
                   "topics": r.get("topics", []), "stars": r.get("stargazers_count", 0),
                   "updated": (r.get("pushed_at") or "")[:10], "homepage": r.get("homepage") or None} for r in top],
        "readmes": {r["name"]: readme(login, r["name"]) for r in top[:nread]},
        "recent_commit_messages": commits[:30],
        "forks_count": sum(1 for r in repos if r.get("fork")),
    }
    print(json.dumps(out, indent=1, ensure_ascii=False))

if __name__ == "__main__":
    main()
