#!/usr/bin/env python3
"""Check the repo's catalog rules that `claude plugin validate` may not enforce.

Usage: check_catalog.py [repo_root] [base_ref]
Compares versions with base_ref (default origin/main). Exits 1 on any problem.
"""
import json
import re
import subprocess
import sys
from pathlib import Path


def git(root, *args):
    return subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)


def changed_files(root, base):
    diff = git(root, "diff", "--name-only", base)
    if diff.returncode:
        raise SystemExit(f"cannot compare with {base}: {diff.stderr.strip()}")
    new = git(root, "ls-files", "--others", "--exclude-standard")
    return (diff.stdout + new.stdout).splitlines()


def parse_version(text):
    if not re.fullmatch(r"\d+\.\d+\.\d+", text or ""):
        return None
    return tuple(int(part) for part in text.split("."))


def check(root, base):
    problems = []
    if (root / ".agents/plugins/marketplace.json").exists():
        problems.append(".agents/plugins/marketplace.json exists; Codex would ignore the shared catalog")
    catalog = json.loads((root / ".claude-plugin/marketplace.json").read_text())
    entries = {entry["name"]: entry for entry in catalog["plugins"]}
    folders = {path.name for path in (root / "plugins").iterdir() if path.is_dir()}
    problems += [f"{n}: folder is not in marketplace.json" for n in sorted(folders - entries.keys())]
    problems += [f"{n}: in marketplace.json but has no folder" for n in sorted(entries.keys() - folders)]
    changed = changed_files(root, base)

    for name in sorted(folders & entries.keys()):
        if entries[name].get("source") != f"./plugins/{name}":
            problems.append(f"{name}: source must be ./plugins/{name}")
        if "version" in entries[name]:
            problems.append(f"{name}: set version in plugin.json only, not in marketplace.json")
        manifest_path = f"plugins/{name}/.claude-plugin/plugin.json"
        if not (root / manifest_path).exists():
            problems.append(f"{name}: missing {manifest_path}")
            continue
        manifest = json.loads((root / manifest_path).read_text())
        if manifest.get("name") != name:
            problems.append(f"{name}: plugin.json name is {manifest.get('name')!r}")
        version = parse_version(manifest.get("version"))
        if version is None:
            problems.append(f"{name}: plugin.json needs an x.y.z version")
        for skill in sorted((root / "plugins" / name / "skills").glob("*/SKILL.md")):
            found = re.search(r"^name:\s*(\S+)\s*$", skill.read_text(), re.M)
            if not found or found.group(1) != skill.parent.name:
                problems.append(f"{name}: skill name must match its folder {skill.parent.name}")
        old = git(root, "show", f"{base}:{manifest_path}")
        if version and old.returncode == 0 and any(f.startswith(f"plugins/{name}/") for f in changed):
            old_version = parse_version(json.loads(old.stdout).get("version"))
            if old_version and version <= old_version:
                problems.append(f"{name}: changed since {base} but version was not bumped")
    return problems


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    base = sys.argv[2] if len(sys.argv) > 2 else "origin/main"
    problems = check(root, base)
    for problem in problems:
        print(f"FAIL {problem}")
    if not problems:
        print("OK catalog rules")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
