---
# claude-tools: requires=verify-runtime,reconcile-docs,ship
name: oneshot
description: Fast feature implementation for small tasks — Explore, Code, Validate. Use instead of apex for focused, single-scope changes.
argument-hint: "[-b] [-pr] [-w] <task description>"
---

# OneShot — Fast Feature Workflow

Ship small features fast. Explore minimal context, code, validate. Done.

## Policies

The shared rules in `.claude/rules/` apply — `language.md`, `concision.md`, `interactive-stops.md` — and are not repeated here. Specific to this skill:

- **Answers** — what changed, in one or two lines.
- **Documentation** — patch the lines that changed. No new doc file, ever.
- **Atomic skills** — validation runs through `verify-runtime`, doc reconciliation through `reconcile-docs`, commit/push/PR through `ship`.

No review pass here: OneShot ships small, verified changes. When a change warrants an adversarial review, run `/apex -x` instead.

## Context

- Git state: !`git status`
- Current branch: !`git branch --show-current`

## Usage

```
/oneshot add logout button to navbar
/oneshot -b fix date formatting in dashboard
/oneshot -pr add email validation to signup form
/oneshot -w add toast on save success
```

## Flags

| Flag | Long | Description |
|------|------|-------------|
| `-b` | `--branch` | Verify not on main, create branch if needed |
| `-pr` | `--pull-request` | Create PR at end (enables -b) |
| `-w` | `--worktree` | Require execution inside a git worktree; commit + push so the user can review locally (enables -b) |

## When to use OneShot vs Apex

| Use OneShot | Use Apex |
|-------------|----------|
| Single file or 2-3 related files | Cross-cutting changes across many files |
| Familiar stack, known patterns | Unfamiliar library or complex integration |
| Bug fix, small feature, UI tweak | Major feature, architecture change |
| Clear requirements, obvious approach | Ambiguous requirements, needs research |

## State Variables

```
{task_description}    - What to implement
{feature_name}        - Kebab-case identifier
{branch_mode}         - Boolean
{pr_mode}             - Boolean
{worktree_mode}       - Boolean
{branch_name}         - Current branch name
```

## Workflow

```
step-00-init → step-01-code → step-02-validate
```

## Constraints

- ONE task only — no tangential improvements
- NO new documentation files — but if the change materially affects EXISTING project docs (`docs/prd.md`, `docs/architecture.md`, `docs/ux*.md`), reconcile them through `reconcile-docs` at validate (step-02)
- NO refactoring outside immediate scope
- NO "while I'm here" additions
- Direct tools only — no subagents, EXCEPT the agents `reconcile-docs` uses for the affected doc(s)
- If stuck > 2 attempts: report blocker and stop

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
