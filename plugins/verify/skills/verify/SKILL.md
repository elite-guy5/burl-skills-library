---
name: verify
description: >
  Verify that a code change works by running the project's own checks and exercising the
  changed behavior end to end. Use after implementing a feature, fix, or refactor, before
  saying work is done, and for requests like "verify this", "test your work", "does it
  actually work", or "make sure nothing broke".
---

# Verify

Prove the change works by observing it. Passing tests are part of the evidence, not all of it.

## 1. Find the project's instructions

If the project has its own verify skill (for example `.claude/skills/verify/SKILL.md`), follow that and stop here.

Otherwise find the real commands in `CLAUDE.md`, `AGENTS.md`, the README, CI workflows, and package scripts or Makefiles. Do not invent commands. If there is no command for something, say so.

## 2. Define what working means

From the request and the diff, list the behaviors that must now be true, plus nearby behavior that must not have changed. For a bug fix, include the original reproduction: it should fail without the fix and pass with it.

Do not stash, reset, or check out over the user's uncommitted work to test the old version. Use a separate worktree or a temporary copy.

## 3. Run the project's checks

Run the formatter, lint, type checks, and tests that cover the change, then the wider suite when practical. Run independent checks in parallel. If something fails, find out whether it also fails without the change before calling it unrelated.

## 4. Exercise the change

Use it the way its user would:

| Change | How to check it |
|--------|-----------------|
| Web UI | Open the page, do the task, look at a screenshot, read the console |
| API or service | Start it locally, send real requests, check responses and stored data |
| CLI or script | Run it with normal, empty, and invalid input; check output and exit code |
| Library | Call the public API from a short throwaway script |
| Mobile app | Run it in a simulator and go through the changed screen |
| Data or migration | Run on a copy or sample; compare counts and spot-check rows |
| Config or CI | Run the tool's validate or dry-run command |

Try at least one edge case likely to break it.

Test against local or disposable resources only. Do not touch production, send real messages, or spend money without the user's approval.

## 5. Fix and repeat

If a check fails because of the change, fix the cause and rerun the affected checks. Never weaken, skip, or delete a test to get a pass. If the same failure survives several different fixes, stop and report what you know.

Stop any servers and remove any temporary files you created.

## 6. Report

Lead with the verdict: **verified**, **partly verified**, or **failing**. Then list:

- each behavior checked, the command or action used, and what happened
- anything not checked, and why

Only say "verified" when you exercised the changed behavior in this session and it worked.
