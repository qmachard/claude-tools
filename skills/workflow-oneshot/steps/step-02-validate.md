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

### 2. Reconcile Project Docs (only if the change materially touches them)

OneShot is deliberately minimal, so this runs **only when project docs exist AND this change actually deviates from or extends them**. Otherwise skip silently.

1. **Check for a material decision** — did this task swap a library, add a pattern/endpoint/data model, change a user flow/screen/component, or drop/add/reshape product scope? If not → skip, note nothing.
2. **Locate docs** (skip a dimension whose doc is absent — never create one):
   - Architecture → `docs/architecture.md`
   - UX → `docs/ux.md`, `docs/ux-design.md`, or `docs/ux/*.md`
   - PRD → `docs/prd.md` or `docs/prd/*.md`
3. **Draft surgical updates** — for each affected dimension that has a doc, spawn the owning agent in parallel (distinct files, no conflict; never `git stash` / `git add .` — see [[feedback-git-parallel-agents]]):
   - `team-architect` → architecture doc · `team-ux` → UX doc (UI work) · `team-pm` → PRD
   - Each produces a **minimal patch** (only what changed; preserve voice/structure/frontmatter; record drops/deferrals explicitly — no rewrites).
   - This is the one exception to OneShot's "no subagents" rule; keep it to the affected doc(s) only.
4. **Confirm before persisting** (garde-fou — NEVER silent doc changes): present the proposed changes and **MUST use `AskUserQuestion`** — "Apply" / "Skip". On Apply, write the edits and include the doc files in the commit below.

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
