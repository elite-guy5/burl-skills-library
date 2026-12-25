# burl-skills-library

Plugin marketplace for Claude Code and Codex. Both read the catalog at `.claude-plugin/marketplace.json`.

| Plugin | What it does |
|--------|--------------|
| `obsidian-vault-ingest` | Daily Morning Run for the obsidian-m3 vault: Teams transcripts, wiki ingest, calendar and daily note, and the Priorities-Status epic refresh. |
| `weekly-pr-review-patterns` | Weekly retro on the automated AI code reviewer for the M3LLC Data and Analytics ADO project: closed PRs, coverage gaps, false positives and duplicates, written to a dated Obsidian report. Read-only in ADO. Needs the `az` CLI (azure-devops extension) and `jq`. |
| `resume-screener` | Screen and score candidate resumes against a job description, with scorecards and a ranked recommendation table. |
| `verify` | Verify a code change end to end: run the project's own checks, exercise the changed behavior, and report the evidence. |

## Claude Code

```bash
claude plugin marketplace add elite-guy5/burl-skills-library
claude plugin install obsidian-vault-ingest@burl-skills-library
```

Update: `claude plugin marketplace update burl-skills-library`, then `claude plugin update <plugin>@burl-skills-library`, and restart Claude Code.

## Codex

```bash
codex plugin marketplace add elite-guy5/burl-skills-library
codex plugin add obsidian-vault-ingest@burl-skills-library
```

Update: `codex plugin marketplace upgrade burl-skills-library`, then `codex plugin add <plugin>@burl-skills-library`, and restart Codex.

## Add a plugin

1. Create `plugins/<plugin-name>/.claude-plugin/plugin.json` and put skills at `plugins/<plugin-name>/skills/<skill-name>/SKILL.md`.
2. Add an entry to `.claude-plugin/marketplace.json` with `"source": "./plugins/<plugin-name>"`.
3. Bump `version` in `plugin.json` on every change. Installed copies only update when the version changes.
4. Run `claude plugin validate .` before pushing. In Claude Code, `/verify` runs the full check in `.claude/skills/verify/`.

Do not add a second catalog at `.agents/plugins/marketplace.json`: Codex reads that path first and would ignore the shared one.
