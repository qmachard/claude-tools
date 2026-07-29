---
name: dev-story
description: Implement a story end-to-end — from local file or GitHub issue. Analyze, plan, implement tasks, validate, review, commit. Supports solo and team modes.
argument-hint: <story-file-or-issue-number> [-a] [-b] [-p] [-w] [-x] [-t] [-e] [--teams] [--base <branch>]
---

# Dev Story — Story Implementation Workflow

Implement a story end-to-end: load spec, analyze codebase, implement tasks, validate, review, commit.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.
- **Exception — `{pr_mode}`**: the `-p`/`--pr` flag is itself an explicit authorization to push and open a PR. When `{pr_mode}` is true, do NOT ask before committing, pushing, or creating the PR — commit, push, and open the PR directly (the branch is already guaranteed non-`main`/`master` and targets `{base_branch}`, resolved at init step-00). The other garde-fous (overwrite, auto-commit of unrelated changes, silent doc changes) still apply.

## Context

- Git state: !`git status`
- Current branch: !`git branch --show-current`
- Recent commits: !`git log --oneline -5`
- Project config: !`cat .claude/project.json 2>/dev/null || echo "no project config"`

## Usage

```
/dev-story 1.2                         # Story 1.2 — auto-resolved from GitHub or local files
/dev-story path/to/story.md           # Local story file (explicit path)
/dev-story 42                          # GitHub issue #42 (requires .claude/project.json)
/dev-story 1.2 -a -b                  # Story number + auto mode + branch
/dev-story 42 --teams -p              # GitHub issue, team mode, create PR (targets current branch)
/dev-story 1.2 -p --base main         # PR targeting an explicit base branch (overrides auto-detect)
/dev-story 1.2 -w -b                  # Isolate work in a git worktree carrying the story branch
/dev-story 1.2 -w                     # Detached worktree from the current branch (or main if detached)
```

### Epic worktree workflow

When the command is launched from a worktree checked out on an epic branch (e.g. `epic/auth`),
`{base_branch}` defaults to that current branch. The story branch (`feat/story-<identifier>`) is
created from it, and `--pr` opens the PR against that epic branch — not against `main`. Use
`--base <branch>` to target a different branch.

Running dev-story again from the same worktree (e.g. story 8.2 right after 8.1, while still
checked out on `feat/story-8.1`) resolves the epic parent automatically — the workflow reads
`git config branch.feat/story-8.1.parent` (persisted on the previous run), falls back to
`@{upstream}`, then to `main`. It never uses a sibling `feat/story-*` branch as the base, and it
does not ask for confirmation: the parent is deterministic.

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve steps |
| `branch_mode` | `-b`, `--branch` | Create feature branch, commit per milestone |
| `pr_mode` | `-p`, `--pr` | Create PR at finish (implies `-b`); PR targets `{base_branch}` (current branch at launch, or `--base` if provided) |
| `base_branch` | `--base <branch>` | Override the PR base branch. Default: branch currently checked out when the workflow starts (supports epic worktrees) |
| `worktree_mode` | `-w`, `--worktree` | Run the whole workflow in a dedicated git worktree, created from the current branch (or `main` detached when HEAD has no branch). With `-b`/`-p` the worktree carries the new story branch; otherwise it is a detached checkout |
| `examine_mode` | `--no-examine` to disable | Adversarial code review before finish **(default: ON)** |
| `test_mode` | `-t`, `--test` | Generate and run tests |
| `economy_mode` | `-e`, `--economy` | No subagents, direct tools only |
| `teams_mode` | `--teams` | Parallel execution with team agents |

## Project Config

Optional `.claude/project.json` at project root — shared across skills:

```json
{
  "github": {
    "owner": "user-or-org",
    "repo": "repo-name"
  }
}
```

Required when story source is a GitHub issue number.

## Story Sources

### Story Number (auto-resolved)
A dotted number like `1.2`, `2.1`, `3.4`. The skill resolves it automatically:
1. If `.claude/project.json` exists with `github` config → search GitHub issues for a story matching that number (title contains "Story 1.2" or "[1.2]" or "story-1.2")
2. Otherwise → search local `docs/stories/` for a file matching `story-1.2-*.md`

### Local File
Any markdown file with story content. The skill infers:
- **Tasks/subtasks** from checkboxes (`- [ ]`), headers, or numbered lists
- **Acceptance criteria** from AC sections, or inferred from task descriptions
- **Context** from any additional content (dev notes, technical details, etc.)

### GitHub Issue
A GitHub issue number (integer). Uses `gh-issue` agent to read the issue. Same inference logic.

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-architect` | Codebase analysis, impact assessment; reconciles `docs/architecture.md` with implementation decisions | Analyze, Finish |
| `team-ux` | User flows, screen specs, component inventory (UI stories only, runs in parallel with architect); reconciles UX docs with implementation decisions | Analyze, Finish |
| `team-pm` | Validates AC coverage, story completeness; reconciles PRD scope with implementation decisions | Plan, Validate, Finish |
| `team-dev` | Implements tasks (full-stack) | Implement |
| `team-dev-front` | Implements frontend tasks | Implement |
| `team-dev-back` | Implements backend tasks | Implement |
| `code-reviewer` | Adversarial review | Review |
| `gh-issue` | Read/comment on GitHub issues | Load, milestones |

## State Variables

```
{story_source}        - "file", "github", or "story-number"
{story_path}          - File path or issue number
{story_content}       - Raw story content
{tasks}               - Extracted tasks list
{acceptance_criteria}  - Extracted AC
{github_config}       - Owner/repo from project.json (if github)
{base_branch}         - Branch used as parent for the story branch and PR target (auto-detected from the current branch at launch, overridable via --base)
{branch_name}         - Git branch (if branch_mode), created from {base_branch}
{worktree_path}       - Path of the dedicated worktree (if worktree_mode)
{auto_mode}           - Boolean
{branch_mode}         - Boolean
{pr_mode}             - Boolean
{worktree_mode}       - Boolean
{examine_mode}        - Boolean
{test_mode}           - Boolean
{economy_mode}        - Boolean
{teams_mode}          - Boolean
```

## Workflow

```
step-00-init → step-01-load-story → step-02-analyze
  → step-03-plan → step-04-implement
  → step-05-validate → [step-06-review]
  → step-07-finish (reconcile PRD / architecture / UX docs, then commit)
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
