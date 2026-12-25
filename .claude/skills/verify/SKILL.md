---
name: verify
description: Verify changes to this plugin marketplace repo before committing or pushing. Use after editing marketplace.json, any plugin.json, SKILL.md, or bundled script, and whenever asked to check, test, or verify work in this repo.
---

# Verify this repo

Run every step from the repo root. Fix what fails, then rerun that step. Independent steps can run in parallel.

## 1. Static checks

```bash
git fetch -q origin
claude plugin validate .
python3 .claude/skills/verify/scripts/check_catalog.py
(cd .claude/skills/verify/scripts && python3 -m unittest -q)
```

Also run `claude plugin validate ./plugins/<plugin>` for each changed plugin, and any `test_*.py` next to a changed script. Its plugin directory notes about a missing license or icon do not fail the check: this repo is a personal marketplace.

`check_catalog.py` covers this repo's own rules: folder, catalog, and skill names match; versions live only in `plugin.json`; changed plugins have a version bump over `origin/main`.

## 2. Install test

Use a throwaway config so the user's own setup is untouched:

```bash
tmp=$(mktemp -d)
CLAUDE_CONFIG_DIR="$tmp" claude plugin marketplace add "$PWD"
CLAUDE_CONFIG_DIR="$tmp" claude plugin install <plugin>@burl-skills-library
CLAUDE_CONFIG_DIR="$tmp" claude plugin list
```

If `codex` is installed, repeat with `CODEX_HOME="$tmp"`, `codex plugin marketplace add "$PWD"`, and `codex plugin add <plugin>@burl-skills-library`.

## 3. Trial run

For each changed skill, start a session that loads the plugin from source, with a prompt a user would plausibly type:

```bash
claude -p "<prompt>" --plugin-dir ./plugins/<plugin> --no-session-persistence --output-format stream-json --verbose
```

Confirm the output shows a `Skill` call for the right skill and that the result follows its instructions.

Some skills write to real systems such as a notes vault, calendar, or task list. For those, pass `--tools "Skill,Read"` and add `--strict-mcp-config` so no connectors load. Check only that the skill triggers and plans the right steps, and say the write path was not tested.

## 4. Public repo check

Read the full diff, including new files. It must contain no secrets, machine-specific paths, or real people's data. Examples must be fictional.

## Report

List each step as passed, failed, or skipped, with the reason for any skip. Do not call the change verified if a step failed or the trial run was skipped.
