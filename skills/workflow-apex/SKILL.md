---
# claude-tools: requires=plan-change,verify-runtime,adversarial-review,reconcile-docs,ship
name: apex
description: Systematic implementation of a feature or multi-file change — plan, execute, verify, then optional tests, adversarial review, doc reconciliation and PR. Orchestrates the plan-change, verify-runtime, adversarial-review, reconcile-docs and ship skills.
argument-hint: "[-a] [-x] [-t] [-e] [-b] [-p] [-w] [--teams] <task description>"
---

# APEX — Plan, Execute, Verify, Ship

An orchestrator: each stage is an atomic skill, invoked with the Skill tool. Run the stages in order, apply user feedback inside the current stage, never exit early.

## Policies

The shared rules in `.claude/rules/` apply — `language.md`, `concision.md`, `interactive-stops.md`. Specific to APEX:

- **Auto** — with `-a`, skip confirmations and take the documented defaults. Doc changes still ask.
- **PR** — `-p` is itself the authorization to push and open the PR: no confirmation for those.
- **Agents** — every `Agent` call whose result the next stage needs passes `run_in_background: false`. Repeat the concision rule to each agent and ask for the result, not a write-up.

## Flags

Short flags or the same intent in plain words ("avec review", "ouvre une PR").

| Flag | Effect |
|---|---|
| `-a`, `--auto` | Minimal confirmations |
| `-x`, `--examine` | Adversarial review after verification |
| `-t`, `--test` | Write and run tests for the change |
| `-e`, `--economy` | No subagents, direct tools only |
| `-b`, `--branch` | Feature branch, a commit per logical unit |
| `-p`, `-pr`, `--pr` | Open a PR at the end (implies `-b`) |
| `-w`, `--worktree` | Must run inside a git worktree; push after each commit (implies `-b`) |
| `--teams` | Parallel execution and review through the `Workflow` tool — the user's explicit opt-in |

## Stages

1. **Setup**
   - `-w`: if `git rev-parse --git-dir` equals `git rev-parse --git-common-dir`, stop — `-w` needs a worktree (`git worktree add ../<name> <branch>`).
   - `-b` / `-p` / `-w`: on `main`/`master`, create `feat/<kebab-name>` (confirm the name unless `-a`); otherwise keep the current branch.
   - Show the active flags in one line.

2. **Plan** — `plan-change` (`--auto` with `-a`, `--economy` with `-e`). Keep its tasks, its levels and any deferred slices.

3. **Execute**
   - Default: implement the tasks in order — read before writing, nothing outside the plan, `TaskUpdate` as each one starts and ends. Delegate a large task to its agent (`team-dev-front` · `team-dev-back` · `team-dev`) unless `-e`.
   - `--teams` with 3+ tasks: follow `references/execute-teams.md`.
   - With `-b`: commit each logical unit — explicit paths only, never `git add .` / `-A` / `git stash`, gitmoji subject. With `-w`: push right after each commit.

4. **Verify** — `verify-runtime` on what the task changes. Then scan the diff once: unplanned files, unmet acceptance criteria, leftover TODO/FIXME or debug output. With `-x` and not `-e`, `team-pm` checks the criteria against the code.

5. **Tests** (`-t`) — read 1-3 existing tests close to the change, follow their conventions exactly, and propose a test plan (confirm unless `-a`). Write the tests, then run them in a fix loop: max 3 attempts per failing test, 10 in total, then ask. A config or infra error is reported, not looped on.

6. **Review** (`-x`) — `adversarial-review` (`--auto`, `--economy`, `--teams` passed through).

7. **Docs** — `reconcile-docs`, before the final commit.

8. **Ship** (`-b`) — `ship --kind feature`: level `pr` with `-p`, else `push` (skipped when `-w` already pushed everything); `--authorized` with `-a` or `-p`; `--slice 1/N` when the plan was split.

## Output

```
🏁 APEX — <task>
✓ Plan · ✓ Execute · ✓ Verify [· ✓ Tests] [· ✓ Review] · Docs: <status>
Branch: <branch> · Commits: <n> · PR: <url or —>
[Follow-up PRs: 2. <slice> · 3. <slice> → relaunch /apex on the next slice]
```
