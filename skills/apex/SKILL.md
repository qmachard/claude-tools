---
# claude-tools: requires=issue-brief,plan-change,verify,reconcile-docs,ship
name: apex
description: Systematic implementation of a feature or multi-file change — plan, execute, verify, then optional tests, code review, doc reconciliation and PR. Orchestrates the plan-change, verify, reconcile-docs and ship skills.
argument-hint: "[-a] [-x] [-t] [-e] [-b] [-p] [-w] [--teams] [--issue <n> [--step <N>] [--base <branch>]] <task description>"
---

# APEX

Each stage is an atomic skill. Run them in order to the end; user feedback is applied inside the current stage.

Short flags, or the same intent in plain words ("avec review", "ouvre une PR"):

| Flag | Effect |
|---|---|
| `-a`, `--auto` | Minimal confirmations — doc changes still ask |
| `-x`, `--examine` | Code review after verification |
| `-t`, `--test` | Write and run tests for the change |
| `-e`, `--economy` | No subagents, direct tools only |
| `-b`, `--branch` | Feature branch, a commit per logical unit |
| `-p`, `-pr`, `--pr` | Push and open a PR at the end (implies `-b`); the flag is the authorization |
| `-w`, `--worktree` | Must run inside a git worktree; push after each commit (implies `-b`) |
| `--teams` | Parallel execution through `Workflow`; the flag is the user's opt-in |
| `--issue <n>` | The task comes from a GitHub issue — also `#<n>` or an issue URL in the task |
| `--step <N>` | With an epic issue: build that step of its plan (from `/epic`) |
| `--base <branch>` | Branch from it and open the PR into it (an epic branch) instead of the default branch |

## Stages

0. **Issue** (`--issue`) — `issue-brief` with `--step` / `--base`. Its brief and criteria become the task; its base and link line go to Setup and Ship.
1. **Setup** — `git fetch origin <base>` and branch from `origin/<base>` when `--base` is set. `-w`: if `git rev-parse --git-dir` equals `git rev-parse --git-common-dir`, stop: `-w` needs a worktree (`git worktree add ../<name> <branch>`). `-b`: on `main`/`master` or on the base, create `feat/<kebab-name>` — `feat/<issue>-<kebab-name>` from an issue (confirm the name unless `-a`).
2. **Plan** — `plan-change` (`--auto` with `-a`, `--economy` with `-e`). Keep its tasks, levels and deferred slices.
3. **Execute** — the tasks in order, nothing outside the plan. Delegate a large task to its agent unless `-e`; with `--teams` and 3+ tasks, follow `references/execute-teams.md`. With `-b`, commit each logical unit (explicit paths, gitmoji); with `-w`, push right after.
4. **Verify** — `verify`, then one pass over the diff for unplanned files, unmet criteria, leftover TODO or debug output. With `-x` (not `-e`), `team-pm` checks the criteria against the code.
5. **Tests** (`-t`) — copy the conventions of 1-3 neighboring tests, confirm the test plan unless `-a`, write the tests, then run them in a fix loop: 3 attempts per failing test, 10 overall, then ask. An infra error is reported, not looped on.
6. **Review** (`-x`) — Claude Code's built-in `/code-review` on the diff — `--fix` with `-a`, otherwise list the findings and ask which to apply. Add `/security-review` when the diff touches auth, user input or secrets. Then `verify` again. Built-in missing → say so and skip the stage; never hand-roll a review. Effort `medium`; `low` with `-e`.
7. **Docs** — `reconcile-docs`, before the final commit.
8. **Ship** (`-b`) — `ship --kind feature`: `pr` with `-p`, otherwise `push` (skipped when `-w` already pushed everything); `--authorized` with `-a` or `-p`; `--slice 1/N` when the plan was split; `--base` and `--link <line>` from the issue brief.

## Output

```
🏁 APEX — <task>
✓ Plan · ✓ Execute · ✓ Verify [· ✓ Tests] [· ✓ Review] · Docs: <status>
Branch: <branch> → <base> · Commits: <n> · PR: <url or —> [· Issue: #<n>]
[Follow-up PRs: 2. <slice> · 3. <slice> → relaunch /apex on the next slice]
```
