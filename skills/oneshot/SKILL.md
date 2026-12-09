---
# claude-tools: requires=issue-brief,verify,reconcile-docs,ship
name: oneshot
description: Fast implementation of a small, single-scope change — find the 2-3 files that matter, code it, verify it, ship it. Use for a small feature, UI tweak or obvious fix in a familiar stack; use apex for cross-cutting or ambiguous work.
argument-hint: "[-b] [-pr] [-w] [--issue <n>] <task description>"
---

# OneShot

Speed is the point: minimal context, no subagents, no plan. Stuck after 2 attempts on the same issue → report the blocker and stop.

| Flag | Effect |
|---|---|
| `-b`, `--branch` | Feature branch + commit |
| `-pr`, `--pull-request` | Push and open a PR (implies `-b`); the flag is the authorization |
| `-w`, `--worktree` | Must run inside a git worktree; commit + push for local review (implies `-b`) |
| `--issue <n>` | The task comes from a GitHub issue — also `#<n>` or an issue URL in the task |

0. **Issue** (`--issue`) — `issue-brief`; an epic step or a cross-cutting issue belongs to `apex`: say so and stop.
1. **Setup** — `-w`: if `git rev-parse --git-dir` equals `git rev-parse --git-common-dir`, stop: `-w` needs a worktree. `-b`: on `main`/`master`, `git checkout -b feat/<kebab-name>` (`feat/<issue>-<kebab-name>` from an issue).
2. **Code** — `Glob` / `Grep` for the 2-3 files that matter and a similar implementation to copy the patterns from; no exploration beyond that. Implement, then run the project's formatter if it has one.
3. **Verify** — `verify`.
4. **Docs** — `reconcile-docs`, only when project docs exist and this change deviates from them.
5. **Ship** (`-b`) — `ship --kind feature`: `pr --authorized` with `-pr`, `push --authorized` with `-w`, `commit` otherwise; `--link` from the issue brief.

## Output

```
⚡ Done — <task>
Files: <list>
Verification: <verify line>
[Branch: <branch>] [PR: <url>]
```
