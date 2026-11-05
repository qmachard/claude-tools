---
name: plan-change
description: Plan a change before coding it — gather context, write a file-by-file plan, check that it ships as a reviewable PR (and propose a split when it doesn't), then build the task graph. Use before implementing a feature or change that touches more than a couple of files.
argument-hint: "[--auto] [--economy] <what to build or change>"
---

# Plan Change — Context, Plan, Split, Tasks

Planning only: nothing is implemented here. Planning errors cost more than execution errors — think before committing to a strategy.

## Arguments

- `--auto` — no questions: keep one PR, apply defaults, record the recommended split instead of asking.
- `--economy` — no subagents: explore with `Glob` / `Grep` / `Read` directly, skip the `team-pm` check.

## Process

### 1. Context

Discover what exists — never decide how yet.

- Default: `team-architect` (Agent, `run_in_background: false`) maps structure, conventions, module boundaries and the patterns relevant to the task. For an external library, fetch its current docs (Context7, or the web).
- `--economy`: `Glob` the structure, `Grep` imports and conventions, `Read` configs, entry points and related modules.
- Infer the acceptance criteria from the request.

### 2. Plan

1. Clarify real ambiguities with the user (`AskUserQuestion`, unless `--auto`). Not "ready to proceed?" — questions whose answer changes the plan.
2. Write the plan **by file**, in dependency order:

   ```
   ### 1. path/to/file.ts (modify)
   - What changes and why
   - Depends on: — / file N
   ```

3. Unless `--economy`, have `team-pm` (Agent, `run_in_background: false`) check that every acceptance criterion maps to at least one file change.

### 3. PR split check

Past a certain size, a PR stops being reviewed and starts being approved.

- **Alert** when the plan exceeds ~400 changed lines, ~15 files, or mixes 2+ independent concerns (refactor + behavior change, migration + feature, backend + frontend that could land behind a flag).
- **Split** along seams that keep each PR independently reviewable and mergeable: prep/refactor first (no behavior change), then the feature, then the cleanup. Never cut mid-concern — a repo broken between PRs is worse than one big PR.

  ```
  ⚠️ Plan too large for one review — ~<lines> lines / <files> files / <concerns> concerns
  1. <PR 1 title> — <files> files, ~<lines> lines — <why it stands alone>
  2. <PR 2 title> — depends on PR 1 — ...
  ```

- **Ask** (`AskUserQuestion`): "Split — start with PR 1" (recommended) · "Keep one PR" · "Adjust the split". With `--auto`, keep one PR and record the split as deferred.
- On a split, narrow the plan to slice 1. The other slices are **deferred**: not implemented in this run, carried to the PR as follow-ups.

### 4. Tasks

- `TaskCreate` one task per coherent unit of 1-3 files (`subject`, `description`, `activeForm`), then wire dependencies with `TaskUpdate` (`addBlockedBy`) — they cannot be set at creation.
- Give each task: id, title, objective, files (a hard boundary), acceptance criteria, and the agent that fits — `team-dev-front` (UI), `team-dev-back` (API, DB, services), `team-dev` (full-stack or unclear). Group them into dependency levels: level N starts only once level N-1 is done.
- Present the plan, the split decision and the task levels; unless `--auto`, confirm (`AskUserQuestion`). This is the last gate before code gets written.

## Output

```
🗺 Plan — <n> files · <n> tasks in <n> levels
PR: single, reviewable | slice 1/N — deferred: <titles>
Acceptance criteria:
- [ ] AC1
```

Then return to the caller's next step, if a workflow invoked this skill.
