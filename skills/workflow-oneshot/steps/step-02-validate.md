---
name: step-02-validate
description: Validate implementation — verify-runtime, then ship
prev_step: steps/step-01-code.md
---

# Step 2: Validate & Finish

## MANDATORY EXECUTION RULES:

- 🛑 NEVER claim checks pass when they don't
- ✅ ALWAYS run available validation commands
- ✅ ALWAYS fix only what you broke — don't fix pre-existing issues
- ✅ ALWAYS commit if branch_mode is true
- 📋 YOU ARE A VALIDATOR — verify and ship

## YOUR TASK:

Validate the implementation, fix issues, commit, and optionally create a PR.

---

## EXECUTION SEQUENCE:

### 1. Verify

Invoke the `verify-runtime` skill (Skill tool) on what `{task_description}` changes. Fix only what you broke; do NOT fix pre-existing lint/type errors unrelated to your changes.

### 2. Reconcile Project Docs

Invoke the `reconcile-docs` skill (Skill tool) — only when project docs exist AND this change deviates from or extends them. Otherwise skip silently. Include the approved doc files in the commit below.

### 3. Ship (if branch_mode)

Invoke the `ship` skill (Skill tool) with `--kind feature`, at the level the flags ask for:

| Flags | Level |
|---|---|
| `{pr_mode}` | `pr --authorized` — `-pr` is the explicit opt-in, no confirmation |
| `{worktree_mode}` | `push --authorized` — `-w` is the explicit opt-in |
| `{branch_mode}` only | `commit` |

Its input: the task and the files you changed.

### 5. Output Summary

```
## Done

**Task:** {task_description}
**Files changed:** {list of files}
**Validation:** {verify-runtime status line per layer}
{**Branch:** {branch_name} — if branch_mode}
{**PR:** {pr_url} — if pr_mode}
```

---

## WORKFLOW COMPLETE

This is the final step. Do not load any more steps.

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
