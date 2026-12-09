---
# claude-tools: requires=issue-brief,reproduce-bug,verify,reconcile-docs,ship
name: fix
argument-hint: "[-a] [-r] [-w] [-pr] [--issue <n>] <error description>"
description: Systematic bug fix — reproduce and find the root cause, choose a solution, implement it, check it, then optional review and PR. Orchestrates the reproduce-bug, verify, reconcile-docs and ship skills.
---

# Fix

Each stage is an atomic skill or a short gate. Run them in order to the end; user feedback is applied inside the current stage. Fix the reported bug only — adjacent problems get reported. The answer is the root cause, then the fix, in a couple of lines.

| Flag | Effect |
|---|---|
| `-a`, `--auto` | Recommended solution, minimal prompts — doc changes still ask |
| `-r`, `--review` | Code review of the fix |
| `-w`, `--worktree` | Must run inside a git worktree; commit + push the fix for local review |
| `-pr`, `--pull-request` | Fix branch, commit, push and PR once verified; the flag is the authorization |
| `--issue <n>` | The bug comes from a GitHub issue — also `#<n>` or an issue URL in the description |

## Stages

0. **Issue** (`--issue`) — `issue-brief`: its reproduction steps and comments are the bug report; keep its link line for Ship.
1. **Setup** — `-w`: if `git rev-parse --git-dir` equals `git rev-parse --git-common-dir`, stop: `-w` needs a worktree. `-pr`: on `main`/`master`, `git checkout -b fix/<kebab-slug>` now (`fix/<issue>-<kebab-slug>` from an issue).
2. **Root cause** — `reproduce-bug`. Keep its table and its tracked debug logs.
3. **Solutions** — 2 to 3, without touching files: a quick fix (symptom), a proper fix (root cause), a refactor only when it prevents a whole class of bugs. Each with approach, files, effort, risk, pros/cons, checked against the codebase's patterns — by `team-architect` when the fix crosses modules. Recommend one; the user chooses (`-a` takes the recommendation).
4. **Fix** — exactly the chosen solution. 1-2 lines → directly; otherwise delegate to `team-dev-front` · `team-dev-back` · `team-dev` with the solution and the root cause. Then remove every tracked debug log.
5. **Verify** — `verify`. A reproduction captured as a failing test must now pass. Never run the app in real conditions — the user tests it. Failure → back to stage 3 or 4.
6. **Review** (`-r`) — Claude Code's built-in `/code-review` on the diff — `--fix` with `-a`, otherwise list the findings and ask which to apply. Add `/security-review` when the diff touches auth, user input or secrets. Then `verify` again. Built-in missing → say so and skip the stage; never hand-roll a review.
7. **Confirm** — unless `-a`, the user confirms the fix works.
8. **Docs** — `reconcile-docs`, only when the root cause or the fix contradicts a documented contract, flow or requirement.
9. **Ship** (`-w` / `-pr`) — `ship --kind fix --authorized`: `pr` with `-pr`, `push` with `-w`. It gets the root cause, the solution and `--link` from the issue brief.

## Output

```
🔧 Fix verified
Root cause: <one line>
Fix: <one line> — <files>
Verification: ✓ static · ✓ checks [· ✓ review] · ✓ confirmed
[PR: <url>] [· Issue: #<n>]
```
