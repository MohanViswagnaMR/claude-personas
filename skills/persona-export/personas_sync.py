#!/usr/bin/env python3
"""Export / import Claude Personas as one portable .zip file.

  export  [--out FILE] [--people a,b] [--no-jobs] [--no-skills]
  plan    FILE                       -> JSON: what an import would add / skip / conflict
  apply   FILE --conflicts keep|take|both [--people a,b] [--no-jobs] [--skills auto|yes|no]

Only touches $CLAUDE_CONFIG_DIR (default ~/.claude): personas/ and the persona skills.
Never runs anything from the zip.
"""
import argparse, datetime, io, json, os, shutil, sys, zipfile
from pathlib import Path, PurePosixPath

CLAUDE = Path(os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude")
PERSONAS = CLAUDE / "personas"
SKILLS_DIR = CLAUDE / "skills"
SKILL_NAMES = ["persona", "create-persona", "create-persona-github", "persona-edit", "persona-list", "persona-remember",
               "persona-off", "persona-delete", "persona-job", "create-job", "job-edit", "job-list",
               "persona-task", "create-task", "task-edit", "persona-export", "persona-import", "persona-sync"]
FORMAT = "claude-personas-export"
SKIP_DIRS = {".trash"}
TODAY = datetime.date.today().isoformat()


def people_in(root: Path):
    return sorted(p.stem for p in root.glob("*.md") if not p.name.startswith("_") and p.name != "README.md")


def collect(people, jobs=True):
    """Yield (archive path under personas/, local path)."""
    for p in sorted(PERSONAS.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(PERSONAS)
        top = rel.parts[0]
        if top in SKIP_DIRS or top.startswith((".", "_imported-", "_local-")) or p.name.startswith(".") or p.suffix in {".zip"}:
            continue
        if len(rel.parts) == 1 and not rel.name.startswith("_") and rel.name != "README.md":
            if rel.stem not in people:          # a person file
                continue
        elif top == "jobs":
            if not jobs:
                continue
        elif top.startswith("_") or rel.name == "README.md":
            pass                                 # templates, examples
        elif top not in people:                  # <person>/tasks/...
            continue
        yield "personas/" + rel.as_posix(), p


def cmd_export(a):
    everyone = people_in(PERSONAS)
    people = [x.strip().lower() for x in a.people.split(",")] if a.people else everyone
    missing = [x for x in people if x not in everyone]
    if missing:
        sys.exit(f"Unknown persona(s): {', '.join(missing)}. Have: {', '.join(everyone) or 'none'}")
    out = Path(a.out or Path.home() / "Downloads" / f"personas-export-{TODAY}.zip").expanduser()
    out.parent.mkdir(parents=True, exist_ok=True)
    n = 1
    base = out
    while out.exists():
        n += 1
        out = base.with_name(f"{base.stem}-{n}{base.suffix}")
    files = list(collect(people, not a.no_jobs))
    skill_src = Path(__file__).resolve().parent.parent      # folder holding the skills
    manifest = {
        "format": FORMAT, "version": 1, "created": TODAY,
        "people": people,
        "tasks": {p: sorted(x.stem for x in (PERSONAS / p / "tasks").glob("*.md")) for p in people},
        "jobs": [] if a.no_jobs else sorted(x.stem for x in (PERSONAS / "jobs").glob("*.md") if not x.name.startswith("_")),
        "skills": [] if a.no_skills else [s for s in SKILL_NAMES if (skill_src / s / "SKILL.md").exists()],
    }
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("manifest.json", json.dumps(manifest, indent=2))
        for arc, p in files:
            z.write(p, arc)
        for s in manifest["skills"]:
            for f in sorted((skill_src / s).rglob("*")):
                if f.is_file() and "__pycache__" not in f.parts:
                    z.write(f, f"skills/{s}/{f.relative_to(skill_src / s).as_posix()}")
        z.writestr("README.txt", README)
    print(json.dumps({"file": str(out), "bytes": out.stat().st_size, "files": len(files), **manifest}, indent=2))


README = """Claude Personas export
======================
Your personas, their tasks and jobs (+ the persona skills), for Claude Code.

On a new computer:
  - Skills already installed?  In Claude Code run:   /persona-import <path to this zip>
  - Not installed yet?         unzip it, then:  python3 skills/persona-export/personas_sync.py apply <this zip> --conflicts keep --skills yes
                               (installs the skills + personas into ~/.claude), restart Claude Code.

Contains personal information. Keep it private.
"""


def safe_members(z):
    """Allowed entries only; blocks absolute paths, '..' and anything outside personas/ or skills/<known>/."""
    ok = []
    for info in z.infolist():
        if info.is_dir():
            continue
        p = PurePosixPath(info.filename)
        if p.is_absolute() or ".." in p.parts or "\\" in info.filename:
            raise SystemExit(f"Unsafe path in zip: {info.filename}")
        if p.parts[0] == "personas" and len(p.parts) >= 2:
            ok.append(info)
        elif p.parts[0] == "skills" and len(p.parts) >= 3 and p.parts[1] in SKILL_NAMES:
            ok.append(info)
    return ok


def open_export(path):
    path = Path(path).expanduser()
    if not path.exists():
        sys.exit(f"File not found: {path}")
    z = zipfile.ZipFile(path)
    try:
        man = json.loads(z.read("manifest.json"))
    except KeyError:
        sys.exit("Not a personas export (no manifest.json).")
    if man.get("format") != FORMAT:
        sys.exit("Not a personas export (wrong format).")
    return z, man


def wanted(arc, people, jobs):
    parts = PurePosixPath(arc).parts
    if parts[0] != "personas":
        return True
    rel = parts[1:]
    if len(rel) == 1 and not rel[0].startswith("_") and rel[0] != "README.md":
        return PurePosixPath(rel[0]).stem in people
    if rel[0] == "jobs":
        return jobs
    if rel[0].startswith("_") or rel[0] == "README.md":
        return True
    return rel[0] in people


def plan(z, man, people, jobs, skills):
    res = {"new": [], "same": [], "conflict": [], "skills_installed": [], "skills_missing": []}
    for s in man.get("skills", []):
        (res["skills_installed"] if (SKILLS_DIR / s / "SKILL.md").exists() else res["skills_missing"]).append(s)
    for info in safe_members(z):
        arc = info.filename
        if not wanted(arc, people, jobs):
            continue
        if arc.startswith("skills/"):
            continue
        dest = PERSONAS / PurePosixPath(arc).relative_to("personas")
        data = z.read(info)
        if not dest.exists():
            res["new"].append(arc)
        elif dest.read_bytes() == data:
            res["same"].append(arc)
        else:
            res["conflict"].append(arc)
    return res


def cmd_plan(a):
    z, man = open_export(a.file)
    people = man["people"]
    out = plan(z, man, people, True, "auto")
    out["export"] = {k: man[k] for k in ("created", "people", "tasks", "jobs")}
    out["existing_people"] = people_in(PERSONAS) if PERSONAS.exists() else []
    print(json.dumps(out, indent=2))


def cmd_apply(a):
    z, man = open_export(a.file)
    people = [x.strip().lower() for x in a.people.split(",")] if a.people else man["people"]
    jobs = not a.no_jobs
    p = plan(z, man, people, jobs, a.skills)
    backup = None
    if PERSONAS.exists() and any(PERSONAS.iterdir()) and (p["conflict"] and a.conflicts == "take"):
        backup = PERSONAS / ".trash" / f"before-import-{datetime.datetime.now():%Y%m%d-%H%M%S}.zip"
        backup.parent.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(backup, "w", zipfile.ZIP_DEFLATED) as bz:
            for f in PERSONAS.rglob("*"):
                if f.is_file() and ".trash" not in f.relative_to(PERSONAS).parts:
                    bz.write(f, f.relative_to(PERSONAS).as_posix())
    written, kept, both = [], [], []
    for arc in p["new"] + p["conflict"]:
        dest = PERSONAS / PurePosixPath(arc).relative_to("personas")
        data = z.read(arc)
        if arc in p["conflict"]:
            if a.conflicts == "keep":
                kept.append(arc); continue
            if a.conflicts == "both":
                dest = PERSONAS / f"_imported-{TODAY}" / PurePosixPath(arc).relative_to("personas")
                both.append(str(dest))
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)
        written.append(str(dest))
    installed = []
    if a.skills == "yes" or (a.skills == "auto" and p["skills_missing"]):
        names = man.get("skills", []) if a.skills == "yes" else p["skills_missing"]
        members = [i for i in safe_members(z) if i.filename.startswith("skills/")]
        for s in names:
            target = SKILLS_DIR / s
            if a.skills == "yes" and target.exists():
                shutil.rmtree(target)
            for info in members:
                parts = PurePosixPath(info.filename).parts
                if parts[1] == s:
                    d = SKILLS_DIR.joinpath(*parts[1:])
                    d.parent.mkdir(parents=True, exist_ok=True)
                    d.write_bytes(z.read(info))
            installed.append(s)
    print(json.dumps({"written": written, "kept_mine": kept, "saved_as_copy": both,
                      "unchanged": len(p["same"]), "skills_installed": installed,
                      "backup": str(backup) if backup else None}, indent=2))


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    e = sub.add_parser("export"); e.add_argument("--out"); e.add_argument("--people")
    e.add_argument("--no-jobs", action="store_true"); e.add_argument("--no-skills", action="store_true")
    pl = sub.add_parser("plan"); pl.add_argument("file")
    ap_ = sub.add_parser("apply"); ap_.add_argument("file")
    ap_.add_argument("--conflicts", choices=["keep", "take", "both"], default="keep")
    ap_.add_argument("--people"); ap_.add_argument("--no-jobs", action="store_true")
    ap_.add_argument("--skills", choices=["auto", "yes", "no"], default="auto")
    a = ap.parse_args()
    {"export": cmd_export, "plan": cmd_plan, "apply": cmd_apply}[a.cmd](a)


if __name__ == "__main__":
    main()
