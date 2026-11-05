---
name: fix
argument-hint: "[-a] [-r] [-w] [-pr] <error description>"
description: Systematic bug fixing workflow — analyze, research solutions, implement fix, verify with runtime execution. Emphasizes reproducing before fixing and multi-layer verification.
---

# Fix — Bug Fixing Workflow

Systematic debugging and fix workflow. Reproduce first, research solutions, implement precisely, verify at runtime.

## Policies

The shared rules in `.claude/rules/` apply — `language.md`, `concision.md`, `interactive-stops.md` — and are not repeated here. Specific to this skill:

- **Auto mode** — when `{auto_mode}` is true, auto-select the recommended solution and skip confirmations.
- **PR mode** — `-pr` is itself the explicit authorization to commit, push and open a PR: when `{pr_mode}` is true, do it without asking (the branch is guaranteed non-`main`/`master` at init). The other NEVER guardrails (overwrite, silent doc changes) still ask.
- **Answers** — root cause, then fix, in a couple of lines. The investigation trail only if asked.
- **Scope** — fix the reported bug only; adjacent problems get reported.
- **PRs** — title and body follow `references/pr-description.md` (bug fix template).

## Review (`{review_mode}`)

Re-reading your own fix is **off by default** — layer 3 (runtime execution) is the proof, not a second read. The `-r` flag is the user's explicit request for an adversarial pass; without it, no `code-reviewer` is spawned.

## Context

- Git state: !`git status`
- Current branch: !`git branch --show-current`

## Usage

```
/fix [error description or context]
/fix -a [error]          # Auto mode — minimal confirmations
/fix -r [error]          # Review mode — adversarial review of the fix
/fix -w [error]          # Worktree mode — commit + push after fix for local review
/fix -pr [error]         # PR mode — fix branch, commit, push and open a PR
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Auto-select recommended solution, minimal prompts |
| `review_mode` | `-r`, `--review` | Adversarial review of the fix by `code-reviewer` (verify, layer 3b) |
| `worktree_mode` | `-w`, `--worktree` | Require execution inside a git worktree; commit + push the fix so the user can review locally |
| `pr_mode` | `-pr`, `--pull-request` | Work on a fix branch (created from `main`/`master` if needed); commit, push and open a PR once verified |

## Core Principle

> Tests passing ≠ fix working. Always execute the actual code path.

The Verification Pyramid:
1. **Static analysis** — syntax, imports, types
2. **Automated checks** — build, lint, tests
3. **Runtime execution** (CRITICAL) — actual behavior, real execution
4. **User confirmation** — manual review

~20-40% of fixes that pass tests still fail at runtime. NEVER skip layer 3.

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-architect` | Explores codebase impact, validates solution feasibility; reconciles `docs/architecture.md` when the fix changes documented behavior | Analyze, Find Solutions, Verify |
| `team-dev` | Implements the fix (full-stack or ambiguous) | Fix |
| `team-dev-front` | Implements frontend fixes (components, pages, CSS) | Fix |
| `team-dev-back` | Implements backend fixes (API, DB, services) | Fix |
| `team-pm` | Reconciles PRD when the fix invalidates a documented requirement/AC | Verify |
| `team-ux` | Reconciles UX docs when the fix changes a documented user flow/behavior (UI fixes) | Verify |
| `code-reviewer` | Adversarial review of the fix (security, logic, regression) — only with `-r` | Verify |

## State Variables

```
{error_context}       - User's error description
{auto_mode}           - Boolean
{review_mode}         - Boolean
{worktree_mode}       - Boolean
{pr_mode}             - Boolean
{branch_name}         - Current branch (captured in worktree or PR mode)
{pr_url}              - URL of the created PR (PR mode)
{error_analysis}      - Root cause analysis results
{debug_logs}          - Tracked debug logs (for cleanup)
{solutions}           - Researched solutions list
{selected_solution}   - User's chosen solution
{files_modified}      - Files changed during fix
{verification_result} - Multi-layer verification outcome
```

## Workflow

```
step-00-init → step-01-analyze → [step-01b-log-technique]
  → step-02-find-solutions → step-03-propose
  → step-04-fix → step-05-verify
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
