---
name: ship
description: Commit, push and open a pull request for finished work — explicit-path gitmoji commits, a guarded push, and a plain-language French PR. Use whenever work is done and has to be committed, pushed or turned into a PR, on its own ("commit", "pousse", "ouvre une PR") or as the last step of a workflow.
argument-hint: "[commit|push|pr] [--kind feature|fix] [--authorized] [--slice N/M]"
---

# Ship

Finished, verified work → git and GitHub. No code change, no extra check.

| Argument | Default | Meaning |
|---|---|---|
| `commit` · `push` · `pr` | `pr` | How far to go; each level includes the previous ones |
| `--kind feature\|fix` | inferred | PR template in `references/pr-description.md` |
| `--authorized` | off | The caller's `-pr` / `-w` already authorizes push and PR: don't ask |
| `--slice N/M` | — | The plan was split: title suffix ` (N/M)`, and a `## PR suivantes` section listing the rest |

1. **Branch** — on `main`/`master`, create `<feat|fix>/<kebab-slug>` first (confirm the name unless `--authorized`).
2. **Commit** — stage this task's files by explicit path: never `git add .` / `-A` / `git stash`, since parallel agents may own other changes in the tree. A modified file the task didn't touch stays out — mention it. Gitmoji subject describing the effect.
3. **Push** (`push`, `pr`) — unless `--authorized`, show the commits and confirm. `git push -u origin <branch>`.
4. **PR** (`pr`) — reuse the open PR for the branch if there is one. Otherwise write title and body from the work's context (root cause, plan, checks run) following `references/pr-description.md` — never a paraphrase of the diff — and create it with `gh pr create`, or the GitHub MCP tools where `gh` isn't available.

## Output

```
🚀 Shipped — <branch> · <n> commit(s) · pushed ✓/— · PR <url or —>
```
