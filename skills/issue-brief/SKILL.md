---
name: issue-brief
description: Turn a GitHub issue into the brief of the task at hand — the issue and its decisive comments, or for an epic step the plan's shared contract and that step's section — plus the base branch and the line that links the PR to the issue. Use when a task names an issue (#123, an issue URL, --issue), on its own or as the first stage of a workflow.
argument-hint: "<issue> [--step <N>] [--base <branch>]"
---

# Issue Brief

Read-only: never edits, labels or comments on the issue. GitHub calls follow `rules/github.md`.

1. **Resolve** — `#123`, `123`, `owner/repo#123` or an issue URL; the repository defaults to
   `git remote get-url origin`. Fetch `repos/{owner}/{repo}/issues/{n}` and its comments
   (`…/comments?per_page=100`). A `pull_request` key means it's a PR, not an issue: stop and say so.
2. **Kind**
   - **Epic step** — `--step <N>`, or the body is an epic plan (step list + `### <N> ·` sections).
     The brief is the plan's shared sections (objective, invariants, PR contract) plus step N in full
     (scope, « Comment tester », « Terminé quand »), and the spec files the plan links. Base branch:
     `--base`, else the epic branch the plan names; the recette step targets the default branch. An
     epic without a step number → ask which step, first unticked one recommended. A step already
     ticked → say so and ask before going on.
   - **Idea** (label `idea`) — not framed yet: recommend `/epic <n>`, go on only if the user confirms.
   - **Issue** (anything else) — title, body, the comments that carry a decision, a reproduction or a
     rejected option; task-list items become acceptance criteria. A `bug` label in a feature workflow
     (or the reverse) → say once which workflow fits better, then go on.
3. **Link line** for the PR body:
   - PR into the default branch → `Closes #<n>`.
   - PR into another branch (epic step) → `Partie de #<epic> — étape <N>`: GitHub only closes issues
     on merge into the default branch, and the epic closes with its recette PR.

## Output

```
📌 Issue #<n> — <title> · <epic step N | issue | idea> · base <branch>
Brief: <2–4 lines>
Criteria:
- [ ] <criterion>
Specs: <paths or —>
PR link: Closes #<n> | Partie de #<epic> — étape <N>
```
