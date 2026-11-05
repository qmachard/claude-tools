---
name: ship
description: Commit, push and open a pull request for finished work — explicit-path gitmoji commits, a guarded push, and a plain-language French PR. Use whenever work is done and has to be committed, pushed or turned into a PR, on its own ("commit", "pousse", "ouvre une PR") or as the last step of a workflow.
argument-hint: "[commit|push|pr] [--kind feature|fix] [--authorized] [--slice N/M]"
---

# Ship — Commit, Push, PR

Take finished, verified work to git and GitHub. Nothing else: no code change, no extra check.

## Arguments

| Argument | Default | Meaning |
|---|---|---|
| `commit` · `push` · `pr` | `pr` | How far to go. Each level includes the previous ones. |
| `--kind feature\|fix` | inferred from the work | PR body template in `references/pr-description.md` |
| `--authorized` | off | The caller's flag (`-pr`, `-w`) already authorizes the push and the PR: do not ask |
| `--slice N/M` | none | The plan was split: suffix the title with ` (N/M)` and list the remaining slices |

When a workflow invokes this skill, its context (files modified, plan, root cause, checks run) is the input. Standalone, read it from the conversation and `git diff`.

## Rules

- Stage **explicit paths only** — never `git add .` / `-A`, never `git stash`. Parallel agents may own other changes in the tree.
- Stage only what this task changed. A modified file the task did not touch → leave it out and mention it in one line.
- Never commit on `main`/`master`, never push there (the `guard-push` hook enforces the push).
- Never an empty commit, never `--no-verify`, never a force push without the user's explicit ask.
- Pushing and opening a PR need either `--authorized` or a yes through `AskUserQuestion`.

## Process

### 1. Branch

`git branch --show-current`. On `main`/`master`: create `<feat|fix>/<kebab-slug>` from the task — directly with `--authorized`, otherwise confirm the name through `AskUserQuestion`.

### 2. Commit

Skip if there is nothing to commit. Otherwise:

```bash
git add <path> <path>
git commit -m "<gitmoji> <short description of the effect>"
```

One-line subject; a body only when the change needs one.

### 3. Push (`push`, `pr`)

Show the commits ahead of the remote. Without `--authorized`, confirm through `AskUserQuestion`. Then `git push -u origin <branch>` — plain `git push` once the upstream exists.

### 4. Pull request (`pr`)

1. If a PR is already open for the branch (`gh pr view --json url`), reuse it: report its URL, stop.
2. Write title and body in French, plain language, following `references/pr-description.md` and the `--kind` template. Feed it from the work's context — never paraphrase the diff.
3. With `--slice N/M`: title suffix ` (N/M)`, and a `## PR suivantes` section listing the remaining slices in order.
4. Create it with a quoted heredoc body, so accents, backticks and `$` survive:

```bash
gh pr create --title "<titre>" --body "$(cat <<'BODY'
<corps>
BODY
)"
```

## Output

```
🚀 Shipped
Branch: <branch>
Commits: <n> · Pushed: ✓/—
PR: <url or —>
```

Then return to the caller's next step, if a workflow invoked this skill.
