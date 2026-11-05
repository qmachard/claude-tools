---
name: plan-change
description: Plan a change before coding it — gather context, write a file-by-file plan, check it ships as a reviewable PR (and propose a split when it doesn't), then build the task graph. Use before implementing a feature or change that touches more than a couple of files.
argument-hint: "[--auto] [--economy] <what to build or change>"
---

# Plan Change

Planning only — nothing gets implemented here.

- `--auto` — no questions: defaults everywhere, one PR, the recommended split recorded as deferred.
- `--economy` — no subagents: explore with `Glob` / `Grep` / `Read`, skip the `team-pm` check.

## 1. Context

What exists, not how to change it yet. By default `team-architect` maps the structure, conventions, boundaries and patterns relevant to the task. For an external library, fetch its current docs (Context7). Infer the acceptance criteria from the request.

## 2. Plan

Ask only the questions whose answer changes the plan. Then plan **by file**, in dependency order — each file with its change, its reason, and what it depends on. Unless `--economy`, `team-pm` checks that every acceptance criterion maps to a file change.

## 3. PR split check

Past a certain size a PR stops being reviewed and starts being approved. Alert when the plan exceeds ~400 changed lines, ~15 files, or mixes independent concerns (refactor + behavior change, migration + feature, backend + frontend that could land behind a flag):

```
⚠️ Plan too large for one review — ~<lines> lines / <files> files / <concerns> concerns
1. <PR 1> — <files> files, ~<lines> lines — <why it stands alone>
2. <PR 2> — depends on PR 1 — …
```

Cut along seams that keep each PR mergeable on its own — prep or refactor first, then the feature, then the cleanup; never mid-concern. Ask: "Split — start with PR 1" (recommended) · "Keep one PR" · "Adjust the split". On a split, narrow the plan to slice 1; the other slices are deferred to follow-up PRs.

## 4. Tasks

One task per coherent unit of 1-3 files, with: objective, files (a hard boundary), acceptance criteria, and agent — `team-dev-front` (UI), `team-dev-back` (API, DB, services), `team-dev` (full-stack or unclear). Wire the dependencies and group the tasks into levels: level N starts once level N-1 is done.

Present plan, split and levels; unless `--auto`, confirm — the last gate before code gets written.

## Output

```
🗺 Plan — <n> files · <n> tasks in <n> levels
PR: single, reviewable | slice 1/N — deferred: <titles>
Acceptance criteria:
- [ ] AC1
```
