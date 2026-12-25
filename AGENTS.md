# Project AGENTS.md

> Project-specific instructions. Inherits global behavior from `~/.codex/AGENTS.md`.

## Project Info

### Purpose

> Personal plugin marketplace: one GitHub repo (`elite-guy5/burl-skills-library`)
> that serves Burl's Claude Code and Codex plugins and skills, installed with
> `claude plugin marketplace add` or `codex plugin marketplace add` instead of
> copying files by hand.

### Language / Framework

> Markdown skills (`SKILL.md` with YAML frontmatter) and JSON manifests
> (`.claude-plugin/marketplace.json`, `.claude-plugin/plugin.json`) in Claude
> Code's plugin format, which Codex also reads. No code, package manager, build
> system, or database.

### Key Entry Points

> `.claude-plugin/marketplace.json` (the catalog, named `burl-skills-library`),
> `plugins/<plugin>/.claude-plugin/plugin.json`,
> `plugins/<plugin>/skills/<skill>/SKILL.md`

### Repository Layout

| Path | What it is |
|------|------------|
| `.claude-plugin/marketplace.json` | Catalog named `burl-skills-library`. Claude Code and Codex both read it |
| `plugins/obsidian-vault-ingest/` | One skill: the daily Morning Run for the obsidian-m3 vault (Obsidian, Microsoft 365, Todoist and Azure DevOps MCP tools) |
| `plugins/weekly-pr-review-patterns/` | One skill plus zsh `scripts/` (`az` CLI and `jq`) and a report template in `references/`. Weekly retro on the ADO AI code reviewer; read-only in ADO, writes one Obsidian report |
| `plugins/resume-screener/` | One skill. Keep its examples fictional: this repo is public |
| `plugins/verify/` | One skill. General end-to-end verification for any project; defers to a project's own verify skill |
| `.claude/skills/verify/` | Project skill, not a published plugin. Verifies changes to this repo, with `scripts/check_catalog.py` and its unit tests |
| `README.md` | Install, update and add-a-plugin steps for both CLIs |
| `file` | Leftover placeholder from the first commit. Not part of the marketplace |

Current versions: `obsidian-vault-ingest` 0.1.1, `weekly-pr-review-patterns` 0.1.2, `resume-screener` 0.1.0, `verify` 0.1.0. Each folder name matches the
plugin's `name` in `plugin.json` and in `marketplace.json`.

How the marketplace works:

- The marketplace root is the folder that contains
  `.claude-plugin/marketplace.json`. Here, that is the repo root.
- `marketplace.json` needs `name`, `owner` and a `plugins` array. Each entry
  needs a `name` and a `source`.
- `source` is a path relative to the repo root. It starts with `./`, uses
  forward slashes, and never uses `..`.
- A plugin keeps `plugin.json` inside `.claude-plugin/`. Its `skills/`,
  `commands/`, `agents/`, hooks and `.mcp.json` sit at the plugin root.
- Codex uses the same files. It looks for a marketplace at
  `.agents/plugins/marketplace.json` first and then at
  `.claude-plugin/marketplace.json`, and it reads a plugin's
  `.claude-plugin/plugin.json`. Do not add a second catalog under
  `.agents/plugins/`: Codex would read it and ignore the shared one.
- Install: `claude plugin marketplace add elite-guy5/burl-skills-library` then
  `claude plugin install <plugin>@burl-skills-library`; for Codex,
  `codex plugin marketplace add elite-guy5/burl-skills-library` then
  `codex plugin add <plugin>@burl-skills-library`.

---

## Commands

| Task | Command |
|------|---------|
| **Build** | None. Plugins ship as source |
| **Test** | Follow `.claude/skills/verify/SKILL.md`. No plugin test suite. Run `claude plugin validate .` from the repo root (marketplace and every plugin) and `claude plugin validate ./plugins/<plugin>` for a single plugin |
| **Format** | No formatter configured. Keep JSON valid: `python3 -m json.tool <file>.json` |
| **Lint / Typecheck** | `claude plugin validate` (above) |
| **Run** | Try a plugin without installing it: `claude --plugin-dir ./plugins/<plugin>`. Test installs without touching your own setup: `CLAUDE_CONFIG_DIR=<tmp> claude plugin marketplace add "$PWD"` then `claude plugin install <plugin>@burl-skills-library`; for Codex, `CODEX_HOME=<tmp> codex plugin marketplace add "$PWD"` then `codex plugin add <plugin>@burl-skills-library` |

### Required Verification Flow

After editing files:

```text
1. Run the project-native formatter for changed files, if configured.
2. Run the project-native lint or typecheck command, if configured.
3. Run the relevant tests.
4. Review the diff.
5. Declare completion only after verification passes or clearly report failures.
```

If the project has no formatter, linter, or tests yet, state that explicitly and
verify with the best available command.

---

## Conventions

### Testing

> No automated tests yet. A change counts as verified when:
>
> - `claude plugin validate` passes for every plugin it touches, and
> - the skill has been tried once in a session started with `--plugin-dir`.
>
> If a plugin gets a bundled script with non-trivial logic, add a stdlib
> `unittest` file next to it (`scripts/test_<script>.py`). Do not add a test
> framework dependency.

### Coding Style & Architecture

> - **One plugin per folder under `plugins/`.** Name the folder after the
>   plugin's kebab-case `name`, with no version and no spaces.
> - **Register every plugin in `.claude-plugin/marketplace.json`.** A plugin
>   that is not listed there cannot be installed from this marketplace.
> - **Versioning.** Set `version` in `plugin.json` only, never in the
>   marketplace entry, and bump it on every change. Installed copies only
>   update when the version changes. Codex labels a plugin with no version
>   `local`, so always set one.
> - **Skill frontmatter.** `name` matches the skill's folder name. The
>   `description` says what the skill does and when to use it, because Claude
>   and Codex load skills based on it.
> - **No machine-specific paths.** Refer to bundled files as
>   `${CLAUDE_PLUGIN_ROOT}/...`.
> - **No secrets.** Plugins read credentials from the user's environment
>   (`${VAR}` in `.mcp.json`) or from `userConfig` with `sensitive: true`.
> - **obsidian-vault-ingest defers to the vault.** The vault's own `CLAUDE.md`
>   is the authoritative contract; the skill is a runbook that points at it.
>   When editing the skill, keep that precedence and its unattended-run rules
>   (no questions, only the write actions it names).

### Model Selection

How to set the model in Claude Code:

- Interactive session: `/model` (`/fast` toggles faster Opus output; it does not
  downgrade to a smaller model).
- Per subagent: the `model:` key in the agent definition's frontmatter, or the
  `model` parameter on an `Agent` call, which overrides it.
- This repo is stdlib-Python-and-YAML with a 28-test suite that runs in seconds,
  so the implementer tier is the default. Escalate to the reviewer tier only for
  changes that cross `render_config.py`, `validate_build.py` and the config
  files at once — that triple is where the real coupling lives.
- **For this repo:** the bullet above was copied from another project. This
  repo has no `render_config.py`, `validate_build.py` or test suite. Use the
  implementer tier for skill and manifest edits. Use the reviewer tier only for
  changes that touch `marketplace.json` and several plugins at once, or that
  touch a plugin's MCP or hook configuration.

---

## Token-Saver File Boundaries

- Keep generated files, secrets, logs, coverage reports, dependency folders,
  local databases, and binary assets out of agent context by default.
- Projects should maintain:
  - `AGENTS.md` path guidance and LeanCTX path controls for Codex context-budget exclusions.
  - `.claude/settings.json` for Claude Code permissions and tool behavior.

- If this repository requires broader or narrower exclusions, update the local
  settings or context-layer files instead of weakening global behavior.
- Keep `.claude/settings.local.json` for private machine-local Claude settings
  only, and do not commit it.

---

## Development Workflow

This repository inherits the global session requirements:

- Use LeanCTX for AST-aware workspace scoping when available.
- Activate Caveman for conversational efficiency when available.
- Superpowers is optional and limited to two skills: `brainstorming` and
  `writing-plans`. Invoke them only when explicitly requested or when an active
  workflow already requires them.
- Do not use Superpowers' subagent-driven development, `executing-plans`, or the
  `using-superpowers` bootstrap.

When Superpowers is invoked, follow the `brainstorming` and `writing-plans`
workflows, including their spec, plan, and worktree requirements. In Claude Code,
execute the resulting plan with `fable-foreman` or `opus-foreman`, never with
Superpowers' execution skills. Select between them by: the model leading the
session. Use `opus-foreman` when Claude Opus leads. Use `fable-foreman` for
any other frontier-class lead.

When Superpowers is not in use, follow this repository's normal development and
verification rules.

### 1. Planning And Subagents

Use subagents only when persistent task state, parallel investigation,
isolation, or review checkpoints materially help.

Do not spawn additional agents for docs-only edits, one-file fixes, simple
config changes, command output checks, formatting, linting, or tasks where all
steps must be performed sequentially.

Default flow:

```text
1. Clarify the goal, or use the active Superpowers plan when one exists
   (brainstorming -> writing-plans).
2. Split the work into atomic tasks with clear file ownership and verification.
3. Keep sequential or tightly coupled work in the main agent.
4. Dispatch plan execution to fable-foreman or opus-foreman. Use other focused
   subagents only for independent tasks outside a plan.
5. Use the main agent as supervisor and final reviewer.
```

### 2. Test-Driven Development

This repository prefers TDD by default for non-trivial code changes.

Follow the Red, Green, Refactor cycle when practical:

1. Write a failing test.
2. Verify the test fails with the project-native test command.
3. Implement the minimum code required.
4. Refactor while keeping tests green.

For trivial changes, documentation-only edits, or config-only changes, use the
most relevant verification command instead. In this repo that is
`claude plugin validate` on each changed plugin.

### 3. Code Review And Branch Completion

Workflow:

```text
Request code review
        |
Address feedback
        |
Run verification
        |
Merge or create PR
        |
Clean up branch
```

The remote is GitHub (`elite-guy5/burl-skills-library`). The `gh` login
`m3ac-johnsonb` is a collaborator with push access. Push with
`git push origin main`. `gh auth setup-git` has made `gh` the only credential
helper for github.com, so Git Credential Manager no longer opens a sign-in
window. If that window appears again, rerun `gh auth setup-git`. Do not add
`-c credential.helper=...` to the push: it adds a helper after GCM instead of
replacing it.
